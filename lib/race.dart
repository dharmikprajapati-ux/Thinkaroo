import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'family.dart' show device;
import 'garage.dart';
import 'progress_ring.dart';

import 'sprint_page.dart';
import 'rally_track.dart';

part 'pit_stop.dart';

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
    choices = List.unmodifiable([answer, ...nearby.take(3)]..shuffle(random));
  }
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
  String get worked => prompt.replaceFirst('?', answer.toString());
}

class Race {
  Race(int seed, {this.challenge = false, this.twenty = false})
    : assert(!challenge || !twenty) {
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
  final bool challenge, twenty;
  Circuit get circuit => challenge
      ? Circuit.city
      : twenty
      ? Circuit.coast
      : Circuit.meadow;
  final misses = <RaceQuestion>[];
  final practiceFacts = <String>{};
  Race rematch(int seed) {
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
  int speed = 0, boost = 0;
  String get cue => switch (boost) {
    10 => 'turbo',
    7 => 'quick',
    _ => 'boost',
  };
  String get boostLabel => switch (boost) {
    10 => 'Turbo!',
    7 => 'Quick boost!',
    _ => 'Speed boost!',
  };
  Phase phase = Phase.start;
  int score = 0, answered = 0, streak = 0, timeouts = 0;
  bool get playing => phase == Phase.race || phase == Phase.bonus;
  int get position => streak == 3 ? 1 : 11 - score;
  double get distance {
    if (position == 1) return 1;
    final base = answered * .03 + score * .07;
    return phase == Phase.bonus ? base + streak * (.95 - base) / 3 : base;
  }

  RaceQuestion get current => items[answered + streak];
  void begin() {
    if (phase == Phase.start) {
      phase = Phase.race;
    } else if (phase == Phase.offer) {
      phase = Phase.bonus;
    }
  }

  void answer(int? value, {required Duration elapsed}) {
    if (!playing) return;
    final correct = value == current.answer;
    boost = !correct
        ? 0
        : elapsed <= const Duration(seconds: 3)
        ? 10
        : elapsed <= const Duration(seconds: 6)
        ? 7
        : 4;
    speed = !correct
        ? max(0, speed - 5)
        : boost == 4
        ? max(4, speed - 2)
        : speed + boost;
    if (value == null) timeouts++;
    if (phase == Phase.bonus) {
      if (correct) streak++;
      if (!correct || streak == 3) phase = Phase.finish;
      return;
    }
    if (!correct) misses.add(current);
    answered++;
    if (correct) score++;
    if (answered == 10) phase = score == 10 ? Phase.finish : Phase.offer;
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
  Race game = Race(DateTime.now().microsecondsSinceEpoch);
  Color carColor = paints.first;
  late final garage = widget.garage ?? Garage();
  final times = <Duration>[];
  Vehicle? prize;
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
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'My garage',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
              ),
              const Padding(
                padding: EdgeInsets.all(12),
                child: Text(
                  'Solve all 10 in 50 seconds of thinking time. Retries count. Bonus turns are just for fun.',
                  textAlign: TextAlign.center,
                ),
              ),
              for (final vehicle in Vehicle.values)
                ListTile(
                  enabled: vehicle.index < garage.unlocked,
                  leading: Text(
                    vehicle.badge,
                    style: const TextStyle(fontSize: 30),
                  ),
                  title: Text(vehicle.label),
                  subtitle: Text('Level ${vehicle.index + 1}'),
                  trailing: Icon(
                    vehicle.index >= garage.unlocked
                        ? Icons.lock_outline
                        : garage.selected == vehicle
                        ? Icons.check_circle
                        : Icons.chevron_right,
                  ),
                  onTap: () => Navigator.pop(ctx, vehicle),
                ),
            ],
          ),
        ),
      ),
    );
    if (mounted && v != null) {
      setState(() {
        garage.selected = v;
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

  void choose(Circuit circuit) {
    setState(
      () => game = Race(
        DateTime.now().microsecondsSinceEpoch,
        challenge: circuit == Circuit.city,
        twenty: circuit == Circuit.coast,
      ),
    );
  }

  Timer? ticker;
  Timer? transition;
  int seconds = 15;
  final watch = Stopwatch();
  String? feedback;
  bool paused = false, timed = false;
  late bool quiet = widget.muted;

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
    WidgetsBinding.instance.removeObserver(this);
    ticker?.cancel();
    transition?.cancel();
    scroll.dispose();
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
    watch.stop();
    ticker?.cancel();
    sound("stop");
    setState(() => paused = true);
  }

  void run() {
    ticker?.cancel();
    watch.start();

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
      times.clear();
      prize = null;
      solved = true;
    }
    game.begin();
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
        game.speed = max(0, game.speed - 3);
        game.boost = 0;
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
          prize = garage.promote(times);
          if (prize != null) storeGarage();
        }
      }
      final first = retry;
      retry = null;
      game.answer(
        value == null ? null : first ?? value,
        elapsed: watch.elapsed,
      );
      if (before != prize || game.position == 1 && game.boost > 0) {
        sound('win');
      } else if (game.boost > 0) {
        sound(game.cue);
      }
      feedback = value == s.answer
          ? first != null
                ? 'Nice retry!'
                : game.boost == 4
                ? 'You got it!'
                : '${game.boostLabel}  +${game.boost} mph'
          : value == null
          ? 'Time’s up'
          : 'You chose $value';
    });
    if (value != s.answer) {
      missed = s;
      top();
      return;
    }
    transition = Timer(const Duration(milliseconds: 1100), nextTurn);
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
    if (game.playing && !paused) run();
  }

  @override
  Widget build(BuildContext context) {
    final g = game;
    final still = widget.still || MediaQuery.disableAnimationsOf(context);
    final bonus = g.phase == Phase.bonus;
    return Scaffold(
      backgroundColor: const Color(0xff102844),
      appBar: AppBar(
        backgroundColor: const Color(0xff102844),
        foregroundColor: Colors.white,
        title: const FittedBox(
          fit: BoxFit.scaleDown,
          child: Text('Math Rally'),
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
        child: Align(
          alignment: Alignment.topCenter,
          child: SingleChildScrollView(
            controller: scroll,
            padding: EdgeInsets.fromLTRB(
              16,
              8 + max(0.0, (MediaQuery.sizeOf(context).height - 890) * .26),
              16,
              18,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: DefaultTextStyle(
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  height: 1.3,
                ),
                textAlign: TextAlign.center,
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: meter(
                            Icons.emoji_events_rounded,
                            'Place ${g.position}',
                            const Color(0xffffce62),
                          ),
                        ),
                        Speedometer(speed: g.speed, still: still),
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
                              'Lv ${garage.unlocked} • ${garage.selected.label}',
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
                    RallyTrack(
                      vehicle: garage.selected,
                      speed: g.speed,
                      moving: g.playing && !paused && missed == null,
                      key: ObjectKey(g),
                      circuit: g.circuit,
                      color: carColor,
                      name: widget.mascot.isEmpty
                          ? widget.driver
                          : '${widget.mascot} ${widget.driver}',
                      score: g.score,
                      streak: g.streak,
                      boost: g.boost,
                      still: still,
                    ),
                    const SizedBox(height: 12),
                    if (paused) ...[
                      const Text('Pit stop'),
                      FilledButton(
                        onPressed: () => setState(() {
                          paused = false;
                          if (feedback == null) run();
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
                      Text(
                        g.circuit.name,
                        style: const TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          for (final route in Circuit.values)
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 3,
                                ),
                                child: FilledButton(
                                  style: FilledButton.styleFrom(
                                    backgroundColor: route == g.circuit
                                        ? const Color(0xff61eed0)
                                        : const Color(0xff253f5e),
                                    foregroundColor: route == g.circuit
                                        ? const Color(0xff102844)
                                        : Colors.white,
                                    padding: const EdgeInsets.all(6),
                                  ),
                                  onPressed: () => choose(route),
                                  child: Text(
                                    route.range,
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 4,
                        children: [
                          for (final (i, color) in paints.indexed)
                            IconButton(
                              tooltip: ['Mint car', 'Gold car', 'Lilac car'][i],
                              onPressed: () => setState(() => carColor = color),
                              icon: Icon(
                                carColor == color
                                    ? Icons.check_circle
                                    : Icons.circle,
                                color: color,
                                size: 30,
                              ),
                            ),
                          FilterChip(
                            label: const Text('15s timer'),
                            selected: timed,
                            onSelected: (v) => setState(() => timed = v),
                          ),
                        ],
                      ),
                      action('Start race', begin),
                      const Text(
                        'Pass a car with each correct answer.\n10 right wins the race!',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        garage.unlocked == 5
                            ? 'All vehicles unlocked!'
                            : 'Solve 10 • Average 5s or less to unlock ${Vehicle.values[garage.unlocked].label}',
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
                            : 'You passed ${g.score} cars.',
                      ),
                      if (g.timeouts > 0)
                        Text('Time ran out on ${g.timeouts}.'),
                      Text(
                        'Addition ${g.split(true)}   •   Subtraction ${g.split(false)}',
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
                      action('Race again', () {
                        game = g.rematch(DateTime.now().microsecondsSinceEpoch);
                        begin();
                      }),
                      OutlinedButton(
                        onPressed: () {
                          choose(g.circuit);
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
                      if (g.current.task != RaceTask.result)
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

  Widget meter(IconData icon, String label, Color accent) => Container(
    decoration: BoxDecoration(
      color: const Color(0xff1d3a56),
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
  Widget heading(String text) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 14),
    child: Text(
      text,
      style: TextStyle(
        fontSize: game.playing ? 42 : 30,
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
        if (!game.challenge)
          _Frames(q, widget.still || MediaQuery.disableAnimationsOf(context)),
        const SizedBox(height: 8),
        Text(_explain(q)),
        if (repair == null)
          action(
            'Try a similar one',
            () => setState(() {
              repair = _related(game, q, exclude: game.practiceFacts);
              game.practiceFacts.add(repair!.worked);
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
      FittedBox(fit: BoxFit.scaleDown, child: heading(q.prompt)),
      Row(
        children: [
          for (final (i, n) in q.choices.indexed)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 5),
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    elevation: 4,
                    shadowColor: Colors.black,
                    minimumSize: const Size(0, 68),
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
                    style: const TextStyle(
                      fontSize: 26,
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

// A perfect ten can earn 100 mph. Nine correct plus three bonus turns
// is the maximum possible run, so the gauge has room for 120 mph.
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
          painter: _Dial(value / 120),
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
