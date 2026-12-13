import 'package:material_ui/material_ui.dart';

import 'course.dart';
import 'garden_page.dart';
import 'progress.dart';
import 'progress_ring.dart';
import 'sprint_page.dart';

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
              padding: const EdgeInsets.all(16),
              child: Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                child: Padding(
                  padding: const EdgeInsets.all(18),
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
                        title('${badges[u - 1]}  ${units[u - 1]}'),
                        for (int j = 0; j < 5; j++)
                          ListTile(
                            leading: Icon(
                              record.done.contains(j)
                                  ? Icons.check_circle
                                  : Icons.play_circle_outline,
                              color: const Color(0xff007568),
                            ),
                            title: Text(taskFor(u, j, 0).topic),
                            onTap: () => open(u, lesson: j),
                          ),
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

  Widget unitTile(int i) {
    final r = widget.p.course[i - 1];
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Text(badges[i - 1], style: const TextStyle(fontSize: 26)),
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

  List<Widget> lessonScreen(int u, int j) {
    final q = taskFor(u, j, variant + (step == 0 ? 0 : 1));
    final correct = picks.isNotEmpty && q.options[picks.last] == q.key;
    return [
      title(q.topic),
      copy(q.tip),
      if (widget.speak != null) listen("${q.tip} ${q.ask}"),
      if (step == 0) ...[
        title('Watch first'),
        copy(q.ask),
        if (q.pairs case final pair?) pairs(pair),
        copy('${q.key} • ${q.reason}'),
        button('My turn', () => update(() => step = 1)),
      ] else ...[
        title(q.ask),
        if (q.pairs case final pair?) pairs(pair),
        if (step == 1) ...[
          if (picks.isNotEmpty)
            copy(
              q.pairs == null
                  ? 'Try the steps above once more.'
                  : 'Look for the shells without a partner.',
            ),
          for (final (i, v) in q.options.indexed)
            button(
              v,
              () => update(() {
                picks.add(i);
                if (v == q.key || picks.length == 2) {
                  record.done.add(j);
                  step = 2;
                }
              }),
            ),
        ] else ...[
          Cheer(still: still, mascot: widget.p.mascot, win: correct),
          copy(correct ? 'You got it!' : 'Let’s look together.'),
          copy('${q.key} • ${q.reason}'),
          button('Try another', () => open(u, lesson: j)),
          button(
            j < 4 ? 'Next lesson' : 'Chapter menu',
            () => open(u, lesson: j < 4 ? j + 1 : null),
          ),
        ],
      ],
    ];
  }

  Widget pairs((int, int) counts) => TweenAnimationBuilder<double>(
    key: ValueKey((counts, step)),
    tween: Tween(begin: 0, end: counts.$2.toDouble()),
    duration: still ? Duration.zero : const Duration(milliseconds: 1600),
    builder: (_, value, child) => FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        children: [
          for (int i = 0; i < counts.$1; i++)
            Container(
              margin: const EdgeInsets.all(3),
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: i < value.floor()
                    ? const Color(0xffcdf4ec)
                    : const Color(0xffffe8ad),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                '🐚\n${i < counts.$2 ? '🐚' : ' '}',
                style: const TextStyle(fontSize: 24),
              ),
            ),
        ],
      ),
    ),
  );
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
            copy('${q.ask}\nAnswer: ${q.key} • ${q.reason}'),
        ];
      }
      final q = extra[answers.length];
      return [
        copy('Practice • ${answers.length + 1} of 5'),
        title(q.ask),
        if (widget.speak != null) listen(q.ask),
        for (final (i, v) in q.options.indexed)
          button(v, () => setState(() => answers.add(i))),
      ];
    }
    if (!r.finished) {
      final q = r.quiz(u, r.responses.length);
      return [
        copy(
          'Round ${r.scores.length + 1} • Question ${r.responses.length + 1} of 10',
        ),
        title(q.ask),
        if (widget.speak != null) listen(q.ask),
        for (final (i, v) in q.options.indexed)
          button(v, () => update(() => r.answer(u, i))),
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
        'You chose ${q.options[v]} • Answer ${q.key}\n${q.reason}',
      ),
      trailing: right ? null : const Icon(Icons.chevron_right),
      onTap: right ? null : () => open(unit, lesson: j),
    );
  }
}
