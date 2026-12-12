import 'dart:math';

typedef Pair = (int, int);

bool _valid(int start, int change, bool join) =>
    start > 0 &&
    change > 0 &&
    start != change &&
    (join
        ? start + change <= 10
        : start <= 10 && start > change && start != 2 * change);

class Story {
  Story(
    this.start,
    this.change,
    this.picture,
    this.text,
    this.hint, {
    required this.family,
    this.join = false,
    List<int>? order,
  }) {
    if (!_valid(start, change, join) ||
        [picture, text, hint, family].any((s) => s.trim().isEmpty)) {
      throw ArgumentError('Invalid story in $family');
    }
    final values = [start, change, answer];
    // Older saved sessions presented sorted options.
    choices = List.unmodifiable(order ?? (values..sort()));
    if (choices.length != 3 || !choices.toSet().containsAll(values)) {
      throw ArgumentError('Invalid choices');
    }
  }
  final int start, change;
  final String picture, text, hint, family;
  final bool join;
  late final List<int> choices;
  int get answer => join ? start + change : start - change;
  String get worked => '$start ${join ? "+" : "−"} $change = $answer';
}

class Family {
  const Family(
    this.id,
    this.picture,
    this.first,
    this.template,
    this.hint, {
    this.join = false,
  });
  final String id, picture, template, hint;
  final Pair first;
  final bool join;

  Story make(Pair pair, int seed) {
    final (a, b) = pair;
    String fill(String text) => text
        .replaceAll('{a}', '$a')
        .replaceAll('{b}', '$b')
        .replaceAllMapped(RegExp(r'\{([ab]):([^|]+)\|([^}]+)\}'), (match) {
          final count = match[1] == 'a' ? a : b;
          return match[count == 1 ? 2 : 3]!;
        });
    return Story(
      a,
      b,
      picture,
      fill(template),
      fill(hint),
      family: id,
      join: join,
      order: [a, b, join ? a + b : a - b]..shuffle(Random(seed)),
    );
  }
}

const practiceFamilies = [
  Family(
    'ducks.v1',
    '🦆',
    (8, 3),
    '{a} ducks are on a pond. {b} {b:swims|swim} away. How many are left?',
    'What happened to the {b} {b:duck|ducks}?',
  ),
  Family(
    'bugs.v1',
    '🐞',
    (4, 2),
    'I see {a} {a:bug|bugs} on a leaf. Then I see {b} more. How many bugs are there now?',
    'Count the new bugs with the first group.',
    join: true,
  ),
  Family(
    'berries.v1',
    '🍓',
    (7, 5),
    '{a} berries are in a bowl. Mia eats {b}. How many are left?',
    'Which berries are still in the bowl?',
  ),
];
const quizFamilies = [
  Family(
    'apples.v1',
    '🍎',
    (6, 2),
    '{a} apples are on a plate. I eat {b}. How many are left?',
    'How many stayed on the plate?',
  ),
  Family(
    'bees.v1',
    '🐝',
    (3, 5),
    'I count {a} {a:bee|bees} on a flower. Then I count {b} more. How many bees are there now?',
    'Count both groups.',
    join: true,
  ),
  Family(
    'balloons.v1',
    '🎈',
    (10, 6),
    '{a} balloons are tied up. The wind takes {b} away. How many are left?',
    'How many stayed tied up?',
  ),
];

const variantsPerFamily = 40;

// A shared permutation per operation gives each family a different starting
// offset. Within a round no two stories ask the same arithmetic question.
List<Pair> validPairs(bool join) => [
  for (var a = 1; a <= 10; a++)
    for (var b = 1; b <= 10; b++)
      if (_valid(a, b, join)) (a, b),
];
List<Pair> _deck(bool join) => validPairs(join)..shuffle(Random(join ? 7 : 11));
final _addition = _deck(true);
final _subtraction = _deck(false);

List<Story> generateRound({required bool quiz, required int round}) {
  if (round < 0) throw ArgumentError.value(round);
  final families = quiz ? quizFamilies : practiceFamilies;
  return [for (final f in families) _generate(f, round)];
}

Story _generate(Family f, int round) {
  final deck = f.join ? _addition : _subtraction;
  final offset = deck.indexOf(f.first);
  if (offset < 0) throw StateError('Invalid first pair for ${f.id}');
  final pair = deck[(offset + round) % deck.length];
  return f.make(pair, round * 101 + offset + (f.join ? 47 : 0));
}

// Keep these contexts out of ordinary practice and quizzes.
const checkFamilies = [
  Family(
    'crayons.v1',
    '🖍️',
    (9, 2),
    '{a} crayons are in a cup. Mia takes {b} out. How many are still in the cup?',
    'Count the crayons still in the cup.',
  ),
  Family(
    'books.v1',
    '📚',
    (6, 4),
    'A shelf holds {a} books. Sam borrows {b}. How many are still on the shelf?',
    'Count the books on the shelf.',
  ),
  Family(
    'shells.v1',
    '🐚',
    (10, 3),
    'I have {a} shells. I give {b} to Jo. How many do I have now?',
    'Count the shells you kept.',
  ),
];

Story? freshCheck(Set<String> usedFamilies, Set<Pair> usedPairs) {
  for (final family in checkFamilies) {
    if (usedFamilies.contains(family.id)) continue;
    for (final pair in [family.first, ..._subtraction]) {
      if (!usedPairs.contains(pair)) {
        return family.make(pair, pair.$1 * 10 + pair.$2);
      }
    }
  }
  return null;
}

// Reuse practice templates and leave quiz and transfer contexts reserved.
List<Story> targetedRound({
  required bool addition,
  required int round,
  required Iterable<Story> recent,
}) {
  final used = {for (final s in recent) (s.join, s.start, s.change)};
  final chosen = <Story>[];
  for (final index in addition ? [1, 1, 0] : [0, 2, 1]) {
    final family = practiceFamilies[index];
    final options = Iterable.generate(
      variantsPerFamily,
      (i) => _generate(family, round + i),
    );
    final next = options.firstWhere(
      (s) => !used.contains((s.join, s.start, s.change)),
      orElse: () =>
          options.firstWhere((s) => !chosen.any((c) => c.worked == s.worked)),
    );
    chosen.add(next);
    used.add((next.join, next.start, next.change));
  }
  return chosen;
}

enum Topic {
  subtract('How many are left?'),
  add('How many altogether?'),
  mixed('Mixed stories');

  const Topic(this.label);
  final String label;

  List<Story> paper(int seed) {
    final result = <Story>[];
    for (var i = 0; i < 6; i++) {
      final add = this == Topic.add || (this == Topic.mixed && i.isOdd);
      final family =
          practiceFamilies[add
              ? 1
              : (this == Topic.mixed ? i ~/ 2 : i).isEven
              ? 0
              : 2];
      for (var j = 0; j < variantsPerFamily; j++) {
        final s = _generate(family, seed + i + j);
        if (result.every((other) => other.worked != s.worked)) {
          result.add(s);
          break;
        }
      }
    }
    return result;
  }
}
