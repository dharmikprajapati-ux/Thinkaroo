import 'package:material_ui/material_ui.dart';

import 'course.dart';
import 'coin_lab.dart';
import 'lesson_visual.dart';
import 'garden_page.dart';
import 'progress.dart';
import 'progress_ring.dart';
import 'sprint_page.dart';
import 'subtraction_page.dart';

class CoursePage extends StatefulWidget {
  const CoursePage(
    this.p,
    this.save, {
    super.key,
    this.resume,
    this.lesson,
    this.quiz = false,
    this.practice,
    this.speak,
  });
  final ValueChanged<String>? speak;
  final Progress p;
  final VoidCallback save;
  final int? resume, lesson;
  final bool quiz;
  final FocusSet? practice;
  @override
  State<CoursePage> createState() => _CoursePageState();
}

class _CoursePageState extends State<CoursePage> {
  late int? unit = widget.resume;
  int? goal;
  late FocusSet? focus = widget.practice;
  int? explained;
  int hops = 0;
  bool reveal = false;
  @override
  void initState() {
    super.initState();
    if (widget.lesson != null) {
      loadLesson(widget.resume!, widget.lesson!);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) update(() {});
      });
    }
  }

  void loadLesson(int u, int j) {
    goal = j;
    hops = 0;
    reveal = false;
    final d = widget.p.lessonDraft;
    if (d != null && d[0] == u && d[1] == j) {
      variant = d[2];
      step = d[3];
      if (step == 0) {
        hops = d.length > 4 ? d[4] : 0;
        reveal = d.length > 5 && d[5] == 1;
      } else {
        picks.addAll(d.skip(4));
      }
    } else {
      variant = u == 1 && j == 0 && !record.done.contains(0)
          ? 6
          : DateTime.now().millisecondsSinceEpoch % 10000;
    }
  }

  final extra = <CardTask>[];
  final answers = <int>[];
  void more(int u) {
    final r = record;
    final missed = <int>{
      for (final (i, _) in r.responses.indexed)
        if (!r.correct(u, i)) r.goalAt(i),
    };
    variant = variant < r.seed + 2 ? r.seed + 2 : variant + 1;
    final recent = {
      for (int i = 0; i < 10; i++) r.quiz(u, i).ask,
      for (final q in extra) q.ask,
    };
    extra.clear();
    answers.clear();
    for (final j in {...missed, 0, 1, 2, 3, 4}) {
      var task = taskFor(u, j, variant);
      for (var offset = 1; offset < 48 && recent.contains(task.ask); offset++) {
        task = taskFor(u, j, variant + offset);
      }
      extra.add(task);
    }
    if (scroll.hasClients) scroll.jumpTo(0);
    setState(() {});
  }

  Widget listen(String text) => IconButton(
    tooltip: 'Read aloud',
    onPressed: () =>
        widget.speak!(text.replaceAll('□', 'blank').replaceAll('−', ' minus ')),
    icon: const Icon(Icons.volume_up_rounded),
  );
  late bool testing =
      widget.quiz || (widget.lesson == null && unit != null && record.active);
  UnitRecord get record => widget.p.course[unit! - 1];
  bool failed = false;
  int step = 0, variant = 0;
  final picks = <int>[];
  final scroll = ScrollController();
  @override
  void dispose() {
    scroll.dispose();
    super.dispose();
  }

  void update(VoidCallback change) {
    change();
    if (goal != null) {
      widget.p.lessonDraft = step < 2
          ? [
              unit!,
              goal!,
              variant,
              step,
              if (step == 0) ...[hops, reveal ? 1 : 0] else ...picks,
            ]
          : null;
    }
    try {
      widget.save();
      failed = false;
    } catch (_) {
      failed = true;
    }
    if (scroll.hasClients) scroll.jumpTo(0);
    setState(() {});
  }

  void open(int? u, {int? lesson, bool quiz = false}) {
    if (scroll.hasClients) scroll.jumpTo(0);
    widget.speak?.call('');
    setState(() {
      unit = u;
      goal = lesson;
      testing = quiz;
      extra.clear();
      answers.clear();
      step = 0;
      picks.clear();
      if (lesson != null) loadLesson(u!, lesson);
      if (quiz && !record.active && !record.finished) record.startRound(u!);
    });
    if (lesson != null) update(() {});
  }

  bool get still => widget.p.still || MediaQuery.disableAnimationsOf(context);
  Widget title(String text) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: Text(
      text,
      textAlign: TextAlign.center,
      style: const TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w900,
        color: Color(0xff143b54),
      ),
    ),
  );
  Widget copy(String text) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 10),
    child: Text(
      text,
      textAlign: TextAlign.center,
      style: const TextStyle(fontSize: 18, height: 1.4),
    ),
  );
  Widget button(String text, VoidCallback f) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: FilledButton(
      onPressed: f,
      child: Text(text, textAlign: TextAlign.center),
    ),
  );
  @override
  Widget build(BuildContext context) {
    final u = unit;
    return Scaffold(
      bottomNavigationBar:
          goal != null && step == 0 && focus == null && !testing && !failed
          ? SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
                child: FilledButton.icon(
                  icon: const Icon(Icons.play_arrow),
                  onPressed: () => update(() => step = 1),
                  label: const Text('My turn'),
                ),
              ),
            )
          : null,
      appBar: AppBar(
        leading: IconButton(
          tooltip: u == null ? 'Home' : 'Back',
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () {
            if (failed || u == null || focus != null) {
              Navigator.pop(context);
              return;
            }
            open(testing || goal != null ? u : null);
          },
        ),
        title: Text(
          focus != null
              ? 'Practice'
              : u == null
              ? 'Grade 1 math'
              : 'Chapter $u',
        ),
        actions: [
          if (u != null && focus == null)
            IconButton(
              tooltip: 'Home',
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.home_rounded),
            ),
          if (focus != null) ...[
            if (focus!.completed == null)
              ProgressRing(focus!.outcomes.length, 3),
          ] else if (extra.isNotEmpty)
            ProgressRing(answers.length, 5)
          else if (u != null)
            testing
                ? record.finished
                      ? const SizedBox.shrink()
                      : ProgressRing(record.answered, 10)
                : goal == null
                ? ProgressRing(record.done.length, 5, unit: 'lessons visited')
                : ProgressRing(step, 2, unit: 'lesson steps finished'),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 670),
            child: SingleChildScrollView(
              controller: scroll,
              padding: const EdgeInsets.all(12),
              child: Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (failed)
                        button('Retry saving', () => update(() {}))
                      else if (focus != null)
                        ...focused(focus!)
                      else if (u == null) ...[
                        title('Choose a chapter'),
                        for (int i = 1; i <= units.length; i++) unitTile(i),
                      ] else if (testing)
                        ...quizScreen(u)
                      else if (goal != null)
                        ...lessonScreen(u, goal!)
                      else ...[
                        title(units[u - 1]),
                        if (record.done.length < 5)
                          button(
                            'Continue • ${taskFor(u, nextGoal, 0).topic}',
                            () => open(u, lesson: nextGoal),
                          ),
                        for (int j = 0; j < 5; j++) lessonTile(u, j),
                        if (u == 11)
                          const Text(
                            'United States Mint image.',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 12),
                          ),
                        const SizedBox(height: 10),
                        if (record.scores.isNotEmpty)
                          copy('Last quiz ${record.scores.last}/10'),
                        button(
                          record.active
                              ? 'Resume quiz'
                              : record.finished
                              ? 'See results'
                              : 'Start 10 questions',
                          () {
                            if (!record.active && !record.finished) {
                              record.startRound(u);
                            }
                            open(u, quiz: true);
                            update(() {});
                          },
                        ),
                        if (u == 4)
                          SubtractionTile(
                            widget.p,
                            widget.save,
                            speak: widget.speak,
                          ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  int get nextGoal =>
      List.generate(5, (i) => i).firstWhere((j) => !record.done.contains(j));
  Widget lessonTile(int u, int j) {
    final done = record.done.contains(j);
    final q = taskFor(u, j, 0);
    const icons = [
      ['🐸', '🍐', '🐦', '🐚', '🛍️'],
      ['🐾', '🎲', '🎯', '🔟', '↩️'],
      ['🧮', '🦘', '🎲', '🌉', '🐠'],
      ['👣', '🪜', '🛑', '🏠', '⭐'],
      ['🟰', '🧮', '🔎', '🧩', '⚖️'],
      ['🔵', '✏️', '🐱', '🧱', '📊'],
      ['🐾', '💯', '🐰', '🖐️', '🔟'],
      ['🪵', '🏗️', '🧩', '🧱', '➕'],
      ['🧮', '🔎', '🚂', '⚖️', '🏆'],
      ['🔺', '🟦', '🔄', '📦', '🧱'],
      ['', '', '🌓', '🥧', '🕒'],
      ['📏', '🧊', '🧱', '🥢', '🧵'],
      ['💵', '🧥', '🚗', '📚', '🎁'],
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Material(
        color: done ? const Color(0xffddf8ee) : chapterTint(u + j),
        borderRadius: BorderRadius.circular(20),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            vertical: 6,
            horizontal: 12,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          leading: SizedBox.square(
            dimension: 46,
            child: Center(
              child: u == 11 && j < 2
                  ? CoinPhoto(Coin.nickel, back: j == 1, size: 44)
                  : Text(icons[u - 1][j], style: const TextStyle(fontSize: 32)),
            ),
          ),
          title: Text(
            q.topic,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: Color(0xff143953),
            ),
          ),
          subtitle: Text(
            done ? record.practiceStatus[j] ?? 'Visited' : 'Lesson ${j + 1}',
          ),
          trailing: Icon(
            record.practiceStatus[j] == 'On my own'
                ? Icons.check_circle
                : Icons.play_circle_fill_rounded,
            size: 30,
            color: const Color(0xff00695f),
          ),
          onTap: () => open(u, lesson: j),
        ),
      ),
    );
  }

  Widget unitTile(int i) {
    final r = widget.p.course[i - 1];
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        width: 50,
        height: 50,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: chapterTint(i),
        ),
        child: Text(badges[i - 1], style: const TextStyle(fontSize: 28)),
      ),
      title: Text(
        '$i. ${units[i - 1]}',
        style: const TextStyle(fontWeight: FontWeight.w800),
      ),
      subtitle: Text(
        '${taskFor(i, 0, 0).topic} • ${r.done.length}/5 visited${r.scores.isEmpty ? '' : ' • Quiz ${r.scores.last}/10'}${r.active ? ' • ${r.responses.length} answered' : ''}',
      ),
      trailing: r.done.isEmpty
          ? const Icon(Icons.chevron_right)
          : ProgressRing(r.done.length, 5, unit: 'lessons visited'),
      onTap: () => open(i),
    );
  }

  Widget stage(String label, {String? read}) => Row(
    children: [
      Expanded(
        child: Text(
          label,
          style: const TextStyle(
            color: Color(0xff00695f),
            fontWeight: FontWeight.w800,
            fontSize: 16,
          ),
        ),
      ),
      if (widget.speak != null && read != null) listen(read),
    ],
  );
  Widget coach(String message) => Container(
    margin: const EdgeInsets.symmetric(vertical: 6),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: const Color(0xfffff4cf),
      borderRadius: BorderRadius.circular(18),
    ),
    child: Row(
      children: [
        const Text('💡', style: TextStyle(fontSize: 25)),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            message,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              height: 1.3,
              color: Color(0xff48391d),
            ),
          ),
        ),
      ],
    ),
  );

  Widget choices(CardTask q, ValueChanged<int> answer) {
    final compact =
        q.options.every((v) => v.length <= 5) &&
        MediaQuery.textScalerOf(context).scale(20) <= 27;
    final tiles = [
      for (final (i, v) in q.options.indexed)
        Padding(
          padding: const EdgeInsets.all(4),
          child: FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 58),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              backgroundColor: const [
                Color(0xff225caa),
                Color(0xff007364),
                Color(0xff7045a6),
              ][i],
              textStyle: TextStyle(
                fontSize: compact ? 23 : 19,
                fontWeight: FontWeight.w800,
              ),
            ),
            onPressed: () => answer(i),
            child: Text(v, textAlign: TextAlign.center),
          ),
        ),
    ];
    return LayoutBuilder(
      builder: (_, box) => compact && box.maxWidth >= 270
          ? Row(children: [for (final tile in tiles) Expanded(child: tile)])
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: tiles,
            ),
    );
  }

  String vStatus(bool correct, int count) => !correct
      ? 'Tried'
      : count == 1
      ? 'On my own'
      : 'With help';
  List<Widget> lessonScreen(int u, int j) {
    final worked = step == 0;
    final q = taskFor(u, j, variant + (worked ? 0 : 1));
    final correct = picks.isNotEmpty && q.options[picks.last] == q.key;
    final explore = worked && u == 11 && j == 0;
    final frogs = worked && u == 1 && j == 0;
    final start = q.model.a > q.model.b ? q.model.a : q.model.b;
    final total = q.model.a + q.model.b;
    final story = frogs
        ? '$start frogs sit on a log. ${total - start} more hop on. How many now?'
        : q.prompt;
    return [
      stage(
        worked
            ? 'Learn together'
            : step == 1
            ? 'Your turn'
            : 'Let’s check',
        read: explore
            ? null
            : worked
            ? '${frogs ? story : q.spoken} ${q.tip} ${reveal ? q.explanation : ""}'
            : q.spoken,
      ),
      title(worked ? q.topic : q.prompt),
      if (worked && !explore) copy(story),
      if (frogs) ...[
        Semantics(
          liveRegion: true,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: chapterTint(1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                title('${start + hops} on the log'),
                Wrap(
                  alignment: WrapAlignment.center,
                  children: [
                    for (int i = 0; i < start + hops; i++)
                      TweenAnimationBuilder<double>(
                        key: ValueKey(i),
                        duration: still || i < start
                            ? Duration.zero
                            : const Duration(milliseconds: 420),
                        tween: Tween(begin: 0, end: 1),
                        builder: (_, v, child) => Transform.translate(
                          offset: Offset(0, -52 * (1 - v) * v),
                          child: child,
                        ),
                        child: const Text('🐸', style: TextStyle(fontSize: 32)),
                      ),
                  ],
                ),
                Container(
                  height: 14,
                  decoration: BoxDecoration(
                    color: const Color(0xff996237),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (start + hops < total)
          button('Hop on  +1', () {
            update(() {
              hops++;
              reveal = start + hops == total;
            });
            widget.speak?.call('${start + hops}');
          }),
      ] else
        LessonVisual(q, still: still, worked: worked, speak: widget.speak),
      if (worked) ...[
        if (!explore) ...[
          coach(reveal ? '${q.explanation}\nAnswer  ·  ${q.key}' : q.tip),
          if (!reveal)
            TextButton(
              onPressed: () => update(() {
                reveal = true;
                if (frogs) hops = total - start;
              }),
              child: const Text('Show me'),
            ),
        ],
      ] else if (step == 1) ...[
        if (picks.isNotEmpty)
          Semantics(liveRegion: true, child: coach('${q.tip} Try again.')),
        choices(
          q,
          (i) => update(() {
            picks.add(i);
            if (q.options[i] == q.key || picks.length == 2) {
              record.practiceStatus[j] = vStatus(
                q.options[i] == q.key,
                picks.length,
              );
              record.done.add(j);
              step = 2;
            }
          }),
        ),
      ] else ...[
        Cheer(still: still, mascot: widget.p.mascot, win: correct),
        copy(correct ? 'You got it!' : 'Let’s look together.'),
        coach('${q.key} • ${q.explanation}'),
        button('Try another', () => open(u, lesson: j)),
        button(
          j < 4 ? 'Next lesson' : 'Chapter menu',
          () => open(u, lesson: j < 4 ? j + 1 : null),
        ),
      ],
    ];
  }

  List<Widget> quizScreen(int u) {
    final r = record;
    if (extra.isNotEmpty) {
      if (answers.length == 5) {
        final correct = answers.indexed
            .where((e) => extra[e.$1].options[e.$2] == extra[e.$1].key)
            .length;
        return [
          Cheer(still: still, mascot: widget.p.mascot),
          title('$correct/5 in practice'),
          copy('Time for a stretch?'),
          button('Play 5 more', () => more(u)),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Done for now'),
          ),
          for (final q in extra)
            copy('${q.ask}\nAnswer: ${q.key} • ${q.explanation}'),
        ];
      }
      final q = extra[answers.length];
      return [
        stage('Practice • ${answers.length + 1} of 5', read: q.spoken),
        title(q.prompt),
        LessonVisual(q, still: still),
        choices(q, (i) {
          if (scroll.hasClients) scroll.jumpTo(0);
          setState(() => answers.add(i));
        }),
      ];
    }
    if (!r.finished) {
      if (r.cursor == 10) {
        return [
          title('Check your answers'),
          copy('${r.answered} answered • ${10 - r.answered} skipped'),
          button('Submit quiz', () => update(() => r.submit(u))),
          for (int i = 0; i < 10; i++)
            ListTile(
              title: Text('${i + 1}. ${r.quiz(u, i).prompt}'),
              subtitle: Text(
                r.responses[i] < 0
                    ? 'Skipped'
                    : 'Chosen  ${r.quiz(u, i).options[r.responses[i]]}',
              ),
              trailing: const Icon(Icons.edit_outlined),
              onTap: () => update(() => r.move(i)),
            ),
        ];
      }
      final index = r.cursor;
      final q = r.quiz(u, index);
      return [
        stage('Question ${index + 1} of 10', read: q.spoken),
        segments(index, 10),
        title(q.prompt),
        mat(
          q,
          select(
            q,
            r.draft,
            (i) => update(() {
              r.draft = i;
              r.touched = DateTime.now().microsecondsSinceEpoch;
            }),
          ),
        ),
        FilledButton(
          onPressed: r.draft == null
              ? null
              : () => update(() {
                  if (r.cursor == index) r.commit(u);
                }),
          child: Text(index == 9 ? 'Review answers' : 'Next'),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            if (index > 0)
              TextButton(
                onPressed: () => update(() => r.move(index - 1)),
                child: const Text('Back'),
              ),
            TextButton(
              onPressed: () => update(() => r.commit(u, skip: true)),
              child: const Text('Skip'),
            ),
            if (r.responses.length == 10)
              TextButton(
                onPressed: () => update(() {
                  if (r.draft != null) r.commit(u);
                  r.move(10);
                }),
                child: const Text('Review'),
              ),
          ],
        ),
      ];
    }
    final report = r.reports.lastOrNull;
    final misses = [
      for (int i = 0; i < 10; i++)
        if (!r.correct(u, i)) i,
    ];
    final target = report?.focus;
    if (target != null) {
      final preferred = misses.firstWhere(
        (i) => r.goalAt(i) == target.goals.first,
      );
      misses.remove(preferred);
      misses.insert(0, preferred);
    }
    return [
      Cheer(still: still, win: r.scores.last >= 8, mascot: widget.p.mascot),
      title('${r.scores.last} right out of 10'),
      if (misses.isNotEmpty) ...[
        if (report != null) copy(report.finding),
        modelFor(r.quiz(u, misses.first), count: true),
        coach(
          '${r.quiz(u, misses.first).prompt}\n${r.quiz(u, misses.first).explanation}',
        ),
        if (target != null && target.completed == null)
          button(
            'Practice • ${target.title}',
            () => update(() {
              focus = target;
            }),
          )
        else
          button(
            'Review lesson',
            () => open(u, lesson: r.goalAt(misses.first)),
          ),
      ] else if (u < units.length)
        button('Next chapter', () => open(u + 1)),
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Done for now'),
      ),
      ExpansionTile(
        title: const Text('All answers'),
        children: [
          for (final i in [
            ...misses,
            for (int j = 0; j < 10; j++)
              if (r.correct(u, j)) j,
          ])
            review(r.quiz(u, i), r.responses[i], r.goalAt(i)),
        ],
      ),
      ExpansionTile(
        title: const Text('More ways to play'),
        children: [
          OutlinedButton.icon(
            icon: const Icon(Icons.local_florist_rounded),
            label: Text(
              widget.p.garden.active ? 'Return to my garden' : 'Grow a flower',
            ),
            onPressed: () async {
              widget.speak?.call('');
              await Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => GardenPage(
                    widget.p,
                    widget.save,
                    unit: u,
                    speak: widget.speak,
                  ),
                ),
              );
              if (mounted) {
                widget.speak?.call('');
                setState(() {});
              }
            },
          ),
          button('Play 5 more', () => more(u)),
          button(
            'New quiz',
            () => update(() {
              r.startRound(u);
            }),
          ),
        ],
      ),
    ];
  }

  Widget review(CardTask q, int v, int j) {
    final right = v >= 0 && q.options[v] == q.key;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        right ? Icons.check_circle : Icons.school,
        color: right ? Colors.teal : Colors.deepOrange,
      ),
      title: Text(q.ask),
      subtitle: Text(
        '${v < 0 ? 'Skipped' : 'You chose ${q.options[v]}'} • Answer ${q.key}\n${q.explanation}',
      ),
      trailing: right ? null : const Icon(Icons.chevron_right),
      onTap: right ? null : () => open(unit, lesson: j),
    );
  }

  Widget segments(int at, int count) => Row(
    children: [
      for (int i = 0; i < count; i++)
        Expanded(
          child: Container(
            height: 7,
            margin: const EdgeInsets.symmetric(horizontal: 2, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(6),
              color: i < at
                  ? const Color(0xff007568)
                  : i == at
                  ? const Color(0xffffbf42)
                  : const Color(0xffdbe9ee),
            ),
          ),
        ),
    ],
  );
  Widget modelFor(CardTask q, {bool count = false}) =>
      count && q.model.unit == 1 && q.model.goal == 2
      ? _CountRemaining(q, key: ValueKey(q.model))
      : LessonVisual(q, still: still);
  Widget mat(CardTask q, Widget answers, {bool count = false}) {
    final picture = modelFor(q, count: count);
    return LayoutBuilder(
      builder: (_, box) =>
          box.maxWidth > 590 && MediaQuery.textScalerOf(context).scale(16) < 22
          ? Row(
              children: [
                Expanded(flex: 3, child: picture),
                const SizedBox(width: 18),
                Expanded(flex: 2, child: answers),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [picture, answers],
            ),
    );
  }

  Widget select(
    CardTask q,
    int? value,
    ValueChanged<int> pick, {
    int? disabled,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (i, label) in q.options.indexed)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Semantics(
            selected: value == i,
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(0, 54),
                backgroundColor: value == i
                    ? const Color(0xffd9faee)
                    : const Color(0xfff3f8fc),
                foregroundColor: const Color(0xff153951),
                side: BorderSide(
                  width: 2,
                  color: value == i
                      ? const Color(0xff007568)
                      : const Color(0xffdce8ef),
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              onPressed: disabled == i ? null : () => pick(i),
              child: Row(
                children: [
                  Icon(
                    value == i
                        ? Icons.check_circle
                        : Icons.radio_button_unchecked,
                  ),
                  Expanded(
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 21,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
    ],
  );
  List<Widget> focused(FocusSet f) {
    final i = explained ?? f.outcomes.length;
    final now = DateTime.now();
    if (explained == null && f.completed != null && !f.due(now)) {
      return [
        Cheer(still: still, mascot: widget.p.mascot),
        title('Three questions finished!'),
        copy(
          '${f.independent} of 3 on your own. Come back in two days to try one more.',
        ),
        button('Done for today', () => Navigator.pop(context)),
      ];
    }
    final q = f.item(i);
    final check = i == 3;
    if (explained != null) {
      final ok = check ? f.passed! : f.outcomes[i] != 'Tried';
      return [
        stage(check ? 'One on your own' : f.outcomes[i], read: q.explanation),
        title(ok ? 'You got it!' : 'Let’s look together'),
        copy(q.prompt),
        LessonVisual(q, still: still),
        coach('${q.key} • ${q.explanation}'),
        button(
          check
              ? 'Done'
              : i == 2
              ? 'Finish'
              : 'Next question',
          () {
            if (check) {
              Navigator.pop(context);
            } else {
              update(() => explained = null);
            }
          },
        ),
      ];
    }
    return [
      stage(
        check ? 'One on your own' : '${f.title} • ${i + 1} of 3',
        read: q.spoken,
      ),
      if (!check) segments(i, 3),
      if (f.repeats[i]) copy('Review question'),
      title(q.prompt),
      if (f.wrong != null)
        Semantics(liveRegion: true, child: coach('${q.tip} Try again.')),
      mat(
        q,
        select(
          q,
          f.selected,
          (v) => update(() => f.selected = v),
          disabled: f.wrong,
        ),
        count: f.wrong != null,
      ),
      FilledButton(
        onPressed: f.selected == null
            ? null
            : () => update(() {
                f.answer(DateTime.now());
                if (f.wrong == null) explained = i;
              }),
        child: const Text('Check my answer'),
      ),
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Take a break'),
      ),
    ];
  }
}

class _CountRemaining extends StatefulWidget {
  const _CountRemaining(this.task, {super.key});
  final CardTask task;
  @override
  State<_CountRemaining> createState() => _CountRemainingState();
}

class _CountRemainingState extends State<_CountRemaining> {
  final counted = <int>{};
  @override
  Widget build(BuildContext context) {
    final q = widget.task, m = q.model;
    final symbol = q.token ?? '🐦';
    return Card(
      color: const Color(0xffe2f4ff),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          children: [
            Text(
              '${m.b} left. Tap each one that stayed.',
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            ExcludeSemantics(
              child: Wrap(
                alignment: WrapAlignment.center,
                children: [
                  for (int i = 0; i < m.b; i++)
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        Opacity(
                          opacity: .38,
                          child: Text(
                            symbol,
                            style: const TextStyle(fontSize: 26),
                          ),
                        ),
                        const Icon(
                          Icons.close_rounded,
                          color: Color(0xff71304a),
                          size: 32,
                        ),
                      ],
                    ),
                ],
              ),
            ),
            Wrap(
              alignment: WrapAlignment.center,
              children: [
                for (int i = 0; i < m.a; i++)
                  Semantics(
                    button: true,
                    selected: counted.contains(i),
                    label: 'Animal ${i + 1}',
                    child: IconButton(
                      onPressed: () => setState(() {
                        if (!counted.remove(i)) counted.add(i);
                      }),
                      icon: ExcludeSemantics(
                        child: Stack(
                          children: [
                            Text(symbol, style: const TextStyle(fontSize: 28)),
                            if (counted.contains(i))
                              const Positioned(
                                right: 0,
                                bottom: 0,
                                child: CircleAvatar(
                                  radius: 10,
                                  backgroundColor: Color(0xff00695f),
                                  child: Icon(
                                    Icons.check,
                                    color: Colors.white,
                                    size: 16,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            Semantics(
              liveRegion: true,
              child: Text(
                'Counted ${counted.length}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
