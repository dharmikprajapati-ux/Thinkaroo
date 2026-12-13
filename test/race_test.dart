import 'package:material_ui/material_ui.dart';
import 'package:thinkaroo/family.dart' show device;
import 'package:thinkaroo/progress.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thinkaroo/race.dart';
import 'package:thinkaroo/garage.dart';
import 'package:thinkaroo/main.dart';

void main() {
  test('vehicle thresholds, order and saved selection', () {
    final p = Progress();
    final times = List.filled(10, const Duration(seconds: 5));
    expect(p.garage.promote(times.take(9).toList()), isNull);
    expect(
      p.garage.promote([
        ...times.take(9),
        const Duration(microseconds: 5000001),
      ]),
      isNull,
    );
    for (final v in Vehicle.values.skip(1)) {
      expect(p.garage.promote(times), v);
    }
    expect(p.garage.promote(times), isNull);
    p.garage.selected = Vehicle.suv;
    final saved = Progress.decode(p.encode());
    expect(saved.garage.unlocked, 5);
    expect(saved.garage.selected, Vehicle.suv);
  });
  test(
    'Neon City races have four trick turns and one valid choice per turn',
    () {
      for (var i = 0; i < 100; i++) {
        final items = Race(i, challenge: true).items;
        final main = items.take(10);
        expect(main.where((q) => q.add).length, 5);
        expect(main.where((q) => q.task != RaceTask.result).length, 4);
        expect(main.where((q) => q.task == RaceTask.balance).length, 2);
        for (final q in items) {
          expect(q.choices.toSet().length, 4);
          expect(q.choices, everyElement(inInclusiveRange(0, 20)));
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
            RegExp(r'\d+')
                .allMatches(q.worked)
                .every((m) => int.parse(m[0]!) <= 20),
            isTrue,
          );
        }
      }
    },
  );
  test('Cruise starts through five, never exceeds ten and has no puzzles', () {
    for (int i = 0; i < 100; i++) {
      final g = Race(i);
      expect(g.items.length, 13);
      expect(g.items.take(10).where((q) => q.add).length, 5);
      for (final (index, q) in g.items.indexed) {
        expect(q.task, RaceTask.result);
        expect([
          q.start,
          q.change,
          q.answer,
        ], everyElement(inInclusiveRange(1, index < 4 ? 5 : 10)));
        expect(q.choices.toSet().length, 4);
        expect(q.choices, contains(q.answer));
      }
    }
  });
  test('Faster correct answers add speed, never extra places', () {
    final g = Race(1)..begin();
    for (final (ms, delta) in [
      (3000, 10),
      (3001, 7),
      (6000, 7),
      (6001, -2),
      (40000, -2),
    ]) {
      final speed = g.speed, position = g.position;
      g.answer(g.current.answer, elapsed: Duration(milliseconds: ms));
      expect(g.speed, speed + delta);
      expect(g.position, position - 1);
    }
    g.answer(-1, elapsed: Duration.zero);
    g.answer(null, elapsed: const Duration(seconds: 15));
    expect(g.speed, 10);
    expect(g.position, 6);
  });
  test('Perfect race reaches first directly', () {
    for (var i = 0; i < 50; i++) {
      final game = Race(i)..begin();
      expect(game.items.map((q) => q.worked).toSet().length, 13);
      for (var n = 0; n < 10; n++) {
        final before = game.distance;
        game.answer(game.current.answer, elapsed: const Duration(seconds: 9));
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
      ..answer(null, elapsed: const Duration(seconds: 15));
    for (var i = 1; i < 10; i++) {
      g.answer(g.current.answer, elapsed: Duration.zero);
    }
    expect(g.position, 2);
    expect(g.phase, Phase.offer);
    g.begin();
    for (var i = 0; i < 3; i++) {
      g.answer(g.current.answer, elapsed: Duration.zero);
    }
    expect(g.position, 1);
    expect(g.score, 9);
    expect(g.speed, 120);
    expect(g.phase, Phase.finish);
  });
  test('Bonus timeout or miss keeps original place', () {
    for (final timeout in [true, false]) {
      final g = Race(4)..begin();
      for (var i = 0; i < 10; i++) {
        g.answer(null, elapsed: const Duration(seconds: 15));
      }
      g.begin();
      g.answer(g.current.answer, elapsed: Duration.zero);
      g.answer(
        timeout
            ? null
            : g.current.choices.firstWhere((v) => v != g.current.answer),
        elapsed: Duration.zero,
      );
      expect(g.phase, Phase.finish);
      expect(g.position, 11);
      expect(g.timeouts, timeout ? 11 : 10);
    }
  });
  for (final muted in [false, true]) {
    testWidgets('Turbo gauge and native sounds with mute set to $muted', (
      t,
    ) async {
      await t.binding.setSurfaceSize(const Size(320, 700));
      addTearDown(() => t.binding.setSurfaceSize(null));
      final events = <String>[];
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(device, (call) async {
        if (call.method == 'rallySound') events.add(call.arguments as String);
        return null;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(device, null));
      await t.pumpWidget(
        MaterialApp(
          home: RacePage(driver: 'Pip', still: muted, muted: muted),
        ),
      );
      Future<void> tap(String label) async {
        final f = find.text(label);
        await t.ensureVisible(f);
        await t.pump();
        await t.pump(const Duration(milliseconds: 650));
        await t.tap(f);
        await t.pump();
        await t.pump(const Duration(milliseconds: 650));
      }

      await tap('Start race');
      expect(find.text('15 s'), findsNothing);
      expect(find.text('0 mph'), findsOneWidget);
      for (int i = 0; i < 10; i++) {
        final terms = t
            .widget<Text>(find.textContaining('= ?'))
            .data!
            .split(' ');
        final a = int.parse(terms[0]), b = int.parse(terms[2]);
        await tap('${terms[1] == '+' ? a + b : a - b}');
        expect(find.text('${(i + 1) * 10} mph'), findsOneWidget);
        await t.pump(const Duration(milliseconds: 1200));
        await t.pump();
        await t.pump(const Duration(milliseconds: 650));
      }
      expect(find.text('First place!'), findsOneWidget);
      expect(events, muted ? [] : ['start', ...List.filled(9, 'turbo'), 'win']);
      await tap('Race again');
      expect(find.text('0 mph'), findsOneWidget);
      if (!muted) {
        await t.tap(find.byTooltip('Mute race sounds'));
        await t.pump();
        await t.pump(const Duration(milliseconds: 650));
        expect(events.last, 'stop');
      }
    });
  }
  testWidgets('Race can pause and return without touching practice', (t) async {
    await t.pumpWidget(
      Thinkaroo(
        initial: Progress()
          ..sprintWins = 3
          ..driver = 'Nova',
      ),
    );
    await t.ensureVisible(find.text('Race'));
    await t.tap(find.text('Race'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 650));
    expect(find.text('Nova'), findsOneWidget);
    await t.ensureVisible(find.text('15s timer'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 650));
    await t.tap(find.text('15s timer'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 650));
    await t.ensureVisible(find.text('Start race'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 650));
    await t.tap(find.text('Start race'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 650));
    expect(find.text('Question 1 of 10'), findsOneWidget);
    expect(find.text('15 s'), findsOneWidget);
    await t.tap(find.byTooltip('Pause race'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 650));
    expect(find.text('Resume'), findsOneWidget);
    await t.pageBack();
    await t.pumpAndSettle();
    expect(find.text('Practice'), findsOneWidget);
  });
}
