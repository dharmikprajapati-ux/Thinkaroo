part of 'race.dart';

// Course choices can be words, symbols or numbers. Score the option index.
class ChapterTurn extends RaceQuestion {
  ChapterTurn(this.card, this.seconds) : super.options(card.options.length);
  final CardTask card;
  final int seconds;
  @override
  int get answer => card.options.indexOf(card.key);
  @override
  String get prompt => card.prompt;
  @override
  String get worked => card.key;
  @override
  int get difficultyBonus => seconds == 7
      ? 5
      : seconds == 6
      ? 2
      : 0;
}

ChapterTurn chapterTurn(
  int unit,
  int goal,
  int seconds,
  Random rng,
  Set<String> used,
) {
  late CardTask task;
  for (int i = 0; i < 32; i++) {
    task = taskFor(unit, goal, rng.nextInt(10000));
    if (!used.contains(task.ask)) break;
  }
  used.add(task.ask);
  return ChapterTurn(task, seconds);
}

List<ChapterTurn> chapterRound(
  int seed,
  Set<int> allowed,
  Set<String> previous,
) {
  final rng = Random(seed);
  final pool = <int>[];
  final used = {...previous};
  final turns = <ChapterTurn>[];
  // Rotate introductory, intermediate and later goals across each difficulty.
  final goals = <int, List<int>>{};
  for (final seconds in [4, 4, 6, 7, 4, 6, 7, 6, 7, 7, 6, 6, 7]) {
    if (pool.isEmpty) pool.addAll(allowed.toList()..shuffle(rng));
    final unit = pool.removeLast();
    final bag = goals.putIfAbsent(unit, () => []);
    if (bag.isEmpty) bag.addAll([0, 1, 2, 3, 4]..shuffle(rng));
    final goal = bag.firstWhere(
      (g) => seconds == 4
          ? g <= 1
          : seconds == 6
          ? g == 2
          : g >= 3,
      orElse: () => bag.first,
    );
    bag.remove(goal);
    turns.add(chapterTurn(unit, goal, seconds, rng, used));
  }
  return turns;
}
