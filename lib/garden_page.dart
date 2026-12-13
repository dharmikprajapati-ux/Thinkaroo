import 'package:material_ui/material_ui.dart';

import 'course.dart';
import 'lesson_visual.dart';
import 'garden.dart';
import 'garden_art.dart';
import 'progress.dart';

const _ink = Color(0xff143953);
const _green = Color(0xff006c5e);

class GardenTile extends StatelessWidget {
  const GardenTile(
    this.garden, {
    super.key,
    required this.open,
    required this.still,
  });
  final Garden garden;
  final bool still;
  final VoidCallback open;

  @override
  Widget build(BuildContext context) {
    final count = garden.plots.length;
    final ready = garden.plots.values.any(
      (plot) => plot.ready(DateTime.now().millisecondsSinceEpoch),
    );
    final text = garden.active
        ? 'Keep growing • ${garden.growth}/3'
        : ready
        ? 'Try a skill again'
        : count == 0
        ? 'Grow a flower in 3 questions'
        : '$count of 13 spots in bloom';
    return Material(
      color: const Color(0xfffffbef),
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: open,
        borderRadius: BorderRadius.circular(22),
        child: Row(
          children: [
            SizedBox(
              width: MediaQuery.sizeOf(context).width < 400 ? 88 : 130,
              child: GardenScene(
                garden,
                still: still,
                compact: true,
                focus: garden.active || count == 0 ? garden.chapter : null,
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Math Garden',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: _green,
                      ),
                    ),
                    Text(
                      text,
                      style: const TextStyle(
                        color: _ink,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: _green),
            const SizedBox(width: 6),
          ],
        ),
      ),
    );
  }
}

class GardenPage extends StatefulWidget {
  const GardenPage(
    this.progress,
    this.save, {
    super.key,
    this.unit,
    this.speak,
  });
  final Progress progress;
  final VoidCallback save;
  final int? unit;
  final ValueChanged<String>? speak;
  @override
  State<GardenPage> createState() => _GardenPageState();
}

class _GardenPageState extends State<GardenPage> {
  Garden get g => widget.progress.garden;
  late int unit =
      widget.unit ?? g.suggest(widget.progress.course, DateTime.now());
  Flower seed = Flower.sunny;
  bool finished = false, failed = false;
  final scroll = ScrollController();

  @override
  void dispose() {
    scroll.dispose();
    super.dispose();
  }

  void change(VoidCallback fn) {
    widget.speak?.call('');
    fn();
    try {
      widget.save();
      failed = false;
    } catch (_) {
      failed = true;
    }
    if (scroll.hasClients) scroll.jumpTo(0);
    setState(() {});
  }

