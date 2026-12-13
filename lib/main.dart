import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'progress_ring.dart';

import 'learning.dart';

import 'package:path_provider/path_provider.dart';

import 'progress.dart';
import 'race.dart';
import 'coach_page.dart';
import 'sprint_page.dart';
import 'subtraction_page.dart';
import 'fluency.dart';
import 'chapter_page.dart';
import 'chapter.dart';
import 'course.dart';
import 'course_page.dart';
import 'garden_page.dart';
import 'scenery.dart';
import 'family.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  ProgressStore? store;
  try {
    final dir = await getApplicationSupportDirectory();
    store = ProgressStore('${dir.path}/learning.sqlite');
    runApp(Thinkaroo(store: store, initial: store.load()));
  } catch (_) {
    store?.close();
    runApp(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: FilledButton(
              onPressed: main,
              child: const Text('Could not open progress. Retry'),
            ),
          ),
        ),
      ),
    );
  }
}

const ink = Color(0xff193951);
const teal = Color(0xff007568);

class Thinkaroo extends StatelessWidget {
  const Thinkaroo({super.key, this.store, this.initial});
  final ProgressStore? store;
  final Progress? initial;
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: teal, primary: teal),
      scaffoldBackgroundColor: const Color(0xffeff6fa),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 50),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(17),
          ),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(44, 48),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        filled: true,
        fillColor: Color(0xffedf5f8),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(14)),
          borderSide: BorderSide.none,
        ),
      ),
    ),
    home: Lesson(store, initial),
  );
}

class Lesson extends StatefulWidget {
  const Lesson(this.store, this.initial, {super.key});
  final ProgressStore? store;
  final Progress? initial;
  @override
  State<Lesson> createState() => _LessonState();
}

class _LessonState extends State<Lesson> {
  late Progress progress = widget.initial ?? Progress();
  Mode get mode => progress.mode;
  Session get session => progress.sessions[mode]!;
  int get index => progress.positions[mode]!;
  bool get quiz => mode == Mode.quiz;
  int? get selection => progress.selection;
  int get removed => quiz ? 0 : progress.removed;
  bool failed = false;
  bool home = true, playHub = false;
  final name = TextEditingController();
  void enter(Mode selected) {
    save(() {
      home = false;
      progress.mode = selected;
    });
  }

  void welcome(String value) {
    FocusScope.of(context).unfocus();
    save(() {
      progress.driver = value.trim().isEmpty ? 'Pip' : value.trim();
      progress.welcomed = true;
    });
    name.clear();
  }

  FollowUp? check;
  Timer? timer;

  @override
  void initState() {
    super.initState();
    refreshCheck();
    if (progress.music && !progress.muted) syncMusic();
  }

  List<Session> recent = [];
  FocusSkill? suggested;
  void refreshCheck() {
    timer?.cancel();
    try {
      check = widget.store?.pending();
      recent =
          widget.store?.recent().map((r) => r.session).toList() ?? [session];
      suggested = recommend(recent);
      final waits = [
        if (progress.plans.lastOrNull?.due case final DateTime d)
          d.difference(widget.store?.now() ?? DateTime.now()),
        if (check != null) check!.due.difference(widget.store!.now()),
        for (final f in progress.sets)
          if (f.completed != null && f.checked == null)
            DateTime.fromMillisecondsSinceEpoch(f.completed!)
                .add(const Duration(hours: 48))
                .difference(DateTime.now()),
      ].where((d) => d > Duration.zero).toList()..sort();
      if (waits.isNotEmpty) {
        timer = Timer(waits.first, () => setState(refreshCheck));
      }
    } catch (_) {
      failed = true;
    }
  }

  @override
  void dispose() {
    timer?.cancel();
    name.dispose();
    super.dispose();
  }

