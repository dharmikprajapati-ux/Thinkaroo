import 'package:material_ui/material_ui.dart';
import 'package:thinkaroo/family.dart' show device;
import 'package:thinkaroo/progress.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thinkaroo/race.dart';
import 'package:thinkaroo/rally_track.dart';
import 'package:thinkaroo/garage.dart';
import 'package:thinkaroo/main.dart';

void main() {
  test(
    'Parents can grant a single car and reset without losing tuning or limits',
    () {
      final p = Progress();
      final g = p.garage..restore([5, 4]);
      expect(g.unlocked, 5);
      expect(g.promote(List.filled(10, Duration.zero)), isNull);
      g.setAccess([Vehicle.rocket], earn: false);
      g.kit.jets = 3;
      g.takeStart();
      final saved = Progress.decode(p.encode()).garage;
      expect(saved.availableCars, {Vehicle.car, Vehicle.rocket});
      expect(saved.selected, Vehicle.rocket);
      saved.setAccess([], earn: false);
      expect(saved.selected, Vehicle.car);
      expect(saved.kits[Vehicle.rocket]!.jets, 3);
      expect(saved.starts, 1);
      expect(saved.unlocked, 1);
    },
  );

  test(
    'All 13 single chapter races keep choices, bonuses and rematches in scope',
    () {
      for (int u = 1; u <= 13; u++) {
        final g = Race(u, mixed: true, chapters: {u})..begin();
        for (final race in [g, g.rematch(u + 13)]) {
          final turns = race.items.cast<ChapterTurn>();
          expect(turns.length, 13);
          expect(turns.map((q) => q.card.model.goal).toSet().length, 5);
          for (final q in turns) {
            expect(q.card.model.unit, u);
            expect(q.card.options[q.answer], q.card.key);
          }
        }
        for (int i = 0; i < 10; i++) {
          g.answer(g.current.answer, elapsed: const Duration(seconds: 2));
        }
        expect(g.score, 10);
      }
    },
  );
  testWidgets(
    'Last start plays, persists, then blocks reentry until PIN approval',
    (t) async {
      final db = ProgressStore(':memory:');
      addTearDown(db.close);
      final p = db.load();
      p.garage
        ..games = 1
        ..minutes = 45
        ..chapters = {11}
        ..renew();
      final messenger = t.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(device, (call) async {
        if (call.method == 'hasPin') return true;
        if (call.method == 'unlock') return call.arguments == '123456';
        return null;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(device, null));
      await t.pumpWidget(
        MaterialApp(
          home: RacePage(
            driver: 'Pip',
            garage: p.garage,
            save: () => db.save(p),
            still: true,
            muted: true,
          ),
        ),
      );
      expect(find.text('General'), findsNothing);
      expect(find.textContaining('warm-up'), findsNothing);
      await t.ensureVisible(find.text('Start race'));
      await t.tap(find.text('Start race'));
      await t.pump();
      expect(find.textContaining('Ch. 11'), findsOneWidget);
      expect(db.load().garage.gamesLeft, 0);
      await t.pumpWidget(const SizedBox());
      final saved = db.load();
      expect(saved.garage.chapters, {11});
      expect(saved.garage.remaining.inMinutes, greaterThan(30));
      await t.pumpWidget(
        MaterialApp(
          home: RacePage(
            driver: 'Pip',
            garage: saved.garage,
            save: () => db.save(saved),
            still: true,
            muted: true,
          ),
        ),
      );
      await t.tap(find.text('Parent PIN • Renew races'));
      await t.pumpAndSettle();
      for (final pin in ['111111', '123456']) {
        await t.enterText(find.byType(TextField), pin);
        await t.tap(find.text('Unlock'));
        await t.pumpAndSettle();
        expect(db.load().garage.gamesLeft, pin == '111111' ? 0 : 1);
      }
      expect(db.load().garage.remaining.inMinutes, 45);
      expect(db.load().garage.chapters, {11});
      await t.pumpWidget(const SizedBox());
    },
  );

  test('Every signature is reachable, timed per answer and pays once', () {
    expect(
      Vehicle.values.map((v) => v.power).toSet().length,
      Vehicle.values.length,
    );
    for (final v in Vehicle.values) {
      for (final lateBy in [0, 1]) {
        final race = Race(22, mixed: true)..begin(vehicle: v);
        int hits = 0;
        for (final q in race.items.take(10)) {
          final p = v.power;
          final matching = (q as SchoolFact).kind.level == p.level;
          if (matching) hits++;
          final before = race.passed;
          race.answer(
            q.answer,
            elapsed: Duration(seconds: p.seconds, microseconds: lateBy),
          );
          expect(
            race.ultimate,
            matching && lateBy == 0 && hits % p.count == 0,
            reason: v.label,
          );
          if (race.ultimate) expect(race.rocketBurst, isTrue);
          expect(race.passed - before, lessThanOrEqualTo(2));
        }
        expect(hits, greaterThanOrEqualTo(v.power.count));
      }
    }
  });
  test('Charge survives other levels but misses and slow targets reset it', () {
    for (final slow in [false, true]) {
      final race = Race(8, mixed: true)..begin(vehicle: Vehicle.suv);
      for (int i = 0; i < 6; i++) {
        race.answer(
          !slow && i == 4 ? null : race.current.answer,
          elapsed: Duration(seconds: slow && i == 5 ? 7 : 3),
        );
        if (i == 3) expect(race.charge, 1);
      }
      expect(race.ultimate, isFalse);
      expect(race.charge, slow ? 0 : 1);
    }
  });
  test(
    'Tuning trades road speed for thrust and ignores inapplicable parts',
    () {
      final smooth = Kit()..restore([0, 1, 0, 1]);
      final grip = Kit()..restore([0, 3, 0, 2]);
      for (final v in Vehicle.values) {
        expect(
          smooth.speed(v, 80),
          v.wheels ? greaterThan(grip.speed(v, 80)) : equals(grip.speed(v, 80)),
        );
        expect(
          smooth.ultimate(v),
          v.wheels ? lessThan(grip.ultimate(v)) : equals(grip.ultimate(v)),
        );
      }
      final p = Progress();
      p.garage.kit.restore([3, 2, 1, 2]);
      expect(Progress.decode(p.encode()).garage.kit.encode(), [3, 2, 1, 2]);
      expect((Kit()..restore([3, 2, 1])).aero, 0);
    },
  );

  test('Custom kits and earned cars survive migration and faster unlocks', () {
    final p = Progress();
    p.garage.restore([5, 4]);
    p.garage.kit
      ..paint = 5
      ..jets = 3;
    p.garage.kits[Vehicle.suv]!.tires = 3;
    final saved = Progress.decode(p.encode()).garage;
    expect(saved.order.take(5), Vehicle.values.take(5));
    expect(saved.kit.encode(), [5, 0, 3, 0]);
    expect(saved.kits[Vehicle.suv]!.encode(), [0, 3, 0, 0]);
    expect(Vehicle.ladder.toSet().length, Vehicle.values.length);
    var last = 0;
    for (final v in Vehicle.ladder) {
      expect(v.drive(60), greaterThan(last));
      expect(v.drive(200), v.limit);
      last = v.drive(60);
    }
  });
  testWidgets('Locked cars can be heard and viewed without unlocking them', (
    t,
  ) async {
    await t.binding.setSurfaceSize(const Size(320, 700));
    addTearDown(() => t.binding.setSurfaceSize(null));
    final garage = Garage()..restore([12, 11]);
    final sounds = <String>[];
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: GarageShowroom(
            garage: garage,
            muted: false,
            preview: sounds.add,
          ),
        ),
      ),
    );
    expect(find.text('Drive this one'), findsOneWidget);
    for (final label in ['Mud', 'High', 'Mega']) {
      await t.ensureVisible(find.text(label));
      await t.tap(find.text(label));
      await t.pumpAndSettle();
    }
    expect(garage.kit.encode(), [0, 3, 3, 2]);
    await t.ensureVisible(find.byTooltip('Next vehicle'));
    for (final car in garage.order.skip(12)) {
      await t.tap(find.byTooltip('Next vehicle'));
      await t.pumpAndSettle();
      expect(find.textContaining(car.label), findsOneWidget);
      expect(find.text('Drive this one'), findsNothing);
      await t.tap(find.text('Hear engine'));
      expect(sounds.last, car.name);
    }
    expect(garage.selected, Vehicle.ram);
    expect(garage.unlocked, 12);
  });

  test(
    'Warm-ups count starts by local day, persist and stop unlocking after four',
    () {
      final p = Progress();
      p.garage.earnVehicles = true;
      final day = DateTime(2026, 12, 13);
      final times = List.filled(10, const Duration(seconds: 3));
      for (int i = 0; i < 3; i++) {
        expect(p.garage.startWarm(day), isTrue);
        expect(p.garage.promote(times, warm: true), isNotNull);
      }
      final garage = Progress.decode(p.encode()).garage;
      expect(garage.startWarm(day), isFalse);
      expect(garage.startWarm(DateTime(2026, 12, 14)), isTrue);
      expect(garage.promote(times, warm: true), isNull);
      expect(garage.promote(times), Vehicle.buggy);
    },
  );
  test(
    'General gives a balanced school round with fair mixed boost timing',
    () {
      for (int seed = 0; seed < 100; seed++) {
        final race = Race(seed, mixed: true)..begin();
        final main = race.items.take(10).cast<SchoolFact>();
        expect(main.map((q) => q.kind).toSet(), FactKind.values.toSet());
        expect(main.map((q) => q.prompt).toSet().length, 10);
        for (final q in race.items.cast<SchoolFact>()) {
          expect(q.choices.toSet().length, 4);
          expect(q.choices, contains(q.answer));
          expect(q.choices, everyElement(inInclusiveRange(0, 20)));
          if (q.kind == FactKind.story) {
            expect(q.answer, q.start + q.change);
            expect(q.start, greaterThan(q.change));
            expect(q.kind.seconds, 7);
          }
        }
        for (final q in main.take(6)) {
          race.answer(q.answer, elapsed: Duration(seconds: q.kind.seconds));
        }
        expect(race.rocketBurst, isTrue);
        expect(race.extraPasses, 2);
      }
    },
  );

  test(
    'Both harder modes allow an average of six seconds and reset on a miss',
    () {
      for (final g in [Race(9, twenty: true), Race(1, challenge: true)]) {
        g.begin();
        void solve(int ms) =>
            g.answer(g.current.answer, elapsed: Duration(milliseconds: ms));
        solve(8000);
        solve(6000);
        expect(g.cue, 'turbo');
        solve(4000);
        expect(g.rocketBurst, isTrue);
        solve(6001);
        solve(6000);
        solve(6000);
        expect(g.rocketBurst, isFalse);
        solve(5999);
        expect(g.rocketBurst, isTrue);
        solve(5000);
        g.answer(null, elapsed: const Duration(seconds: 15));
        expect(g.fastRun, 0);
      }
    },
  );
  testWidgets(
    'Race time expires across restarts and only a verified PIN adds time',
    (t) async {
      final db = ProgressStore(':memory:');
      addTearDown(db.close);
      final p = db.load();
      p.garage.remaining = const Duration(seconds: 2);
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(device, (call) async {
        if (call.method == 'hasPin') return true;
        if (call.method == 'unlock') return call.arguments == '123456';
        return null;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(device, null));
      await t.pumpWidget(
        MaterialApp(
          home: RacePage(
            driver: 'Pip',
            still: true,
            muted: true,
            garage: p.garage,
            save: () => db.save(p),
          ),
        ),
      );
      final start = find.text('Start race');
      await t.ensureVisible(start);
      await t.pump();
      await t.tap(start);
      await t.pump();
      await t.pump(const Duration(seconds: 2));
      expect(find.text('Time for a break!'), findsOneWidget);
      expect(db.load().garage.remaining, Duration.zero);
      await t.tap(find.text('Parent PIN • Add 30 minutes'));
      await t.pumpAndSettle();
      for (final pin in ['000000', '123456']) {
        await t.enterText(find.byType(TextField), pin);
        await t.tap(find.text('Unlock'));
        await t.pumpAndSettle();
        expect(
          db.load().garage.remaining,
          pin == '000000' ? Duration.zero : const Duration(minutes: 30),
        );
      }
      expect(find.text('Resume'), findsOneWidget);
      await t.pumpWidget(const SizedBox());
    },
  );
  test('Rocket jets need three consecutive correct answers strictly below four seconds', () {
    final g = Race(12)..begin();
    void turn(int ms, {bool miss = false}) {
      g.answer(
        miss ? null : g.current.answer,
        elapsed: Duration(milliseconds: ms),
      );
    }

    turn(3999);
    turn(3999);
    turn(4000);
    expect(g.fastRun, 0);
    expect(g.rocketBurst, isFalse);
    turn(1000);
    turn(1000, miss: true);
    expect(g.fastRun, 0);
    turn(3000);
    turn(3200);
    expect(g.rocketBurst, isFalse);
    turn(3999);
    expect(g.rocketBurst, isTrue);
    expect(g.fastRun, 0);
    turn(1000);
    expect(g.rocketBurst, isFalse);
  });
  test('Personal bests require ten first-try answers and survive a restart by difficulty', () {
    final db = ProgressStore(':memory:');
    addTearDown(db.close);
    final p = db.load();
    final g = p.garage..reputation = 7;
    final times = List.filled(10, const Duration(seconds: 5));
    expect(g.record('meadow', 9, times), isFalse);
    expect(g.record('meadow', 10, times), isTrue);
    expect(g.record('meadow', 10, times), isFalse);
    expect(g.record('city', 10, times), isTrue);
    times[0] = const Duration(milliseconds: 4200);
    expect(g.record('meadow', 10, times), isTrue);
    times[0] = const Duration(seconds: 7);
    expect(g.record('meadow', 10, times), isFalse);
    db.save(p);
    expect(db.load().garage.reputation, 7);
    expect(db.load().garage.bestTimes, {'meadow': 4920, 'city': 5000});
  });
  test('Existing garage and tour checkpoints', () {
    final garage = Garage()
      ..restore([5, 4])
      ..earnVehicles = true;
    expect(garage.selected, Vehicle.rocket);
    expect(
      garage.promote(List.filled(10, const Duration(seconds: 4))),
      Vehicle.sundae,
    );
    expect(
      [
        for (final n in [0, 2, 3, 6, 9, 10]) RallyWorld.tour(0, n),
      ],
      [
        RallyWorld.meadow,
        RallyWorld.meadow,
        RallyWorld.candy,
        RallyWorld.ice,
        RallyWorld.orbit,
        RallyWorld.orbit,
      ],
    );
  });
  testWidgets('Every new vehicle and world paints', (t) async {
    for (final vehicle in Vehicle.values) {
      await t.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: RallyTrack(
              vehicle: vehicle,
              tires: 3,
              jets: 3,
              aero: 2,
              ultimate: true,
              rocketBurst: true,
              circuit:
                  RallyWorld.values[vehicle.index % RallyWorld.values.length],
              color: Colors.teal,
              name: 'Pip',
              score: 0,
              streak: 0,
              boost: 0,
              still: true,
            ),
          ),
        ),
      );
      expect(t.takeException(), isNull);
    }
  });
  test('vehicle thresholds, order and saved selection', () {
    final p = Progress();
    p.garage.earnVehicles = true;
    final times = List.filled(10, const Duration(seconds: 4));
    expect(
      p.garage.promote(List.filled(10, const Duration(seconds: 5))),
      isNull,
    );
    expect(p.garage.promote(times.take(9).toList()), isNull);
    expect(
      p.garage.promote([
        ...times.take(9),
        const Duration(microseconds: 4000001),
      ]),
      isNull,
    );
    for (final v in Vehicle.ladder.skip(1)) {
      expect(p.garage.promote(times), v);
    }
    expect(p.garage.promote(times), isNull);
    p.garage.selected = Vehicle.suv;
    final saved = Progress.decode(p.encode());
    expect(saved.garage.unlocked, Vehicle.values.length);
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
  test('Harder facts add mph and each fast triple earns a double pass', () {
    expect(roadRate(50), greaterThan(roadRate(10) * 2));
    expect(roadRate(110), greaterThan(roadRate(10) * 3));
    for (final game in [Race(3, twenty: true), Race(5, challenge: true)]) {
      game.begin();
      for (int i = 0; i < 10; i++) {
        final q = game.current;
        final extra = switch (q.task) {
          RaceTask.balance => 5,
          RaceTask.result => (q.add ? q.result : q.start) > 10 ? 2 : 0,
          _ => 3,
        };
        final before = game.speed;
        game.answer(q.answer, elapsed: const Duration(seconds: 2));
        expect(game.speed, before + 10 + extra);
        expect(game.cue, 'turbo');
        expect(game.position, (10 - i - (i + 1) ~/ 3).clamp(1, 11));
        expect(game.score, i + 1);
      }
    }
  });

  test('Speed and streak passes are independent', () {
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
      expect(g.position, position - (g.rocketBurst ? 2 : 1));
    }
    g.answer(-1, elapsed: Duration.zero);
    g.answer(null, elapsed: const Duration(seconds: 15));
    expect(g.speed, 20);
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
      g.answer(g.current.answer, elapsed: const Duration(seconds: 4));
    }
    expect(g.position, 2);
    expect(g.phase, Phase.offer);
    g.begin();
    for (var i = 0; i < 3; i++) {
      g.answer(g.current.answer, elapsed: Duration.zero);
    }
    expect(g.position, 1);
    expect(g.score, 9);
    expect(g.speed, Race.launchSpeed - 5 + 9 * 7 + 3 * 10);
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
      final motors = <Object?>[];
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(device, (call) async {
        if (call.method == 'rallyEngine') motors.add(call.arguments);
        if (call.method == 'rallySound') events.add(call.arguments as String);
        return null;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(device, null));
      await t.pumpWidget(
        MaterialApp(
          home: RacePage(
            driver: 'Pip',
            still: muted,
            muted: muted,
            garage: Garage()..earnVehicles = true,
          ),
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

      await tap('0–10 warm-up • 3 of 3 left today');
      await tap('Start race');
      expect(find.text('15 s'), findsNothing);
      expect(find.text('10 mph'), findsOneWidget);
      final driver = find.text('Pip');
      final start = t.getCenter(driver);
      for (int frame = 0; frame < 12; frame++) {
        await t.pump(const Duration(milliseconds: 32));
      }
      final shift = (t.getCenter(driver) - start).distance;
      expect(
        shift,
        muted ? isZero : greaterThan(2),
        reason: 'Car and name move before the first answer unless motion is reduced',
      );
      for (int i = 0; i < 10; i++) {
        final terms = t
            .widget<Text>(find.textContaining('= ?'))
            .data!
            .split(' ');
        final a = int.parse(terms[0]), b = int.parse(terms[2]);
        await tap('${terms[1] == '+' ? a + b : a - b}');
        expect(
          find.text(
            '${Race.launchSpeed + (i + 1) * 10 + ((i + 1) % 3 == 0 ? 40 : 0)} mph',
          ),
          findsOneWidget,
        );
        expect(
          t.widget<RallyTrack>(find.byType(RallyTrack)).rocketBurst,
          (i + 1) % 3 == 0,
        );
        if ((i + 1) % 3 == 0) {
          expect(find.textContaining('Reputation +1'), findsOneWidget);
          await t.pump(const Duration(milliseconds: 1200));
          expect(
            t.widget<RallyTrack>(find.byType(RallyTrack)).rocketBurst,
            isTrue,
          );
          await t.pump(const Duration(milliseconds: 200));
          expect(
            t.widget<RallyTrack>(find.byType(RallyTrack)).rocketBurst,
            isFalse,
          );
        } else {
          await t.pump(const Duration(milliseconds: 1200));
        }
        await t.pump();
        await t.pump(const Duration(milliseconds: 650));
      }
      expect(find.text('First place!'), findsOneWidget);
      expect(find.textContaining('First record!'), findsOneWidget);
      expect(events, muted ? [] : ['start', ...List.filled(9, 'turbo'), 'win']);
      if (muted) {
        expect(motors, isEmpty);
      } else {
        expect(motors.first, {'vehicle': 'car', 'speed': 10});
        expect(motors[1], {'vehicle': 'car', 'speed': 20});
        expect(motors.last, isNull);
      }
      await tap('Race again');
      expect(find.text('10 mph'), findsOneWidget);
      if (!muted) {
        expect(motors.last, {'vehicle': 'suv', 'speed': 10});
        await t.tap(find.byTooltip('Mute race sounds'));
        await t.pump();
        await t.pump(const Duration(milliseconds: 650));
        expect(events.last, 'stop');
        expect(motors.last, isNull);
      }
    });
  }
  testWidgets(
    'Motion can resume in the race when the app preference is still',
    (t) async {
      await t.pumpWidget(
        const MaterialApp(
          home: RacePage(driver: 'Pip', still: true, muted: true),
        ),
      );
      final start = find.text('Start race');
      await t.ensureVisible(start);
      await t.pump();
      await t.tap(start);
      await t.pump();
      final driver = find.text('Pip');
      final before = t.getCenter(driver);
      await t.pump(const Duration(milliseconds: 300));
      expect(t.getCenter(driver), before);
      await t.tap(find.text('Motion off • Animate this race'));
      await t.pump();
      final after = t.getCenter(driver);
      for (int i = 0; i < 10; i++) {
        await t.pump(const Duration(milliseconds: 32));
      }
      expect((t.getCenter(driver) - after).distance, greaterThan(3));
      await t.pumpWidget(const SizedBox());
    },
  );
  testWidgets(
    'iOS Reduce Motion defaults to still and can be overridden for a race',
    (t) async {
      final platform = t.binding.platformDispatcher;
      platform.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
        disableAnimations: true,
      );
      addTearDown(platform.clearAccessibilityFeaturesTestValue);
      final motors = <Object?>[];
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(device, (call) async {
        if (call.method == 'rallyEngine') motors.add(call.arguments);
        return null;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(device, null));
      await t.pumpWidget(
        MaterialApp(
          home: RacePage(
            driver: 'Pip',
            still: false,
            garage: Garage()
              ..availableCars.add(Vehicle.rocket)
              ..selected = Vehicle.rocket,
          ),
        ),
      );
      final start = find.text('Start race');
      await t.ensureVisible(start);
      await t.pump();
      await t.tap(start);
      await t.pump();
      final driver = find.text('Pip');
      final fixed = t.getCenter(driver);
      await t.pump(const Duration(milliseconds: 300));
      expect(t.getCenter(driver), fixed);
      await t.tap(find.text('iOS Reduce Motion • Animate this race'));
      await t.pump();
      final before = t.getCenter(driver);
      for (int i = 0; i < 10; i++) {
        await t.pump(const Duration(milliseconds: 32));
      }
      expect((t.getCenter(driver) - before).distance, greaterThan(3));
      expect(motors.last, {'vehicle': 'rocket', 'speed': 10});
      await t.tap(find.byTooltip('Pause race'));
      await t.pump();
      expect(motors.last, isNull);
      await t.pumpWidget(const SizedBox());
    },
  );
  testWidgets('Race can pause and return without touching practice', (t) async {
    final levels = <int>[];
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(device, (call) async {
      if (call.method == 'music') levels.add(call.arguments as int);
      return null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(device, null));
    await t.pumpWidget(
      Thinkaroo(
        initial: Progress()
          ..music = true
          ..musicLevel = 34
          ..sprintWins = 3
          ..driver = 'Nova',
      ),
    );
    await t.tap(find.text('Play'));
    await t.pumpAndSettle();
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
    final stopped = t.getCenter(find.text('Nova'));
    await t.pump(const Duration(milliseconds: 200));
    expect(t.getCenter(find.text('Nova')), stopped);
    await t.tap(find.text('Resume'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 50));
    expect(t.getCenter(find.text('Nova')), isNot(stopped));
    expect(levels, [34, 0]);
    await t.pageBack();
    await t.pumpAndSettle();
    expect(find.text('Practice'), findsOneWidget);
    expect(levels, [34, 0, 34]);
  });
}
