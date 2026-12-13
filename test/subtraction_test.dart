import 'package:material_ui/material_ui.dart';
import 'package:thinkaroo/subtraction_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thinkaroo/subtraction.dart';
import 'package:thinkaroo/progress.dart';

void main() {
  testWidgets('mark a space, finish a bridge, then submit and review', (
    t,
  ) async {
    final p = Progress();
    final r = p.subtraction;
    r.answers.addAll(r.items.take(4).map((q) => q.key));
    await t.pumpWidget(MaterialApp(home: SubtractionPage(p, () {})));
    Future<void> tap(Finder f) async {
      await t.ensureVisible(f);
      await t.tap(f);
      await t.pumpAndSettle();
    }

    await tap(find.bySemanticsLabel('Space between 14 and 15'));
    await tap(find.text('14').last);
    await tap(find.text('Next question'));
    for (final v in ['2', '6', '8']) {
      await tap(find.text(v).last);
      if (v != '8') await tap(find.text('Next box'));
    }
    await tap(find.text('Next question'));
    expect(r.answers.last, '2 + 6 = 8');
    expect(find.text('You finished all 20!'), findsNothing);
    r.answers.addAll(r.items.skip(6).take(13).map((q) => q.key));
    await t.pumpWidget(
      MaterialApp(home: SubtractionPage(p, () {}, key: UniqueKey())),
    );
    await t.pumpAndSettle();
    await tap(find.text('22'));
    await tap(find.text('Submit all 20'));
    expect(find.text('You finished all 20!'), findsOneWidget);
    expect(r.score(stretch: true), 6);
  });

  test('first draw matches the paper key and separates stretch scores', () {
    final p = Progress();
    final r = p.subtraction;
    expect(r.items.map((q) => q.key), [
      '7',
      '9',
      '5',
      '17',
      '14',
      '2 + 6 = 8',
      '5 + 4 = 9',
      '3 + 9 = 12',
      '3 + 6 = 9',
      '4 + 10 = 14',
      '11',
      '15 − 5 = 10',
      '13 − 8 = 5\n13 − 5 = 8',
      '8',
      '16',
      '9',
      '19',
      '12',
      '22',
      '22',
    ]);
    r.answers.addAll(r.items.map((q) => q.key));
    r.answers[5] = '1 + 7 = 8';
    final saved = Progress.decode(p.encode());
    expect(saved.subtraction.score(stretch: false), 13);
    expect(saved.subtraction.score(stretch: true), 6);
    expect(saved.victories, 0);
    saved.subtraction.next();
    expect(saved.subtraction.finished, isFalse);
    expect(saved.subtraction.answers, isEmpty);
    saved.subtraction.answers.add(saved.subtraction.items.first.key);
    final restored = Progress.decode(saved.encode()).subtraction;
    expect(restored.items.first.prompt, saved.subtraction.items.first.prompt);
    expect(restored.correct(restored.items.first), isTrue);
  });
  test('generated rounds keep four choices or two valid jumps and a total', () {
    for (int seed = 0; seed < 64; seed++) {
      final items = subtractionSet(seed);
      expect(items.length, 20);
      expect(items.where((q) => q.stretch).length, 6);
      for (final q in items) {
        if (q.bridge case final b?) {
          expect(
            q.key,
            '${b.via - b.from} + ${b.to - b.via} = ${b.to - b.from}',
          );
          expect(b.from < b.via && b.via < b.to && b.to <= 30, isTrue);
        } else {
          expect(q.choices.toSet().length, 4);
          expect(q.choices.where((v) => v == q.key).length, 1);
        }
      }
    }
    expect(
      () => SubtractionRound().restore({
        'round': 0,
        'answers': ['99'],
      }),
      throwsFormatException,
    );
  });
}
