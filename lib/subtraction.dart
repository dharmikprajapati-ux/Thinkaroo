import 'dart:math';

const challengeTopics = [
  'Number line hops',
  'Make a ten',
  'Fact families & balance',
  'Math stories',
];
const _extended = {4, 5, 9, 10, 19, 20};

class ChallengeItem {
  const ChallengeItem(
    this.number,
    this.prompt,
    this.key,
    this.steps,
    this.choices, {
    this.line,
    this.bridge,
    this.parts,
    this.symbol,
  });
  final int number;
  final String prompt, key, steps;
  final List<String> choices;
  final ({int low, int high, int mark, int? other})? line;
  final ({int from, int via, int to})? bridge;
  final ({int whole, int part})? parts;
  final String? symbol;
  bool get stretch => _extended.contains(number);
  String get topic => challengeTopics[(number - 1) ~/ 5];
}

// V1 starts with the printable packet. Draw new values from disjoint ranges
// where needed to keep the two jumps positive and avoid repeated bridges.
List<ChallengeItem> subtractionSet(int round) {
  final rng = Random(round);
  int vary(int original, int lo, int hi) =>
      round == 0 ? original : lo + rng.nextInt(hi - lo + 1);
  final items = <ChallengeItem>[];
  void add(
    String prompt,
    Object key,
    String steps, {
    List<Object> wrong = const [],
    ({int low, int high, int mark, int? other})? line,
    ({int whole, int part})? parts,
    String? symbol,
    int? slot,
  }) {
    final options = <String>{
      for (final v in wrong)
        if (v != key) '$v',
    }.toList();
    if (key is int) {
      for (final offset in [-1, 1, -2, 2, 3, -3]) {
        final alt = key + offset;
        if (alt >= 0 && alt <= 30 && !options.contains('$alt')) {
          options.add('$alt');
        }
      }
    }
    final choices = options.take(3).toList();
    if (round == 0 && slot != null) {
      choices.insert(slot, '$key');
    } else {
      choices.add('$key');
      choices.shuffle(rng);
    }
    items.add(
      ChallengeItem(
        items.length + 1,
        prompt,
        '$key',
        steps,
        choices,
        line: line,
        parts: parts,
        symbol: symbol,
      ),
    );
  }

  for (int i = 1; i <= 5; i++) {
    final (a, b) = switch (i) {
      1 => (vary(7, 5, 9), vary(14, 12, 15)),
      2 => (vary(9, 7, 9), vary(18, 16, 19)),
      3 => (vary(8, 6, 9), vary(13, 11, 14)),
      4 => (vary(17, 15, 19), vary(24, 22, 25)),
      _ => (vary(14, 14, 18), vary(22, 21, 24)),
    };
    final hops = b - a;
    final (prompt, key, steps) = switch (i) {
      1 => (
        'Hop from $a to $b. How many hops do you make?',
        hops,
        'From $a to 10 takes ${10 - a} hops. From 10 to $b takes ${b - 10} more.\n${10 - a} + ${b - 10} = $hops hops.',
      ),
      2 => (
        'Start at $b. Hop back to $a. How many hops is that?',
        hops,
        'Hop back ${b - 10} spaces to 10. Go back ${10 - a} more to $a.\n${b - 10} + ${10 - a} = $hops hops.',
      ),
      3 => (
        'Max counts ${hops + 1} marks from $a to $b. He says he made ${hops + 1} hops. How many hops did he really make?',
        hops,
        'Max counted the start. The first hop ends at ${a + 1}.\nThere are $hops spaces between ${hops + 1} marks.',
      ),
      4 => (
        'Start at $b. Hop back $hops spaces. Where do you land?',
        a,
        'Hop back ${b - 20} to 20. You still have $hops − ${b - 20} = ${20 - a} hops.\n20 − ${20 - a} = $a.',
      ),
      _ => (
        'I hopped $hops spaces to the right and landed on $b. Where did I start?',
        a,
        'Go left to undo the hops. Go ${b - 20} spaces to 20, then ${20 - a} more.\n20 − ${20 - a} = $a. Check that $a + $hops = $b.',
      ),
    };
    add(
      prompt,
      key,
      steps,
      line: (
        low: i < 4 ? a - 1 : 13,
        high: i < 4 ? b + 1 : 26,
        mark: i == 1 || i == 3 ? a : b,
        other: i == 2
            ? a
            : i < 4
            ? b
            : null,
      ),
      wrong: switch (i) {
        1 => [hops - 1, hops + 1, hops + 2],
        2 => [hops + 1, hops - 1, hops + 2],
        4 => [a + 1, a - 1, a + 2],
        _ => [],
      },
      slot: switch (i) {
        1 => 1,
        2 => 3,
        4 => 0,
        _ => null,
      },
    );
  }
  for (final (from, via, to) in [
    (vary(8, 6, 9), 10, vary(16, 15, 17)),
    (vary(5, 3, 8), 10, vary(14, 11, 14)),
    (vary(7, 4, 9), 10, vary(19, 18, 20)),
    (vary(17, 15, 19), 20, vary(26, 22, 26)),
    (vary(16, 12, 18), 20, vary(30, 27, 30)),
  ]) {
    final first = via - from, second = to - via;
    final key = '$first + $second = ${to - from}';
    items.add(
      ChallengeItem(
        items.length + 1,
        'Find $to − $from. Stop at $via on the way up.',
        key,
        '$from + $first = $via. Then $via + $second = $to.\nAdd the jumps. $key spaces.',
        const [],
        bridge: (from: from, via: via, to: to),
      ),
    );
  }
  final whole = vary(18, 14, 20), part = vary(7, 4, 9);
  add(
    'The whole is $whole. One part is $part. What is the other part?',
    whole - part,
    'Take the known part away. $whole − $part = ${whole - part}.\nCheck the two parts. $part + ${whole - part} = $whole.',
    parts: (whole: whole, part: part),
    wrong: [part, whole],
  );
  final a = vary(6, 4, 7), b = vary(9, 8, 12), sum = a + b;
  add(
    'Which true fact does NOT belong to the $a, $b, $sum family?',
    '$sum − ${a - 1} = ${b + 1}',
    'The family uses only $a, $b and $sum.\n${a - 1} and ${b + 1} belong to another family.',
    wrong: ['$b + $a = $sum', '$sum − $b = $a', '$sum − $a = $b'],
    slot: 2,
  );
  final p = vary(8, 8, 12), q = vary(5, 3, 7), s = p + q;
  add(
    'Use $p + $q = $s. Which pair shows both subtraction facts?',
    '$s − $p = $q\n$s − $q = $p',
    'Start with $s each time. Take away $p and $q is left.\nNow take away $q from $s and $p is left.',
    wrong: [
      '$s − $p = $p\n$s − $q = $q',
      '$s − $p = $q\n$s − $p = $q',
      '$p − $q = ${p - q}\n$s − $q = $p',
    ],
  );
  final total = vary(17, 15, 20),
      x = vary(4, 2, 5),
      y = vary(5, 4, 7),
      left = total - x - y;
  add(
    '$total − □ = $x + $y\nWhat number makes both sides equal?',
    left,
    'First, $x + $y = ${x + y}. Find what to take from $total to get ${x + y}.\n$total − ${x + y} = $left. Both sides equal ${x + y}.',
    wrong: [x + y, total - x],
  );
  final n = vary(18, 15, 19),
      d = vary(7, 6, 9),
      extra = vary(5, 2, 5),
      z = n - d;
  add(
    '$n − $d = □ − $extra\nWhat number belongs in the blank?',
    z + extra,
    'First, $n − $d = $z. Put back the $extra to find the start.\n$z + $extra = ${z + extra}. Check that ${z + extra} − $extra = $z.',
    wrong: [z - extra, z, z + extra - 1],
    slot: 3,
  );
  final beads = vary(17, 14, 20), kept = vary(8, 5, 11);
  add(
    'Lena had $beads beads. She gave some to a friend. She has $kept left. How many did she give away?',
    beads - kept,
    'Start with all $beads beads. Take away the $kept she kept.\n$beads − $kept = ${beads - kept} beads given away.',
    wrong: [kept, beads],
    symbol: '📿',
  );
  final flew = vary(7, 4, 7), birds = vary(12, 8, 13);
  add(
    'Some birds sat on a fence. Then $flew flew away. Now $birds are left. How many were there at first?',
    birds + flew,
    'Imagine the $birds birds still there. Put back the $flew that flew away.\n$birds + $flew = ${birds + flew} birds.',
    wrong: [birds - flew, birds],
    symbol: '🐦',
  );
  final kids = vary(8, 5, 9), bus = vary(20, 15, 20);
  add(
    'A bus had $kids kids on it. More kids got on. Now there are $bus kids. How many got on?',
    bus - kids,
    'Count up ${10 - kids} to reach 10. Then count ${bus - 10} more to reach $bus.\n${10 - kids} + ${bus - 10} = ${bus - kids} kids got on.',
    wrong: [bus, kids],
    symbol: '🚌',
  );
  final cards = vary(26, 23, 30), gave = vary(9, 7, 11), got = vary(5, 2, 6);
  add(
    'Sam had $cards cards. He gave $gave away. Then he got $got more. How many cards does he have now?',
    cards - gave + got,
    'Take away the cards he gave away. $cards − $gave = ${cards - gave}.\nAdd the new cards. ${cards - gave} + $got = ${cards - gave + got}.',
    wrong: [cards - gave, cards - gave - got, cards],
    symbol: '🃏',
  );
  final end = vary(24, 21, 24), gift = vary(6, 3, 6), found = vary(8, 7, 10);
  add(
    'Mia had some shells. She found $found more. Then she gave $gift away. Now she has $end. How many did she start with?',
    end + gift - found,
    'Work backward. Put the gift back. $end + $gift = ${end + gift}.\nUndo finding the shells. ${end + gift} − $found = ${end + gift - found}.',
    wrong: [end - gift, end + gift, end - found],
    symbol: '🐚',
  );
  return items;
}

