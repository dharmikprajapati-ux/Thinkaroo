import 'package:material_ui/material_ui.dart';

import 'progress.dart';
import 'progress_ring.dart';
import 'sprint_page.dart';
import 'subtraction.dart';

const _ink = Color(0xff153956),
    _teal = Color(0xff006c61),
    _mint = Color(0xffddf7ed),
    _gold = Color(0xffffd36c),
    _sky = Color(0xffe9f3ff);

class SubtractionTile extends StatefulWidget {
  const SubtractionTile(this.progress, this.save, {super.key, this.speak});
  final Progress progress;
  final VoidCallback save;
  final ValueChanged<String>? speak;
  @override
  State<SubtractionTile> createState() => _SubtractionTileState();
}

class _SubtractionTileState extends State<SubtractionTile> {
  @override
  Widget build(BuildContext context) {
    final r = widget.progress.subtraction;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Material(
        color: const Color(0xfffff0c9),
        borderRadius: BorderRadius.circular(20),
        child: ListTile(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          contentPadding: const EdgeInsets.symmetric(
            vertical: 7,
            horizontal: 13,
          ),
          leading: const Icon(
            Icons.route_rounded,
            color: Color(0xff975213),
            size: 32,
          ),
          title: const Text(
            'Subtraction challenge',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: _ink,
            ),
          ),
          subtitle: Text(
            r.finished
                ? 'Review   •   Core ${r.score(stretch: false)}/14   •   Stretch ${r.score(stretch: true)}/6'
                : r.answers.isEmpty
                ? '20 questions  •  Up to 30  •  No timer'
                : 'Resume at question ${r.answers.length + 1} of 20',
            style: const TextStyle(color: _ink),
          ),
          trailing: r.answers.isEmpty
              ? const Icon(
                  Icons.play_circle_fill_rounded,
                  color: _teal,
                  size: 30,
                )
              : ProgressRing(r.answers.length, 20),
          onTap: () async {
            widget.speak?.call('');
            await Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => SubtractionPage(
                  widget.progress,
                  widget.save,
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
      ),
    );
  }
}

class SubtractionPage extends StatefulWidget {
  const SubtractionPage(this.progress, this.save, {super.key, this.speak});
  final Progress progress;
  final ValueChanged<String>? speak;
  final VoidCallback save;
  @override
  State<SubtractionPage> createState() => _SubtractionPageState();
}

class _SubtractionPageState extends State<SubtractionPage> {
  SubtractionRound get round => widget.progress.subtraction;
  final scroll = ScrollController();
  String? selected;
  final jumps = ['', '', ''];
  int active = 0;
  bool failed = false;
  @override
  void dispose() {
    scroll.dispose();
    super.dispose();
  }

  void persist() {
    try {
      widget.save();
      failed = false;
    } catch (_) {
      failed = true;
    }
    widget.speak?.call('');
    selected = null;
    jumps.fillRange(0, 3, '');
    active = 0;
    if (scroll.hasClients) scroll.jumpTo(0);
    setState(() {});
  }

