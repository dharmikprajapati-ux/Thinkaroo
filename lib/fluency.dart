import 'dart:math';

bool winsQuiz(int correct, int total) => total > 0 && correct * 5 >= total * 4;

enum Drill { mixed, plus, minus }

// A fact has three positions. Derive the result before hiding any one term.
class Fact {
  Fact(this.a, this.b, this.plus, this.blank, Random random) {
    if (a < 0 ||
        a > 10 ||
        b < 0 ||
        b > 10 ||
        result < 0 ||
        result > 10 ||
        blank < 0 ||
        blank > 2) {
      throw ArgumentError('Fact outside the Grade 1 blueprint');
    }
    final distractors = <int>{};
    for (final v in [
      answer - 1,
      answer + 1,
      a,
      b,
      result,
      answer - 2,
      answer + 2,
    ]) {
      if (v != answer && v >= 0 && v <= 10) distractors.add(v);
    }
    choices = List.unmodifiable(
      [answer, ...(distractors.toList()..shuffle(random)).take(2)]
        ..shuffle(random),
    );
  }
  final int a, b, blank;
  final bool plus;
  late final List<int> choices;
  int get result => plus ? a + b : a - b;
  int get answer => [a, b, result][blank];
  String get sign => plus ? '+' : '−';
  String get worked => '$a $sign $b = $result';
  String get prompt =>
      '${blank == 0 ? "□" : a} $sign ${blank == 1 ? "□" : b} = ${blank == 2 ? "□" : result}';
}

class Sprint {
  Sprint(int seed, {this.drill = Drill.mixed}) {
    final random = Random(seed);
    for (final plus in [true, false]) {
      if (drill != Drill.mixed && plus != (drill == Drill.plus)) continue;
      final pairs = [
        for (int a = 0; a <= 10; a++)
          for (int b = 0; b <= 10; b++)
            if (plus ? a + b <= 10 : b <= a) (a, b),
      ]..shuffle(random);
      final count = drill == Drill.mixed ? 5 : 10;
      for (final (i, pair) in pairs.take(count).indexed) {
        items.add(
          Fact(pair.$1, pair.$2, plus, switch (i % 5) {
            0 => 0,
            1 => 1,
            _ => 2,
          }, random),
        );
      }
    }
    items.shuffle(random);
  }
  Sprint.more(int seed, Sprint previous) : drill = previous.drill {
    final random = Random(seed);
    final used = previous.items.map((q) => q.worked).toSet();
    final missed = previous.items.indexed
        .where((e) => previous.starsAt(e.$1) == 0)
        .map((e) => e.$2)
        .take(2)
        .toList();
    for (var i = 0; i < 5; i++) {
      final target = i < missed.length ? missed[i] : null;
      final plus =
          target?.plus ??
          (drill == Drill.mixed ? i.isEven : drill == Drill.plus);
      final blank = target?.blank ?? (i == 4 ? random.nextInt(2) : 2);
      final pairs = [
        for (int a = 0; a <= 10; a++)
          for (int b = 0; b <= 10; b++)
            if (plus ? a + b <= 10 : b <= a) (a, b),
      ]..shuffle(random);
      for (final (a, b) in pairs) {
        final fact = Fact(a, b, plus, blank, random);
        if (used.add(fact.worked)) {
          items.add(fact);
          break;
        }
      }
    }
  }
  bool get practice => items.length == 5;
  static const limit = Duration(seconds: 15);
  static const quick = Duration(seconds: 5);
  final Drill drill;
  final items = <Fact>[];
  final responses = <({int? value, Duration elapsed})>[];
  bool get finished => responses.length == items.length;
  Fact get current => items[responses.length];
  int starsAt(int i) => responses[i].value != items[i].answer
      ? 0
      : responses[i].elapsed <= quick
      ? 2
      : 1;
  int get correct => responses.indexed.where((e) => starsAt(e.$1) > 0).length;
  int get fast => responses.indexed.where((e) => starsAt(e.$1) == 2).length;
  bool get won => !practice && finished && winsQuiz(correct, items.length);
  int get stars => correct + fast;
  void pick(int? choice, Duration elapsed) {
    if (finished) throw StateError('Quiz complete');
    if (elapsed.isNegative ||
        (choice != null && !current.choices.contains(choice))) {
      throw ArgumentError();
    }
    responses.add((value: elapsed >= limit ? null : choice, elapsed: elapsed));
  }
}
