import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'family.dart' show device, approveRaceTime;
import 'garage.dart';
import 'course.dart' show CardTask, taskFor, units;
import 'lesson_visual.dart';
import 'progress_ring.dart';

import 'sprint_page.dart';
import 'rally_track.dart';

part 'pit_stop.dart';
part 'race_facts.dart';
part 'race_chapters.dart';
part 'garage_showroom.dart';

enum Phase { start, race, offer, bonus, finish }

enum RaceTask { result, missingStart, missingChange, balance }

class RaceQuestion {
  RaceQuestion(
    this.start,
    this.change,
    this.add,
    this.task,
    Random random, {
    int limit = 20,
  }) {
    final nearby = [
      for (final offset in [-1, 1, -2, 2, -3, 3])
        if (answer + offset >= 0 && answer + offset <= limit) answer + offset,
    ]..shuffle(random);
    final distractors = {...traps, ...nearby}..remove(answer);
    choices = List.unmodifiable(
      [answer, ...distractors.take(3)]..shuffle(random),
    );
  }
  RaceQuestion.options(int count)
    : start = 0,
      change = 0,
      add = true,
      task = RaceTask.result {
    choices = List.generate(count, (i) => i);
  }
  int get budget => switch (this) {
    ChapterTurn q => q.seconds,
    SchoolFact q => q.kind.seconds,
    _ => 4,
  };
  String get level => budget == 4
      ? 'Easy'
      : budget == 6
      ? 'Medium'
      : 'Hard';
  Iterable<int> get traps => const [];
  final int start, change;
  final bool add;
  final RaceTask task;
  late final List<int> choices;
  int get result => add ? start + change : start - change;
  String get sign => add ? '+' : '−';
  // Shift one from the first term, then compensate on the other side.
  int get answer => switch (task) {
    RaceTask.result => result,
    RaceTask.missingStart => start,
    RaceTask.missingChange => change,
    RaceTask.balance => add ? change + 1 : change - 1,
  };
  String get prompt => switch (task) {
    RaceTask.result => '$start $sign $change = ?',
    RaceTask.missingStart => '? $sign $change = $result',
    RaceTask.missingChange => '$start $sign ? = $result',
    RaceTask.balance => '$start $sign $change = ${start - 1} $sign ?',
  };
  // Reward the reasoning in the question, independent of track selection.
  int get difficultyBonus => switch (task) {
    RaceTask.balance => 5,
    RaceTask.missingStart || RaceTask.missingChange => 3,
    RaceTask.result => (add ? result : start) > 10 ? 2 : 0,
  };
  String get worked => prompt.replaceFirst('?', answer.toString());
}

class Race {
  Race(
    int seed, {
    this.challenge = false,
    this.twenty = false,
    this.mixed = false,
    this.chapters = const {},
    Set<String> previous = const {},
  }) : assert(!challenge || !twenty) {
    if (mixed) {
      items.addAll(
        chapters.isEmpty
            ? schoolRound(seed, previous)
            : chapterRound(seed, chapters, previous),
      );
      return;
    }
    if (twenty) {
      final random = Random(seed);
      final bonus = <RaceQuestion>[];
      for (final plus in [true, false]) {
        final parts = [
          for (int whole = 11; whole <= 20; whole++)
            for (int part = 1; part <= 10; part++)
              if (whole - part <= 10) (whole, part),
        ]..shuffle(random);
        for (final (i, (whole, part)) in parts.take(7).indexed) {
          final q = RaceQuestion(
            plus ? whole - part : whole,
            part,
            plus,
            RaceTask.result,
            random,
            limit: 20,
          );
          (i < 5 ? items : bonus).add(q);
        }
      }
      items.shuffle(random);
      items.addAll((bonus..shuffle(random)).take(3));
      return;
    }
    final random = Random(seed);
    if (!challenge) {
      // Start gently. A bonus is always drawn from the same difficulty.
      final bonus = <RaceQuestion>[];
      for (final small in [true, false]) {
        final turns = <RaceQuestion>[];
        for (final plus in [true, false]) {
          final pairs = [
            for (int a = 1; a <= 10; a++)
              for (int b = 1; b <= 10; b++)
                if ((plus ? a + b <= 10 : b < a) &&
                    ((plus ? a + b : a) <= 5) == small)
                  (a, b),
          ]..shuffle(random);
          RaceQuestion draw() {
            final (a, b) = pairs.removeLast();
            return RaceQuestion(a, b, plus, RaceTask.result, random, limit: 10);
          }

          turns.addAll(List.generate(small ? 2 : 3, (_) => draw()));
          bonus.add(draw());
        }
        items.addAll(turns..shuffle(random));
      }
      items.addAll((bonus..shuffle(random)).take(3));
      return;
    }
    // Draw unique part-part-whole families, including inverse operations.
    final pools = {true: <(int, int)>[], false: <(int, int)>[]};
    for (int a = 1; a <= 10; a++) {
      for (int b = a; a + b <= 20; b++) {
        pools[a % 10 + b % 10 >= 10]!.add((a, b));
      }
    }
    for (final pool in pools.values) {
      pool.shuffle(random);
    }
    void draw(bool add, RaceTask task, bool regroup) {
      final (x, y) = pools[regroup]!.removeLast();
      final (a, b) = random.nextBool() ? (x, y) : (y, x);
      items.add(RaceQuestion(add ? a : a + b, b, add, task, random));
    }

    final first = random.nextBool();
    for (final add in [first, !first]) {
      draw(add, RaceTask.result, false);
      draw(add, RaceTask.result, false);
    }
    items.shuffle(random);
    draw(first, RaceTask.missingChange, false);
    draw(!first, RaceTask.result, true);
    draw(!first, RaceTask.missingStart, false);
    draw(first, RaceTask.result, true);
    draw(!first, RaceTask.balance, false);
    draw(first, RaceTask.balance, false);
    // Comeback round.
    draw(!first, RaceTask.result, false);
    draw(first, RaceTask.result, true);
    draw(!first, RaceTask.missingChange, false);
  }
  final Set<int> chapters;
  final bool challenge, twenty, mixed;
  String get recordKey => chapters.isNotEmpty
      ? 'course-${(chapters.toList()..sort()).join("-")}'
      : mixed
      ? 'generalV1'
      : circuit.name;
  Circuit get circuit => challenge
      ? Circuit.city
      : twenty
      ? Circuit.coast
      : Circuit.meadow;
  final misses = <RaceQuestion>[];
  final practiceFacts = <String>{};
  Race rematch(int seed) {
    if (mixed) {
      return Race(
        seed,
        mixed: true,
        chapters: chapters,
        previous: {
          ...items.map((q) => q is ChapterTurn ? q.card.ask : q.worked),
          ...practiceFacts,
        },
      );
    }
    final next = Race(seed, challenge: challenge, twenty: twenty);
    final used = <int>{};
    final previous = {...items.map((q) => q.worked), ...practiceFacts};
    for (final miss in misses.take(3)) {
      // Use the existing operation slots to preserve the five/five split.
      // Leave the gentle opening intact in Pine Valley.
      final slots = [
        for (int i = challenge || twenty ? 0 : 4; i < 10; i++)
          if (!used.contains(i) && next.items[i].add == miss.add) i,
      ];
      if (slots.isEmpty) continue;
      final index =
          slots.where((i) => next.items[i].task == miss.task).firstOrNull ??
          slots.first;
      next.items[index] = _related(
        next,
        miss,
        seed: seed + index,
        exclude: previous,
      );
      used.add(index);
    }
    return next;
  }

