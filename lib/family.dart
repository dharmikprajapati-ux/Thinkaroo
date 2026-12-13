import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'learning.dart';
import 'garage.dart';
import 'coach_page.dart';
import 'progress.dart';
import 'course.dart';
import 'lesson_visual.dart';

const device = MethodChannel('thinkaroo/family');

void notifyUser(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

Future<void> openFamily(BuildContext context, ProgressStore db) async {
  try {
    final exists = await device.invokeMethod<bool>('hasPin');
    if (!context.mounted || exists == null) return;
    final unlocked = await showDialog<bool>(
      context: context,
      builder: (_) => _Gate(exists),
    );
    if (!context.mounted || unlocked != true) return;
    await Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => FamilyPage(db)),
    );
  } catch (_) {
    if (context.mounted) notifyUser(context, 'Could not open the parent area.');
  }
}

Future<bool> approveRaceTime(BuildContext context) async {
  try {
    final exists = await device.invokeMethod<bool>('hasPin');
    if (!context.mounted) return false;
    if (exists != true) {
      notifyUser(context, 'Ask a grown-up to set up a PIN in Parents first.');
      return false;
    }
    return await showDialog<bool>(
          context: context,
          builder: (_) => const _Gate(true),
        ) ==
        true;
  } catch (_) {
    if (context.mounted) notifyUser(context, 'Could not check the parent PIN.');
    return false;
  }
}

class _Gate extends StatefulWidget {
  const _Gate(this.exists);
  final bool exists;
  @override
  State<_Gate> createState() => _GateState();
}

class _GateState extends State<_Gate> {
  final pin = TextEditingController();
  String? first, error;
  bool busy = false;
  @override
  void dispose() {
    pin.dispose();
    super.dispose();
  }

  Future<void> unlock() async {
    if (busy) return;
    final value = pin.text;
    if (value.length != 6) {
      setState(() => error = 'Enter six digits.');
      return;
    }
    if (!widget.exists && first == null) {
      setState(() {
        first = value;
        pin.clear();
        error = null;
      });
      return;
    }
    if (first != null && first != value) {
      setState(() {
        first = null;
        pin.clear();
        error = 'PINs did not match. Start again.';
      });
      return;
    }
    setState(() => busy = true);
    try {
      final ok = await device.invokeMethod<bool>(
        widget.exists ? 'unlock' : 'createPin',
        value,
      );
      if (!mounted) return;
      if (ok == true) {
        Navigator.pop(context, true);
        return;
      }
      error = 'Check the PIN. After five misses, wait a minute.';
    } catch (_) {
      error = 'Keychain unavailable. Try again.';
    }
    if (mounted) {
      setState(() {
        busy = false;
        pin.clear();
      });
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    scrollable: true,
    title: Text(
      widget.exists
          ? 'Parent PIN'
          : first == null
          ? 'Set a parent PIN'
          : 'Confirm your PIN',
    ),
    content: Column(
      children: [
        if (!widget.exists)
          const Text(
            'Grown-ups only. Choose six digits you can remember. This prototype has no PIN recovery.',
          ),
        TextField(
          controller: pin,
          autofocus: true,
          obscureText: true,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          maxLength: 6,
          onSubmitted: (_) => unlock(),
          decoration: InputDecoration(
            labelText: 'Six-digit PIN',
            errorText: error,
            errorMaxLines: 3,
          ),
        ),
      ],
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: busy ? null : unlock,
        child: Text(widget.exists ? 'Unlock' : 'Continue'),
      ),
    ],
  );
}

class FamilyPage extends StatefulWidget {
  const FamilyPage(this.db, {super.key});
  final ProgressStore db;
  @override
  State<FamilyPage> createState() => _FamilyPageState();
}