  Widget heading(String s) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 10),
    child: Text(
      s,
      textAlign: TextAlign.center,
      style: const TextStyle(
        color: _ink,
        fontSize: 24,
        fontWeight: FontWeight.w900,
      ),
    ),
  );
  Widget copy(String s) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Text(
      s,
      textAlign: TextAlign.center,
      style: const TextStyle(color: _ink, fontSize: 17, height: 1.35),
    ),
  );
  Widget action(String label, VoidCallback tap) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: FilledButton(
      onPressed: tap,
      child: Text(label, textAlign: TextAlign.center),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final still =
        widget.progress.still || MediaQuery.disableAnimationsOf(context);
    return Scaffold(
      backgroundColor: const Color(0xffecf8f1),
      appBar: AppBar(
        backgroundColor: const Color(0xffecf8f1),
        title: const Text('Math Garden'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: SingleChildScrollView(
              controller: scroll,
              padding: const EdgeInsets.all(14),
              child: Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(26),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      GardenScene(
                        g,
                        still: still,
                        focus: g.active ? g.chapter : null,
                      ),
                      if (failed) ...[
                        copy('Your garden could not be saved.'),
                        action('Retry saving', () => change(() {})),
                      ] else if (g.active)
                        ...play()
                      else if (finished) ...[
                        heading('You grew ${g.flower.label}!'),
                        copy(
                          '${units[g.chapter - 1]} • ${g.plots.length} of 13 spots in bloom',
                        ),
                        copy(
                          'Your garden is saved. Take a break and come back whenever you like.',
                        ),
                        action('Done for now', () => Navigator.pop(context)),
                      ] else
                        ...setup(),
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

  List<Widget> setup() {
    final plot = g.plots[unit];
    final due = plot?.ready(DateTime.now().millisecondsSinceEpoch) ?? false;
    return [
      heading('3 questions • ${units[unit - 1]}'),
      copy('Pick a flower or keep this one.'),
      Row(
        children: [
          for (final flower in Flower.values)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: Semantics(
                  selected: seed == flower,
                  button: true,
                  child: Material(
                    borderRadius: BorderRadius.circular(16),
                    color: seed == flower
                        ? const Color(0xffc6f3dc)
                        : const Color(0xfff3f6fa),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => setState(() => seed = flower),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Column(
                          children: [
                            FlowerIcon(flower),
                            Text(
                              flower.label,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: _ink,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Icon(
                              seed == flower
                                  ? Icons.check_circle
                                  : Icons.circle_outlined,
                              color: _green,
                              size: 19,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
      const SizedBox(height: 16),
      DropdownButtonFormField<int>(
        initialValue: unit,
        isExpanded: true,
        decoration: const InputDecoration(labelText: 'Chapter spot'),
        items: [
          for (int i = 1; i <= units.length; i++)
            DropdownMenuItem(
              value: i,
              child: Text(
                '${g.plots[i]?.flower.label ?? '#$i'} • ${units[i - 1]}',
                overflow: TextOverflow.ellipsis,
              ),
            ),
        ],
        onChanged: (v) {
          if (v != null) setState(() => unit = v);
        },
      ),
      if (due)
        copy(
          'Remember “${taskFor(unit, plot!.review!, plot.variant).topic}”? Try it again.',
        ),
      copy(
        plot == null
            ? 'Three questions grow one flower. Take your time.'
            : 'Your ${plot.flower.label} grows here. Finish three questions to plant ${seed.label} in its place.',
      ),
      action(
        'Plant ${seed.label}',
        () => change(
          () => g.plant(
            unit,
            seed,
            widget.progress.course[unit - 1],
            DateTime.now(),
          ),
        ),
      ),
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Maybe later'),
      ),
    ];
  }

  List<Widget> play() {
    final q = g.question;
    final hint = g.pick != null && !g.feedback;
    return [
      copy('${units[g.chapter - 1]} • ${g.turn + 1} of 3'),
      if (g.feedback)
        Semantics(
          liveRegion: true,
          child: heading(
            g.correct
                ? ['A sprout!', 'A bud!', 'Your flower bloomed!'][g.turn]
                : 'Let’s see how it works.',
          ),
        ),
      heading(q.prompt),
      LessonVisual(
        q,
        still: widget.progress.still || MediaQuery.disableAnimationsOf(context),
      ),
      if (widget.speak != null)
        IconButton(
          tooltip: 'Read aloud',
          icon: const Icon(Icons.volume_up_rounded, color: _green),
          onPressed: () => widget.speak!(
            [
              q.spoken,
              if (hint) q.tip,
              if (g.feedback) q.explanation,
            ].join('. ').replaceAll('□', 'blank').replaceAll('−', ' minus '),
          ),
        ),
      if (g.feedback) ...[
        copy(
          '${g.correct ? 'You got it!' : 'Answer: ${q.key}'}\n${q.explanation}',
        ),
        action(
          g.turn == 2 ? 'See my garden' : 'Next question',
          () => change(() => finished = g.advance(DateTime.now())),
        ),
      ] else ...[
        if (hint)
          Semantics(liveRegion: true, child: copy('${q.tip} Try again.')),
        for (final (index, value) in q.options.indexed)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: FilledButton(
              onPressed: g.pick == index
                  ? null
                  : () => change(() => g.answer(index)),
              child: Text(value, style: const TextStyle(fontSize: 19)),
            ),
          ),
      ],
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Save and leave'),
      ),
    ];
  }
}