  int practiceCount = 0, practiceCorrect = 0;
  String split(bool add) {
    final all = items.take(answered).where((q) => q.add == add);
    return '${all.where((q) => !misses.contains(q)).length}/${all.length}';
  }

  final items = <RaceQuestion>[];
  static const launchSpeed = 10, coastSpeed = 4;
  static const rocketMph = 40;
  int extraPasses = 0;
  bool get harder => mixed || twenty || challenge;
  final quickTimes = <Duration>[];
  int get fastRun => quickTimes.length;
  int get passed => min(10, score + extraPasses);
  bool rocketBurst = false, ultimate = false;
  int charge = 0;
  Power power = Vehicle.car.power;

  void resetCharge() {
    quickTimes.clear();
    charge = 0;
    ultimate = rocketBurst = false;
  }

  void chargePower(bool correct, Duration elapsed) {
    ultimate = false;
    if (!correct) {
      resetCharge();
      return;
    }
    if (!mixed || phase != Phase.race) return;
    if (current.level != power.level) return;
    if (elapsed > Duration(seconds: power.seconds)) {
      charge = 0;
      return;
    }
    if (++charge == power.count) {
      ultimate = true;
      charge = 0;
    }
  }

  int speed = 0, boost = 0, bonusMph = 0;
  String get cue => switch (boost - bonusMph) {
    10 => 'turbo',
    7 => 'quick',
    _ => 'boost',
  };
  String get boostLabel => switch (boost - bonusMph) {
    10 => 'Turbo!',
    7 => 'Quick boost!',
    _ => 'Speed boost!',
  };
  Phase phase = Phase.start;
  int score = 0, answered = 0, streak = 0, timeouts = 0;
  bool get playing => phase == Phase.race || phase == Phase.bonus;
  int get position => streak == 3 ? 1 : 11 - passed;
  double get distance {
    if (position == 1) return 1;
    final base = answered * .03 + score * .07;
    return phase == Phase.bonus ? base + streak * (.95 - base) / 3 : base;
  }

  RaceQuestion get current => items[answered + streak];
  void begin({Vehicle vehicle = Vehicle.car}) {
    if (phase == Phase.start) {
      power = vehicle.power;
      speed = launchSpeed;
      phase = Phase.race;
    } else if (phase == Phase.offer) {
      resetCharge();
      phase = Phase.bonus;
    }
  }

  void answer(int? value, {required Duration elapsed}) {
    if (!playing) return;
    final correct = value == current.answer;
    final budget = mixed || current is SchoolFact
        ? current.budget
        : harder
        ? 6
        : 4;
    if (!correct || (!harder && elapsed >= const Duration(seconds: 4))) {
      quickTimes.clear();
    } else {
      quickTimes.add(elapsed - Duration(seconds: budget));
    }
    final triple =
        fastRun == 3 &&
        (!harder || quickTimes.reduce((a, b) => a + b) <= Duration.zero);
    chargePower(correct, elapsed);
    // Simultaneous triggers pay the larger reward once.
    rocketBurst = triple || ultimate;
    if (triple) {
      quickTimes.clear();
    } else if (fastRun == 3) {
      quickTimes.removeAt(0);
    }
    boost = !correct
        ? 0
        : elapsed <= Duration(seconds: budget == 4 ? 3 : budget)
        ? 10
        : elapsed <= Duration(seconds: budget == 4 ? 6 : budget + 3)
        ? 7
        : 4;
    bonusMph = boost >= 7 ? current.difficultyBonus : 0;
    boost += bonusMph;
    speed = !correct
        ? max(coastSpeed, speed - 5)
        : boost == 4
        ? max(coastSpeed, speed - 2)
        : speed + boost;
    if (value == null) timeouts++;
    if (phase == Phase.bonus) {
      if (correct) streak++;
      if (!correct || streak == 3) phase = Phase.finish;
      return;
    }
    if (rocketBurst && passed < 9) extraPasses++;
    if (!correct) misses.add(current);
    answered++;
    if (correct) score++;
    if (answered == 10) phase = passed == 10 ? Phase.finish : Phase.offer;
  }
}

class RacePage extends StatefulWidget {
  const RacePage({
    super.key,
    required this.still,
    required this.driver,
    this.garage,
    this.save,
    this.mascot = '',
    this.muted = false,
  });
  final Garage? garage;
  final VoidCallback? save;
  final String driver, mascot;
  final bool still, muted;
  @override
  State<RacePage> createState() => _RacePageState();
}

