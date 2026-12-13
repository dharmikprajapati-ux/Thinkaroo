import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'progress_ring.dart';

import 'fluency.dart';
import 'progress.dart';

class SprintPage extends StatefulWidget {
  const SprintPage(this.progress, this.save, {super.key});
  final Progress progress;
  final VoidCallback save;
  @override
  State<SprintPage> createState() => _SprintPageState();
}

class _SprintPageState extends State<SprintPage> with WidgetsBindingObserver {
  Progress get p => widget.progress;
  Sprint? game;
  Drill drill = Drill.mixed;
  Timer? timer;
  final watch = Stopwatch();
  bool paused = false,
      waiting = false,
      failed = false,
      newBest = false,
      justUnlocked = false;
  int seconds = 15;
  final scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    timer?.cancel();
    scroll.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed &&
        game != null &&
        !game!.finished &&
        !paused) {
      pause();
    }
  }

  int rounds = 0;
  void start([Sprint? previous]) {
    setState(() {
      final seed = DateTime.now().microsecondsSinceEpoch;
      game = previous == null
          ? Sprint(seed, drill: drill)
          : Sprint.more(seed, previous);
      paused = false;
      waiting = false;
      newBest = false;
      justUnlocked = false;
    });
    next();
  }

  void next() {
    if (scroll.hasClients) scroll.jumpTo(0);
    watch.reset();
    setState(() {
      waiting = false;
      seconds = 15;
    });
    if (!paused) run();
  }

  void run() {
    watch.start();
    timer = Timer.periodic(const Duration(milliseconds: 100), (_) {
      final left = Sprint.limit.inSeconds - watch.elapsed.inSeconds;
      if (left <= 0) {
        pick(null);
      } else if (left != seconds) {
        setState(() => seconds = left);
      }
    });
  }

  void pause() {
    watch.stop();
    timer?.cancel();
    setState(() => paused = true);
  }

  void store() {
    try {
      widget.save();
      failed = false;
    } catch (_) {
      failed = true;
    }
  }

  void pick(int? answer) {
    final g = game!;
    if (g.finished || waiting || paused) return;
    timer?.cancel();
    watch.stop();
    g.pick(answer, watch.elapsed);
    if (g.finished) {
      rounds++;
      final locked = !p.unlocked;
      if (g.won) p.sprintWins++;
      p.stars += g.stars;
      final best = p.bestFast[drill] ?? 0;
      newBest = g.won && g.fast > best;
      if (newBest) p.bestFast[drill] = g.fast;
      justUnlocked = locked && p.unlocked;
      store();
      if (scroll.hasClients) scroll.jumpTo(0);
    } else {
      waiting = true;
      timer = Timer(const Duration(milliseconds: 400), next);
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final g = game;
    final still = p.still || MediaQuery.disableAnimationsOf(context);
    return Scaffold(
      backgroundColor: const Color(0xffeef3ff),
      appBar: AppBar(
        backgroundColor: const Color(0xffeef3ff),
        title: const Text(
          'Star Sprint',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
        actions: [
          if (g != null)
            ProgressRing(
              g.responses.length,
              g.items.length,
              unit: 'sprint turns finished',
              color: const Color(0xff5946aa),
            ),
          if (g != null && !g.finished && !paused)
            IconButton(
              tooltip: 'Pause',
              onPressed: pause,
              icon: const Icon(Icons.pause_circle_rounded),
            ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: SingleChildScrollView(
              controller: scroll,
              padding: const EdgeInsets.all(18),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (failed)
                      FilledButton(
                        onPressed: () => setState(store),
                        child: const Text('Retry saving'),
                      )
                    else if (g == null)
                      ...intro(still)
                    else if (g.finished)
                      ...results(g, still)
                    else if (paused) ...[
                      title('Take a breath'),
                      FilledButton(
                        onPressed: () {
                          setState(() => paused = false);
                          if (waiting) {
                            next();
                          } else {
                            run();
                          }
                        },
                        child: const Text('Resume'),
                      ),
                    ] else ...[
                      title(
                        'Question ${g.responses.length + 1} of ${g.items.length}',
                      ),
                      LinearProgressIndicator(
                        value: seconds / 15,
                        minHeight: 10,
                        borderRadius: BorderRadius.circular(12),
                        color: seconds <= 5
                            ? const Color(0xffbc6000)
                            : const Color(0xff6554ba),
                      ),
                      caption('$seconds seconds'),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            waiting ? 'Next up…' : g.current.prompt,
                            style: const TextStyle(
                              fontSize: 54,
                              fontWeight: FontWeight.w900,
                              color: Color(0xff193951),
                            ),
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          for (final n in g.current.choices)
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.all(4),
                                child: FilledButton(
                                  style: FilledButton.styleFrom(
                                    minimumSize: const Size(0, 76),
                                    padding: EdgeInsets.zero,
                                    backgroundColor: const Color(0xff5946aa),
                                  ),
                                  onPressed: waiting ? null : () => pick(n),
                                  child: Text(
                                    '$n',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 28,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      caption('Tap the number that fits the box.'),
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

  Widget title(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Text(
      text,
      textAlign: TextAlign.center,
      style: const TextStyle(
        color: Color(0xff193951),
        fontSize: 24,
        fontWeight: FontWeight.w900,
      ),
    ),
  );
  Widget caption(String text) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 10),
    child: Text(
      text,
      textAlign: TextAlign.center,
      style: const TextStyle(fontSize: 17, height: 1.35),
    ),
  );
  List<Widget> intro(bool still) => [
    Cheer(mascot: p.mascot, still: still),
    title('Collect stars, ${p.driver}!'),
    caption('10 questions • 15 seconds each\n8 correct wins a quiz.'),
    caption(
      'Get 1 star for each correct answer. Earn 1 more if you solve it in 5 seconds.',
    ),
    Wrap(
      alignment: WrapAlignment.center,
      spacing: 6,
      children: [
        for (final d in Drill.values)
          ChoiceChip(
            label: Text(switch (d) {
              Drill.mixed => 'Mixed',
              Drill.plus => 'Add',
              Drill.minus => 'Subtract',
            }),
            selected: drill == d,
            onSelected: (_) => setState(() => drill = d),
          ),
      ],
    ),
    caption('${p.stars} stars • ${p.rallyStatus}'),
    if (p.bestFast[drill] case final best?)
      caption('Best winning round: $best quick answers'),
    FilledButton.icon(
      onPressed: start,
      icon: const Icon(Icons.bolt_rounded),
      label: const Text('Start timed quiz'),
    ),
    TextButton(
      onPressed: () => Navigator.pop(context, false),
      child: const Text('Try an untimed quiz'),
    ),
  ];
  List<Widget> results(Sprint g, bool still) => [
    Cheer(mascot: p.mascot, still: still, win: g.won),
    title(
      justUnlocked
          ? 'Race unlocked!'
          : g.won
          ? 'Quiz won, ${p.driver}!'
          : 'Nice practice, ${p.driver}!',
    ),
    caption(
      '${g.correct}/${g.items.length} correct • ${g.fast} quick\n+${g.stars} stars • ${p.stars} saved',
    ),
    if (newBest) title('New speed record!'),
    caption(
      g.correct < g.items.length
          ? 'Review your missed facts below.'
          : 'You solved every one!',
    ),
    caption(p.rallyStatus),
    title(rounds.isEven ? 'Time for a stretch?' : 'Ready to keep going?'),
    FilledButton.icon(
      onPressed: () => start(g),
      icon: const Icon(Icons.play_arrow),
      label: const Text('Play 5 more'),
    ),
    const Text('Extra practice earns stars only.', textAlign: TextAlign.center),
    TextButton(
      onPressed: () => Navigator.pop(context, false),
      child: const Text('Done for now'),
    ),
    if (p.unlocked)
      FilledButton.icon(
        onPressed: () => Navigator.pop(context, true),
        icon: const Icon(Icons.sports_score),
        label: const Text('Go to race'),
      ),
    OutlinedButton(
      onPressed: () => setState(() => game = null),
      child: const Text('Practice another set'),
    ),
    for (final (i, r) in g.responses.indexed)
      ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Icon(
          g.starsAt(i) > 0 ? Icons.star_rounded : Icons.refresh,
          color: g.starsAt(i) > 0
              ? const Color(0xffdb8a00)
              : const Color(0xff6554ba),
        ),
        title: Text(g.items[i].worked),
        subtitle: Text(
          r.value == null
              ? 'Time ran out'
              : 'You chose ${r.value} • ${(r.elapsed.inMilliseconds / 1000).toStringAsFixed(1)} s',
        ),
        trailing: Text('+${g.starsAt(i)} ★'),
      ),
  ];
}

class Cheer extends StatelessWidget {
  const Cheer({
    super.key,
    required this.still,
    this.win = true,
    this.mascot = '',
  });
  final String mascot;
  final bool still, win;
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: still ? 1 : 0, end: 1),
    duration: still ? Duration.zero : const Duration(milliseconds: 850),
    builder: (_, t, child) => SizedBox(
      height: 105,
      child: Stack(
        alignment: Alignment.center,
        children: [
          for (int i = 0; i < 14; i++)
            Transform.translate(
              offset: Offset(
                cos(i * pi / 7) * 92 * t,
                sin(i * pi / 7) * 40 * t,
              ),
              child: Transform.rotate(
                angle: i + t * 3,
                child: Container(
                  width: 6,
                  height: i.isEven ? 11 : 6,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(3),
                    color: const [
                      Color(0xff4fbea3),
                      Color(0xffffa53b),
                      Color(0xff9683fc),
                    ][i % 3],
                  ),
                ),
              ),
            ),
          Transform.scale(scale: .8 + .2 * t + .2 * sin(t * pi), child: child),
        ],
      ),
    ),
    child: mascot.isNotEmpty
        ? Stack(
            clipBehavior: Clip.none,
            children: [
              Text(mascot, style: const TextStyle(fontSize: 62, height: 1.2)),
              Positioned(
                bottom: 0,
                right: -12,
                child: Icon(
                  win ? Icons.emoji_events_rounded : Icons.auto_awesome_rounded,
                  size: 32,
                  color: const Color(0xffffad28),
                ),
              ),
            ],
          )
        : Icon(
            win ? Icons.emoji_events_rounded : Icons.auto_awesome_rounded,
            size: 76,
            color: const Color(0xffffad28),
          ),
  );
}
