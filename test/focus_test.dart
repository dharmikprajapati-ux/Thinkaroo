import 'package:flutter_test/flutter_test.dart';
import 'package:thinkaroo/learning.dart';
import 'package:thinkaroo/main.dart';
import 'package:thinkaroo/progress.dart';

void main() {
  test(
    'One miss, duplicate items, skips and different mistakes do not trigger',
    () {
      final one = Session(Mode.quiz)
        ..answer(0, 6)
        ..submit();
      expect(recommend([one, one]), isNull);
      final mixed = Session(Mode.quiz)
        ..answer(0, 6)
        ..answer(2, 6)
        ..submit();
      expect(recommend([mixed]), isNull);
      final draft = Session(Mode.quiz)
        ..answer(0, 6)
        ..answer(2, 10);
      expect(recommend([draft]), isNull);
      draft.submit();
      expect(recommend([draft]), FocusSkill.start);
    },
  );
  test('Two coached retries keep the signal until first-try success', () {
    final p = Session(Mode.practice)
      ..answer(0, 3)
      ..answer(0, 5)
      ..answer(1, 6)
      ..answer(2, 5)
      ..answer(2, 2)
      ..submit();
    expect(recommend([p]), FocusSkill.removed);
    final q = Session(Mode.quiz)
      ..answer(0, 4)
      ..answer(2, 4)
      ..submit();
    expect(recommend([q, p]), isNull);
  });
  test('Joining errors select two fresh joining tasks and a contrast', () {
    final p = Session(Mode.practice)
      ..answer(0, 5)
      ..answer(1, 2)
      ..answer(1, 6)
      ..answer(2, 2)
      ..submit();
    final q = Session(Mode.quiz)
      ..answer(1, 3)
      ..submit();
    expect(recommend([q, p]), FocusSkill.join);
    final seen = [...p.attempts, ...q.attempts].map((a) => a.story);
    final tasks = targetedRound(addition: true, round: 0, recent: seen);
    expect(tasks.map((s) => s.join), [true, true, false]);
    expect(tasks.map((s) => s.worked).toSet().length, 3);
    expect(tasks.any((s) => seen.any((v) => s.worked == v.worked)), isFalse);
  });
  testWidgets(
    'Recommendation starts persisted practice without replacing quiz',
    (t) async {
      final db = ProgressStore(':memory:');
      addTearDown(db.close);
      final p = db.load()..mode = Mode.quiz;
      p.sessions[Mode.quiz]!
        ..answer(0, 6)
        ..answer(2, 10)
        ..submit();
      db.save(p);
      await t.pumpWidget(Thinkaroo(initial: p..welcomed = true, store: db));
      await t.tap(find.text('Play'));
      await t.pumpAndSettle();
      await t.tap(find.text('Quiz'));
      await t.pumpAndSettle();
      final start = find.text('Start focused practice');
      await t.ensureVisible(start);
      await t.tap(start);
      await t.pumpAndSettle();
      expect(find.text('Focused practice'), findsOneWidget);
      final saved = db.load();
      expect(saved.sessions[Mode.quiz]!.submitted, isTrue);
      final practice = saved.sessions[Mode.practice]!;
      expect(practice.focus, FocusSkill.start);
      expect(practice.attempts.map((a) => a.story.join), [false, false, true]);
    },
  );

  testWidgets('Keep unfinished practice intact after a quiz recommendation', (
    t,
  ) async {
    final db = ProgressStore(':memory:');
    addTearDown(db.close);
    final p = db.load()..mode = Mode.quiz;
    p.sessions[Mode.practice]!.answer(0, 8);
    p.sessions[Mode.quiz]!
      ..answer(0, 6)
      ..answer(2, 10)
      ..submit();
    db.save(p);
    await t.pumpWidget(Thinkaroo(initial: p..welcomed = true, store: db));
    await t.tap(find.text('Play'));
    await t.pumpAndSettle();
    await t.tap(find.text('Quiz'));
    await t.pumpAndSettle();
    final resume = find.text('Finish current practice');
    await t.ensureVisible(resume);
    await t.tap(resume);
    await t.pumpAndSettle();
    expect(db.load().sessions[Mode.practice]!.attempts.first.answers, [8]);
    expect(find.text('What happened to the 3 ducks?'), findsOneWidget);
  });
}
