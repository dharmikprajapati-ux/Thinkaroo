import 'package:material_ui/material_ui.dart' show MaterialApp;
import 'package:thinkaroo/family.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thinkaroo/course.dart';
import 'package:thinkaroo/progress.dart';
import 'package:thinkaroo/lesson_visual.dart';

void main() {
  testWidgets('parent assignment keeps the previewed questions and order', (
    tester,
  ) async {
    final db = ProgressStore(':memory:');
    addTearDown(db.close);
    final p = db.load();
    final r = p.course.first..startRound(1, roundSeed: 14);
    for (int i = 0; i < 10; i++) {
      final q = r.quiz(1, i);
      r.draft = q.options.indexWhere((v) => (v == q.key) != (r.goalAt(i) == 2));
      r.commit(1, skip: i == 9);
    }
    r.submit(1);
    db.save(p);
    final f = p.suggestion!.focus!;
    expect(p.reports.first.finding, contains('2 missed'));
    await tester.pumpWidget(MaterialApp(home: FamilyPage(db)));
    await tester.pumpAndSettle();
    expect(find.text('7/10 correct'), findsOneWidget);
    Future<void> tap(String title) async {
      final button = find.text(title).first;
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();
      await tester.tap(button);
      await tester.pumpAndSettle();
    }

    await tap('Preview • Take away');
    for (int i = 0; i < 3; i++) {
      expect(find.textContaining(f.item(i).prompt), findsOneWidget);
    }
    await tap('Assign 3 questions');
    final saved = db.load().pendingSet!;
    expect(saved.assigned, isTrue);
    for (int i = 0; i < 3; i++) {
      expect(saved.item(i).prompt, f.item(i).prompt);
      expect(saved.item(i).options, f.item(i).options);
    }
  });
  test('quiz drafts, skips, corrections, focused practice and delayed check survive restarts', () {
    final db = ProgressStore(':memory:');
    addTearDown(db.close);
    var p = db.load();
    var r = p.course.first..startRound(1, roundSeed: 14);
    final q = r.quiz(1, 0);
    r.draft = q.options.indexWhere((v) => v != q.key);
    db.save(p);
    p = db.load();
    r = p.course.first;
    expect(r.draft, isNotNull);
    r.commit(1);
    for (int i = 1; i < 10; i++) {
      final task = r.quiz(1, i);
      r.draft = task.options.indexWhere(
        (v) => (v == task.key) != (r.goalAt(i) == 2),
      );
      r.commit(1, skip: i == 9);
    }
    expect(r.scores, isEmpty);
    db.save(p);
    p = db.load();
    r = p.course.first;
    expect(r.cursor, 10);
    r.move(0);
    r.draft = q.options.indexOf(q.key);
    r.commit(1);
    r.move(10);
    r.submit(1);
    r.submit(1);
    expect(r.scores, [7]);
    expect(r.reports.single.initial, 6);
    expect(p.suggestion!.targets, [2]);
    final original = p.suggestion!.focus!;
    expect(original.seeds.toSet().length, 4);
    original.assigned = true;
    final now = DateTime(2026, 12, 13);
    original.selected = original
        .item(0)
        .options
        .indexWhere((v) => v != original.item(0).key);
    original.answer(now);
    db.save(p);
    p = db.load();
    final f = p.pendingSet!;
    expect(f.wrong, isNotNull);
    for (int i = 0; i < 3; i++) {
      final task = f.item(i);
      f.selected = task.options.indexOf(task.key);
      f.answer(now);
    }
    expect(f.independent, 2);
    expect(f.due(now.add(const Duration(hours: 47))), isFalse);
    final later = now.add(const Duration(hours: 48));
    expect(f.due(later), isTrue);
    f.selected = f.item(3).options.indexOf(f.item(3).key);
    f.answer(later);
    p.course.first.startRound(1);
    db.save(p);
    expect(db.load().reports.first.focus!.passed, isTrue);
    expect(db.load().course.first.scores, [7]);
    expect(db.load().victories, 0);
  });
  test('rotated shapes have neutral spoken prompts', () {
    for (int i = 0; i < 3; i++) {
      final q = taskFor(10, 2, i);
      expect(q.spoken, isNot(contains(q.key)));
    }
  });
}
