import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'coin_lab.dart';
import 'progress.dart';
import 'quiz_coach.dart';

String coachDate(BuildContext c, DateTime d) =>
    MaterialLocalizations.of(c).formatMediumDate(d);

Future<QuizPlan?> createCoach(BuildContext context, DateTime now) {
  var skill = CoachSkill.left;
  DateTime? date;
  return showDialog<QuizPlan>(
    context: context,
    builder: (c) => StatefulBuilder(
      builder: (c, set) => AlertDialog(
        scrollable: true,
        title: const Text('Practice for my next quiz'),
        content: SizedBox(
          width: 420,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final s in CoachSkill.values)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    skill == s ? Icons.check_circle : Icons.circle_outlined,
                  ),
                  title: Text(s.title),
                  subtitle: Text(s.example),
                  onTap: () => set(() => skill = s),
                ),
              OutlinedButton.icon(
                icon: const Icon(Icons.event),
                label: Text(
                  date == null
                      ? 'Add quiz date (optional)'
                      : coachDate(c, date!),
                ),
                onPressed: () async {
                  final day = await showDatePicker(
                    context: c,
                    firstDate: now,
                    lastDate: now.add(const Duration(days: 365)),
                    initialDate: date ?? now,
                  );
                  if (day != null && c.mounted) set(() => date = day);
                },
              ),
              const Text(
                'Four questions first, then up to three guided turns. Four new questions open 48 hours later, even if the school quiz comes sooner.',
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.pop(c, QuizPlan.draw(skill, date, Random())),
            child: const Text('Assign to Today'),
          ),
        ],
      ),
    ),
  );
}

Future<String?> coachMark(BuildContext context, DateTime now) async {
  String a = '', b = '';
  DateTime day = now;
  return showDialog<String>(
    context: context,
    builder: (c) => StatefulBuilder(
      builder: (c, set) {
        final earned = int.tryParse(a) ?? -1, total = int.tryParse(b) ?? 0;
        return AlertDialog(
          scrollable: true,
          title: const Text('Returned school work'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Only enter points for this skill. Leave a mixed quiz out if you only know the total.',
              ),
              TextButton(
                onPressed: () async {
                  final d = await showDatePicker(
                    context: c,
                    firstDate: DateTime(now.year - 2),
                    lastDate: now,
                    initialDate: day,
                  );
                  if (d != null && c.mounted) set(() => day = d);
                },
                child: Text(coachDate(c, day)),
              ),
              for (final label in ['Earned', 'Possible'])
                TextField(
                  key: ValueKey(label),
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: label),
                  onChanged: (s) => set(() {
                    if (label == 'Earned') {
                      a = s;
                    } else {
                      b = s;
                    }
                  }),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: earned >= 0 && total > 0 && earned <= total
                  ? () => Navigator.pop(
                      c,
                      '${day.toIso8601String().split("T").first} • $earned/$total',
                    )
                  : null,
              child: const Text('Save result'),
            ),
          ],
        );
      },
    ),
  );
}

class CoachPage extends StatefulWidget {
  const CoachPage(this.db, {super.key});
  final ProgressStore db;
  @override
  State<CoachPage> createState() => _CoachPageState();
}

