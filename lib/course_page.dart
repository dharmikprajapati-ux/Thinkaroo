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
  const CoursePage(this.p, this.save, {super.key, this.resume, this.speak});
  final ValueChanged<String>? speak;
  final Progress p;
  final VoidCallback save;
  final int? resume;
  @override
  State<CoursePage> createState() => _CoursePageState();
}

class _CoursePageState extends State<CoursePage> {
  late int? unit = widget.resume;
  int? goal;
  final extra = <CardTask>[];
  final answers = <int>[];
  void more(int u) {
    final r = record;
    final missed = <int>{
      for (final (i, v) in r.responses.indexed)
        if (r.quiz(u, i).options[v] != r.quiz(u, i).key) r.goalAt(i),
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
  late bool testing = unit != null && record.active;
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
    setState(() {
      unit = u;
      goal = lesson;
      testing = quiz;
      extra.clear();
      answers.clear();
      step = 0;
      picks.clear();
      variant = DateTime.now().millisecondsSinceEpoch % 10000;
    });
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
      appBar: AppBar(
        leading: IconButton(
          tooltip: u == null ? 'Home' : 'Back',
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () {
            if (failed || u == null) {
              Navigator.pop(context);
              return;
            }
            open(testing || goal != null ? u : null);
          },
        ),
        title: Text(u == null ? 'Grade 1 math' : 'Chapter $u'),
        actions: [
          if (extra.isNotEmpty)
            ProgressRing(answers.length, 5)
          else if (u != null)
            testing
                ? ProgressRing(record.responses.length, 10)
                : goal == null
                ? ProgressRing(record.done.length, 5, unit: 'lessons finished')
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
                      else if (u == null) ...[
                        title('Choose a chapter'),
                        for (int i = 1; i <= units.length; i++) unitTile(i),
                      ] else if (testing)
                        ...quizScreen(u)
                      else if (goal != null)
                        ...lessonScreen(u, goal!)
                      else ...[
                        title(units[u - 1]),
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
                            if (record.responses.isEmpty) {
                              record.startRound(u);
                            }
                            open(u, quiz: true);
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
          subtitle: Text(done ? 'Practice again' : 'Lesson ${j + 1}'),
          trailing: Icon(
            done ? Icons.check_circle : Icons.play_circle_fill_rounded,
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
        'Period ${periods[i - 1]} • ${r.done.length}/5 lessons${r.scores.isEmpty ? '' : ' • Quiz ${r.scores.last}/10'}${r.active ? ' • ${r.responses.length} answered' : ''}',
      ),
      trailing: ProgressRing(r.done.length, 5, unit: 'lessons finished'),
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

  List<Widget> lessonScreen(int u, int j) {
    final worked = step == 0;
    final q = taskFor(u, j, variant + (worked ? 0 : 1));
    final correct = picks.isNotEmpty && q.options[picks.last] == q.key;
    final explore = worked && u == 11 && j == 0;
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
            ? '${q.tip} ${q.spoken} ${q.key}. ${q.explanation}'
            : q.spoken,
      ),
      title(worked ? q.topic : q.prompt),
      if (worked && !explore) copy(q.prompt),
      LessonVisual(q, still: still, worked: worked, speak: widget.speak),
      if (worked) ...[
        if (!explore) ...[
          coach('${q.tip}\n${q.explanation}'),
          Text(
            'Answer  ·  ${q.key}',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 21,
              color: Color(0xff00695f),
            ),
          ),
        ],
        button('My turn', () => update(() => step = 1)),
      ] else if (step == 1) ...[
        if (picks.isNotEmpty)
          Semantics(liveRegion: true, child: coach('${q.tip} Try again.')),
        choices(
          q,
          (i) => update(() {
            picks.add(i);
            if (q.options[i] == q.key || picks.length == 2) {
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
      final q = r.quiz(u, r.responses.length);
      return [
        stage(
          'Round ${r.scores.length + 1} • Question ${r.responses.length + 1} of 10',
          read: q.spoken,
        ),
        title(q.prompt),
        LessonVisual(q, still: still),
        choices(q, (i) => update(() => r.answer(u, i))),
      ];
    }
    return [
      Cheer(still: still, win: r.scores.last >= 8, mascot: widget.p.mascot),
      title('${r.scores.last}/10 correct'),
      copy('Ready to keep going?'),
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
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Done for now'),
      ),
      for (final (i, v) in r.responses.indexed)
        review(r.quiz(u, i), v, r.goalAt(i)),
    ];
  }

  Widget review(CardTask q, int v, int j) {
    final right = q.options[v] == q.key;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        right ? Icons.check_circle : Icons.school,
        color: right ? Colors.teal : Colors.deepOrange,
      ),
      title: Text(q.ask),
      subtitle: Text(
        'You chose ${q.options[v]} • Answer ${q.key}\n${q.explanation}',
      ),
      trailing: right ? null : const Icon(Icons.chevron_right),
      onTap: right ? null : () => open(unit, lesson: j),
    );
  }
}