  Widget checkCard(FollowUp task) {
    final db = widget.store!;
    if (!task.ready(db.now())) {
      final dates = MaterialLocalizations.of(context);
      return Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Text(
          'Independent check opens ${dates.formatMediumDate(task.due)} at ${dates.formatTimeOfDay(TimeOfDay.fromDateTime(task.due))}',
          textAlign: TextAlign.center,
        ),
      );
    }
    return OutlinedButton.icon(
      icon: const Icon(Icons.timer_outlined),
      label: const Text('Try one on your own'),
      onPressed: () => showCheck(task),
    );
  }

  Future<void> showCheck(FollowUp task) async {
    final db = widget.store!;

    final s = task.story;
    final answer = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        scrollable: true,
        title: const Text('One try • No hints'),
        content: Text(s.text, style: const TextStyle(fontSize: 22)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Later'),
          ),
          for (final v in s.choices)
            FilledButton(
              onPressed: () => Navigator.pop(ctx, v),
              child: Text('$v'),
            ),
        ],
      ),
    );
    if (!mounted || answer == null) return;
    try {
      db.completeCheck(task, answer);
    } catch (_) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Check not saved. Please try again.')),
      );
      setState(refreshCheck);
      return;
    }
    setState(refreshCheck);
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          answer == s.answer ? 'You got it!' : 'Let’s look together.',
        ),
        content: Text(s.worked),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  void save(VoidCallback change) {
    final retry = failed;
    final before = session;
    final wasSubmitted = before.submitted;
    change();
    try {
      widget.store?.save(progress);
      failed = false;
      if (retry || (!wasSubmitted && before.submitted) || before != session) {
        refreshCheck();
      }
    } catch (_) {
      failed = true;
    }
    setState(() {});
  }

  void go(int position) {
    if (widget.store != null) {
      device.invokeMethod<void>('speak', '').catchError((_) {});
    }
    save(() => progress.go(position));
  }

  Future<void> audio(String method, Object arg) async {
    try {
      await device.invokeMethod<void>(method, arg);
    } catch (_) {
      if (mounted) notifyUser(context, 'Audio unavailable on this device.');
    }
  }

  void syncMusic() {
    audio('music', progress.music && !progress.muted ? progress.musicLevel : 0);
  }

  Future<void> parents() async {
    await audio('speak', '');
    if (!mounted) return;
    await openFamily(context, widget.store!);
    if (!mounted) return;
    try {
      progress = widget.store!.load();
      if (progress.needsWelcome) home = true;
      setState(refreshCheck);
      syncMusic();
    } catch (_) {
      notifyUser(context, 'Unable to reload progress.');
    }
  }

  void settings() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: StatefulBuilder(
          builder: (ctx, rebuild) {
            void change(VoidCallback action) {
              save(action);
              rebuild(() {});
            }

            return SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Sound & motion',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: ink,
                    ),
                  ),
                  SwitchListTile(
                    secondary: const Icon(Icons.volume_off_rounded),
                    title: const Text('Mute all sounds'),
                    value: progress.muted,
                    onChanged: (v) {
                      change(() => progress.muted = v);
                      if (v) audio('speak', '');
                      syncMusic();
                    },
                  ),
                  SwitchListTile(
                    secondary: const Icon(Icons.music_note_rounded),
                    title: const Text('Soft music'),
                    subtitle: const Text('Still Pond  •  Gentle keys'),
                    value: progress.music && !progress.muted,
                    onChanged: progress.muted
                        ? null
                        : (v) {
                            change(() => progress.music = v);
                            syncMusic();
                          },
                  ),
                  if (progress.music && !progress.muted)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Row(
                        children: [
                          const Icon(Icons.volume_down_rounded),
                          Expanded(
                            child: Slider(
                              value: progress.musicLevel.toDouble(),
                              min: 1,
                              max: 100,
                              divisions: 99,
                              label: '${progress.musicLevel}%',
                              semanticFormatterCallback: (v) =>
                                  'Music volume ${v.round()} percent',
                              onChanged: (v) {
                                rebuild(() => progress.musicLevel = v.round());
                                syncMusic();
                              },
                              onChangeEnd: (_) => save(() {}),
                            ),
                          ),
                          Text('${progress.musicLevel}%'),
                        ],
                      ),
                    ),
                  SwitchListTile(
                    secondary: const Icon(Icons.motion_photos_off_outlined),
                    title: const Text('Reduce motion'),
                    value: progress.still,
                    onChanged: (v) => change(() => progress.still = v),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Done'),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget avatar(String emoji) => emoji.isEmpty
      ? const FittedBox(
          child: CustomPaint(size: Size(64, 52), painter: _Pip()),
        )
      : FittedBox(child: Text(emoji, style: const TextStyle(fontSize: 44)));

  Future<void> chooseMascot() async {
    const friends = {
      '': 'Pip',
      '🦊': 'Fox',
      '🐼': 'Panda',
      '🐯': 'Tiger',
      '🐸': 'Frog',
      '🐶': 'Puppy',
      '🐱': 'Kitten',
      '🦄': 'Unicorn',
      '🐲': 'Dragon',
      '🦖': 'Dinosaur',
      '🐨': 'Koala',
      '🐰': 'Bunny',
      '🦁': 'Lion',
      '🐵': 'Monkey',
      '🐧': 'Penguin',
      '🐙': 'Octopus',
      '🐬': 'Dolphin',
      '🦉': 'Owl',
      '🤖': 'Robot',
      '🚀': 'Rocket',
    };
    final choice = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      constraints: BoxConstraints(
        maxWidth: 480,
        maxHeight: MediaQuery.sizeOf(context).height * .85,
      ),
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
          child: Column(
            children: [
              const Text(
                'Choose your mascot',
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.w900,
                  color: ink,
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final entry in friends.entries)
                    Semantics(
                      selected: progress.mascot == entry.key,
                      child: IconButton(
                        tooltip: entry.value,
                        style: IconButton.styleFrom(
                          backgroundColor: progress.mascot == entry.key
                              ? const Color(0xffb5f5de)
                              : const Color(0xffeef3ff),
                          side: progress.mascot == entry.key
                              ? const BorderSide(
                                  color: Color(0xff007566),
                                  width: 3,
                                )
                              : null,
                        ),
                        onPressed: () => Navigator.pop(ctx, entry.key),
                        icon: SizedBox.square(
                          dimension: 40,
                          child: ExcludeSemantics(child: avatar(entry.key)),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    if (mounted && choice != null && choice != progress.mascot) {
      save(() => progress.mascot = choice);
    }
  }

  Widget header(bool small) => Row(
    children: [
      AnimatedRotation(
        turns: !quiz && session.attempts[index].correct ? .035 : 0,
        duration: still ? Duration.zero : const Duration(milliseconds: 330),
        child: IconButton(
          tooltip: 'Choose mascot',
          onPressed: chooseMascot,
          padding: EdgeInsets.zero,
          icon: SizedBox(
            width: small ? 44 : 66,
            height: small ? 44 : 58,
            child: avatar(progress.mascot),
          ),
        ),
      ),
      const SizedBox(width: 4),
      Expanded(
        child: Align(
          alignment: Alignment.centerLeft,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              'Thinkaroo',
              style: TextStyle(
                fontSize: small ? 25 : 32,
                letterSpacing: -1.1,
                fontWeight: FontWeight.w900,
                color: ink,
              ),
            ),
          ),
        ),
      ),
      if (widget.store != null)
        TextButton.icon(
          onPressed: parents,
          icon: const Icon(Icons.lock_outline_rounded, size: 18),
          label: const Text('Parents'),
          style: TextButton.styleFrom(
            foregroundColor: ink,
            minimumSize: const Size(44, 48),
            padding: const EdgeInsets.symmetric(horizontal: 8),
          ),
        ),
      IconButton(
        tooltip: 'Sound & motion',
        onPressed: settings,
        icon: Icon(
          progress.muted ? Icons.volume_off_rounded : Icons.tune_rounded,
          color: ink,
        ),
      ),
    ],
  );

  bool get still => progress.still || MediaQuery.disableAnimationsOf(context);

  Future<void> visitGarden() async {
    await Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => GardenPage(
          progress,
          () {
            widget.store?.save(progress);
          },
          speak: widget.store == null || progress.muted
              ? null
              : (text) => audio('speak', text),
        ),
      ),
    );
    if (!mounted) return;
    if (widget.store != null) audio('speak', '');
    setState(() {});
  }

  Widget coachTile() {
    final db = widget.store!;
    final plan = progress.plans.last;
    final waiting = plan.waiting(db.now());
    return Card(
      color: const Color(0xffffedb7),
      margin: const EdgeInsets.only(bottom: 14),
      child: ListTile(
        leading: const Icon(Icons.school_rounded, color: Color(0xff164561)),
        title: Text(
          'Quiz Coach • ${plan.skill.title}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          waiting
              ? 'Next check • ${coachDate(context, plan.due!)} at ${TimeOfDay.fromDateTime(plan.due!).format(context)}'
              : plan.due != null
              ? 'Try four new questions'
              : plan.guided
              ? 'Practice together'
              : 'Try four on your own',
        ),
        trailing: Icon(waiting ? Icons.schedule : Icons.arrow_forward),
        onTap: waiting
            ? null
            : () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute<void>(builder: (_) => CoachPage(db)),
                );
                if (mounted) {
                  progress = db.load();
                  setState(refreshCheck);
                }
              },
      ),
    );
  }

  Future<void> library([
    int? unit,
    int? lesson,
    FocusSet? practice,
    bool quiz = false,
  ]) async {
    if (quiz && unit != null) {
      final r = progress.course[unit - 1];
      if (!r.active && !r.finished) {
        save(() => r.startRound(unit));
      }
    }
    await Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => CoursePage(
          progress,
          () {
            widget.store?.save(progress);
          },
          resume: unit,
          lesson: lesson,
          practice: practice,
          quiz: quiz,
          speak: widget.store == null || progress.muted
              ? null
              : (text) => audio("speak", text),
        ),
      ),
    );
    if (widget.store != null && mounted) audio("speak", "");
    if (mounted) setState(refreshCheck);
  }

  Widget dashboard(bool small) {
    final p = progress;
    final intro = p.needsWelcome;
    final paths = [p.addition, p.chapter];
    final draft = paths
        .where((c) => !c.submitted && c.answers.isNotEmpty)
        .firstOrNull;
    final active = [mode, ...Mode.values.where((m) => m != mode)].where((m) {
      final saved = p.sessions[m]!;
      return !saved.submitted &&
          (saved.assignment != null ||
              saved.focus != null ||
              saved.attempts.any((a) => a.last != null) ||
              p.positions[m] != 0 ||
              (m == Mode.practice && (p.selection != null || p.removed > 0)));
    }).firstOrNull;
    final due =
        check != null &&
        widget.store != null &&
        check!.ready(widget.store!.now());
    final path = paths
        .where((c) => c.completed.length < c.lessons.length)
        .firstOrNull;
    final next = path?.lessons
        .where((g) => !path.completed.contains(g))
        .firstOrNull;
    final drafts = p.course.where((r) => r.active).toList()
      ..sort((a, b) => b.touched.compareTo(a.touched));
    final courseDraft = drafts.isEmpty ? -1 : p.course.indexOf(drafts.first);
    final lessonDraft = p.lessonDraft;
    final pending = p.pendingSet;
    final dueSkill = p.sets.where((s) => s.due(DateTime.now())).firstOrNull;
    final offer = p.suggestion;
    final latest = p.reports.firstOrNull;
    bool recommending = false;
    String cta = 'Let’s go';
    final chapterIndex = p.course.indexWhere(
      (r) => r.done.length < 5 || r.scores.isEmpty,
    );
    String task;
    VoidCallback launch;
    if (active != null) {
      task = p.sessions[active]!.assignment != null
          ? 'My assignment'
          : active == Mode.quiz
          ? 'Finish your quiz'
          : 'Continue practice';
      launch = () => enter(active);
    } else if (courseDraft >= 0) {
      task = 'Resume ${units[courseDraft]}';
      launch = () => library(courseDraft + 1);
    } else if (lessonDraft != null) {
      task = 'Continue ${taskFor(lessonDraft[0], lessonDraft[1], 0).topic}';
      launch = () => library(lessonDraft[0], lessonDraft[1]);
    } else if (draft != null) {
      task = 'Resume ${draft.addition ? 'addition' : 'Pond pals'} quiz';
      launch = () => chapter(draft, test: true);
    } else if (p.queued != null && p.canStart) {
      task = 'My assignment';
      launch = () => save(() {
        p.startAssignment();
        home = false;
      });
    } else if (pending != null || dueSkill != null) {
      final f = pending ?? dueSkill!;
      task =
          '${f.completed != null
              ? "One on your own"
              : f.assigned
              ? "My assignment"
              : "Keep practicing"} • ${f.title}';
      launch = () => library(f.unit, null, f);
    } else if (due) {
      task = 'Try one on your own';
      launch = () => showCheck(check!);
    } else if (offer != null) {
      recommending = true;
      task = offer.focus!.title;
      cta = 'Practice 3';
      launch = () => library(offer.unit, null, offer.focus);
    } else if (chapterIndex >= 0) {
      final u = chapterIndex + 1;
      final j = List.generate(
        5,
        (i) => i,
      ).where((i) => !p.course[chapterIndex].done.contains(i)).firstOrNull;
      task = j == null
          ? 'Quiz • ${units[chapterIndex]}'
          : u == 1 && j == 0
          ? 'Help the frogs hop on'
          : taskFor(u, j, 0).topic;
      launch = () => library(u, j, null, j == null);
    } else if (path != null && next != null) {
      task = next.title;
      launch = () => chapter(path, goal: next);
    } else {
      task = 'Mixed practice';
      launch = () => enter(Mode.practice);
    }
    return Scaffold(
      bottomNavigationBar: intro
          ? null
          : NavigationBar(
              selectedIndex: playHub ? 2 : 0,
              backgroundColor: Colors.white,
              indicatorColor: const Color(0xffc9f4e8),
              onDestinationSelected: (i) {
                if (i == 1) {
                  library();
                } else {
                  setState(() => playHub = i == 2);
                }
              },
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.wb_sunny_rounded),
                  label: 'Today',
                ),
                NavigationDestination(
                  icon: Icon(Icons.map_rounded),
                  label: 'Chapters',
                ),
                NavigationDestination(
                  icon: Icon(Icons.sports_esports_rounded),
                  label: 'Play',
                ),
              ],
            ),
      body: CustomPaint(
        painter: const Landscape(),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: intro ? 510 : 780),
              child: SingleChildScrollView(
                padding: EdgeInsets.all(small ? 14 : 26),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    header(small),
                    const SizedBox(height: 18),
                    if (failed)
                      FilledButton(
                        onPressed: () => save(() {}),
                        child: const Text('Progress not saved. Retry'),
                      )
                    else if (intro) ...[
                      Material(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(32),
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          children: [
                            SizedBox(
                              height: 150,
                              width: double.infinity,
                              child: ClipRect(
                                child: CustomPaint(
                                  painter: const Landscape(pond: true),
                                  child: Center(
                                    child: IconButton(
                                      tooltip: 'Pick a buddy',
                                      onPressed: chooseMascot,
                                      icon: SizedBox.square(
                                        dimension: 98,
                                        child: avatar(p.mascot),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(22, 16, 22, 0),
                              child: FilledButton.icon(
                                onPressed: () {
                                  welcome(name.text);
                                  if (!failed) library(1, 0);
                                },
                                icon: const Icon(Icons.play_arrow_rounded),
                                label: const Text('Play with Pip'),
                              ),
                            ),
                            TextButton.icon(
                              onPressed: chooseMascot,
                              icon: const Icon(Icons.pets_rounded),
                              label: const Text('Choose your math buddy'),
                            ),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(22, 4, 22, 14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  const Text(
                                    'Your nickname (optional)',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 26,
                                      fontWeight: FontWeight.w900,
                                      color: ink,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  TextField(
                                    controller: name,
                                    maxLength: 10,
                                    autocorrect: false,
                                    enableSuggestions: false,
                                    textCapitalization:
                                        TextCapitalization.words,
                                    decoration: const InputDecoration(
                                      labelText: 'First name or nickname',
                                      helperText: 'Saved only on this device.',
                                      prefixIcon: Icon(Icons.face_rounded),
                                    ),
                                    onSubmitted: welcome,
                                  ),
                                  const SizedBox(height: 12),
                                  FilledButton.icon(
                                    onPressed: () => welcome(name.text),
                                    icon: const Icon(Icons.play_arrow_rounded),
                                    label: const Text('Let’s play'),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ] else if (playHub) ...[
                      const Text(
                        'Choose a game',
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                          color: ink,
                        ),
                      ),
                      const SizedBox(height: 14),
                      modes(),
                      const SizedBox(height: 12),
                      SubtractionTile(
                        p,
                        () => widget.store?.save(p),
                        speak: widget.store == null || p.muted
                            ? null
                            : (text) => audio('speak', text),
                      ),
                      GardenTile(p.garden, still: still, open: visitGarden),
                      const SizedBox(height: 12),
                      FilledButton.icon(
                        onPressed: sprint,
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xff5946aa),
                        ),
                        icon: const Icon(
                          Icons.bolt_rounded,
                          color: Color(0xffffd066),
                        ),
                        label: const Text('Star Sprint'),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        p.rallyStatus,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: ink,
                          fontWeight: FontWeight.w800,
                        ),
                      ),

                      const SizedBox(height: 16),
                      const Text(
                        'Extra story practice',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 18,
                          color: ink,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 720),
                        child: LayoutBuilder(
                          builder: (context, space) {
                            final stacked =
                                space.maxWidth < 320 ||
                                MediaQuery.textScalerOf(context).scale(14) > 19;
                            return Wrap(
                              spacing: 10,
                              runSpacing: 8,
                              children: [
                                for (final path in [
                                  progress.addition,
                                  progress.chapter,
                                ])
                                  SizedBox(
                                    width: stacked
                                        ? space.maxWidth
                                        : (space.maxWidth - 10) / 2,
                                    child: topicCard(path),
                                  ),
                              ],
                            );
                          },
                        ),
                      ),
                    ] else ...[
                      if (widget.store != null &&
                          p.plans.isNotEmpty &&
                          !p.plans.last.done)
                        coachTile(),
                      Container(
                        padding: EdgeInsets.all(small ? 18 : 28),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(30),
                          gradient: const LinearGradient(
                            colors: [Color(0xff143955), Color(0xff006e66)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    'Hi, ${p.driver}!',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w900,
                                      fontSize: small ? 27 : 34,
                                    ),
                                  ),
                                ),
                                CircleAvatar(
                                  backgroundColor: const Color(0xffe0fff4),
                                  radius: 27,
                                  child: Padding(
                                    padding: const EdgeInsets.all(4),
                                    child: avatar(p.mascot),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              recommending ? 'FROM YOUR LAST QUIZ' : 'UP NEXT',
                              style: const TextStyle(
                                color: Color(0xffa5f5db),
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.4,
                                fontSize: 13,
                              ),
                            ),
                            Text(
                              task,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 14),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(18),
                              child: SizedBox(
                                height: small ? 116 : 174,
                                child: CustomPaint(
                                  painter: const Landscape(pond: true),
                                  child: Center(
                                    child: Text(
                                      recommending
                                          ? offer!.unit == 1 &&
                                                    offer.targets.first == 2
                                                ? '🐦   🐦   🐦'
                                                : badges[offer.unit - 1]
                                          : task.contains('frogs')
                                          ? '🐸   🐸'
                                          : p.mascot.isEmpty
                                          ? '🌟'
                                          : p.mascot,
                                      style: TextStyle(
                                        fontSize: small ? 32 : 46,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            FilledButton.icon(
                              onPressed: launch,
                              style: FilledButton.styleFrom(
                                backgroundColor: const Color(0xffffd36c),
                                foregroundColor: ink,
                                minimumSize: const Size(0, 56),
                              ),
                              icon: const Icon(Icons.play_arrow_rounded),
                              label: Text(
                                cta,
                                style: const TextStyle(
                                  fontSize: 19,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                            if (recommending)
                              TextButton(
                                onPressed: () =>
                                    save(() => offer!.dismissed = true),
                                child: const Text(
                                  'Choose something else',
                                  style: TextStyle(color: Colors.white),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      if (latest != null)
                        Material(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          child: ListTile(
                            leading: const Icon(
                              Icons.auto_stories_rounded,
                              color: teal,
                            ),
                            title: Text(
                              p.course[latest.unit - 1].active
                                  ? 'Resume quiz'
                                  : 'Last quiz • ${latest.score} right out of 10',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                color: ink,
                              ),
                            ),
                            subtitle: Text(units[latest.unit - 1]),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () => library(latest.unit, null, null, true),
                          ),
                        ),
                      const SizedBox(height: 10),
                      OutlinedButton.icon(
                        onPressed: () => library(),
                        icon: const Icon(Icons.map_rounded),
                        label: const Text('Explore 13 chapters'),
                      ),
                      if (p.subtraction.answers.isNotEmpty &&
                          !p.subtraction.finished)
                        SubtractionTile(
                          p,
                          () => widget.store?.save(p),
                          speak: widget.store == null || p.muted
                              ? null
                              : (text) => audio('speak', text),
                        ),
                      if (p.garden.active)
                        GardenTile(p.garden, still: still, open: visitGarden),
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

  Widget topicCard(ChapterProgress path) {
    final last = path.history.lastOrNull;
    final accent = path.addition ? teal : const Color(0xff5946aa);
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => chapter(path),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  path.label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: accent,
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ProgressRing(
                    path.completed.length,
                    path.lessons.length,
                    unit: 'lessons finished',
                    color: accent,
                  ),
                  const SizedBox(width: 4),
                  Flexible(
                    child: DefaultTextStyle(
                      style: const TextStyle(
                        fontSize: 13,
                        height: 1.4,
                        fontWeight: FontWeight.w600,
                        color: ink,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${path.completed.length}/${path.lessons.length} lessons',
                          ),
                          if (last != null)
                            Text('Last quiz ${last.finalScore}/${path.length}'),
                          if (!path.submitted && path.answers.isNotEmpty)
                            Text(
                              '${path.answers.length}/${path.length} answered',
                            )
                          else if (last == null)
                            const Text('Quiz ready'),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> chapter(
    ChapterProgress path, {
    LessonGoal? goal,
    bool test = false,
  }) async {
    void read(String text) {
      audio('speak', text);
    }

    if (widget.store != null) read('');
    await Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => ChapterPage(
          progress: path,
          initialGoal: goal,
          initialQuiz: test,
          save: () {
            widget.store?.save(progress);
          },
          speak: progress.muted ? null : read,
        ),
      ),
    );
    if (!mounted) return;
    if (widget.store != null) read('');
    setState(() {});
  }

  Future<void> sprint() async {
    if (widget.store != null) audio('speak', '');
    final openRace = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => SprintPage(progress, () {
          widget.store?.save(progress);
        }),
      ),
    );
    if (!mounted) return;
    setState(() {});
    if (openRace == true && progress.unlocked) race();
    if (openRace == false) enter(Mode.quiz);
  }

  Future<void> race() async {
    if (widget.store != null) audio('speak', '');
    if (!progress.unlocked) {
      final start = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          scrollable: true,
          title: const Text('Unlock Math Rally'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < 3; i++)
                    Icon(
                      Icons.emoji_events_rounded,
                      size: 48,
                      color: i < progress.victories
                          ? const Color(0xffffad28)
                          : const Color(0xffb7c8d5),
                    ),
                ],
              ),
              Text(
                '${progress.victories} of 3 quiz wins',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              const Text(
                'Get 80% or more on three quizzes. Try Star Sprint, a chapter quiz or the regular quiz. Your wins stay saved.',
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Later'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Try Star Sprint'),
            ),
          ],
        ),
      );
      if (mounted && start == true) await sprint();
      return;
    }
    final pauseMusic = progress.music && !progress.muted;
    if (pauseMusic) audio('music', 0);
    try {
      await Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) => RacePage(
            garage: progress.garage,
            save: () => widget.store?.save(progress),
            muted: progress.muted,
            still: progress.still,
            driver: progress.driver,
            mascot: progress.mascot,
          ),
        ),
      );
    } finally {
      if (mounted && pauseMusic) syncMusic();
    }
  }

  Widget modes() => Container(
    padding: const EdgeInsets.all(5),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: const Color(0xffdae8ef)),
      borderRadius: BorderRadius.circular(24),
    ),
    child: Row(
      children: [
        for (final m in Mode.values)
          Expanded(
            child: nav(
              m == Mode.quiz ? 'Quiz' : 'Practice',
              m == Mode.quiz
                  ? Icons.fact_check_rounded
                  : Icons.auto_stories_rounded,
              !home && mode == m,
              () {
                if (home) {
                  enter(m);
                  return;
                }
                if (mode == m) return;
                if (widget.store != null) {
                  device.invokeMethod<void>('speak', '').catchError((_) {});
                }
                save(() => progress.mode = m);
              },
            ),
          ),
        Expanded(
          child: nav(
            'Race',
            progress.unlocked
                ? Icons.sports_score_rounded
                : Icons.lock_outline_rounded,
            false,
            race,
          ),
        ),
      ],
    ),
  );
  Widget nav(
    String label,
    IconData icon,
    bool active,
    VoidCallback tap,
  ) => Semantics(
    selected: active,
    child: TextButton(
      onPressed: tap,
      style: TextButton.styleFrom(
        minimumSize: const Size(0, 48),
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(19)),
        backgroundColor: active ? teal : Colors.transparent,
        foregroundColor: active ? Colors.white : ink,
      ),
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 5,
        children: [
          Icon(
            icon,
            size: 21,
            color: active
                ? Colors.white
                : label == 'Race'
                ? const Color(0xffc35417)
                : teal,
          ),
          Text(
            label,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, viewport) {
      final w = viewport.maxWidth;
      final small = w < 600;
      final margin = small ? 14.0 : 32.0;
      if (home) return dashboard(small);
      return Scaffold(
        body: CustomPaint(
          painter: const Landscape(),
          child: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1120),
                child: Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        margin,
                        small ? 2 : 14,
                        margin,
                        small ? 4 : 14,
                      ),
                      child: Row(
                        children: [
                          IconButton(
                            tooltip: 'Home',
                            icon: const Icon(Icons.home_rounded, color: teal),
                            onPressed: () {
                              if (widget.store != null) audio('speak', '');
                              setState(() => home = true);
                            },
                          ),
                          Expanded(child: header(small)),
                        ],
                      ),
                    ),
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, box) => SingleChildScrollView(
                          key: ValueKey((mode, index, session.submitted)),
                          padding: EdgeInsets.symmetric(horizontal: margin),
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minHeight: box.maxHeight,
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                if (failed)
                                  FilledButton(
                                    onPressed: () => save(() {}),
                                    child: const Text(
                                      'Progress not saved. Retry',
                                    ),
                                  )
                                else ...[
                                  if (!small) const SizedBox(height: 8),
                                  ConstrainedBox(
                                    constraints: const BoxConstraints(
                                      maxWidth: 500,
                                    ),
                                    child: modes(),
                                  ),
                                  const SizedBox(height: 12),
                                  if (progress.queued != null)
                                    FilledButton.tonal(
                                      onPressed: () => save(() {
                                        if (progress.canStart) {
                                          progress.startAssignment();
                                        } else {
                                          progress.mode = Mode.practice;
                                        }
                                      }),
                                      child: Text(
                                        progress.canStart
                                            ? 'Start my assignment'
                                            : 'Finish practice to unlock assignment',
                                      ),
                                    ),
                                  if (check != null)
                                    Padding(
                                      padding: const EdgeInsets.only(
                                        bottom: 10,
                                      ),
                                      child: checkCard(check!),
                                    ),
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: small ? 16 : 30,
                                      vertical: small ? 8 : 30,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(
                                        small ? 26 : 36,
                                      ),
                                      boxShadow: const [
                                        BoxShadow(
                                          color: Color(0x13235874),
                                          blurRadius: 28,
                                          offset: Offset(0, 12),
                                        ),
                                        BoxShadow(
                                          color: Color(0xffd4e6ed),
                                          offset: Offset(0, 5),
                                        ),
                                      ],
                                    ),
                                    child: Column(
                                      children: [
                                        if (session.round >= variantsPerFamily)
                                          const Text(
                                            'Review round · Previously seen stories',
                                          ),
                                        if (session.submitted)
                                          ...results()
                                        else
                                          ...question(small),
                                      ],
                                    ),
                                  ),
                                  SizedBox(height: small ? 8 : 18),
                                  SizedBox(height: small ? 12 : 44),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    },
  );

  Widget focusCard(FocusSkill skill) {
    final practice = progress.sessions[Mode.practice]!;
    final inProgress =
        !practice.submitted &&
        (practice.assignment != null ||
            practice.focus != null ||
            practice.attempts.any((a) => a.last != null) ||
            progress.selection != null ||
            progress.removed > 0);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Text(
              skill.title,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: ink,
              ),
            ),
            Text(skill.reason, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(skill.example, textAlign: TextAlign.center),
            const SizedBox(height: 10),
            FilledButton(
              onPressed: () => save(() {
                progress.mode = Mode.practice;
                if (inProgress) return;
                final round = practice.round + (practice.submitted ? 1 : 0);
                final items = targetedRound(
                  addition: skill.addition,
                  round: round,
                  recent: [
                    ...recent,
                    ...progress.sessions.values,
                  ].expand((s) => s.attempts.map((a) => a.story)),
                );
                progress.sessions[Mode.practice] = Session.withItems(
                  Mode.practice,
                  items,
                  round: round,
                  focus: skill,
                );
                progress.go(0);
              }),
              child: Text(
                inProgress
                    ? 'Finish current practice'
                    : 'Start focused practice',
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> question(bool small) {
    final a = session.attempts[index];
    final s = a.story;
    final n = session.attempts.length;
    final last = index == n - 1;
    final selected = quiz ? a.last : selection;

    final move = !quiz && !s.join && !a.complete && removed < s.start
        ? () => save(() => progress.removed++)
        : null;
    final mat = Column(
      children: [
        CountingScene(
          count: s.start,
          picture: s.picture,
          removed: removed,
          still: still,
          move: move,
        ),
        if (!quiz && !s.join && !a.complete)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              children: [
                TextButton.icon(
                  onPressed: move,
                  icon: const Icon(
                    Icons.remove_circle_outline_rounded,
                    size: 20,
                  ),
                  label: const Text('Move one away'),
                ),
                TextButton.icon(
                  onPressed: removed > 0
                      ? () => save(() => progress.removed--)
                      : null,
                  icon: const Icon(Icons.undo_rounded, size: 20),
                  label: const Text('Undo'),
                ),
              ],
            ),
          ),
      ],
    );
    final controls = Column(
      children: [
        if (a.complete) ...[
          Flex(
            direction: small ? Axis.horizontal : Axis.vertical,
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                a.correct ? Icons.stars_rounded : Icons.lightbulb_rounded,
                color: const Color(0xffef9b18),
                size: small ? 38 : 58,
              ),
              Flexible(
                child: message(
                  '${a.correct ? "You got it!" : "Let’s look together."}\n${s.worked}',
                ),
              ),
            ],
          ),
        ] else ...[
          if (a.hinted)
            message(a.prompt)
          else
            const Text(
              'Choose your answer',
              style: TextStyle(
                fontSize: 17,
                color: ink,
                fontWeight: FontWeight.w700,
              ),
            ),
          const SizedBox(height: 14),
          Row(
            children: [
              for (final v in s.choices)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Semantics(
                      selected: v == selected,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(19),
                          boxShadow: [
                            BoxShadow(
                              color: v == selected
                                  ? const Color(0xff166558)
                                  : const Color(0xffc4d9e6),
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            minimumSize: Size(0, small ? 64 : 84),
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            backgroundColor: v == selected
                                ? const Color(0xffd6f6e9)
                                : const Color(0xfff7fbff),
                            foregroundColor: v == selected ? teal : ink,
                            side: BorderSide(
                              color: v == selected
                                  ? teal
                                  : const Color(0xffd2e3ef),
                              width: 2,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(19),
                            ),
                          ),
                          onPressed: () => save(() {
                            if (quiz) {
                              session.answer(index, v);
                            } else {
                              progress.selection = v;
                            }
                          }),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Center(
                                child: Text(
                                  '$v',
                                  style: TextStyle(
                                    fontSize: small ? 31 : 39,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              if (v == selected)
                                const Positioned(
                                  right: 4,
                                  top: 0,
                                  child: Icon(Icons.check_circle, size: 16),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
        SizedBox(height: small ? 8 : 18),
        FilledButton(
          style: FilledButton.styleFrom(
            minimumSize: const Size(double.infinity, 56),
            textStyle: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 19,
            ),
            disabledBackgroundColor: const Color(0xffe2edf3),
            disabledForegroundColor: const Color(0xff536b7a),
          ),
          onPressed: !quiz && !a.complete && selection == null
              ? null
              : () {
                  if (!quiz && !a.complete) {
                    save(() {
                      session.answer(index, selection!);
                      progress.selection = null;
                    });
                  } else if (!last) {
                    go(index + 1);
                  } else {
                    save(() {
                      session.submit();
                      if (widget.store == null &&
                          quiz &&
                          winsQuiz(session.score, n)) {
                        progress.storyWins++;
                      }
                    });
                  }
                },
          child: Text(
            !quiz && !a.complete
                ? 'Check'
                : !last
                ? 'Next'
                : quiz
                ? 'Submit quiz'
                : 'See results',
          ),
        ),
        if (quiz && index > 0)
          TextButton(onPressed: () => go(index - 1), child: const Text('Back')),
      ],
    );
    return [
      if (session.focus != null) const Text('Focused practice'),
      if (session.assignment != null)
        Text('My assignment • ${session.assignment!.label}'),
      Row(
        children: [
          Expanded(
            child: Text(
              'Question ${index + 1} of $n',
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: teal,
              ),
            ),
          ),
          ProgressRing(
            session.attempts
                .where((a) => quiz ? a.last != null : a.complete)
                .length,
            n,
            unit: quiz ? 'questions answered' : 'questions finished',
          ),
          const SizedBox(width: 10),
          IconButton.filledTonal(
            tooltip: 'Read aloud',
            onPressed: progress.muted ? null : () => audio('speak', s.text),
            icon: const Icon(Icons.volume_up_rounded),
          ),
        ],
      ),
      Padding(
        padding: EdgeInsets.only(top: small ? 6 : 16, bottom: small ? 14 : 26),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Text(
            s.text,
            style: TextStyle(
              color: ink,
              fontSize: small ? 22 : 30,
              fontWeight: FontWeight.w700,
              letterSpacing: -.4,
              height: 1.28,
            ),
          ),
        ),
      ),
      if (quiz)
        Wrap(
          alignment: WrapAlignment.center,
          children: [
            for (var i = 0; i < n; i++)
              TextButton(
                onPressed: () => go(i),
                child: Text(
                  'Q${i + 1}  ${session.attempts[i].last ?? "—"}',
                  style: TextStyle(
                    decoration: i == index ? TextDecoration.underline : null,
                  ),
                ),
              ),
          ],
        ),
      LayoutBuilder(
        builder: (_, box) => box.maxWidth >= 820
            ? Row(
                children: [
                  Expanded(flex: 5, child: mat),
                  const SizedBox(width: 36),
                  Expanded(flex: 3, child: controls),
                ],
              )
            : Column(
                children: [
                  mat,
                  SizedBox(height: small ? 10 : 20),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 480),
                    child: controls,
                  ),
                ],
              ),
      ),
    ];
  }

  Widget message(String text) => Semantics(
    liveRegion: true,
    child: Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 21,
          fontWeight: FontWeight.bold,
          color: ink,
        ),
      ),
    ),
  );

  List<Widget> results() => [
    Semantics(
      header: true,
      child: Text(
        quiz ? 'Quiz complete' : 'Practice complete',
        style: const TextStyle(
          fontSize: 24,
          color: ink,
          fontWeight: FontWeight.w900,
        ),
      ),
    ),
    const SizedBox(height: 16),
    Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xffe6f7f2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          if (quiz && winsQuiz(session.score, session.attempts.length)) ...[
            Cheer(still: still, mascot: progress.mascot),
            Text('Quiz won! ${progress.rallyStatus}'),
          ] else
            const Icon(Icons.star_rounded, color: Color(0xfff7af22), size: 38),
          ProgressRing(
            session.attempts.where((a) => a.last != null).length,
            session.attempts.length,
          ),
          message(
            'First try: ${session.firstScore} / ${session.attempts.length}',
          ),
          Text('Final answers correct: ${session.score}'),
        ],
      ),
    ),
    const SizedBox(height: 10),
    for (final a in session.attempts)
      ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
        leading: Text(a.story.picture, style: const TextStyle(fontSize: 28)),
        trailing: Icon(
          a.hinted && a.correct
              ? Icons.lightbulb_rounded
              : a.correct
              ? Icons.check_circle_rounded
              : Icons.refresh_rounded,
          color: a.correct && !a.hinted ? teal : const Color(0xffb76814),
          semanticLabel: a.hinted && a.correct
              ? 'With a hint'
              : a.correct
              ? 'Correct'
              : 'Review',
        ),
        titleTextStyle: const TextStyle(
          fontSize: 19,
          color: ink,
          fontWeight: FontWeight.w800,
        ),
        title: Text(a.story.worked),
        subtitle: Text(
          a.last == null
              ? 'Skipped'
              : 'Your answers: ${a.answers.join(" → ")}${a.hinted ? " · Hint used" : ""}',
        ),
      ),
    if (suggested case final skill?) focusCard(skill),
    const SizedBox(height: 14),
    FilledButton.icon(
      icon: const Icon(Icons.replay_rounded),
      onPressed: () {
        save(() {
          progress.sessions[mode] = Session(mode, round: session.round + 1);
          progress.go(0);
        });
      },
      label: const Text('Try again'),
    ),
  ];
}

class _Pip extends CustomPainter {
  const _Pip();
  @override
  void paint(Canvas c, Size size) {
    final p = Paint()..color = teal;
    c.drawOval(const Rect.fromLTWH(3, 12, 44, 32), p);
    for (final x in [13.0, 21.0, 29.0]) {
      c.drawPath(
        Path()
          ..moveTo(x, 39)
          ..quadraticBezierTo(x - 5, 26, x + 5, 15),
        p
          ..color = const Color(0xff75cbb3)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
    }
    p
      ..style = PaintingStyle.fill
      ..color = const Color(0xffffb561);
    c.drawOval(const Rect.fromLTWH(33, 4, 11, 21), p);
    c.drawOval(const Rect.fromLTWH(32, 14, 26, 27), p);
    c.drawOval(const Rect.fromLTWH(44, 27, 17, 11), p);
    p.color = ink;
    for (final o in [
      const Offset(48, 24),
      const Offset(60, 30),
      const Offset(14, 43),
      const Offset(38, 43),
    ]) {
      c.drawCircle(o, 3, p);
    }
  }

  @override
  bool shouldRepaint(_Pip old) => false;
}