  String say(String text) => text
      .replaceAll('□', 'blank')
      .replaceAll('−', ' minus ')
      .replaceAll('=', ' equals ')
      .replaceAll('+', ' plus ');
  Widget read(String text) => IconButton(
    tooltip: 'Read aloud',
    icon: const Icon(Icons.volume_up_rounded, color: _teal),
    onPressed: () => widget.speak!(say(text)),
  );
  Widget headline(String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: Text(
      value,
      textAlign: TextAlign.center,
      style: const TextStyle(
        color: _ink,
        fontSize: 23,
        height: 1.3,
        fontWeight: FontWeight.w900,
      ),
    ),
  );
  Widget note(String value) => Text(
    value,
    textAlign: TextAlign.center,
    style: const TextStyle(
      color: _ink,
      fontSize: 17,
      height: 1.35,
      fontWeight: FontWeight.w600,
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Subtraction'),
        actions: [ProgressRing(round.answers.length, 20)],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 660),
            child: SingleChildScrollView(
              controller: scroll,
              padding: const EdgeInsets.all(12),
              child: Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(26),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: failed
                        ? [
                            headline('Let’s save your work'),
                            note(
                              'Your last answer is still here. Try saving again.',
                            ),
                            const SizedBox(height: 14),
                            FilledButton(
                              onPressed: persist,
                              child: const Text('Retry saving'),
                            ),
                          ]
                        : round.finished
                        ? review()
                        : play(round.items[round.answers.length]),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> play(ChallengeItem q) {
    final ready = q.bridge == null
        ? selected != null
        : jumps.every((s) => s.isNotEmpty);
    return [
      Row(
        children: [
          Expanded(
            child: Text(
              '${q.number} of 20   •   ${q.topic}',
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 16,
                color: _teal,
              ),
            ),
          ),
          if (widget.speak != null)
            read(
              [
                q.prompt,
                if (q.bridge != null) 'Enter both jumps, then the total.',
                for (final (i, value) in q.choices.indexed)
                  '${"ABCD"[i]}. $value',
              ].join('. '),
            ),
        ],
      ),
      if (q.stretch)
        const Text(
          '★  Stretch problem',
          style: TextStyle(
            color: Color(0xff8e4b00),
            fontWeight: FontWeight.w800,
          ),
        ),
      const SizedBox(height: 8),
      Row(
        children: [
          for (int i = 0; i < 4; i++)
            Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 2),
                height: 7,
                decoration: BoxDecoration(
                  color: i < (q.number - 1) ~/ 5
                      ? _teal
                      : i == (q.number - 1) ~/ 5
                      ? _gold
                      : _sky,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
        ],
      ),
      if (q.symbol != null)
        Padding(
          padding: const EdgeInsets.only(top: 16),
          child: Text(
            q.symbol!,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 52),
          ),
        ),
      headline(q.prompt),
      if (q.line != null) ...[
        _NumberLine(q, key: ValueKey(q.number)),
        const SizedBox(height: 8),
        note('Tap the spaces to mark your hops.'),
        const SizedBox(height: 10),
      ],
      if (q.parts case final parts?) ...[
        _box('${parts.whole}', _sky),
        const SizedBox(height: 5),
        Row(
          children: [
            Expanded(flex: parts.part, child: _box('${parts.part}', _mint)),
            const SizedBox(width: 5),
            Expanded(flex: parts.whole - parts.part, child: _box('?', _gold)),
          ],
        ),
        const SizedBox(height: 10),
      ],
      if (q.bridge != null) ...bridge(q) else choices(q),
      const SizedBox(height: 14),
      FilledButton.icon(
        onPressed: !ready
            ? null
            : () {
                if (round.answers.length + 1 != q.number) return;
                round.answers.add(
                  selected ?? '${jumps[0]} + ${jumps[1]} = ${jumps[2]}',
                );
                persist();
              },
        label: Text(q.number == 20 ? 'Submit all 20' : 'Next question'),
        icon: Icon(
          q.number == 20 ? Icons.flag_rounded : Icons.arrow_forward_rounded,
        ),
      ),
      if ((q.number - 1) % 5 == 0)
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(
            q.number == 1
                ? 'Take a break'
                : '${q.number - 1} of 20 complete • Take a break',
          ),
        ),
    ];
  }