class SubtractionRound {
  int _round = 0;
  late List<ChallengeItem> items = subtractionSet(_round);
  final answers = <String>[];
  bool get started => _round != 0 || answers.isNotEmpty;
  bool get finished => answers.length == 20;
  int score({required bool stretch}) =>
      items.where((q) => q.stretch == stretch && correct(q)).length;
  bool correct(ChallengeItem q) =>
      answers.length >= q.number && answers[q.number - 1] == q.key;
  void next() {
    if (!finished) return;
    items = subtractionSet(++_round);
    answers.clear();
  }

  Map<String, Object> encode() => {'round': _round, 'answers': answers};
  void restore(Map data) {
    final round = data['round'], saved = data['answers'];
    if (round is! int || round < 0 || saved is! List || saved.length > 20) {
      throw const FormatException('Invalid challenge round');
    }
    _round = round;
    items = subtractionSet(round);
    answers.clear();
    for (final (i, answer) in saved.indexed) {
      final q = items[i];
      if (answer is! String ||
          (q.bridge == null
              ? !q.choices.contains(answer)
              : !RegExp(
                  r'^(?:[0-9]|[12][0-9]|30) \+ (?:[0-9]|[12][0-9]|30) = (?:[0-9]|[12][0-9]|30)$',
                ).hasMatch(answer))) {
        throw const FormatException('Invalid challenge answer');
      }
      answers.add(answer);
    }
  }
}
