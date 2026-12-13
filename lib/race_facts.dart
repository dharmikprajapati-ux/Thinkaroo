part of 'race.dart';

enum FactKind {
  sum('Addition', 4),
  subtract('Take away', 4),
  doubles('Doubles', 4),
  near('Near doubles', 6),
  bridge('Subtract through 10', 6),
  make('Make 10', 6),
  missing('Missing number', 7),
  equal('Equal sides', 7),
  story('Two-step story', 7);

  const FactKind(this.label, this.seconds);
  final String label;
  final int seconds;
  String get level => seconds == 4
      ? 'Easy'
      : seconds == 6
      ? 'Medium'
      : 'Hard';
}

class SchoolFact extends RaceQuestion {
  SchoolFact(
    this.kind,
    int a,
    int b,
    bool plus,
    Random rng, {
    RaceTask form = RaceTask.result,
    this.storyIndex = 0,
  }) : super(a, b, plus, form, rng);
  final FactKind kind;
  @override
  Iterable<int> get traps => switch (kind) {
    FactKind.story => [change, start + start - change, start * 2],
    FactKind.bridge => [10, 10 - result],
    FactKind.near => [start * 2, change * 2],
    _ => const [],
  };
  final int storyIndex;
  @override
  int get difficultyBonus => kind.seconds == 7
      ? 5
      : kind.seconds == 6
      ? 2
      : 0;
  @override
  String get prompt {
    if (kind != FactKind.story) return super.prompt;
    final (first, second, things) = [
      ('Divit', 'Shree', 'apples'),
      ('Mia', 'Leo', 'stickers'),
      ('Sam', 'Ava', 'shells'),
      ('Pip', 'Bo', 'marbles'),
    ][storyIndex];
    return '$first has $start $things. $second has ${start - change} fewer than $first. How many $things do they have together?';
  }

  @override
  String get worked => kind == FactKind.story
      ? '$start − ${start - change} = $change   •   $start + $change = $result'
      : super.worked;
  String? get teaching => switch (kind) {
    FactKind.story => 'First find the smaller group. Then add both groups. The difference is not the total.',
    FactKind.near => 'Double $start to get ${2 * start}. Then add one more.',
    FactKind.doubles => 'Two equal groups of $start make $result.',
    FactKind.bridge =>
      '$start − ${start - 10} = 10. Take away ${10 - result} more. 10 − ${10 - result} = $result.',
    FactKind.make =>
      '$start needs ${10 - start} to reach 10. Add the leftover ${result - 10} to get $result.',
    _ => null,
  };
}

SchoolFact drawFact(FactKind kind, Random rng, Set<String> avoid) {
  int pick(int low, int high) => low + rng.nextInt(high - low + 1);
  late SchoolFact q;
  for (int attempt = 0; attempt < 100; attempt++) {
    final n = pick(2, 5), a = pick(5, 9), b = pick(1, 8);
    q = switch (kind) {
      FactKind.sum => SchoolFact(kind, n, pick(1, 10 - n), true, rng),
      FactKind.subtract => SchoolFact(kind, a, pick(1, a), false, rng),
      FactKind.doubles => SchoolFact(kind, n, n, true, rng),
      FactKind.near => SchoolFact(kind, a, a + 1, true, rng),
      FactKind.bridge => SchoolFact(kind, 10 + b, pick(b + 1, 10), false, rng),
      FactKind.make => SchoolFact(kind, a, pick(11 - a, 10), true, rng),
      FactKind.missing => SchoolFact(
        kind,
        10 + b,
        a,
        false,
        rng,
        form: rng.nextBool() ? RaceTask.missingStart : RaceTask.missingChange,
      ),
      FactKind.equal => SchoolFact(
        kind,
        a,
        b,
        true,
        rng,
        form: RaceTask.balance,
      ),
      FactKind.story => SchoolFact(
        kind,
        a,
        pick(1, a - 1),
        true,
        rng,
        storyIndex: rng.nextInt(4),
      ),
    };
    if (avoid.contains(q.worked)) continue;
    if (kind == FactKind.sum && q.start == q.change) continue;
    if (kind == FactKind.make && (q.start - q.change).abs() <= 1) continue;
    break;
  }
  return q;
}

List<SchoolFact> schoolRound(int seed, Set<String> previous) {
  final rng = Random(seed);
  final used = {...previous};
  final middle = [FactKind.near, FactKind.bridge, FactKind.make]..shuffle(rng);
  final result = <SchoolFact>[];
  for (final kind in [
    FactKind.sum,
    FactKind.doubles,
    middle.first,
    FactKind.story,
    FactKind.subtract,
    middle[1],
    FactKind.missing,
    middle[2],
    FactKind.equal,
    FactKind.story,
    FactKind.near,
    FactKind.bridge,
    FactKind.story,
  ]) {
    final q = drawFact(kind, rng, used);
    used.add(q.worked);
    result.add(q);
  }
  return result;
}
