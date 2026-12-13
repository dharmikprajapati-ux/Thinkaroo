import 'package:flutter_test/flutter_test.dart';
import 'package:thinkaroo/chapter.dart';
import 'package:thinkaroo/main.dart';
import 'package:thinkaroo/progress.dart';

void main() {
  test('All three forms have verified keys and distinct options', () {
    for (var k = 0; k < 3; k++) {
      final p = ChapterProgress()..round = k;
      final keys = [
        ['5', '8 − 2', '5', '7', '4', 'Count the steps from 2 up to 8.'],
        ['6', '9 − 2', '6', '8', '6', 'Count the steps from 3 up to 9.'],
        ['7', '10 − 2', '4', '9', '8', 'Count the steps from 4 up to 10.'],
      ][k];
      for (final (i, q) in p.items.indexed) {
        expect(q.answer, keys[i]);
        expect(q.choices.toSet().length, q.choices.length);
        p.index = i;
        p.select(keys[i]);
      }
      p.submit();
      expect(p.score, 6);
      expect(p.review, isEmpty);
      expect(() => p.select('1'), throwsStateError);
    }
  });
  test(
    'SQLite saves revisions, skipped items and chapter scores separately',
    () {
      final db = ProgressStore(':memory:');
      addTearDown(db.close);
      final learner = db.load();
      final p = learner.chapter;
      p.completed.add(LessonGoal.join);
      p.select('2');
      p.select('5');
      p.index = 1;
      db.save(learner);
      final reopened = db.load();
      final q = reopened.chapter;
      expect(q.completed, contains(LessonGoal.join));
      expect(q.index, 1);
      q.submit();
      q.submit();
      expect(q.firstScore, 0);
      expect(q.score, 1);
      expect(q.history.length, 1);
      expect(q.review.length, 3);
      q.retry();
      db.save(reopened);
      expect(db.load().chapter.history.single.finalScore, 1);
      expect(db.load().chapter.answers, isEmpty);
      expect(db.recent(), isEmpty);
      expect(db.pending(), isNull);
    },
  );
  testWidgets(
    'Model two jumps, retry a guided response, submit a quiz without early answers',
    (t) async {
      await t.pumpWidget(const Thinkaroo());
      Future<void> tap(String label) async {
        final f = find.text(label);
        await t.ensureVisible(f);
        await t.pumpAndSettle();
        await t.tap(f);
        await t.pumpAndSettle();
      }

      await tap('Let’s play');
      await tap('Play');
      await tap('Chapter 1 • Pond pals');
      await tap('Put groups together');
      await tap('Add a frog');
      await tap('Add a frog');
      await tap('3');
      expect(find.text(LessonGoal.join.hint), findsOneWidget);
      await tap('8');
      expect(find.textContaining('3 + 5 = 8'), findsOneWidget);
      await t.tap(find.byTooltip('Chapter menu'));
      await t.pumpAndSettle();
      await tap('Start chapter quiz');
      await tap('5');
      expect(find.text('17%'), findsOneWidget);
      await tap('Next question');
      for (var i = 0; i < 4; i++) {
        await tap('Skip for now');
      }
      expect(find.text('17%'), findsOneWidget);
      await tap('Review answers');
      expect(find.textContaining('2 + 3 = 5'), findsNothing);
      await tap('Submit chapter quiz');
      expect(find.textContaining('Final score: 1/6'), findsOneWidget);
      await t.tap(find.byTooltip('Chapter menu'));
      await t.pumpAndSettle();
      await t.tap(find.byTooltip('Back to practice'));
      await t.pumpAndSettle();
      expect(find.text('Last quiz 1/6'), findsOneWidget);
      expect(find.text('1/${pondPath.length} lessons'), findsOneWidget);
    },
  );
}