  Widget choices(ChallengeItem q) => LayoutBuilder(
    builder: (_, box) {
      final grid =
          q.choices.every((s) => s.length <= 2) &&
          box.maxWidth >= 245 &&
          MediaQuery.textScalerOf(context).scale(20) < 30;
      return Wrap(
        runSpacing: 9,
        spacing: 10,
        children: [
          for (final (i, v) in q.choices.indexed)
            SizedBox(
              width: grid ? (box.maxWidth - 10) / 2 : box.maxWidth,
              child: Semantics(
                selected: v == selected,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    backgroundColor: v == selected
                        ? _mint
                        : const Color(0xfff6faff),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(17),
                    ),
                    side: BorderSide(
                      width: 2,
                      color: v == selected ? _teal : const Color(0xffdce9f3),
                    ),
                  ),
                  onPressed: () => setState(() => selected = v),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 16,
                        backgroundColor: v == selected ? _teal : _sky,
                        child: Text(
                          'ABCD'[i],
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            color: v == selected ? Colors.white : _ink,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          v,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: grid ? 25 : 19,
                            color: _ink,
                            fontWeight: FontWeight.w800,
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
    },
  );

  Widget _box(String value, Color color) => Container(
    padding: const EdgeInsets.symmetric(vertical: 9),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Text(
      value,
      textAlign: TextAlign.center,
      style: const TextStyle(
        color: _ink,
        fontWeight: FontWeight.w900,
        fontSize: 21,
      ),
    ),
  );

  List<Widget> bridge(ChallengeItem q) {
    final b = q.bridge!;
    Widget field(int index) => Expanded(
      child: Semantics(
        selected: index == active,
        label: ['First jump', 'Second jump', 'Total'][index],
        child: OutlinedButton(
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            minimumSize: const Size(0, 52),
            side: BorderSide(
              color: index == active ? _teal : const Color(0xffbed2de),
              width: 2,
            ),
            backgroundColor: index == active ? _mint : Colors.white,
          ),
          onPressed: () => setState(() => active = index),
          child: Text(
            jumps[index].isEmpty ? '?' : jumps[index],
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              color: _ink,
              fontSize: 22,
            ),
          ),
        ),
      ),
    );
    Widget key(String value) => Expanded(
      child: Padding(
        padding: const EdgeInsets.all(3),
        child: FilledButton(
          style: FilledButton.styleFrom(
            padding: EdgeInsets.zero,
            backgroundColor: value == 'Next' ? _teal : _sky,
            foregroundColor: value == 'Next' ? Colors.white : _ink,
            minimumSize: const Size(0, 48),
          ),
          onPressed: () => setState(() {
            if (value == 'Next') {
              active = (active + 1) % 3;
              return;
            }
            final old = jumps[active];
            if (value == 'Clear') {
              jumps[active] = '';
              return;
            }
            final next = int.parse(old + value);
            if (next <= 30) jumps[active] = '$next';
          }),
          child: value == 'Clear'
              ? const Icon(Icons.backspace_rounded, semanticLabel: 'Clear')
              : value == 'Next'
              ? const Text(
                  'Next box',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                )
              : Text(
                  value,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),
        ),
      ),
    );
    return [
      Row(
        children: [
          for (final (i, v) in [b.from, b.via, b.to].indexed) ...[
            Expanded(child: _box('$v', i == 1 ? _gold : _sky)),
            if (i < 2)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Icon(
                  Icons.arrow_forward_rounded,
                  size: active == i || active == 2 ? 32 : 24,
                  color: active == i || active == 2 ? _teal : Colors.blueGrey,
                ),
              ),
          ],
        ],
      ),
      const SizedBox(height: 12),
      note('First jump + second jump = total'),
      const SizedBox(height: 8),
      Row(
        children: [
          field(0),
          const Text('  +  '),
          field(1),
          const Text('  =  '),
          field(2),
        ],
      ),
      const SizedBox(height: 8),
      Text(
        [
          'Hop from ${b.from} to ${b.via}. How far?',
          'Hop from ${b.via} to ${b.to}. How far?',
          'How far did you jump in all?',
        ][active],
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: _teal,
          fontWeight: FontWeight.bold,
          fontSize: 16,
        ),
      ),
      const SizedBox(height: 6),
      for (final row in [
        ['1', '2', '3'],
        ['4', '5', '6'],
        ['7', '8', '9'],
        ['Clear', '0', 'Next'],
      ])
        Row(children: [for (final v in row) key(v)]),
    ];
  }

  List<Widget> review() {
    final core = round.score(stretch: false),
        stretch = round.score(stretch: true);
    final missed = round.items.where((q) => !round.correct(q));
    return [
      Cheer(
        still: widget.progress.still || MediaQuery.disableAnimationsOf(context),
        mascot: widget.progress.mascot,
      ),
      headline('You finished all 20!'),
      Row(
        children: [
          Expanded(child: _box('Core\n$core / 14', _mint)),
          const SizedBox(width: 8),
          Expanded(child: _box('Stretch\n$stretch / 6', _gold)),
        ],
      ),
      const SizedBox(height: 14),
      note(
        missed.isEmpty
            ? 'Every answer is right! Tap a question to see the steps.'
            : 'Tap a question to see the steps. Let’s look at ${missed.first.topic.toLowerCase()} first.',
      ),
      const SizedBox(height: 12),
      FilledButton.icon(
        onPressed: () {
          round.next();
          persist();
        },
        icon: const Icon(Icons.refresh_rounded),
        label: const Text('Play with new numbers'),
      ),
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Done for now'),
      ),
      for (final q in [...missed, ...round.items.where(round.correct)])
        ExpansionTile(
          key: ValueKey(q.number),
          tilePadding: EdgeInsets.zero,
          leading: Icon(
            round.correct(q)
                ? Icons.check_circle
                : Icons.lightbulb_outline_rounded,
            color: round.correct(q) ? _teal : const Color(0xff995b14),
          ),
          title: Text(
            '${q.number}. ${q.prompt}',
            style: const TextStyle(color: _ink, fontWeight: FontWeight.w700),
          ),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _sky,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (!round.correct(q))
                    Text(
                      'You chose  ${round.answers[q.number - 1]}',
                      style: const TextStyle(fontSize: 16),
                    ),
                  Text(
                    'Answer  ${q.key}',
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                      color: _teal,
                    ),
                  ),
                  const SizedBox(height: 10),
                  for (final (i, step) in q.steps.split('\n').indexed)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Text(
                        '${i + 1}.  $step',
                        style: const TextStyle(
                          fontSize: 17,
                          height: 1.3,
                          color: _ink,
                        ),
                      ),
                    ),
                  if (widget.speak != null)
                    read('${q.prompt} Answer. ${q.key}. ${q.steps}'),
                ],
              ),
            ),
          ],
        ),
    ];
  }
}