class _FamilyPageState extends State<FamilyPage> with WidgetsBindingObserver {
  ProgressStore get db => widget.db;
  late final runs = db.recent();
  late final suggestion = recommend(runs.map((r) => r.session));
  late Topic topic = suggestion?.addition == true ? Topic.add : Topic.subtract;
  late Progress progress = db.load();
  late int seed = progress.sessions[Mode.practice]!.round + 1;
  late List<SchoolMark> marks = db.school();
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused && mounted) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  Future<void> vehicleSettings() async {
    final next = db.load();
    final g = next.garage;
    final cars = {...g.availableCars};
    bool earn = g.earnVehicles;
    final save = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, refresh) => AlertDialog(
          title: const Text('Vehicle access'),
          content: SizedBox(
            width: 440,
            child: ListView(
              shrinkWrap: true,
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Earn cars by racing'),
                  subtitle: Text(
                    earn
                        ? 'Fast races unlock the next locked vehicle.'
                        : 'Only a parent can unlock vehicles.',
                  ),
                  value: earn,
                  onChanged: (v) => refresh(() => earn = v),
                ),
                Text(
                  '${cars.length} of ${g.order.length} available • Changes keep paint, parts, scores and race limits.',
                ),
                Wrap(
                  children: [
                    TextButton(
                      onPressed: () => refresh(() => cars.addAll(g.order)),
                      child: const Text('Unlock all'),
                    ),
                    TextButton(
                      onPressed: () => refresh(() {
                        cars
                          ..clear()
                          ..add(Vehicle.car);
                        earn = false;
                      }),
                      child: const Text('Reset to starter'),
                    ),
                  ],
                ),
                for (final v in g.order)
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text('${v.badge}  ${v.label}'),
                    value: cars.contains(v),
                    onChanged: v == Vehicle.car
                        ? null
                        : (yes) => refresh(() {
                            if (yes == true) {
                              cars.add(v);
                            } else {
                              cars.remove(v);
                            }
                          }),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Save access'),
            ),
          ],
        ),
      ),
    );
    if (!mounted || save != true) return;
    g.setAccess(cars, earn: earn);
    update(() => db.save(next));
  }

  Future<void> rallySettings() async {
    final next = db.load();
    final g = next.garage;
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, refresh) {
          Widget picker(
            String label,
            int current,
            List<int> choices,
            ValueChanged<int> change,
          ) => Row(
            children: [
              Expanded(child: Text(label)),
              DropdownButton<int>(
                value: current,
                items: [
                  for (final i in choices)
                    DropdownMenuItem(value: i, child: Text('$i')),
                ],
                onChanged: (i) {
                  if (i != null) refresh(() => change(i));
                },
              ),
            ],
          );
          return AlertDialog(
            scrollable: true,
            title: const Text('Race limits'),
            content: SizedBox(
              width: 430,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Each start counts, even if the race is closed. Pausing stops the clock. When either limit runs out, your PIN starts a new allowance on this device.',
                  ),
                  picker(
                    'Race starts',
                    g.games,
                    List.generate(50, (i) => i + 1),
                    (n) => g.games = n,
                  ),
                  picker(
                    'Active minutes',
                    g.minutes,
                    List.generate(120, (i) => i + 1),
                    (n) => g.minutes = n,
                  ),
                  const Divider(),
                  const Text(
                    'Allowed chapters',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const Text(
                    'Choose at least one. Selecting fewer than 13 turns off General and warm-ups.',
                  ),
                  Wrap(
                    children: [
                      TextButton(
                        onPressed: () => refresh(
                          () => g.chapters.addAll(
                            List.generate(units.length, (i) => i + 1),
                          ),
                        ),
                        child: const Text('Select all'),
                      ),
                      TextButton(
                        onPressed: () => refresh(g.chapters.clear),
                        child: const Text('Clear'),
                      ),
                    ],
                  ),
                  for (final (i, name) in units.indexed)
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text('${i + 1}. $name'),
                      value: g.chapters.contains(i + 1),
                      onChanged: (yes) => refresh(() {
                        if (yes == true) {
                          g.chapters.add(i + 1);
                        } else {
                          g.chapters.remove(i + 1);
                        }
                      }),
                    ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: g.chapters.isEmpty
                    ? null
                    : () => Navigator.pop(ctx, true),
                child: const Text('Save & reset allowance'),
              ),
            ],
          );
        },
      ),
    );
    if (saved != true || !mounted) return;
    g.renew();
    update(() => db.save(next));
  }

  Future<void> editDriver() async {
    var name = progress.driver;
    final value = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        scrollable: true,
        title: const Text('Student nickname'),
        content: TextFormField(
          initialValue: name,
          maxLength: 10,
          autofocus: true,
          enableSuggestions: false,
          autocorrect: false,
          decoration: const InputDecoration(
            helperText: 'Use a nickname, not a full name.',
            helperMaxLines: 2,
          ),
          onChanged: (v) => name = v,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, name.trim()),
            child: const Text('Save nickname'),
          ),
        ],
      ),
    );
    if (value != null && mounted) {
      update(() {
        final next = db.load()
          ..welcomed = true
          ..driver = value.isEmpty ? 'Pip' : value;
        db.save(next);
      });
    }
  }

  Future<bool> confirm(String title, String detail) async =>
      await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(title),
          content: Text(detail),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Delete'),
            ),
          ],
        ),
      ) ??
      false;

  void update(VoidCallback write) {
    try {
      write();
      setState(() {
        progress = db.load();
        marks = db.school();
      });
    } catch (_) {
      notifyUser(context, 'Could not save changes. Please try again.');
    }
  }

  void assign(Topic choice) {
    final next = db.load();
    if (next.pendingSet != null) {
      notifyUser(context, "Finish the current chapter set first.");
      return;
    }
    if (next.queued != null) {
      notifyUser(context, 'Remove the waiting set before assigning another.');
      return;
    }
    final round = next.sessions[Mode.practice]!.round + 1;
    next.queued = Session.withItems(
      Mode.practice,
      choice.paper(seed).take(3).toList(),
      round: round,
      assignment: choice,
    );
    final start = next.canStart;
    if (start) next.startAssignment();
    update(() => db.save(next));
    if (progress.queued != null ||
        progress.sessions[Mode.practice]!.assignment != null) {
      notifyUser(
        context,
        start ? 'Ready in Practice.' : 'Queued after the current practice.',
      );
      setState(() => seed++);
    }
  }

  Future<void> printSet(List<Story> stories) async {
    try {
      final shown = await device.invokeMethod<bool>('print', [
        for (final s in stories) s.text,
        for (final s in stories) s.worked,
      ]);
      if (shown != true && mounted) {
        notifyUser(context, 'Printing unavailable.');
      }
    } catch (_) {
      if (mounted) notifyUser(context, 'Could not open the print dialog.');
    }
  }

  Future<void> edit([SchoolMark? old]) async {
    final mark = await showDialog<SchoolMark>(
      context: context,
      builder: (_) => _MarkEditor(old, marks, db.now()),
    );
    if (mark != null && mounted) update(() => db.changeMark(mark));
  }

  String day(int millis) =>
      MaterialLocalizations.of(context)
          .formatMediumDate(DateTime.fromMillisecondsSinceEpoch(millis));
  Widget focusPreview(FocusSet f, {bool custom = false}) {
    final busy =
        progress.pendingSet != null ||
        progress.queued != null ||
        (progress.sessions[Mode.practice]!.assignment != null &&
            !progress.sessions[Mode.practice]!.submitted);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (f.completed != null) ...[
          Text('Practice • ${f.independent}/3 on the first try'),
          Text(f.outcomes.join(' · ')),
          if (f.checked == null)
            Text(
              '${f.repeats.last ? "Review" : "Independent check"} • ${f.due(db.now()) ? "Ready now" : day(f.completed! + const Duration(hours: 48).inMilliseconds)}',
            )
          else
            Text(
              '${f.repeats.last ? "Repeated item" : "Independent check"} • ${f.passed! ? "1/1" : "0/1"} • ${day(f.checked!)}${f.checked! - f.completed! > const Duration(hours: 72).inMilliseconds ? " • Late" : ""}',
            ),
        ] else if (f.started)
          Text(
            '${f.assigned ? "Assigned" : "In progress"} • ${f.title} • ${f.outcomes.length}/3 finished',
          )
        else ...[
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            title: Text('Preview • ${f.title}'),
            children: [
              for (int i = 0; i < 3; i++) ...[
                Text(
                  '${i + 1}. ${f.item(i).prompt}${f.repeats[i] ? " (review)" : ""}',
                ),
                LessonVisual(f.item(i), still: true),
                Text('Answer • ${f.item(i).key}'),
                const Divider(),
              ],
            ],
          ),
          if (!busy)
            FilledButton.icon(
              icon: const Icon(Icons.send_rounded),
              label: const Text('Assign 3 questions'),
              onPressed: () {
                final next = Progress.decode(progress.encode());
                final target = custom
                    ? f
                    : next
                          .reports[progress.reports.indexWhere(
                            (r) => r.focus == f,
                          )]
                          .focus!;
                target.assigned = true;
                if (custom) next.assignments.add(target);
                update(() => db.save(next));
              },
            )
          else
            const Text('Finish the current set before assigning another.'),
        ],
      ],
    );
  }

  String historyTitle(Result r) {
    if (r.session.assignment != null) return 'Assignment';
    if (r.session.focus != null) return 'Focused practice';
    if (r.practiceDate == null) {
      return r.session.mode == Mode.quiz ? 'Quiz' : 'Practice';
    }
    return r.date.difference(r.practiceDate!) > const Duration(hours: 72)
        ? 'Independent check (late)'
        : 'Independent check';
  }

  Widget reportCard(ChapterReport report) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        '${units[report.unit - 1]} • ${day(report.date)}',
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      Text(
        '${report.score}/10 correct',
        style: const TextStyle(
          fontSize: 25,
          fontWeight: FontWeight.w900,
          color: Color(0xff00695f),
        ),
      ),
      Text('First try ${report.initial}/10 • ${report.finding}'),
      if (report.misses.isNotEmpty)
        ExpansionTile(
          tilePadding: EdgeInsets.zero,
          title: const Text('See what was missed'),
          children: [
            for (final i in report.misses)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(report.item(i).ask),
                subtitle: Text(
                  '${report.finals[i] < 0 ? "Skipped" : "Chose ${report.item(i).options[report.finals[i]]}"}  •  Answer ${report.item(i).key}',
                ),
              ),
          ],
        ),
      if (report.focus case final f?) focusPreview(f),
    ],
  );
  int? chosenUnit;
  FocusSet? preview;
  Widget chapterPanel() {
    final reports = progress.reports;
    return panel(
      '${progress.driver}’s learning',
      Icons.menu_book_rounded,
      const Color(0xff00695f),
      [
        if (reports.isEmpty)
          const Text('Finish a chapter quiz to see which skill to practice.')
        else
          reportCard(reports.first),
        if (progress.pendingSet case final f?)
          if (reports.isEmpty || reports.first.focus != f) focusPreview(f),
        ExpansionTile(
          tilePadding: EdgeInsets.zero,
          title: const Text('All 13 chapters'),
          children: [
            for (final (i, r) in progress.course.indexed)
              ExpansionTile(
                title: Text('${i + 1}. ${units[i]}'),
                subtitle: Text(
                  '${r.done.length}/5 visited${r.scores.isEmpty ? "" : " • Last quiz ${r.scores.last}/10"}',
                ),
                children: [
                  if (r.scores.length > r.reports.length)
                    Text(
                      'Earlier scores • ${r.scores.take(r.scores.length - r.reports.length).join(", ")} out of 10',
                    ),
                  for (int j = 0; j < 5; j++)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(taskFor(i + 1, j, 0).topic),
                      subtitle: Text(
                        r.practiceStatus[j] ??
                            (r.done.contains(j) ? 'Visited' : 'Not yet tried'),
                      ),
                      trailing: const Icon(Icons.preview_outlined),
                      onTap: () => setState(() {
                        chosenUnit = i;
                        preview = FocusSet.draw(
                          i + 1,
                          [j],
                          DateTime.now().microsecondsSinceEpoch,
                          {
                            for (final result in r.reports)
                              for (int k = 0; k < 10; k++) result.item(k).ask,
                          },
                        );
                      }),
                    ),
                  if (chosenUnit == i && preview != null && !preview!.assigned)
                    focusPreview(preview!, custom: true),
                  for (final report in r.reports.reversed) reportCard(report),
                ],
              ),
          ],
        ),
        if (progress.assignments.isNotEmpty)
          ExpansionTile(
            title: const Text('Assigned chapter work'),
            children: [
              for (final f in progress.assignments.reversed) ...[
                Text(f.title),
                focusPreview(f),
                const Divider(),
              ],
            ],
          ),
      ],
    );
  }

  Widget coachPanel() {
    final plans = progress.plans;
    return panel('Quiz Coach', Icons.event_available, const Color(0xff00695f), [
      if (plans.isEmpty)
        const Text(
          'Pick one skill for the next school quiz. Compare two short checks, two days apart.',
        ),
      if (plans.isEmpty || plans.last.done)
        FilledButton.icon(
          icon: const Icon(Icons.add),
          label: const Text('Practice for my next quiz'),
          onPressed: () async {
            final plan = await createCoach(context, db.now());
            if (!mounted || plan == null) return;
            final next = db.load();
            if (next.plans.isNotEmpty && !next.plans.last.done) return;
            next.plans.add(plan);
            update(() => db.save(next));
          },
        ),
      for (final (i, p) in plans.indexed.toList().reversed) ...[
        const Divider(),
        Text(
          p.skill.title,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        if (p.date != null)
          Text('School quiz • ${coachDate(context, p.date!)}'),
        Text(
          p.index < 4
              ? 'First check • ${p.index}/4 answered'
              : 'First check • ${p.score(0, 4)}/4 correct${p.beforeHelp ? " with help" : ""}',
        ),
        if (p.index >= 4)
          Text(
            p.lastStart == 4
                ? 'Practice skipped after 4/4'
                : 'Guided practice • ${p.score(4, p.index.clamp(4, 7))} correct in ${p.index.clamp(4, 7) - 4} attempts',
          ),
        if (p.done) ...[
          Text(
            'Later check • ${p.score(p.lastStart, p.index)}/4 correct${p.afterHelp ? " with help" : ""} • ${coachDate(context, p.finished!)}',
          ),
          Text(
            p.afterHelp || p.beforeHelp
                ? 'Help was used. Try again independently.'
                : p.score(p.lastStart, p.index) < 3
                ? 'Try another guided example together.'
                : 'Try this skill in a new setting.',
          ),
        ] else if (p.due != null)
          Text(
            p.waiting(db.now())
                ? 'Check opens ${coachDate(context, p.due!)} at ${TimeOfDay.fromDateTime(p.due!).format(context)}'
                : 'Check ready on Today',
          ),
        Text('School • ${p.school ?? "Waiting for a returned result"}'),
        Wrap(
          children: [
            TextButton(
              onPressed: () async {
                final value = await coachMark(context, db.now());
                if (!mounted || value == null) return;
                final next = db.load();
                next.plans[i].school = value;
                update(() => db.save(next));
              },
              child: Text(
                p.school == null ? 'Record skill score' : 'Replace skill score',
              ),
            ),
            if (p.school != null)
              TextButton(
                onPressed: () {
                  final next = db.load();
                  next.plans[i].school = null;
                  update(() => db.save(next));
                },
                child: const Text('Clear skill score'),
              ),
            TextButton(
              onPressed: () async {
                if (!await confirm(
                      'Delete plan?',
                      'Remove this plan, its answers and linked score?',
                    ) ||
                    !mounted) {
                  return;
                }
                final next = db.load();
                next.plans.removeAt(i);
                update(() => db.save(next));
              },
              child: const Text('Delete plan'),
            ),
          ],
        ),
      ],
    ]);
  }

  Widget panel(
    String title,
    IconData icon,
    Color accent,
    List<Widget> children,
  ) => Card(
    elevation: 0,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(24),
      side: const BorderSide(color: Color(0xffd9e6ee)),
    ),
    color: Colors.white,
    margin: const EdgeInsets.only(bottom: 16),
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: accent.withValues(alpha: .11),
                foregroundColor: accent,
                child: Icon(icon),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                    color: Color(0xff193951),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    ),
  );

  Widget evidence(Topic skill) {
    final answers = runs
        .where((r) => r.practiceDate == null)
        .expand((r) => r.session.attempts)
        .where((a) => a.story.join == (skill == Topic.add))
        .toList();
    final hinted = answers.where((a) => a.hinted);
    final skipped = answers.where((a) => a.last == null).length;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            skill.label,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
          ),
          const SizedBox(height: 8),
          if (answers.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: LinearProgressIndicator(
                minHeight: 9,
                borderRadius: BorderRadius.circular(8),
                value:
                    answers.where((a) => a.firstCorrect).length /
                    answers.length,
                backgroundColor: const Color(0xffe3f2ef),
              ),
            ),
          if (answers.isEmpty)
            const Text('No completed attempts yet.')
          else ...[
            Text(
              'First try  ${answers.where((a) => a.firstCorrect).length}/${answers.length}   •   Skipped  $skipped',
            ),
            Text(
              hinted.isEmpty
                  ? 'No hints used.'
                  : 'Correct after a hint  ${hinted.where((a) => a.correct).length}/${hinted.length}',
            ),
          ],
          if (suggestion != null &&
              suggestion!.addition == (skill == Topic.add))
            Text(
              '${suggestion!.reason} Try this model together. ${suggestion!.example}',
            ),
          TextButton.icon(
            onPressed: progress.queued == null ? () => assign(skill) : null,
            icon: const Icon(Icons.add),
            label: const Text('Assign three stories'),
          ),
        ],
      ),
    );
  }

  Widget schoolRow(SchoolMark mark) {
    final prior = marks.where((m) => m.id == mark.prior).firstOrNull;
    final delta = prior == null ? null : mark.changeFrom(prior);
    String date(SchoolMark m) =>
        MaterialLocalizations.of(context).formatMediumDate(m.day);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(),
        Text(
          '${mark.topic.label}  •  ${mark.earned}/${mark.total}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        Text('${date(mark)}${mark.retake ? " · Retake" : ""}'),
        if (delta != null && prior != null)
          Text(
            '${delta > 0 ? "+" : ""}${delta.toStringAsFixed(1)} percentage points since ${date(prior)} (${prior.earned}/${prior.total})',
          ),
        Wrap(
          children: [
            TextButton(onPressed: () => edit(mark), child: const Text('Edit')),
            TextButton(
              onPressed: () async {
                if (await confirm(
                      'Delete result?',
                      'Linked comparisons will also be removed.',
                    ) &&
                    mounted) {
                  update(() => db.changeMark(mark, delete: true));
                }
              },
              child: const Text('Delete'),
            ),
            TextButton(
              onPressed: progress.queued == null
                  ? () => assign(mark.topic)
                  : null,
              child: const Text('Assign topic'),
            ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final checks = runs.where((r) => r.practiceDate != null);
    final onTime = checks.where(
      (r) => r.date.difference(r.practiceDate!) <= const Duration(hours: 72),
    );
    final papers = topic.paper(seed);
    final active = progress.sessions[Mode.practice]!;
    final assigned = runs.where((r) => r.session.assignment != null);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xff193951),
        foregroundColor: Colors.white,
        title: const Text(
          'Family dashboard',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          tooltip: 'Lock and return',
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.lock_outline),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Padding(
                  padding: EdgeInsets.only(bottom: 16),
                  child: Text(
                    'Grade 1 math   •   Local demo   •   Use fictional results only',
                  ),
                ),
                coachPanel(),
                chapterPanel(),
                panel(
                  'School results',
                  Icons.school_rounded,
                  const Color(0xff574cba),
                  [
                    const Text(
                      'Use returned classroom papers. Choose comparable scores when adding a new result.',
                    ),
                    if (!marks.any((m) => m.prior != null))
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 10),
                        child: Text(
                          'Add two similar assessments to see a change.',
                        ),
                      ),
                    FilledButton.tonalIcon(
                      onPressed: () => edit(),
                      icon: const Icon(Icons.add),
                      label: const Text('Add school result'),
                    ),
                    for (final m in marks) schoolRow(m),
                  ],
                ),
                panel(
                  'Math Rally',
                  Icons.sports_score_rounded,
                  const Color(0xff5946aa),
                  [
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Vehicle access'),
                      subtitle: Text(
                        '${progress.garage.unlocked} of ${Vehicle.values.length} • ${progress.garage.earnVehicles ? "Race unlocks on" : "Parents only"}',
                      ),
                      trailing: const Icon(Icons.lock_outline),
                      onTap: vehicleSettings,
                    ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Race limits & chapters'),
                      subtitle: Text(
                        '${progress.garage.gamesLeft} of ${progress.garage.games} starts left • ${progress.garage.remaining.inSeconds ~/ 60}m ${progress.garage.remaining.inSeconds % 60}s of ${progress.garage.minutes} min left\n${progress.garage.chapters.length} chapters allowed on this device',
                      ),
                      trailing: const Icon(Icons.tune),
                      onTap: rallySettings,
                    ),
                    Text(
                      '${progress.victories} quiz wins • ${progress.stars} sprint stars',
                    ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text('Student: ${progress.driver}'),
                      subtitle: const Text('On this device only'),
                      trailing: const Icon(Icons.edit_outlined),
                      onTap: editDriver,
                    ),
                    const Text(
                      'Three quizzes at 80% or higher unlock racing. Timed play stays separate from learning reports.',
                    ),
                  ],
                ),
                for (final path in [progress.addition, progress.chapter])
                  panel(
                    path.label,
                    Icons.menu_book_rounded,
                    const Color(0xff007568),
                    [
                      Text(
                        '${path.completed.length} of ${path.lessons.length} lessons finished',
                      ),
                      if (path.history.isEmpty)
                        const Text('No chapter quiz submitted yet.')
                      else ...[
                        Text(
                          'Latest quiz • First try ${path.history.last.first}/${path.length} • Final ${path.history.last.finalScore}/${path.length}',
                        ),
                        if (path.submitted)
                          for (final goal in path.review)
                            Text('Revisit • ${goal.title}'),
                      ],
                      const SizedBox(height: 8),
                      Text(
                        path.addition
                            ? 'Use 9 buttons. Show two ways to split them. Ask your child to write both addition sentences.'
                            : 'At home, use 8 coins. Hide a few. Ask how many are hidden and how your child knows.',
                      ),
                    ],
                  ),
                panel(
                  'Practice and quizzes',
                  Icons.insights_rounded,
                  const Color(0xff007568),
                  [
                    Text(
                      'Based on the last ${runs.length} completed sessions. Delayed checks are shown separately.',
                    ),
                    const SizedBox(height: 12),
                    evidence(Topic.subtract),
                    evidence(Topic.add),
                    ExpansionTile(
                      title: const Text('Recent story sessions'),
                      children: [
                        for (final r in runs)
                          ListTile(
                            title: Text(
                              '${historyTitle(r)} • ${day(r.date.millisecondsSinceEpoch)}',
                            ),
                            subtitle: Text(
                              'First try ${r.session.firstScore}/${r.session.attempts.length} • Final ${r.session.score}/${r.session.attempts.length}',
                            ),
                          ),
                      ],
                    ),
                    const Divider(),
                    const Text(
                      'Independent checks',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      onTime.isEmpty
                          ? 'No checks in the 48–72 hour window yet.'
                          : 'Correct in 48–72 hours  ${onTime.where((r) => r.session.firstScore == 1).length}/${onTime.length}',
                    ),
                    Text('Late checks  ${checks.length - onTime.length}'),
                  ],
                ),
                panel(
                  'Assignments & printing',
                  Icons.assignment_rounded,
                  const Color(0xffab550d),
                  [
                    Text('Completed in recent sessions  ${assigned.length}'),
                    if (active.assignment != null && !active.submitted)
                      Text('Active • ${active.assignment!.label}'),
                    if (progress.queued case final queued?) ...[
                      Text('Waiting • ${queued.assignment!.label}'),
                      TextButton(
                        onPressed: () => update(() {
                          final p = db.load()..queued = null;
                          db.save(p);
                        }),
                        child: const Text('Remove waiting set'),
                      ),
                    ],
                    DropdownButton<Topic>(
                      isExpanded: true,
                      value: topic,
                      items: topicItems,
                      onChanged: (t) => setState(() => topic = t!),
                    ),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xfffff5df),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        papers.first.text,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 17,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () => setState(() => seed++),
                      child: const Text('New numbers'),
                    ),
                    FilledButton(
                      onPressed: progress.queued == null
                          ? () => assign(topic)
                          : null,
                      child: const Text('Assign first three'),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: () => printSet(papers),
                      icon: const Icon(Icons.print),
                      label: const Text('Print six + answer key'),
                    ),
                    const Text(
                      'Page 1 has questions. Keep page 2 for the grown-up.',
                    ),
                  ],
                ),
                TextButton(
                  onPressed: () async {
                    if (await confirm(
                          'Delete all learner data?',
                          'Clears local practice, quizzes, assignments and school results. Your parent PIN stays set.',
                        ) &&
                        mounted) {
                      try {
                        db.clearLearner();
                        if (context.mounted) Navigator.pop(context);
                      } catch (_) {
                        if (context.mounted) {
                          notifyUser(context, 'Could not clear data.');
                        }
                      }
                    }
                  },
                  child: const Text(
                    'Delete all learner data',
                    style: TextStyle(color: Color(0xff9f372a)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

final topicItems = [
  for (final t in Topic.values)
    DropdownMenuItem(value: t, child: Text(t.label)),
];

class _MarkEditor extends StatefulWidget {
  const _MarkEditor(this.old, this.marks, this.now);
  final SchoolMark? old;
  final List<SchoolMark> marks;
  final DateTime now;
  @override
  State<_MarkEditor> createState() => _MarkEditorState();
}

class _MarkEditorState extends State<_MarkEditor> {
  late Topic topic = widget.old?.topic ?? Topic.mixed;
  late DateTime day = widget.old?.day ?? DateUtils.dateOnly(widget.now);
  late bool retake = widget.old?.retake ?? false;
  bool compare = false;
  String? error;
  late final earned = TextEditingController(
    text: widget.old?.earned.toString(),
  );
  late final total = TextEditingController(text: widget.old?.total.toString());
  @override
  void dispose() {
    earned.dispose();
    total.dispose();
    super.dispose();
  }

  Widget points(String label, TextEditingController controller) => TextField(
    controller: controller,
    decoration: InputDecoration(labelText: label),
    keyboardType: TextInputType.number,
    inputFormatters: [
      FilteringTextInputFormatter.digitsOnly,
      LengthLimitingTextInputFormatter(5),
    ],
  );
  @override
  Widget build(BuildContext context) {
    final dates = MaterialLocalizations.of(context);
    final previous = widget.marks
        .where(
          (m) =>
              m.id != widget.old?.id &&
              m.day.isBefore(day) &&
              m.topic == topic &&
              !m.retake &&
              !retake &&
              topic != Topic.mixed,
        )
        .firstOrNull;
    return AlertDialog(
      scrollable: true,
      title: const Text('School result'),
      content: SizedBox(
        width: 360,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButton<Topic>(
              isExpanded: true,
              value: topic,
              items: topicItems,
              onChanged: (t) => setState(() {
                topic = t!;
                compare = false;
              }),
            ),
            TextButton.icon(
              icon: const Icon(Icons.calendar_month),
              label: Text(dates.formatMediumDate(day)),
              onPressed: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: day,
                  firstDate: DateTime(2000),
                  lastDate: widget.now,
                );
                if (mounted && date != null) {
                  setState(() {
                    day = date;
                    compare = false;
                  });
                }
              },
            ),
            points('Points earned', earned),
            points('Points possible', total),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: retake,
              onChanged: (v) => setState(() {
                retake = v!;
                compare = false;
              }),
              title: const Text('Retake'),
            ),
            if (previous != null)
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: compare,
                onChanged: (v) => setState(() => compare = v!),
                title: Text(
                  'Compare with ${dates.formatMediumDate(previous.day)} (${previous.earned}/${previous.total})',
                ),
                subtitle: const Text(
                  'Same skill, difficulty, format, help and scoring rules.',
                ),
              ),
            if (widget.old != null)
              const Text(
                'Editing clears comparisons that use this result as a baseline.',
              ),
            if (error != null)
              Text(
                error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            final a = int.tryParse(earned.text), b = int.tryParse(total.text);
            if (a == null || b == null || b <= 0 || a > b) {
              setState(
                () => error = 'Enter a score from zero to the total. Total must be positive.',
              );
              return;
            }
            Navigator.pop(
              context,
              SchoolMark(
                id: widget.old?.id,
                day: day,
                topic: topic,
                earned: a,
                total: b,
                retake: retake,
                prior: compare ? previous?.id : null,
              ),
            );
          },
          child: const Text('Save result'),
        ),
      ],
    );
  }
}
