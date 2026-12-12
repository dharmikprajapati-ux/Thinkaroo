import 'package:material_ui/material_ui.dart';

import 'learning.dart';

void main() => runApp(const Thinkaroo());

const ink = Color(0xff193951);
const teal = Color(0xff00685e);

class Thinkaroo extends StatelessWidget {
  const Thinkaroo({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: teal, primary: teal),
      scaffoldBackgroundColor: const Color(0xfffffaf0),
    ),
    home: const Lesson(),
  );
}

class Lesson extends StatefulWidget {
  const Lesson({super.key});
  @override
  State<Lesson> createState() => _LessonState();
}

class _LessonState extends State<Lesson> {
  final sessions = {for (final m in Mode.values) m: Session(m)};
  final positions = {for (final m in Mode.values) m: 0};
  Mode mode = Mode.practice;
  Session get session => sessions[mode]!;
  int get index => positions[mode]!;
  bool get quiz => mode == Mode.quiz;
  int? selection;
  int removed = 0;

  void go(int position) => setState(() {
    positions[mode] = position;
    selection = null;
    removed = 0;
  });

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          key: ValueKey((mode, index, session.submitted)),
          padding: const EdgeInsets.all(18),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Column(
              children: [
                const Text(
                  'Thinkaroo',
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w900,
                    color: ink,
                  ),
                ),
                const SizedBox(height: 18),
                SegmentedButton<Mode>(
                  segments: const [
                    ButtonSegment(
                      value: Mode.practice,
                      label: Text('Practice'),
                    ),
                    ButtonSegment(value: Mode.quiz, label: Text('Quiz')),
                  ],
                  selected: {mode},
                  onSelectionChanged: (values) {
                    mode = values.first;
                    go(index);
                  },
                ),
                const SizedBox(height: 24),
                if (session.submitted) ...results() else ...question(),
              ],
            ),
          ),
        ),
      ),
    ),
  );

  List<Widget> question() {
    final a = session.attempts[index];
    final s = a.story;
    final n = session.attempts.length;
    final last = index == n - 1;
    final selected = quiz ? a.last : selection;
    final mat = Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xffdcf4ed),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        children: [
          Text(
            s.text,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: ink,
            ),
          ),
          const SizedBox(height: 16),
          Semantics(
            label: '${s.start} objects at the start, $removed moved away',
            child: ExcludeSemantics(
              child: Wrap(
                alignment: WrapAlignment.center,
                children: [
                  for (int i = 0; i < s.start; i++)
                    Opacity(
                      opacity: i < s.start - removed ? 1 : .2,
                      child: Text(
                        s.picture,
                        style: const TextStyle(fontSize: 36),
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (!quiz && !s.join && !a.complete)
            Wrap(
              alignment: WrapAlignment.center,
              children: [
                TextButton(
                  onPressed: removed < s.start
                      ? () => setState(() => removed++)
                      : null,
                  child: const Text('Move one away'),
                ),
                TextButton(
                  onPressed: removed > 0
                      ? () => setState(() => removed--)
                      : null,
                  child: const Text('Undo'),
                ),
              ],
            ),
        ],
      ),
    );
    final controls = Column(
      children: [
        if (a.complete)
          message(
            '${a.correct ? "You got it!" : "Let’s look together."}\n${s.worked}',
          )
        else ...[
          if (a.hinted) message(a.prompt),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              for (final v in s.choices)
                ChoiceChip(
                  label: Text(
                    '$v',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  padding: const EdgeInsets.all(12),
                  selected: v == selected,
                  onSelected: (_) => setState(() {
                    if (quiz) {
                      session.answer(index, v);
                    } else {
                      selection = v;
                    }
                  }),
                ),
            ],
          ),
        ],
        const SizedBox(height: 18),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(190, 54)),
          onPressed: !quiz && !a.complete && selection == null
              ? null
              : () {
                  if (!quiz && !a.complete) {
                    setState(() {
                      session.answer(index, selection!);
                      selection = null;
                    });
                  } else if (!last) {
                    go(index + 1);
                  } else {
                    setState(session.submit);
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
      Text(
        'GRADE 1   •   MATH      ${index + 1} / $n',
        style: const TextStyle(color: teal, fontWeight: FontWeight.bold),
      ),
      const SizedBox(height: 16),
      LayoutBuilder(
        builder: (_, box) => box.maxWidth >= 650
            ? Row(
                children: [
                  Expanded(child: mat),
                  const SizedBox(width: 20),
                  Expanded(child: controls),
                ],
              )
            : Column(children: [mat, const SizedBox(height: 22), controls]),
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
    message('First try: ${session.firstScore} / ${session.attempts.length}'),
    Text('Final answers correct: ${session.score}'),
    for (final a in session.attempts)
      ListTile(
        leading: Text(a.story.picture, style: const TextStyle(fontSize: 28)),
        title: Text(a.story.worked),
        subtitle: Text(
          a.last == null
              ? 'Skipped'
              : 'Your answers: ${a.answers.join(" → ")}${a.hinted ? " · Hint used" : ""}',
        ),
      ),
    FilledButton(
      onPressed: () {
        sessions[mode] = Session(mode);
        go(0);
      },
      child: const Text('Try again'),
    ),
  ];
}
