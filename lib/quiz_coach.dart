import 'dart:math';

enum CoachSkill {
  left('Take-away stories', 'Find what stays after some objects leave.'),
  coins('Counting nickels', 'Count by fives to find the value in cents.');

  const CoachSkill(this.title, this.example);
  final String title, example;
}

class CoachItem {
  CoachItem(this.ask, this.count, this.gone, this.answer, this.options);
  final String ask;
  final int count, gone, answer;
  final List<int> options;
  List encode() => [ask, count, gone, answer, options];
  factory CoachItem.read(List m) =>
      CoachItem(m[0], m[1], m[2], m[3], List<int>.from(m[4]));
}

class QuizPlan {
  QuizPlan(this.skill, this.date, this.items);
  final CoachSkill skill;
  final DateTime? date;
  final List<CoachItem> items;
  final picks = <int>[];
  DateTime? due, finished;
  bool beforeHelp = false, afterHelp = false;
  String? school;
  int get index => picks.length;
  bool get guided => index >= 4 && due == null;
  bool waiting(DateTime now) => due != null && now.isBefore(due!);
  bool get done => finished != null;
  int score(int start, int end) => [
    for (int i = start; i < end; i++)
      if (picks[i] == items[i >= 4 && lastStart == 4 ? i + 3 : i].answer) i,
  ].length;
  int get lastStart =>
      !beforeHelp &&
          index >= 4 &&
          List.generate(4, (i) => i).every((i) => picks[i] == items[i].answer)
      ? 4
      : 7;
  void commit(int choice, DateTime now) {
    if (done || waiting(now) || !current.options.contains(choice)) return;
    picks.add(choice);
    if (index == lastStart && due == null) {
      due = now.add(const Duration(hours: 48));
    }
    if (index == lastStart + 4) finished = now;
  }

  // Persist the complete draw. The two check forms use different stories or layouts.
  factory QuizPlan.draw(CoachSkill skill, DateTime? date, Random rng) {
    final coins = skill == CoachSkill.coins;
    final contexts = [
      'shells',
      'blocks',
      'stickers',
      'buttons',
      'beads',
      'stars',
      'cards',
      'marbles',
      'crayons',
      'apples',
      'pencils',
    ]..shuffle(rng);
    final counts = [2, 3, 4, 5]..shuffle(rng);
    final practice = [2, 3, 4, 5]..shuffle(rng);
    final later = [...counts.reversed];
    final totals = [6, 7, 8, 9, 10]..shuffle(rng);
    final removed = [
      for (final n in totals) List.generate(n - 1, (i) => i + 1)..shuffle(rng),
    ];
    final items = <CoachItem>[];
    for (int i = 0; i < 11; i++) {
      final j = i < 4
          ? i
          : i < 7
          ? i - 4
          : i - 7;
      final n = coins
          ? (i < 4
                ? counts
                : i < 7
                ? practice
                : later)[j]
          : totals[j];
      final gone = coins ? 0 : removed[j].removeLast();
      final answer = coins ? n * 5 : n - gone;
      final noun = contexts[i];
      final ask = coins
          ? (i < 4
                ? 'How many cents are these nickels worth?'
                : i < 7
                ? 'Count the nickels. How many cents?'
                : 'How many cents are in both groups together?')
          : i < 4
          ? 'I have $n $noun. I give away $gone. How many do I have left?'
          : i < 7
          ? 'There are $n $noun. I take away $gone. How many stay?'
          : 'A box holds $n $noun. Sam removes $gone. How many are still inside?';
      final wrong = coins
          ? {n, answer - 5, answer + 5}
          : {gone, n, answer - 1, answer + 1};
      wrong.remove(answer);
      items.add(
        CoachItem(
          ask,
          n,
          gone,
          answer,
          [answer, ...wrong.take(2)]..shuffle(rng),
        ),
      );
    }
    return QuizPlan(skill, date, items);
  }

  CoachItem get current =>
      items[due != null && lastStart == 4 ? index + 3 : index];
  Map encode() => {
    'skill': skill.name,
    'date': date?.toIso8601String(),
    'items': items.map((q) => q.encode()).toList(),
    'picks': picks,
    'due': due?.millisecondsSinceEpoch,
    'finished': finished?.millisecondsSinceEpoch,
    'before': beforeHelp,
    'after': afterHelp,
    'school': school,
  };
  factory QuizPlan.read(Map m) =>
      QuizPlan(
          CoachSkill.values.byName(m['skill']),
          DateTime.tryParse(m['date'] ?? ''),
          [for (final q in m['items']) CoachItem.read(q)],
        )
        ..picks.addAll(List<int>.from(m['picks']))
        ..due = m['due'] == null
            ? null
            : DateTime.fromMillisecondsSinceEpoch(m['due'])
        ..finished = m['finished'] == null
            ? null
            : DateTime.fromMillisecondsSinceEpoch(m['finished'])
        ..beforeHelp = m['before']
        ..afterHelp = m['after']
        ..school = m['school'];
}
