import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'family.dart' show device;
import 'fluency.dart';
import 'progress_ring.dart';

import 'sprint_page.dart';

enum Phase { start, race, offer, bonus, finish }

enum RaceTask { result, missingStart, missingChange, balance }

class RaceQuestion {
  RaceQuestion(this.start, this.change, this.add, this.task, Random random) {
    final nearby = [
      for (final offset in [-10, 10, -1, 1, -2, 2])
        if (answer + offset >= 10 && answer + offset <= 99) answer + offset,
    ]..shuffle(random);
    choices = List.unmodifiable([answer, ...nearby.take(2)]..shuffle(random));
  }
  RaceQuestion.cruise(Fact fact)
    : start = fact.a,
      change = fact.b,
      add = fact.plus,
      task = RaceTask.result,
      choices = fact.choices;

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
  Race(int seed, {this.challenge = false}) {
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
            return RaceQuestion.cruise(Fact(a, b, plus, 2, random));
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
    for (int a = 11; a <= 49; a++) {
      for (int b = a; a + b <= 99; b++) {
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
  final bool challenge;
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
    speed += boost;
    if (value == null) timeouts++;
    if (phase == Phase.bonus) {
      if (correct) streak++;
      if (!correct || streak == 3) phase = Phase.finish;
      return;
    }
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
    this.mascot = '',
    this.muted = false,
  });
  final String driver, mascot;
  final bool still, muted;
  @override
  State<RacePage> createState() => _RacePageState();
}

class _RacePageState extends State<RacePage> with WidgetsBindingObserver {
  Race game = Race(DateTime.now().microsecondsSinceEpoch);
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
    if (!timed) return;
    ticker = Timer.periodic(const Duration(milliseconds: 100), (_) {
      final left = 15 - watch.elapsed.inSeconds;
      if (left <= 0) {
        pick(null);
      } else if (left != seconds) {
        setState(() => seconds = left);
      }
    });
  }

