import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:thinkaroo/coach_page.dart';
import 'package:thinkaroo/progress.dart';
import 'package:thinkaroo/quiz_coach.dart';

void main() {
  for (final skill in CoachSkill.values) {
    for (final perfect in [false, true]) {
      test(
        '$skill perfect $perfect saves and enforces a delayed independent check',
        () {
          final now = DateTime(2026, 12, 13, 12);
          final db = ProgressStore(':memory:');
          addTearDown(db.close);
          final p = db.load();
          final plan = QuizPlan.draw(skill, now, Random(9));
          p.plans.add(plan);
          for (final q in plan.items) {
            expect(q.options.toSet().length, 3);
            expect(q.options, contains(q.answer));
          }
          for (int i = 0; i < 4; i++) {
            final q = plan.current;
            plan.commit(
              !perfect && i == 0
                  ? q.options.firstWhere((n) => n != q.answer)
                  : q.answer,
              now,
            );
          }
          expect(plan.guided, !perfect);
          if (!perfect) {
            for (int i = 0; i < 3; i++) {
              plan.commit(plan.current.answer, now);
            }
          }
          db.save(p);
          final saved = db.load().plans.single;
          expect(saved.current.ask, plan.items[7].ask);
          expect(saved.score(0, 4), perfect ? 4 : 3);
          saved.commit(
            saved.current.answer,
            now.add(const Duration(hours: 47)),
          );
          expect(saved.index, saved.lastStart);
          for (int i = 0; i < 4; i++) {
            saved.commit(
              saved.current.answer,
              now.add(const Duration(hours: 48)),
            );
          }
          expect(saved.done, true);
          expect(saved.score(saved.lastStart, saved.index), 4);
          expect(p.victories, 0);
        },
      );
    }
  }
  testWidgets(
    'Coach records only committed choices, help keeps practice enabled',
    (t) async {
      final db = ProgressStore(':memory:');
      addTearDown(db.close);
      final p = db.load();
      p.plans.add(QuizPlan.draw(CoachSkill.left, null, Random(45)));
      db.save(p);
      await t.pumpWidget(MaterialApp(home: CoachPage(db)));
      await t.tap(find.text('I had help'));
      await t.pumpAndSettle();
      for (int i = 0; i < 4; i++) {
        await t.tap(find.text('${p.plans.last.items[i].answer}'));
        await t.pump();
        expect(db.load().plans.last.index, i);
        final next = find.text(i == 3 ? 'Finish check' : 'Next');
        await t.ensureVisible(next);
        await t.tap(next);
        await t.pumpAndSettle();
      }
      expect(db.load().plans.last.guided, true);
      expect(find.text('Check my answer'), findsOneWidget);
    },
  );
}