// Mark spaces manually. No automatic counting or hints during the challenge.
class _NumberLine extends StatefulWidget {
  const _NumberLine(this.item, {super.key});
  final ChallengeItem item;
  @override
  State<_NumberLine> createState() => _NumberLineState();
}

class _NumberLineState extends State<_NumberLine> {
  final marked = <int>{};
  @override
  Widget build(BuildContext context) {
    final l = widget.item.line!;
    final count = l.high - l.low;
    final forward = l.other != null && l.other! > l.mark;
    final origin = l.mark - l.low;
    final next =
        (forward
                ? Iterable.generate(count - origin, (i) => origin + i)
                : Iterable.generate(origin, (i) => origin - i - 1))
            .where((i) => !marked.contains(i))
            .firstOrNull;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 12),
      decoration: BoxDecoration(
        color: _sky,
        borderRadius: BorderRadius.circular(18),
      ),
      child: LayoutBuilder(
        builder: (_, box) {
          final gap = (box.maxWidth - 24) / count;
          final stagger = gap < 30;
          return Column(
            children: [
              SizedBox(
                height: stagger ? 106 : 88,
                child: Stack(
                  children: [
                    for (int i = 0; i < count; i++)
                      Positioned(
                        left: 12 + i * gap,
                        width: gap,
                        top: 0,
                        height: 60,
                        child: Semantics(
                          button: true,
                          selected: marked.contains(i),
                          label:
                              'Space between ${l.low + i} and ${l.low + i + 1}',
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => setState(() {
                              if (!marked.remove(i)) marked.add(i);
                            }),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                if (marked.contains(i))
                                  ClipRect(
                                    child: Align(
                                      alignment: Alignment.topCenter,
                                      heightFactor: .5,
                                      child: Container(
                                        height: 42,
                                        decoration: BoxDecoration(
                                          color: _mint,
                                          border: Border.all(
                                            color: _teal,
                                            width: 2.5,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                Container(height: 3, color: _ink),
                                const SizedBox(height: 16),
                              ],
                            ),
                          ),
                        ),
                      ),
                    for (int i = 0; i <= count; i++)
                      Positioned(
                        left: gap * i,
                        top: 33,
                        width: 24,
                        child: IgnorePointer(
                          child: Column(
                            children: [
                              Container(width: 2, height: 18, color: _ink),
                              SizedBox(height: stagger && i.isOdd ? 26 : 4),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  '${i + l.low}',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w900,
                                    color: (i + l.low) % 10 == 0 ? _teal : _ink,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    for (final number in [l.mark, ?l.other])
                      Positioned(
                        left: (number - l.low) * gap + 6,
                        top: 36,
                        child: IgnorePointer(
                          child: Container(
                            width: 12,
                            height: 12,
                            decoration: const BoxDecoration(
                              color: _teal,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Wrap(
                alignment: WrapAlignment.center,
                children: [
                  TextButton.icon(
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Mark next space'),
                    onPressed: next == null
                        ? null
                        : () => setState(() => marked.add(next)),
                  ),
                  IconButton(
                    tooltip: 'Undo last mark',
                    icon: const Icon(Icons.undo),
                    onPressed: marked.isEmpty
                        ? null
                        : () => setState(() => marked.remove(marked.last)),
                  ),
                  IconButton(
                    tooltip: 'Clear marks',
                    icon: const Icon(Icons.refresh),
                    onPressed: marked.isEmpty
                        ? null
                        : () => setState(marked.clear),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