class _RacePageState extends State<RacePage> with WidgetsBindingObserver {
  late Race game = courseRace();
  Race courseRace() => Race(
    DateTime.now().microsecondsSinceEpoch,
    mixed: true,
    chapters: garage.chapters,
  );
  Vehicle? startingCar;
  Vehicle get driverVehicle =>
      prize == null ? garage.selected : startingCar ?? garage.selected;
  Kit get tuning => garage.kits[driverVehicle]!;
  Color get carColor => paints[tuning.paint];
  RallyWorld? selectedWorld;
  int tourStart = 0;
  RallyWorld get world =>
      selectedWorld ?? RallyWorld.tour(tourStart, game.answered);
  Future<void> pickWorld() async {
    final index = await showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              ListTile(
                title: const Text('🏆 World Tour'),
                subtitle: const Text('A new track every 3 questions'),
                selected: selectedWorld == null,
                onTap: () => Navigator.pop(ctx, -1),
              ),
              for (final w in RallyWorld.values)
                ListTile(
                  title: Text(w.label),
                  selected: selectedWorld == w,
                  onTap: () => Navigator.pop(ctx, w.index),
                ),
            ],
          ),
        ),
      ),
    );
    if (mounted && index != null) {
      setState(
        () => selectedWorld = index < 0 ? null : RallyWorld.values[index],
      );
    }
  }

  late final garage = widget.garage ?? Garage();
  final times = <Duration>[];
  Vehicle? prize;
  int? previousBest;
  bool newBest = false;
  int? get best => garage.bestTimes[game.recordKey];
  String secondsText(int ticks) => '${(ticks / 100).toStringAsFixed(2)} s';
  Widget recordBanner(String text) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Semantics(
      liveRegion: true,
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w900,
          color: Color(0xffffda75),
        ),
      ),
    ),
  );
  int? retry;
  bool solved = true, saveFailed = false;
  void storeGarage() {
    try {
      widget.save?.call();
      saveFailed = false;
    } catch (_) {
      saveFailed = true;
    }
  }

  double average(bool live) {
    final total = times.fold(0, (sum, t) => sum + t.inMicroseconds);
    return (total + (live ? watch.elapsedMicroseconds : 0)) /
        1000000 /
        max(1, times.length + (live ? 1 : 0));
  }

  Future<void> openGarage() async {
    final v = await showModalBottomSheet<Vehicle>(
      useSafeArea: true,
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) =>
          GarageShowroom(garage: garage, muted: quiet, preview: sound),
    );
    if (mounted && !quiet) sound('stop');
    if (mounted) {
      setState(() {
        if (v != null) garage.selected = v;
        storeGarage();
      });
    }
  }

  RaceQuestion? missed, repair;
  int? repairPick;
  final scroll = ScrollController();
  void top() {
    if (scroll.hasClients) scroll.jumpTo(0);
  }

  int get warmLeft => garage.warmLeft(DateTime.now());
  void choose({bool warm = false, bool course = true}) {
    if (game.phase == Phase.finish) animateRace = false;
    setState(
      () => game = !garage.allChapters || (course && !warm)
          ? courseRace()
          : Race(DateTime.now().microsecondsSinceEpoch, mixed: !warm),
    );
  }

  // Reserve short slices before play. A forced quit cannot refund spent time.
  Timer? slice;
  final elapsedSlice = Stopwatch();
  Duration reserved = Duration.zero;
  bool get noStarts => game.phase == Phase.start && garage.gamesLeft == 0;
  bool get locked =>
      noStarts || (slice == null && garage.remaining <= Duration.zero);
  Duration get available => garage.remaining + reserved - elapsedSlice.elapsed;
  void reserve() {
    if (slice != null || !game.playing || paused) return;
    reserved = Duration(
      milliseconds: min(10000, garage.remaining.inMilliseconds),
    );
    garage.remaining -= reserved;
    storeGarage();
    if (saveFailed || reserved == Duration.zero) {
      garage.remaining += reserved;
      reserved = Duration.zero;
      pause();
      return;
    }
    elapsedSlice
      ..reset()
      ..start();
    slice = Timer(reserved, () {
      slice = null;
      elapsedSlice
        ..stop()
        ..reset();
      reserved = Duration.zero;
      if (locked) {
        pause();
      } else {
        reserve();
      }
    });
  }

  void releaseTime() {
    if (slice == null) return;
    slice!.cancel();
    slice = null;
    elapsedSlice.stop();
    if (reserved > elapsedSlice.elapsed) {
      garage.remaining += reserved - elapsedSlice.elapsed;
    }
    reserved = Duration.zero;
    elapsedSlice.reset();
    storeGarage();
  }

  Future<void> extendTime() async {
    if (!await approveRaceTime(context) || !mounted) return;
    setState(() {
      final old = garage.remaining;
      final starts = garage.starts;
      garage.renew();
      storeGarage();
      if (saveFailed) {
        garage.remaining = old;
        garage.starts = starts;
      }
    });
  }

  Timer? ticker;
  Timer? transition;
  int seconds = 15;
  final watch = Stopwatch();
  String? feedback;
  bool paused = false, timed = false;
  late bool quiet = widget.muted;
  bool animateRace = false;
  bool get still =>
      !animateRace && (widget.still || MediaQuery.disableAnimationsOf(context));

  (Vehicle, int)? engineState;
  bool get thrust => game.rocketBurst && feedback != null && !paused;
  int get surgeMph => game.ultimate
      ? tuning.ultimate(driverVehicle)
      : Race.rocketMph + tuning.thrust(driverVehicle);
  int get roadSpeed => tuning.speed(driverVehicle, game.speed);
  int get liveSpeed => roadSpeed + (thrust ? surgeMph : 0);
  static const cheers = [
    'Bravo! You’re a great racer!',
    'Great job! You’re flying!',
    'Champion! Great thinking!',
    'Way to go, speed star!',
  ];
  Future<void> syncEngine({bool stop = false}) async {
    final drive =
        !stop &&
        !quiet &&
        (game.playing || thrust) &&
        !paused &&
        missed == null;
    final next = drive ? (driverVehicle, liveSpeed) : null;
    if (next == engineState) return;
    engineState = next;
    try {
      await device.invokeMethod<void>(
        'rallyEngine',
        drive ? {'vehicle': driverVehicle.name, 'speed': liveSpeed} : null,
      );
    } catch (_) {
      // A missing audio device must never block a turn.
    }
  }

  Future<void> sound(String cue) async {
    if (widget.muted || (quiet && cue != 'stop')) return;
    try {
      await device.invokeMethod<void>('rallySound', cue);
    } catch (_) {
      // Play remains available when audio services are unavailable.
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    releaseTime();
    WidgetsBinding.instance.removeObserver(this);
    ticker?.cancel();
    transition?.cancel();
    scroll.dispose();
    syncEngine(stop: true);
    sound("stop");
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) return;
    if (game.playing && !paused) {
      pause();
    } else {
      sound('stop');
    }
  }

  void pause() {
    releaseTime();
    watch.stop();
    ticker?.cancel();
    syncEngine(stop: true);
    sound("stop");
    setState(() => paused = true);
  }

  void run() {
    reserve();
    if (paused || locked) return;
    ticker?.cancel();
    watch.start();
    syncEngine();

    ticker = Timer.periodic(const Duration(milliseconds: 200), (_) {
      final left = 15 - watch.elapsed.inSeconds;
      if (timed && left <= 0) {
        pick(null);
      } else {
        setState(() => seconds = left);
      }
    });
  }

  void begin() {
    top();
    if (game.phase == Phase.start) {
      if (locked) {
        setState(() {});
        return;
      }
      if (!game.mixed) {
        if (!garage.startWarm(DateTime.now())) {
          choose();
          return;
        }
      }
      if (!garage.takeStart()) return;
      storeGarage();
      if (saveFailed) {
        garage.starts--;
        if (!game.mixed) garage.warmStarts--;
        setState(() {});
        return;
      }
      times.clear();
      previousBest = best;
      newBest = false;
      startingCar = garage.selected;
      prize = null;
      solved = true;
    }
    game.begin(vehicle: garage.selected);
    sound("start");
    setState(() {
      seconds = 15;
      paused = false;
      feedback = null;
    });
    watch.reset();
    run();
  }

  void pick(int? value) {
    if (!game.playing || feedback != null || paused) return;
    if (game.phase == Phase.race &&
        retry == null &&
        value != null &&
        value != game.current.answer &&
        (!timed || watch.elapsed.inSeconds < 15)) {
      setState(() {
        retry = value;
        game.resetCharge();
        game.speed = max(Race.coastSpeed, game.speed - 3);
        game.boost = game.bonusMph = 0;
        syncEngine();
      });
      return;
    }
    watch.stop();
    ticker?.cancel();
    if (timed && watch.elapsed.inSeconds >= 15) value = null;
    final s = game.current;
    setState(() {
      final before = prize;
      if (game.phase == Phase.race) {
        times.add(watch.elapsed);
        if (value != s.answer) solved = false;
        if (times.length == 10 && solved) {
          prize = garage.promote(times, warm: !game.mixed);
        }
      }
      final oldPlace = game.position;
      final oldSpeed = roadSpeed;
      final first = retry;
      retry = null;
      game.answer(
        value == null ? null : first ?? value,
        elapsed: watch.elapsed,
      );
      if (times.length == 10 &&
          game.answered == 10 &&
          first == null &&
          game.score == 10) {
        newBest = garage.record(game.recordKey, game.score, times);
      }
      if (!game.playing) releaseTime();
      if (game.rocketBurst) garage.reputation++;
      if (newBest || before != prize || game.rocketBurst) storeGarage();
      if (before != prize ||
          game.phase == Phase.finish && game.position == 1 && game.boost > 0) {
        sound('win');
      } else if (game.boost > 0) {
        sound(game.cue);
      }
      final gain = roadSpeed - oldSpeed;
      feedback = game.rocketBurst
          ? '🚀 ${game.ultimate ? game.power.name : "Rocket boost!"} +$surgeMph mph • 2s\n${oldPlace - game.position == 2 ? "Double pass! " : ""}${cheers[(garage.reputation - 1) % cheers.length]}\n⭐ Reputation +1 • ${garage.reputation}'
          : value == s.answer
          ? first != null
                ? 'Nice retry!'
                : game.boost == 4
                ? 'You got it!'
                : gain == 0
                ? 'Top speed!'
                : '${game.boostLabel}  +$gain mph${game.bonusMph > 0 ? "\nGreat reasoning!" : ""}'
          : value == null
          ? 'Time’s up'
          : 'You chose ${s is ChapterTurn ? s.card.options[value] : value}';
    });
    if (value != s.answer) {
      missed = s;
      syncEngine();
      top();
      return;
    }
    syncEngine();
    transition = Timer(
      Duration(milliseconds: game.rocketBurst ? 2000 : 1100),
      nextTurn,
    );
  }

  void nextTurn() {
    watch.reset();
    top();
    setState(() {
      missed = null;
      repair = null;
      repairPick = null;
      feedback = null;
      seconds = 15;
    });
    if (game.playing && !paused) {
      run();
    } else {
      syncEngine();
    }
  }

  @override
  Widget build(BuildContext context) {
    final g = game;
    final systemStill = MediaQuery.disableAnimationsOf(context);
    if (locked) {
      return Scaffold(
        appBar: AppBar(title: const Text('Math Rally')),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.timer_outlined,
                    size: 72,
                    color: Color(0xff007568),
                  ),
                  Text(
                    'Time for a break!',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '${noStarts ? "All race starts used." : "Race time is up."} A grown-up can renew ${garage.games} starts and ${garage.minutes} minutes.',
                    textAlign: TextAlign.center,
                  ),
                  if (saveFailed) const Text('Could not save time. Try again.'),
                  const SizedBox(height: 18),
                  FilledButton(
                    onPressed: extendTime,
                    child: Text(
                      noStarts
                          ? 'Parent PIN • Renew races'
                          : 'Parent PIN • Add ${garage.minutes} minutes',
                    ),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Back to learning'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }
    final bonus = g.phase == Phase.bonus;
    return Scaffold(
      backgroundColor: const Color(0xff102844),
      appBar: AppBar(
        backgroundColor: const Color(0xff102844),
        foregroundColor: Colors.white,
        title: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            children: [
              const Text('Math Rally'),
              Text(
                '${max(0, available.inSeconds) ~/ 60}:${(max(0, available.inSeconds) % 60).toString().padLeft(2, "0")} left • ${garage.gamesLeft} starts left',
                style: const TextStyle(fontSize: 14),
              ),
            ],
          ),
        ),
        actions: [
          if (!widget.muted)
            IconButton(
              tooltip: quiet ? 'Enable race sounds' : 'Mute race sounds',
              icon: Icon(
                quiet ? Icons.volume_off_rounded : Icons.volume_up_rounded,
              ),
              onPressed: () {
                if (!quiet) sound('stop');
                setState(() => quiet = !quiet);
                syncEngine();
              },
            ),
          if (g.phase != Phase.start)
            ProgressRing(
              bonus ? g.streak : g.answered,
              bonus ? 3 : 10,
              dark: true,
              unit: bonus ? 'bonus boosts' : 'race turns finished',
            ),
          if (g.playing && !paused)
            IconButton(
              onPressed: pause,
              tooltip: 'Pause race',
              icon: const Icon(Icons.pause_circle_outline),
            ),
        ],
      ),
      body: SafeArea(
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xff102844),
                Color(0xff1b446c),
                Color(0xff102844),
                Color(0xff091931),
              ],
              stops: [0, .31, .65, 1],
            ),
          ),
          alignment: Alignment.topCenter,
          child: SingleChildScrollView(
            controller: scroll,
            padding: EdgeInsets.fromLTRB(
              16,
              6 + max(0.0, (MediaQuery.sizeOf(context).height - 890) * .18),
              16,
              18,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 824),
              child: DefaultTextStyle(
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  height: 1.3,
                ),
                textAlign: TextAlign.center,
                child: Column(
                  children: [
                    if (g.phase != Phase.start)
                      Row(
                        children: [
                          Expanded(
                            child: meter(
                              Icons.emoji_events_rounded,
                              'Place ${g.position}',
                              const Color(0xffffce62),
                            ),
                          ),
                          Speedometer(speed: liveSpeed, still: still),
                          Expanded(
                            child: meter(
                              Icons.bolt_rounded,
                              '${g.score}/10',
                              const Color(0xff61eed0),
                            ),
                          ),
                        ],
                      ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextButton.icon(
                            onPressed: g.playing || feedback != null
                                ? null
                                : openGarage,
                            icon: const Icon(
                              Icons.garage_rounded,
                              color: Color(0xffffda75),
                            ),
                            label: Text(
                              'Lv ${garage.order.indexOf(driverVehicle) + 1} • ${driverVehicle.label}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        if (g.phase == Phase.start)
                          TextButton(
                            onPressed: openGarage,
                            child: const Text(
                              'Garage',
                              style: TextStyle(color: Color(0xff61eed0)),
                            ),
                          )
                        else
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              if (g.playing)
                                Text(
                                  'Turn ${(watch.elapsedMilliseconds / 1000).toStringAsFixed(1)} s',
                                  style: const TextStyle(fontSize: 14),
                                ),
                              Text(
                                'Avg ${((average(g.phase == Phase.race && feedback == null) * 10).ceil() / 10).toStringAsFixed(1)} s',
                                style: const TextStyle(
                                  color: Color(0xff61eed0),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                    if (saveFailed)
                      TextButton(
                        onPressed: () => setState(storeGarage),
                        child: const Text('Retry saving garage'),
                      ),
                    if (prize != null && !g.playing && feedback == null)
                      TweenAnimationBuilder<double>(
                        duration: still
                            ? Duration.zero
                            : const Duration(milliseconds: 650),
                        curve: Curves.elasticOut,
                        tween: Tween(begin: .65, end: 1),
                        builder: (_, scale, child) =>
                            Transform.scale(scale: scale, child: child),
                        child: Semantics(
                          liveRegion: true,
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            margin: const EdgeInsets.only(bottom: 12),
                            decoration: BoxDecoration(
                              color: const Color(0xffffda75),
                              borderRadius: BorderRadius.circular(18),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x66ffb82e),
                                  blurRadius: 20,
                                ),
                              ],
                            ),
                            child: Text(
                              '${prize!.badge}  ${prize!.label} unlocked!',
                              style: const TextStyle(
                                fontWeight: FontWeight.w900,
                                color: Color(0xff102844),
                              ),
                            ),
                          ),
                        ),
                      ),
                    if ((systemStill || widget.still) &&
                        (g.phase == Phase.start || g.playing))
                      TextButton.icon(
                        onPressed: () =>
                            setState(() => animateRace = !animateRace),
                        style: TextButton.styleFrom(
                          foregroundColor: const Color(0xffffda75),
                        ),
                        icon: Icon(
                          animateRace
                              ? Icons.motion_photos_on_outlined
                              : Icons.motion_photos_off_outlined,
                        ),
                        label: Text(
                          animateRace
                              ? 'Reduce motion'
                              : systemStill
                              ? 'iOS Reduce Motion • Animate this race'
                              : 'Motion off • Animate this race',
                        ),
                      ),
                    if (g.playing)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Text(
                          world.label,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Color(0xffffda75),
                          ),
                        ),
                      ),
                    RallyTrack(
                      vehicle: driverVehicle,
                      tires: tuning.tires,
                      jets: tuning.jets,
                      aero: tuning.aero,
                      ultimate: thrust && g.ultimate,
                      speed: liveSpeed,
                      moving:
                          (g.playing || thrust) && !paused && missed == null,
                      key: ObjectKey(g),
                      circuit: world,
                      color: carColor,
                      name: widget.mascot.isEmpty
                          ? widget.driver
                          : '${widget.mascot} ${widget.driver}',
                      score: g.passed,
                      streak: g.streak,
                      boost: g.boost,
                      rocketBurst: thrust,
                      still: still,
                    ),
                    if (g.mixed &&
                        (g.phase == Phase.start ||
                            g.phase == Phase.race ||
                            thrust))
                      powerBar(),
                    const SizedBox(height: 12),
                    if (paused) ...[
                      const Text('Pit stop'),
                      FilledButton(
                        onPressed: () => setState(() {
                          paused = false;
                          if (feedback == null) {
                            run();
                          } else {
                            reserve();
                          }
                        }),
                        child: const Text('Resume'),
                      ),
                    ] else if (missed != null)
                      ...pitStop()
                    else if (feedback != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 30),
                        child: Semantics(
                          liveRegion: true,
                          child: Text(
                            feedback!,
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      )
                    else if (g.phase == Phase.start) ...[
                      OutlinedButton.icon(
                        onPressed: pickWorld,
                        icon: const Icon(Icons.swap_horiz_rounded),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                        ),
                        label: Text(
                          selectedWorld?.label ??
                              '🏆 World Tour • Change track',
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        g.chapters.isEmpty
                            ? (g.mixed
                                  ? 'General • Facts, strategies and stories'
                                  : 'Warm-up')
                            : 'Chapter race • ${garage.chapters.length == 1 ? units[garage.chapters.single - 1] : "${garage.chapters.length} chapters"}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      if (garage.allChapters)
                        Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 6,
                          children: [
                            ChoiceChip(
                              label: const Text('Chapters'),
                              selected: g.chapters.isNotEmpty,
                              onSelected: (_) => choose(),
                            ),
                            ChoiceChip(
                              label: const Text('General'),
                              selected: g.mixed && g.chapters.isEmpty,
                              onSelected: (_) => choose(course: false),
                            ),
                            FilterChip(
                              label: Text(
                                '0–10 warm-up • $warmLeft of 3 left today',
                              ),
                              selected: !g.mixed,
                              onSelected: warmLeft == 0
                                  ? null
                                  : (v) => choose(warm: v),
                            ),
                          ],
                        ),
                      const SizedBox(height: 6),
                      Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 4,
                        children: [
                          FilterChip(
                            label: const Text('15s timer'),
                            selected: timed,
                            onSelected: (v) => setState(() => timed = v),
                          ),
                        ],
                      ),
                      recordBanner(
                        best == null
                            ? '🏁 Get 10 right on your first try to set a record!'
                            : '🏆 Beat ${secondsText(best!)} • 10 right on your first try',
                      ),
                      action('Start race', begin),
                      Text(
                        g.mixed
                            ? '🚀 Three right in a row • Easy 4s, medium 6s, hard 7s. Times add up.'
                            : g.harder
                            ? '10 right wins the race!\n🚀 3 right in a row • Average 6s or less to pass 2 cars!'
                            : '10 right wins the race!\n🚀 3 right in a row under 4s each • Pass 2 cars!',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        !g.mixed && garage.unlocked >= 4
                            ? 'Play General to unlock more vehicles.'
                            : garage.unlocked == Vehicle.values.length
                            ? 'All vehicles unlocked!'
                            : 'Solve 10 • Average ${Garage.unlockSeconds}s or less to unlock ${garage.order[garage.unlocked].label}',
                        style: TextStyle(
                          fontSize: 15,
                          color: Color(0xffffda82),
                        ),
                      ),
                    ] else if (g.phase == Phase.offer) ...[
                      heading('One last boost?'),
                      const Text(
                        'Get 3 in a row to take first place. Otherwise, keep your place.',
                      ),
                      action('Go for the boost', begin),
                      TextButton(
                        onPressed: () => setState(() => g.phase = Phase.finish),
                        child: const Text(
                          'Keep my place',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ] else if (g.phase == Phase.finish) ...[
                      Cheer(
                        still: still,
                        mascot: widget.mascot,
                        win: g.position == 1,
                      ),
                      heading(
                        g.position == 1 ? 'First place!' : 'Finish line!',
                      ),
                      Text(
                        g.streak == 3
                            ? 'Three in a row • Bonus win!'
                            : 'You passed ${g.passed} cars.',
                      ),
                      recordBanner('⭐ Racer reputation • ${garage.reputation}'),
                      if (g.score == 10) ...[
                        recordBanner(
                          newBest
                              ? previousBest == null
                                    ? '🏆 First record! ${secondsText(best!)}'
                                    : '🏆 New best! ${secondsText(best!)}\n${secondsText(previousBest! - best!)} faster!'
                              : 'Your time ${secondsText(Garage.raceTime(times))}',
                        ),
                        Text('Next race • Beat ${secondsText(best!)}'),
                      ] else
                        recordBanner(
                          best == null
                              ? 'Try for 10 right on your first try!'
                              : 'Next race • 10 right in under ${secondsText(best!)}',
                        ),
                      if (g.timeouts > 0)
                        Text('Time ran out on ${g.timeouts}.'),
                      Text(
                        g.chapters.isNotEmpty
                            ? 'Chapter questions • ${g.score}/10 first try'
                            : 'Addition ${g.split(true)}   •   Subtraction ${g.split(false)}',
                        style: const TextStyle(
                          color: Color(0xff61eed0),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (g.practiceCount > 0)
                        Text(
                          'Pit stop practice: ${g.practiceCorrect}/${g.practiceCount}',
                        ),
                      if (g.misses.isNotEmpty)
                        const Text(
                          'Next race: practice your misses with new numbers.',
                        )
                      else
                        const Text('Ready to keep going?'),
                      if (!g.mixed)
                        const Text(
                          'Next up • General race with story problems',
                        ),
                      action('Race again', () {
                        tourStart = (tourStart + 4) % RallyWorld.values.length;
                        animateRace = false;
                        game = g.mixed
                            ? g.rematch(DateTime.now().microsecondsSinceEpoch)
                            : Race(
                                DateTime.now().microsecondsSinceEpoch,
                                mixed: true,
                              );
                        begin();
                      }),
                      OutlinedButton(
                        onPressed: () {
                          choose();
                          top();
                        },
                        child: const Text(
                          'Change track',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text(
                          'Back to learning',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ] else ...[
                      Text(
                        bonus
                            ? 'Bonus streak · ${g.streak} of 3'
                            : 'Question ${g.answered + 1} of 10',
                      ),
                      const SizedBox(height: 10),
                      if (timed) ...[
                        LinearProgressIndicator(
                          value: seconds / 15,
                          minHeight: 8,
                          color: const Color(0xff61eed0),
                          backgroundColor: Colors.white24,
                        ),
                        Text('$seconds s'),
                      ],
                      if (g.current case ChapterTurn q)
                        Text(
                          'Ch. ${q.card.model.unit} • ${q.level} • ${q.card.topic}',
                          style: const TextStyle(
                            color: Color(0xffffda75),
                            fontWeight: FontWeight.bold,
                          ),
                        )
                      else if (g.current case SchoolFact q)
                        Text(
                          '${q.kind.level} • ${q.kind.label}',
                          style: const TextStyle(
                            color: Color(0xffffda75),
                            fontWeight: FontWeight.bold,
                          ),
                        )
                      else if (g.current.task != RaceTask.result)
                        Text(
                          g.current.task == RaceTask.balance
                              ? 'Trick turn • Make both sides equal'
                              : 'Trick turn • Find the missing number',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Color(0xffffdb70),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      if (retry != null)
                        const Text(
                          'Almost! Take another look.',
                          style: TextStyle(color: Color(0xffffda75)),
                        ),
                      answerPanel(g.current, pick),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget powerBar() {
    final power = driverVehicle.power;
    final fired = thrust && game.ultimate;
    final target =
        game.phase == Phase.race &&
        feedback == null &&
        retry == null &&
        watch.elapsed <= Duration(seconds: power.seconds) &&
        game.current.level == power.level;
    final count = fired ? power.count : game.charge;
    final accent = fired ? const Color(0xffffdc65) : const Color(0xff65ffe1);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      margin: const EdgeInsets.only(top: 6),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: target || fired ? .16 : .05),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: accent.withValues(alpha: target || fired ? .9 : .2),
        ),
      ),
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 9,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (int i = 0; i < power.count; i++)
                Icon(
                  i < count ? Icons.bolt : Icons.bolt_outlined,
                  color: i < count ? const Color(0xffffdc65) : Colors.white54,
                  size: 20,
                ),
              Text(
                ' $count/${power.count}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          Text(
            fired
                ? 'ULTIMATE!  +$surgeMph mph'
                : target
                ? '${power.name} • ${power.seconds}s this turn'
                : '${power.name} • ${power.goal}',
            textAlign: TextAlign.center,
            style: TextStyle(color: accent, fontWeight: FontWeight.w900),
          ),
        ],
      ),
    );
  }

  Widget meter(IconData icon, String label, Color accent) => Container(
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xff274e75), Color(0xff122a48)],
      ),
      border: Border.all(color: accent.withValues(alpha: .44), width: 1.4),
      boxShadow: const [
        BoxShadow(
          color: Color(0x55051122),
          blurRadius: 6,
          offset: Offset(0, 4),
        ),
      ],
      borderRadius: BorderRadius.circular(18),
    ),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: accent),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
        ),
      ],
    ),
  );
  bool get roomy =>
      MediaQuery.sizeOf(context).shortestSide >= 700 &&
      MediaQuery.sizeOf(context).height >= 950;
  Widget heading(String text) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 14),
    child: Text(
      text,
      style: TextStyle(
        fontSize: game.playing ? (roomy ? 56 : 42) : 30,
        fontWeight: FontWeight.w900,
      ),
    ),
  );
  Widget action(String text, VoidCallback fn) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 16),
    child: FilledButton(
      style: FilledButton.styleFrom(
        backgroundColor: const Color(0xff61eed0),
        foregroundColor: const Color(0xff102844),
        minimumSize: const Size(195, 54),
      ),
      onPressed: fn,
      child: Text(text),
    ),
  );
  List<Widget> pitStop() {
    final q = repair ?? missed!;
    final trying = repair != null && repairPick == null;
    final right = repairPick == q.answer;
    return [
      Semantics(
        liveRegion: true,
        child: Text(
          trying
              ? 'Try this one • No timer'
              : right
              ? 'You got it!'
              : repair == null
              ? 'Pit stop • $feedback'
              : 'Let’s work it out',
          style: const TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: 19,
            color: Color(0xffffda75),
          ),
        ),
      ),
      if (trying)
        answerPanel(q, (v) {
          if (repairPick != null) return;
          setState(() {
            repairPick = v;
            game.practiceCount++;
            if (v == q.answer) {
              game.practiceCorrect++;
              sound('boost');
            }
          });
        })
      else ...[
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            q.worked,
            style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w900),
          ),
        ),
        const SizedBox(height: 8),
        if (q is ChapterTurn)
          Text(q.prompt)
        else if (!game.challenge && q.task == RaceTask.result)
          _Frames(q, still),
        const SizedBox(height: 8),
        Text(_explain(q)),
        if (repair == null)
          action(
            'Try a similar one',
            () => setState(() {
              repair = _related(game, q, exclude: game.practiceFacts);
              game.practiceFacts.add(
                repair is ChapterTurn
                    ? (repair as ChapterTurn).card.ask
                    : repair!.worked,
              );
            }),
          ),
      ],
      if (!trying)
        TextButton(
          onPressed: nextTurn,
          child: Text(
            game.playing ? 'Back to race' : 'See results',
            style: const TextStyle(color: Color(0xff99f8e6)),
          ),
        ),
    ];
  }

  Widget answerPanel(RaceQuestion q, ValueChanged<int> onPick) => Column(
    children: [
      if (q is ChapterTurn) ...[
        if (q.card.model.unit >= 6 && q.card.model.unit <= 12)
          FittedBox(
            fit: BoxFit.scaleDown,
            child: SizedBox(
              width: roomy ? 360 : 248,
              child: LessonVisual(q.card, still: true),
            ),
          ),
        Text(
          q.prompt,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        LayoutBuilder(
          builder: (context, box) {
            final short = q.card.options.every((o) => o.length <= 6);
            return Wrap(
              spacing: 6,
              children: [
                for (final (i, label) in q.card.options.indexed)
                  SizedBox(
                    width: short
                        ? (box.maxWidth - 6 * (q.card.options.length - 1)) /
                              q.card.options.length
                        : box.maxWidth,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.all(6),
                          minimumSize: const Size(0, 52),
                          backgroundColor: const [
                            Color(0xffa2f5e6),
                            Color(0xffffda75),
                            Color(0xffc5bbff),
                            Color(0xffa7dbff),
                          ][i % 4],
                          foregroundColor: const Color(0xff102844),
                        ),
                        onPressed: retry == i ? null : () => onPick(i),
                        child: Text(
                          label,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ] else if (q is SchoolFact && q.kind == FactKind.story)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text(
            q.prompt,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
        )
      else
        FittedBox(fit: BoxFit.scaleDown, child: heading(q.prompt)),
      if (q is! ChapterTurn)
        Row(
          children: [
            for (final (i, n) in q.choices.indexed)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      elevation: 6,
                      shadowColor: const Color(0xff010615),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      backgroundBuilder: (context, states, child) {
                        if (states.contains(WidgetState.disabled)) {
                          return child ?? const SizedBox.shrink();
                        }
                        final pressed = states.contains(WidgetState.pressed);
                        return DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              stops: const [0, .08, .5, .89, .91, 1],
                              colors: [
                                Colors.white70,
                                Colors.white30,
                                Colors.transparent,
                                Colors.transparent,
                                pressed ? Colors.transparent : Colors.black26,
                                Colors.black26,
                              ],
                            ),
                          ),
                          child: child,
                        );
                      },
                      minimumSize: Size(0, roomy ? 88 : 68),
                      padding: const EdgeInsets.all(8),
                      foregroundColor: const Color(0xff102844),
                      backgroundColor: const [
                        Color(0xffa2f5e6),
                        Color(0xffffda75),
                        Color(0xffc5bbff),
                        Color(0xffa7dbff),
                      ][i],
                    ),
                    onPressed: retry == n ? null : () => onPick(n),
                    child: Text(
                      '$n',
                      style: TextStyle(
                        fontSize: roomy ? 34 : 26,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
    ],
  );
}

// The scale includes tuned top speed and the largest ultimate.
class Speedometer extends StatelessWidget {
  const Speedometer({super.key, required this.speed, required this.still});
  final int speed;
  final bool still;
  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Car speed',
    value: '$speed miles per hour',
    excludeSemantics: true,
    child: TweenAnimationBuilder<double>(
      tween: Tween(end: speed.toDouble()),
      duration: still ? Duration.zero : const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
      builder: (_, value, child) => SizedBox(
        width: 132,
        height: 92,
        child: CustomPaint(
          painter: _Dial(value / 300),
          child: Align(
            alignment: Alignment.bottomCenter,
            child: MediaQuery.withNoTextScaling(
              child: Text(
                '${value.round()} mph',
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 18,
                  color: Color(0xffffdc79),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _Dial extends CustomPainter {
  _Dial(this.fraction);
  final double fraction;
  @override
  void paint(Canvas c, Size size) {
    final center = Offset(size.width / 2, 61);
    const radius = 51.0;
    final arc = Rect.fromCircle(center: center, radius: 59);
    c.drawArc(
      arc,
      pi,
      pi,
      true,
      Paint()
        ..shader = const RadialGradient(
          colors: [
            Color(0xff224568),
            Color(0xff09162d),
            Color(0xff26567d),
            Color(0xff08162d),
          ],
          stops: [0, .9, .94, 1],
        ).createShader(arc),
    );
    c.drawArc(
      arc,
      pi,
      pi,
      false,
      Paint()
        ..color = const Color(0xff70abc8)
        ..strokeWidth = 1.5
        ..style = PaintingStyle.stroke,
    );
    final bounds = Rect.fromCircle(center: center, radius: radius);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    Offset point(double t, double r) =>
        center + Offset.fromDirection(pi * (1 + t), r);
    for (int i = 0; i < 24; i++) {
      final lit = i < 24 * fraction;
      paint
        ..strokeWidth = 5
        ..color = !lit
            ? const Color(0xff385978)
            : i < 12
            ? const Color(0xff50edd2)
            : i < 18
            ? const Color(0xffffcf57)
            : const Color(0xffff8565);
      c.drawArc(
        bounds,
        pi * (1 + (i + .14) / 24),
        pi * .72 / 24,
        false,
        paint..strokeCap = StrokeCap.butt,
      );
    }
    for (int i = 0; i <= 12; i++) {
      c.drawLine(
        point(i / 12, 46),
        point(i / 12, i.isEven ? 39 : 43),
        paint
          ..strokeWidth = 1.5
          ..color = Colors.white70,
      );
    }
    final tip = point(fraction, 38);
    final side = Offset.fromDirection(pi * (fraction + .5), 3);
    paint
      ..style = PaintingStyle.fill
      ..color = const Color(0xffffbd58);
    c.drawPath(
      Path()
        ..moveTo(tip.dx, tip.dy)
        ..lineTo((center + side).dx, (center + side).dy)
        ..lineTo((center - side).dx, (center - side).dy)
        ..close(),
      paint,
    );
    c.drawCircle(center, 5, paint);
    c.drawCircle(center, 2, paint..color = const Color(0xff102844));
  }

  @override
  bool shouldRepaint(_Dial old) => fraction != old.fraction;
}
