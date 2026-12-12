import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'questions.dart';

enum Phase { start, race, offer, bonus, finish }

class Race {
  Race(int seed) {
    final random = Random(seed);
    for (final addition in [false, true]) {
      final family = practiceFamilies[addition ? 1 : 0];
      final pairs = validPairs(addition)..shuffle(random);
      for (final pair in pairs.take(addition ? 6 : 7)) {
        items.add(family.make(pair, random.nextInt(100000)));
      }
    }
    items.shuffle(random);
  }
  final items = <Story>[];
  Phase phase = Phase.start;
  int score = 0, answered = 0, streak = 0, timeouts = 0;
  bool get playing => phase == Phase.race || phase == Phase.bonus;
  int get position => streak == 3 ? 1 : 11 - score;
  double get distance {
    if (position == 1) return 1;
    final base = answered * .03 + score * .07;
    return phase == Phase.bonus ? base + streak * (.95 - base) / 3 : base;
  }

  Story get current => items[answered + streak];
  void begin() {
    if (phase == Phase.start) {
      phase = Phase.race;
    } else if (phase == Phase.offer) {
      phase = Phase.bonus;
    }
  }

  void answer(int? value) {
    if (!playing) return;
    final correct = value == current.answer;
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
  const RacePage({super.key, required this.still});
  final bool still;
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
  bool paused = false;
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
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed && game.playing && !paused) pause();
  }

  void pause() {
    watch.stop();
    ticker?.cancel();
    setState(() => paused = true);
  }

  void run() {
    ticker?.cancel();
    watch.start();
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
    if (watch.elapsed.inSeconds >= 15) value = null;
    final s = game.current;
    setState(() {
      feedback = value == s.answer
          ? 'Speed boost!'
          : '${value == null ? "Time’s up" : "Good try"} · ${s.worked}';
      game.answer(value);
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
        title: const Text('Math Rally'),
        actions: [
          if (g.playing && !paused)
            IconButton(
              onPressed: pause,
              tooltip: 'Pause race',
              icon: const Icon(Icons.pause_circle_outline),
            ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(18),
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
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 20,
                      runSpacing: 8,
                      children: [
                        meter(
                          Icons.emoji_events_rounded,
                          'Place ${g.position} of 11',
                          const Color(0xffffce62),
                        ),
                        meter(
                          Icons.bolt_rounded,
                          '${g.score}/10',
                          const Color(0xff61eed0),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: ColoredBox(
                        color: const Color(0xff28445e),
                        child: Column(
                          children: [
                            if (MediaQuery.sizeOf(context).height >= 700)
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
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          feedback!,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      )
                    else if (g.phase == Phase.start) ...[
                      heading('Ready to race?'),
                      const Text(
                        '10 questions · 15 seconds each\nEvery correct answer passes one car.\nGet all 10 to win, or try a bonus streak.',
                      ),
                      action('Start race', begin),
                      const Text(
                        'You drive the mint car in the middle. Race scores stay out of your learning report.',
                        style: TextStyle(
                          fontSize: 14,
                          color: Color(0xffb9d2ea),
                        ),
                      ),
                    ] else if (g.phase == Phase.offer) ...[
                      heading('One last boost?'),
                      const Text(
                        'Get 3 in a row to take first place. A miss or timeout keeps your current place.',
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
                      action('Race again', () {
                        setState(
                          () => game = Race(
                            DateTime.now().microsecondsSinceEpoch,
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
                      LinearProgressIndicator(
                        value: seconds / 15,
                        minHeight: 8,
                        color: const Color(0xff61eed0),
                        backgroundColor: Colors.white24,
                      ),
                      Text('$seconds s'),
                      heading(
                        '${g.current.start} ${g.current.join ? "+" : "−"} ${g.current.change} = ?',
                      ),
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
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: accent),
        const SizedBox(width: 5),
        Flexible(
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
  Widget lane(
    double position,
    Color color,
    bool still,
    String label,
  ) => Semantics(
    label: label,
    child: Container(
      height: MediaQuery.sizeOf(context).height < 700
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
            duration: still ? Duration.zero : const Duration(milliseconds: 700),
            curve: Curves.easeOutCubic,
            alignment: Alignment(position * 2 - 1, 0),
            child: CustomPaint(size: const Size(64, 36), painter: _Car(color)),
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
