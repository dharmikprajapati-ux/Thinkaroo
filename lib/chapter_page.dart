import 'package:material_ui/material_ui.dart';

import 'progress_ring.dart';

import 'chapter.dart';
import 'scenery.dart';

class ChapterPage extends StatefulWidget {
  const ChapterPage({
    super.key,
    required this.progress,
    this.initialGoal,
    this.initialQuiz = false,
    required this.save,
    required this.speak,
  });
  final ChapterProgress progress;
  final LessonGoal? initialGoal;
  final bool initialQuiz;
  final VoidCallback save;
  final ValueChanged<String>? speak;
  @override
  State<ChapterPage> createState() => _ChapterPageState();
}

class _ChapterPageState extends State<ChapterPage> {
  ChapterProgress get p => widget.progress;
  late LessonGoal? goal = widget.initialGoal;
  late bool quiz = widget.initialQuiz;
  bool failed = false, reviewing = false;
  int moved = 0;
  final tries = <int>[];
  final scroll = ScrollController();
  void update(VoidCallback action) {
    action();
    try {
      widget.save();
      failed = false;
    } catch (_) {
      failed = true;
    }
    setState(() {});
  }

  void top() {
    widget.speak?.call('');
    if (scroll.hasClients) scroll.jumpTo(0);
  }

  void show({LessonGoal? lesson, bool test = false}) {
    top();
    setState(() {
      goal = lesson;
      quiz = test;
      reviewing = false;
      moved = 0;
      tries.clear();
    });
  }

