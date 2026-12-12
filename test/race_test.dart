import 'package:flutter_test/flutter_test.dart';
import 'package:thinkaroo/race.dart';
import 'package:thinkaroo/main.dart';

void main() {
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
      g.answer(timeout ? null : g.current.start);
      expect(g.phase, Phase.finish);
      expect(g.position, 11);
      expect(g.timeouts, timeout ? 11 : 10);
    }
  });
  testWidgets('Race can pause and return without touching practice', (t) async {
    await t.pumpWidget(const Thinkaroo());
    await t.tap(find.text('Race'));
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