class _CoachPageState extends State<CoachPage> {
  late Progress data = widget.db.load();
  int? choice;
  bool help = false, shown = false;
  void submit() {
    final p = data.plans.last;
    if (shown) {
      setState(() {
        shown = false;
        choice = null;
      });
      return;
    }
    if (choice == null) return;
    if (p.guided) {
      setState(() => shown = true);
    }
    final guided = p.guided;
    if (help && !guided) {
      if (p.due == null) {
        p.beforeHelp = true;
      } else {
        p.afterHelp = true;
      }
    }
    p.commit(choice!, widget.db.now());
    try {
      widget.db.save(data);
    } catch (_) {
      data = widget.db.load();
      shown = false;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not save. Try again.')),
      );
    }
    setState(() {
      choice = null;
      help = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = data.plans.last;
    final ready = p.done || p.waiting(widget.db.now());
    final coins = p.skill == CoachSkill.coins;
    final q = shown
        ? p.items[p.index - 1]
        : ready
        ? null
        : p.current;
    final guided = shown || p.guided;
    final step = shown
        ? p.index - 4
        : guided
        ? p.index - 3
        : p.due == null
        ? p.index + 1
        : p.index - p.lastStart + 1;
    Widget group(int n) => Wrap(
      alignment: WrapAlignment.center,
      spacing: 6,
      runSpacing: 6,
      children: [
        for (int i = 0; i < n; i++) const CoinPhoto(Coin.nickel, size: 48),
      ],
    );
    return Scaffold(
      backgroundColor: const Color(0xffedf8f5),
      appBar: AppBar(title: const Text('Quiz Coach')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(18),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    p.skill.title,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium
                        ?.copyWith(fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 16),
                  if (q == null) ...[
                    const Icon(
                      Icons.task_alt,
                      size: 82,
                      color: Color(0xff00695f),
                    ),
                    Text(
                      p.done
                          ? 'Check complete! Share your work with a grown-up.'
                          : 'Nice work! Come back on ${coachDate(context, p.due!)} at ${TimeOfDay.fromDateTime(p.due!).format(context)}.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 22),
                    ),
                    FilledButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Back to Today'),
                    ),
                  ] else ...[
                    Text(
                      '${guided ? "Practice together" : "On your own"}  •  $step of ${guided ? 3 : 4}',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    LinearProgressIndicator(
                      value: step / (guided ? 3 : 4),
                      minHeight: 7,
                    ),
                    Card(
                      color: Colors.white,
                      child: Padding(
                        padding: const EdgeInsets.all(22),
                        child: Column(
                          children: [
                            if (coins)
                              Semantics(
                                label: '${q.count} nickels',
                                excludeSemantics: true,
                                child: p.due != null && !shown
                                    ? Column(
                                        children: [
                                          group(q.count ~/ 2),
                                          const SizedBox(height: 16),
                                          group(q.count - q.count ~/ 2),
                                        ],
                                      )
                                    : group(q.count),
                              )
                            else if (guided)
                              Wrap(
                                children: [
                                  for (int i = 0; i < q.count; i++)
                                    Icon(
                                      i < q.gone ? Icons.cancel : Icons.circle,
                                      size: 32,
                                      color: i < q.gone
                                          ? Colors.blueGrey
                                          : Colors.teal,
                                    ),
                                ],
                              ),
                            const SizedBox(height: 14),
                            Text(
                              q.ask,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            if (guided)
                              Text(
                                coins
                                    ? 'Start at 5. Add 5 for each new nickel.'
                                    : 'Cross out the ones taken away. Count what stays.',
                                textAlign: TextAlign.center,
                              ),
                          ],
                        ),
                      ),
                    ),
                    if (shown)
                      Text(
                        '${p.picks.last == q.answer ? "You got it!" : "Let’s check."} ${coins ? "${[for (int i = 1; i <= q.count; i++) i * 5].join(' → ')} cents" : "${q.count} − ${q.gone} = ${q.answer}"}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      )
                    else ...[
                      Row(
                        children: [
                          for (final n in q.options)
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.all(4),
                                child: OutlinedButton(
                                  style: OutlinedButton.styleFrom(
                                    backgroundColor: choice == n
                                        ? const Color(0xffb6f1df)
                                        : Colors.white,
                                    minimumSize: const Size(0, 68),
                                  ),
                                  onPressed: () => setState(() => choice = n),
                                  child: Text(
                                    '$n',
                                    style: const TextStyle(fontSize: 26),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      if (!guided)
                        CheckboxListTile(
                          value: help,
                          onChanged: (v) => setState(() => help = v!),
                          title: const Text('I had help'),
                        ),
                    ],
                    const SizedBox(height: 12),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 56),
                      ),
                      onPressed: choice != null || shown ? submit : null,
                      child: Text(
                        shown
                            ? 'Continue'
                            : guided
                            ? 'Check my answer'
                            : step == 4
                            ? 'Finish check'
                            : 'Next',
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