  @override
  void dispose() {
    scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final home = goal == null && !quiz;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xffe7f5ff),
        title: Text(
          p.addition ? 'Addition • Topic 1' : 'Chapter 1',
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          if (quiz)
            ProgressRing(p.answers.length, p.length)
          else if (goal case final g?)
            ProgressRing(
              moved +
                  ((tries.lastOrNull == g.key || tries.length == 2) ? 1 : 0),
              g.steps + (g == LessonGoal.swap ? 2 : 1),
              unit: 'lesson steps finished',
            )
          else
            ProgressRing(
              p.completed.length,
              p.lessons.length,
              unit: 'lessons finished',
            ),
          const SizedBox(width: 8),
        ],
        leading: IconButton(
          tooltip: home ? 'Back to practice' : 'Chapter menu',
          onPressed: () {
            if (home) {
              Navigator.pop(context);
            } else {
              show();
            }
          },
          icon: const Icon(Icons.arrow_back_rounded),
        ),
      ),
      body: CustomPaint(
        painter: const Landscape(),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: ListView(
                controller: scroll,
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 40),
                children: [
                  Material(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(26),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (failed)
                            FilledButton(
                              onPressed: () => update(() {}),
                              child: const Text('Progress not saved. Retry'),
                            )
                          else if (home)
                            ...menu()
                          else if (goal != null)
                            ...lesson(goal!)
                          else if (p.submitted)
                            ...results()
                          else if (reviewing)
                            ...review()
                          else
                            ...question(),
                        ],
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
  }

  Widget title(String label) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Text(
      label,
      style: const TextStyle(
        fontWeight: FontWeight.w900,
        fontSize: 26,
        color: Color(0xff193951),
      ),
    ),
  );
  Widget body(String label) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Text(
      label,
      style: const TextStyle(
        fontSize: 19,
        height: 1.35,
        color: Color(0xff193951),
      ),
    ),
  );
  Widget listen(String text) => Align(
    alignment: Alignment.centerLeft,
    child: TextButton.icon(
      icon: const Icon(Icons.volume_up_rounded),
      label: const Text('Read aloud'),
      onPressed: widget.speak == null
          ? null
          : () => widget.speak!(
              text
                  .replaceAll('□', 'box')
                  .replaceAll('−', ' minus ')
                  .replaceAll('+', ' plus ')
                  .replaceAll('=', ' equals '),
            ),
    ),
  );
  Widget primary(String label, VoidCallback action) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: FilledButton(onPressed: action, child: Text(label)),
  );
  Widget note(String text) => Semantics(
    liveRegion: true,
    child: Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xffe6f7f2),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 17,
          height: 1.35,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
  );
  List<Widget> menu() => [
    if (p.addition) ...[
      title('Make a number'),
      frame(3, 2),
      body('See the dots in two groups. How many altogether?'),
      listen('See the dots in two groups. How many altogether?'),
    ] else ...[
      title('Pond pals • Add and subtract'),
      const CountingScene(count: 5, picture: '🦆', removed: 0, still: true),
      body(
        'Can you spot 5 ducks without counting one by one? Show two groups with your fingers.',
      ),
      listen(
        'Can you spot five ducks without counting one by one? Show two groups with your fingers.',
      ),
    ],
    Text(
      '${p.completed.length} of ${p.lessons.length} lessons finished',
      style: const TextStyle(fontWeight: FontWeight.w800),
    ),
    if (p.addition)
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: LinearProgressIndicator(
          value: p.completed.length / p.lessons.length,
          minHeight: 8,
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    for (final (i, g) in p.lessons.indexed) ...[
      if (p.addition && [0, 2, 4, 7].contains(i))
        Padding(
          padding: const EdgeInsets.only(top: 14),
          child: Text(
            const {
              0: 'See the groups',
              2: 'Build the whole',
              4: 'Pictures and stories',
              7: 'Show your thinking',
            }[i]!,
            style: const TextStyle(
              color: Color(0xff007568),
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ListTile(
        contentPadding: EdgeInsets.zero,
        leading: CircleAvatar(
          child: p.completed.contains(g)
              ? const Icon(Icons.check)
              : Text('${i + 1}'),
        ),
        title: Text(
          g.title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => show(lesson: g),
      ),
    ],
    const Divider(),
    body('Chapter quiz • ${p.length} questions'),
    if (p.history.isNotEmpty)
      Text('Last score: ${p.history.last.finalScore}/${p.length}'),
    primary(
      p.submitted
          ? 'View quiz results'
          : p.answers.isEmpty
          ? 'Start chapter quiz'
          : 'Resume chapter quiz',
      () => show(test: true),
    ),
  ];

  Widget frame(
    int first,
    int second, {
    bool subtract = false,
    int? whole,
    bool square = false,
    bool reverse = false,
  }) {
    final cols = square ? 3 : 5;
    final count = whole ?? (subtract ? first : first + second);
    return Semantics(
      label: subtract
          ? '$first dots, $second crossed out'
          : reverse
          ? '$first ringed dots and $second solid dots'
          : '$first solid dots and $second ringed dots',
      child: ExcludeSemantics(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: square ? 186 : 340),
            child: Column(
              children: [
                for (int row = 0; row < (square ? 3 : 2); row++)
                  Row(
                    children: [
                      for (int i = row * cols; i < (row + 1) * cols; i++)
                        Expanded(
                          child: AspectRatio(
                            aspectRatio: 1,
                            child: Container(
                              margin: const EdgeInsets.all(2),
                              decoration: BoxDecoration(
                                color: const Color(0xffedf5fa),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: i >= count
                                  ? null
                                  : Icon(
                                      subtract && i >= first - second
                                          ? Icons.cancel_rounded
                                          : i >= first + second
                                          ? Icons.question_mark_rounded
                                          : (i >= first) != reverse
                                          ? Icons.adjust
                                          : Icons.circle,
                                      color: subtract && i >= first - second
                                          ? const Color(0xffae4840)
                                          : (i >= first) != reverse
                                          ? const Color(0xff894b03)
                                          : const Color(0xff007568),
                                      size: 30,
                                    ),
                            ),
                          ),
                        ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget numbers(int? selected, ValueChanged<int> choose) => Wrap(
    alignment: WrapAlignment.center,
    spacing: 6,
    runSpacing: 7,
    children: [
      for (int i = 0; i <= 10; i++)
        Semantics(
          selected: selected == i,
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(49, 50),
              padding: const EdgeInsets.symmetric(horizontal: 8),
              backgroundColor: selected == i
                  ? const Color(0xff007568)
                  : Colors.white,
              foregroundColor: selected == i
                  ? Colors.white
                  : const Color(0xff193951),
            ),
            onPressed: () => choose(i),
            child: Text(
              '$i',
              style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
            ),
          ),
        ),
    ],
  );

  List<Widget> lesson(LessonGoal g) {
    final done = tries.lastOrNull == g.key || tries.length == 2;
    final swapping = g == LessonGoal.swap;
    final swapped = swapping && moved > g.steps;
    final built = swapping ? swapped : moved == g.steps;
    final i = p.lessons.indexOf(g);
    final last = i == p.lessons.length - 1;
    return [
      if (p.addition) Text('Lesson 1-${i + 1}'),
      title(g.title),
      Text(g.word, style: const TextStyle(fontWeight: FontWeight.bold)),
      body(g.story),
      listen('${g.word} ${g.story}'),
      frame(
        swapped ? g.steps : g.start,
        swapped ? g.start : moved,
        reverse: swapped,
        square: g == LessonGoal.patterns,
        subtract: g == LessonGoal.separate,
        whole: g == LessonGoal.missing ? 8 : null,
      ),
      if (!built) ...[
        body(
          g == LessonGoal.missing
              ? 'Tap to uncover each hidden fish.'
              : 'Use the dots to act out the story.',
        ),
        primary(
          swapping && moved == g.steps ? 'Swap the groups' : g.action,
          () => setState(() => moved++),
        ),
      ] else ...[
        note('${g.equation}\n${g.strategy}'),
        body(g == LessonGoal.explain ? g.talk : 'Tell someone: ${g.talk}'),
        const Divider(),
        title('Your turn'),
        if (g == LessonGoal.patterns) frame(5, 3, square: true),
        if (g == LessonGoal.ten) frame(5, 4),
        if (g == LessonGoal.pictureSum) frame(3, 5),
        body(g.exit),
        listen('${g.strategy} ${g.exit}'),
        if (!done) ...[
          if (tries.isNotEmpty) note(g.hint),
          numbers(
            null,
            (v) => update(() {
              tries.add(v);
              if (tries.last == g.key || tries.length == 2) p.completed.add(g);
            }),
          ),
        ] else ...[
          note(
            '${tries.last == g.key ? "You got it!" : "Let’s count together."}  ${g.solution}',
          ),
          if (tries.last != g.key) body(g.hint),
          primary(last ? 'Go to chapter quiz' : 'Next lesson', () {
            if (last) {
              show(test: true);
            } else {
              show(lesson: p.lessons[i + 1]);
            }
          }),
        ],
      ],
      if (moved > 0)
        TextButton(
          onPressed: () => show(lesson: g),
          child: const Text('Model it again'),
        ),
    ];
  }

  void go(int i) {
    top();
    update(() {
      p.index = i;
      reviewing = false;
    });
  }

  List<Widget> question() {
    final q = p.items[p.index];
    final selected = p.answers[p.index]?.lastOrNull;
    return [
      title('Quiz • ${p.index + 1} of ${p.items.length}'),

      body(q.prompt),
      if (q.dots case final dots?)
        frame(dots.$1, dots.$2, square: q.goal == LessonGoal.patterns),
      listen([q.prompt, ...q.choices].join('. ')),
      if (q.choices.isEmpty)
        numbers(
          int.tryParse(selected ?? ''),
          (n) => update(() => p.select('$n')),
        )
      else
        for (final option in q.choices)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Semantics(
              selected: selected == option,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(48, 54),
                  backgroundColor: selected == option
                      ? const Color(0xffd1f4e8)
                      : Colors.white,
                ),
                onPressed: () => update(() => p.select(option)),
                child: Row(
                  children: [
                    Icon(
                      selected == option
                          ? Icons.radio_button_checked
                          : Icons.radio_button_off,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(option, style: const TextStyle(fontSize: 19)),
                    ),
                  ],
                ),
              ),
            ),
          ),
      primary(
        p.index == p.items.length - 1
            ? 'Review answers'
            : selected == null
            ? 'Skip for now'
            : 'Next question',
        () {
          if (p.index == p.items.length - 1) {
            top();
            setState(() => reviewing = true);
          } else {
            go(p.index + 1);
          }
        },
      ),
      if (p.index > 0)
        TextButton(
          onPressed: () => go(p.index - 1),
          child: const Text('Previous question'),
        ),
    ];
  }

  List<Widget> review() => [
    title('Check your choices'),
    body('Tap a question to change your answer.'),
    for (final (i, _) in p.items.indexed)
      ListTile(
        contentPadding: EdgeInsets.zero,
        title: Text('Question ${i + 1}'),
        subtitle: Text(p.answers[i]?.last ?? 'Skipped'),
        trailing: const Icon(Icons.edit_outlined),
        onTap: () => go(i),
      ),
    primary('Submit chapter quiz', () {
      top();
      update(p.submit);
    }),
  ];

  List<Widget> results() => [
    title('Chapter results'),
    note(
      'Final score: ${p.score}/${p.length}\nFirst try: ${p.firstScore}/${p.length}',
    ),
    if (p.review.isEmpty)
      body(
        p.addition ? 'Draw two ways to make 10. Write each number sentence.' : 'Make up a new pond story for 6 − 2. Draw it and explain your answer.',
      )
    else ...[
      body('Try these lessons again.'),
      for (final g in p.review)
        OutlinedButton(
          onPressed: () => show(lesson: g),
          child: Text(g.title),
        ),
    ],
    for (final (i, q) in p.items.indexed) ...[
      const Divider(),
      body('${i + 1}. ${q.prompt}'),
      if (q.dots case final dots?)
        frame(dots.$1, dots.$2, square: q.goal == LessonGoal.patterns),
      Text('Your answer: ${p.answers[i]?.last ?? "Skipped"}'),
      note(q.why),
    ],
    primary('Try another quiz', () {
      top();
      update(p.retry);
    }),
  ];
}
