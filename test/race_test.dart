import 'package:thinkaroo/progress.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thinkaroo/race.dart';
import 'package:thinkaroo/main.dart';

void main() {
  test(
    'Two-digit races have four trick turns and one valid choice per turn',
    () {
      for (var i = 0; i < 100; i++) {
        final items = Race(i).items;
        final main = items.take(10);
        expect(main.where((q) => q.add).length, 5);
        expect(main.where((q) => q.task != RaceTask.result).length, 4);
        expect(main.where((q) => q.task == RaceTask.balance).length, 2);
        for (final q in items) {
          expect(q.choices.toSet().length, 3);
          expect(q.choices, everyElement(inInclusiveRange(10, 99)));
          int evaluate(String side) {
            final parts = side.split(' ');
            if (parts.length == 1) return int.parse(side);
            final a = int.parse(parts.first), b = int.parse(parts.last);
            return parts[1] == '+' ? a + b : a - b;
          }

          expect(
            q.choices.where((v) {
              final sides = q.prompt.replaceFirst('?', '$v').split(' = ');
              return evaluate(sides.first) == evaluate(sides.last);
            }),
            [q.answer],
          );
          expect(
            RegExp(r'\d+').allMatches(q.worked).every((m) => m[0]!.length == 2),
            isTrue,
          );
        }
      }
    },
  );
  test('Perfect race reaches first directly', () {
    for (var i = 0; i < 50; i++) {
      final game = Race(i)..begin();
      expect(game.items.map((q) => q.worked).toSet().length, 13);
      for (var n = 0; n < 10; n++) {
        final before = game.distance;
        game.answer(game.current.answer);
        expect(game.distance, greaterThan(before));
      }
      expect(game.position, 1);
      expect(game.score, 10);
      expect(game.phase, Phase.finish);
    }
  });
  test('Three bonus strikes win without inflating the original score', () {
    final g = Race(3)
      ..begin()
      ..answer(null);
    for (var i = 1; i < 10; i++) {
      g.answer(g.current.answer);
    }
    expect(g.position, 2);
    expect(g.phase, Phase.offer);
    g.begin();
    for (var i = 0; i < 3; i++) {
      g.answer(g.current.answer);
    }
    expect(g.position, 1);
    expect(g.score, 9);
    expect(g.phase, Phase.finish);
  });
  test('Bonus timeout or miss keeps original place', () {
    for (final timeout in [true, false]) {
      final g = Race(4)..begin();
      for (var i = 0; i < 10; i++) {
        g.answer(null);
      }
      g.begin();
      g.answer(g.current.answer);
      g.answer(
        timeout
            ? null
            : g.current.choices.firstWhere((v) => v != g.current.answer),
      );
      expect(g.phase, Phase.finish);
      expect(g.position, 11);
      expect(g.timeouts, timeout ? 11 : 10);
    }
  });
  testWidgets('Race can pause and return without touching practice', (t) async {
    await t.pumpWidget(
      Thinkaroo(
        initial: Progress()
          ..sprintWins = 3
          ..driver = 'Nova',
      ),
    );
    await t.tap(find.text('Race'));
    await t.pumpAndSettle();
    expect(find.text('Nova'), findsOneWidget);
    await t.ensureVisible(find.text('Start race'));
    await t.pumpAndSettle();
    await t.tap(find.text('Start race'));
    await t.pumpAndSettle();
    expect(find.text('Question 1 of 10'), findsOneWidget);
    await t.tap(find.byTooltip('Pause race'));
    await t.pumpAndSettle();
    expect(find.text('Resume'), findsOneWidget);
    await t.pageBack();
    await t.pumpAndSettle();
    expect(find.text('Practice'), findsOneWidget);
  });
}
