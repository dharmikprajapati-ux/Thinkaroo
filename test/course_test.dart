import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thinkaroo/course.dart';
import 'package:thinkaroo/fluency.dart';
import 'package:thinkaroo/main.dart';
import 'package:thinkaroo/progress.dart';

void main() {
  test(
    '13 chapters produce ten distinct prompts with a single selectable key',
    () {
      for (int u = 1; u <= 13; u++) {
        for (int seed = 0; seed < 100; seed++) {
          final r = UnitRecord()..startRound(u, roundSeed: seed);
          final seen = <String>{};
          for (int i = 0; i < 10; i++) {
            final q = r.quiz(u, i);
            if (u <= 5 || (u == 8 && r.goalAt(i) >= 2)) {
              for (final value in RegExp(
                r'\d+',
              ).allMatches([q.ask, q.reason, ...q.options].join(' '))) {
                expect(int.parse(value[0]!), inInclusiveRange(0, 20));
              }
            }
            expect(seen.add(q.ask), isTrue, reason: '$u $i $seed ${q.ask}');
            expect(q.options.toSet().length, 3);
            expect(q.options, contains(q.key));
            expect(q.tip, isNotEmpty);
          }
        }
      }
    },
  );
  test('Course resumes the same quiz and records each submission once', () {
    final db = ProgressStore(':memory:');
    addTearDown(db.close);
    var p = db.load();
    for (int u = 1; u <= 13; u++) {
      for (int i = 0; i < 10; i++) {
        final r = p.course[u - 1];
        final q = r.quiz(u, i);
        r.answer(u, q.options.indexOf(q.key));
        db.save(p);
        p = db.load();
        expect(p.course[u - 1].responses.length, i + 1);
      }
      expect(p.course[u - 1].scores, [10]);
      expect(() => p.course[u - 1].answer(u, 0), throwsStateError);
      expect(p.victories, u);
    }
  });
  test(
    'Five more targets misses without repeating the quiz or granting a win',
    () {
      final q = Sprint(1);
      for (int i = 0; i < 10; i++) {
        q.pick(i < 2 ? null : q.current.answer, Duration.zero);
      }
      final extra = Sprint.more(9, q);
      expect(extra.items.length, 5);
      expect(
        [...q.items, ...extra.items].map((e) => e.worked).toSet().length,
        15,
      );
      for (int i = 0; i < 2; i++) {
        expect(extra.items[i].plus, q.items[i].plus);
        expect(extra.items[i].blank, q.items[i].blank);
      }
      while (!extra.finished) {
        extra.pick(extra.current.answer, Duration.zero);
      }
      expect(extra.won, isFalse);
      expect(extra.stars, 10);
    },
  );
  testWidgets(
    'Choose name once, open a lesson, finish quiz and play five more',
    (t) async {
      final p = Progress();
      await t.pumpWidget(Thinkaroo(initial: p));
      Future<void> tap(String label) async {
        final f = find.text(label);
        await t.ensureVisible(f);
        await t.pumpAndSettle();
        await t.tap(f);
        await t.pumpAndSettle();
      }

      await t.enterText(find.byType(TextField), ' Ari ');
      await tap('Let’s play');
      expect(find.text('Hi, Ari!'), findsOneWidget);
      expect(Progress.decode(p.encode()).needsWelcome, isFalse);
      await tap('Explore 13 chapters');
      await tap('1. What changed?');
      await tap('How many more?');
      await tap('My turn');
      await t.tap(find.byTooltip('Back'));
      await t.pumpAndSettle();
      await tap('Start 10 questions');
      for (int i = 0; i < 10; i++) {
        await tap(p.course.first.quiz(1, i).key);
        await tap(i == 9 ? 'Review answers' : 'Next');
      }
      await tap('Submit quiz');
      expect(find.text('10 right out of 10'), findsOneWidget);
      await tap('More ways to play');
      await tap('Play 5 more');
      for (int i = 0; i < 5; i++) {
        final f = find.byType(FilledButton).first;
        await t.ensureVisible(f);
        await t.tap(f);
        await t.pumpAndSettle();
      }
      await tap('Done for now');
      expect(p.victories, 1);
      expect(find.text('Hi, Ari!'), findsOneWidget);
    },
  );
}