  void begin() {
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
    watch.stop();
    ticker?.cancel();
    if (timed && watch.elapsed.inSeconds >= 15) value = null;
    final s = game.current;
    setState(() {
      game.answer(value, elapsed: watch.elapsed);
      feedback = value == s.answer
          ? '${game.boostLabel}  +${game.boost} mph'
          : '${value == null ? "Time’s up" : "Good try"} · ${s.worked}';
      if (game.boost > 0) sound(game.position == 1 ? "win" : game.cue);
    });
    transition = Timer(const Duration(milliseconds: 1100), () {
      watch.reset();
      setState(() {
        feedback = null;
        seconds = 15;
      });
      if (game.playing && !paused) run();
    });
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
            padding: EdgeInsets.fromLTRB(
              16,
              18 + max(0.0, (MediaQuery.sizeOf(context).height - 870) * .35),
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
                    ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: ColoredBox(
                        color: const Color(0xff28445e),
                        child: Column(
                          children: [
                            if (MediaQuery.sizeOf(context).height >= 760)
                              const SizedBox(
                                height: 68,
                                width: double.infinity,
                                child: CustomPaint(painter: _Horizon()),
                              ),
                            lane(
                              g.answered * .095,
                              const Color(0xffffbc66),
                              still,
                              'Leader pace',
                            ),
                            lane(
                              g.distance,
                              const Color(0xff61eed0),
                              still,
                              'Your car',
                            ),
                            lane(
                              g.answered * .055,
                              const Color(0xffb1afff),
                              still,
                              'Rival pace',
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
                    if (paused) ...[
                      const Text('Pit stop'),
                      FilledButton(
                        onPressed: () => setState(() {
                          paused = false;
                          if (feedback == null) run();
                        }),
                        child: const Text('Resume'),
                      ),
                    ] else if (feedback != null)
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
                      heading('Ready, ${widget.driver}?'),
                      const Text(
                        'Each correct answer passes one car.\nAnswer faster for a bigger boost!',
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        '3s or less  +10 mph   •   Up to 6s  +7 mph\nTake your time  +4 mph',
                        style: TextStyle(
                          fontSize: 15,
                          color: Color(0xffffda82),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 8,
                        children: [
                          FilterChip(
                            label: const Text('15s timer'),
                            selected: timed,
                            onSelected: (v) => setState(() => timed = v),
                          ),
                          FilterChip(
                            label: const Text('Two-digit challenge'),
                            selected: g.challenge,
                            onSelected: (v) => setState(
                              () => game = Race(
                                DateTime.now().microsecondsSinceEpoch,
                                challenge: v,
                              ),
                            ),
                          ),
                        ],
                      ),
                      action('Start race', begin),
                      Text(
                        g.challenge
                            ? 'Advanced • Two digits and puzzles'
                            : 'Cruise • Add and subtract within 10',
                        style: const TextStyle(
                          fontSize: 15,
                          color: Color(0xffb9d2ea),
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
                      const Text('Ready to keep going?'),
                      action('Race again', () {
                        setState(
                          () => game = Race(
                            DateTime.now().microsecondsSinceEpoch,
                            challenge: g.challenge,
                          ),
                        );
                        begin();
                      }),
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
                      heading(g.current.prompt),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        alignment: WrapAlignment.center,
                        children: [
                          for (final n in g.current.choices)
                            FilledButton(
                              style: FilledButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: const Color(0xff102844),
                                minimumSize: Size(
                                  MediaQuery.sizeOf(context).width > 600
                                      ? 115
                                      : 72,
                                  72,
                                ),
                              ),
                              onPressed: () => pick(n),
                              child: Text(
                                '$n',
                                style: const TextStyle(
                                  fontSize: 26,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                        ],
                      ),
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
  Widget lane(double position, Color color, bool still, String label) =>
      Semantics(
        label: label == 'Your car' ? '${widget.driver}, your car' : label,
        child: Container(
          height: label == 'Your car'
              ? 76
              : MediaQuery.sizeOf(context).height < 700
              ? 39
              : MediaQuery.sizeOf(context).width > 650
              ? 78
              : 53,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: label == 'Your car' ? const Color(0xff14535b) : null,
            border: const Border(bottom: BorderSide(color: Colors.white30)),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(
                  12,
                  (_) => Container(height: 2, width: 12, color: Colors.white24),
                ),
              ),
              Positioned(
                right: 0,
                top: 0,
                bottom: 0,
                child: Column(
                  children: [
                    for (var i = 0; i < 8; i++)
                      Expanded(
                        child: Row(
                          children: [
                            for (var j = 0; j < 2; j++)
                              Container(
                                width: 7,
                                color: (i + j).isEven
                                    ? Colors.white70
                                    : Colors.black38,
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              AnimatedAlign(
                duration: still
                    ? Duration.zero
                    : Duration(
                        milliseconds: label == 'Your car' && feedback != null
                            ? 780 - game.boost * 48
                            : 700,
                      ),
                curve: Curves.easeOutCubic,
                alignment: Alignment(position * 2 - 1, 0),
                child: label == 'Your car'
                    ? SizedBox(
                        width: 94,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xff61eed0),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  widget.mascot.isEmpty
                                      ? widget.driver
                                      : '${widget.mascot} ${widget.driver}',
                                  maxLines: 1,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w900,
                                    color: Color(0xff102844),
                                  ),
                                ),
                              ),
                            ),
                            CustomPaint(
                              size: const Size(64, 36),
                              painter: _Car(color),
                            ),
                          ],
                        ),
                      )
                    : CustomPaint(
                        size: const Size(64, 36),
                        painter: _Car(color),
                      ),
              ),
            ],
          ),
        ),
      );
}

class _Car extends CustomPainter {
  _Car(this.color);
  final Color color;
  @override
  void paint(Canvas c, Size size) {
    final p = Paint()..color = color;
    c.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(2, 14, 60, 15),
        const Radius.circular(6),
      ),
      p,
    );
    c.drawPath(
      Path()
        ..moveTo(10, 16)
        ..lineTo(20, 4)
        ..lineTo(36, 4)
        ..lineTo(49, 16)
        ..close(),
      p,
    );
    c.drawPath(
      Path()
        ..moveTo(17, 14)
        ..lineTo(22, 7)
        ..lineTo(34, 7)
        ..lineTo(42, 14)
        ..close(),
      p..color = const Color(0xff102844),
    );
    for (final x in [15.0, 48.0]) {
      c.drawCircle(Offset(x, 28), 7, p..color = const Color(0xff091a30));
      c.drawCircle(Offset(x, 28), 3, p..color = Colors.white);
    }
    if (color == const Color(0xff61eed0)) {
      for (final y in [12.0, 18.0, 24.0]) {
        c.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(-13, y, y == 18 ? 13 : 9, 2),
            const Radius.circular(2),
          ),
          p..color = const Color(0xffffcf60),
        );
      }
    }
    c.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(23, 17, 17, 4),
        const Radius.circular(2),
      ),
      p..color = Colors.white,
    );
    c.drawCircle(const Offset(58, 19), 3, p..color = Colors.white);
  }

  @override
  bool shouldRepaint(_Car old) => old.color != color;
}

class _Horizon extends CustomPainter {
  const _Horizon();
  @override
  void paint(Canvas c, Size size) {
    final p = Paint();
    final w = size.width;
    c.drawRect(
      Offset.zero & size,
      p
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xff6566b3), Color(0xffe89895), Color(0xffffcc74)],
        ).createShader(Offset.zero & size),
    );
    p.shader = null;
    c.drawCircle(Offset(w * .72, 36), 23, p..color = const Color(0xffffe7a1));
    for (var i = 0; i < 30; i++) {
      c.drawCircle(
        Offset(w * (i * 37 % 101) / 100, 5 + (i * 19 % 25).toDouble()),
        i.isEven ? 1 : 1.5,
        p..color = Colors.white60,
      );
    }
    for (double x = 0; x < w; x += 18) {
      final y = 26 + ((x / 18).toInt() * 37 % 29).toDouble();
      c.drawRect(
        Rect.fromLTRB(x, y, x + 19, 68),
        p..color = const Color(0xff38466c),
      );
      for (double a = x + 4; a < x + 15; a += 6) {
        for (double b = y + 4; b < 57; b += 7) {
          c.drawRect(
            Rect.fromLTWH(a, b, 3, 3),
            p..color = const Color(0xffffc884),
          );
        }
      }
    }
    for (double x = 0; x < w; x += 32) {
      c.drawRect(Rect.fromLTWH(x, 61, 32, 7), p..color = Colors.white);
      c.drawRect(
        Rect.fromLTWH(x, 61, 16, 7),
        p..color = const Color(0xffef615a),
      );
    }
  }

  @override
  bool shouldRepaint(_Horizon old) => false;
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
