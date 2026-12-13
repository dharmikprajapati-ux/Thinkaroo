import 'dart:math';

// Version 1 uses chapter 1..13 and goal 0..4. Keep IDs stable for saved work.
const units = [
  'What changed?',
  'Facts through 10',
  'Add through 20',
  'Subtract through 20',
  'Equal on both sides',
  'Graph detectives',
  'Count to 120',
  'Tens and ones',
  'Compare and order',
  'Shape workshop',
  'Coins, shares and clocks',
  'Measure the world',
  'Money choices',
];
const badges = [
  '🐚',
  '🎯',
  '🚀',
  '🛝',
  '⚖️',
  '📊',
  '🐾',
  '🧱',
  '🏆',
  '🔷',
  '🕒',
  '📏',
  '🪙',
];
const periods = [
  '1',
  '1',
  '1–2',
  '2',
  '2',
  '3',
  '3',
  '3',
  '3',
  '4',
  '4',
  '4',
  '4',
];

// Keep pictures and questions on the same draw, including resumed rounds.
typedef LessonModel = ({
  int unit,
  int goal,
  int v,
  int a,
  int b,
  int x,
  int y,
  int d,
  int n,
});

class CardTask {
  CardTask(
    this.topic,
    this.tip,
    this.ask,
    this.key,
    this.reason,
    this.options, {
    required this.model,
    this.token,
  });
  final String topic, tip, ask, key, reason;
  final LessonModel model;
  final String? token;
  final List<String> options;
}

CardTask taskFor(int unit, int goal, int variation, {bool legacy = false}) {
  final r = Random(variation * 101 + unit * 5 + goal);
  late final LessonModel model;
  CardTask pick(
    String title,
    String tip,
    String ask,
    Object key,
    String reason,
    List<Object> wrong,
  ) {
    final options = wrong
        .map((v) => '$v')
        .where((v) => '$key' != v)
        .toSet()
        .take(2)
        .toList();
    options.add('$key');
    options.shuffle(r);
    return CardTask(title, tip, ask, '$key', reason, options, model: model);
  }

  CardTask number(
    String title,
    String tip,
    String ask,
    int key,
    String reason,
  ) {
    final bounded =
        !legacy &&
        (unit <= 5 || unit == 6 || (unit == 8 && goal >= 2) || unit >= 12);
    final limit = unit == 2 ? 10 : 20;
    return pick(title, tip, ask, key, reason, [
      if (!bounded || key < limit) key + 1,
      if (key > 0) key - 1,
      if (!bounded || key + 2 <= limit) key + 2,
      if (key >= 2) key - 2,
    ]);
  }

  var a = 2 + variation % 4, b = 1 + (variation ~/ 4) % 4;
  var x = 6 + variation % 4, y = 11 - x + (variation ~/ 4) % 4;
  var d = 2 + variation % 7, n = 12 + variation % 86;
  if (!legacy) {
    // Build the whole first so every part and every difference is in range.
    if (unit == 1 || unit == 5 || (unit == 13 && [0, 3, 4].contains(goal))) {
      final whole = 4 + variation % 17;
      a = 2 + (variation ~/ 17) % (whole - 3);
      b = whole - a;
      if (unit == 5 && goal == 3) a = variation % 11;
    }
    if (unit == 2) {
      d = variation % 11;
      if (goal == 0 || goal == 4) {
        final whole = variation % 11;
        b = (variation ~/ 11) % (whole + 1);
        a = whole - b;
      }
    }
    if (unit == 3 || unit == 4) {
      d = variation % 11;
      final total = 11 + variation % 10;
      x = goal == 2 && unit == 3
          ? 6 + variation % 5
          : 5 + (variation ~/ 10) % 5;
      y = total - x;
      if (unit == 4 && goal == 0) b = (variation ~/ 11) % (11 + d);
    }
    if (unit == 8 && goal >= 2) {
      n = goal == 4 ? variation % 11 : 10 + variation % 10;
      d = 1;
      a = variation % 10;
    }
  }
  final s = a + b, t = x + y;
  model = (
    unit: unit,
    goal: goal,
    v: variation,
    a: a,
    b: b,
    x: x,
    y: y,
    d: d,
    n: n,
  );
  switch ((unit, goal)) {
    case (1, 0):
      return number(
        'Friends arrive',
        'When groups join, start with the bigger group.',
        '$a frogs sit on a log. $b hop on. How many now?',
        s,
        '$a + $b = $s',
      );
    case (1, 1):
      return number(
        'Put groups together',
        'Both kinds belong in the total.',
        '$b pears and $a apples are in a bag. How many fruits?',
        s,
        '$b + $a = $s',
      );
    case (1, 2):
      return number(
        'Take away',
        'Start with all of them. Cross out the ones that leave.',
        '$s birds sit together. $b fly away. How many stay?',
        a,
        '$s − $b = $a',
      );
    case (1, 3):
      return number(
        'How many more?',
        'Pair one shell from each row. Count only the extras.',
        variation.isEven
            ? 'Mia has $s shells. Leo has $a. How many more does Mia have?'
            : 'Leo has $a shells. Mia has $s. How many fewer does Leo have?',
        b,
        '$a pairs leave $b extras. $s − $a = $b',
      );
    case (1, 4):
      return number(
        'Hidden beads',
        'Subtract the part you see from the whole.',
        '$s beads in all. I see $b. How many are hidden?',
        a,
        '$b + $a = $s',
      );
    case (2, 0):
      return number(
        'Count on',
        'Say the big number first. Jump ahead once for each extra.',
        'Count on $b from $a. Where do you land?',
        s,
        'Start at $a. Jump $b to reach $s.',
      );
    case (2, 1):
      return number(
        'Doubles',
        'Add two groups of the same size.',
        '$a + $a = ?',
        2 * a,
        'Two groups of $a make ${2 * a}.',
      );
    case (2, 2):
      final k = 1 + variation % 4;
      return number(
        'Near doubles',
        'Double the smaller part and add one.',
        '$k + ${k + 1} = ?',
        2 * k + 1,
        '$k + $k + 1 = ${2 * k + 1}',
      );
    case (2, 3):
      return number(
        'Make ten',
        'Imagine two rows of five. Count the empty spots.',
        '$d + □ = 10',
        10 - d,
        '10 − $d = ${10 - d}',
      );
    case (2, 4):
      return number(
        'Undo addition',
        'Use an addition fact you know.',
        '$s − $a = ?',
        b,
        '$a + $b = $s, so $s − $a = $b.',
      );
    case (3, 0):
      return number(
        'Count past ten',
        'Keep the ten and count the extra ones.',
        '10 + $d = ?',
        10 + d,
        'One ten and $d ones make ${10 + d}.',
      );
    case (3, 1):
      return number(
        'Jump ahead',
        'Move right on a number line to add.',
        'Start at $x. Jump $y steps right. Where do you land?',
        t,
        '$x + $y = $t',
      );
    case (3, 2):
      return number(
        'Bigger doubles',
        'Split each number into five and some more.',
        'What is double $x?',
        2 * x,
        '5 + 5 makes 10. Add ${x - 5} twice to get ${2 * x}.',
      );
    case (3, 3):
      return number(
        'Bridge ten',
        'Move enough from the second group to fill the first ten.',
        '$x + $y = ?',
        t,
        'Move ${10 - x} to $x. Now 10 + ${t - 10} = $t.',
      );
    case (3, 4):
      return number(
        'Tell an adding story',
        'Find both parts. Tell someone how they join.',
        '$x fish swim near me. $y more come. How many fish?',
        t,
        '$x + $y = $t',
      );
    case (4, 0):
      return number(
        'Count back',
        'Move left once for each one taken away.',
        'Start at ${10 + d}. Count back $b. Where do you land?',
        10 + d - b,
        'Go back $b from ${10 + d} to ${10 + d - b}.',
      );
    case (4, 1):
      return number(
        'Count up',
        'Find the distance by counting up to the total.',
        '$x + □ = $t',
        y,
        'From $x to 10 is ${10 - x}. Then ${t - 10} more. That makes $y.',
      );
    case (4, 2):
      return number(
        'Stop at ten',
        'Take away enough to reach ten. Then take away the rest.',
        '$t − $y = ?',
        x,
        'Take away ${t - 10}, then ${10 - x}. That leaves $x.',
      );
    case (4, 3):
      return number(
        'Fact families',
        'Use the same three numbers to add and subtract.',
        'If $x + $y = $t, what is $t − $x?',
        y,
        'Remove $x and $y remains.',
      );
    case (4, 4):
      return number(
        'What is left?',
        'Draw the whole group and mark what was used.',
        'I had $t stickers. I used $x. How many are left?',
        y,
        '$t − $x = $y',
      );
    case (5, 0):
      return number(
        'Read both ways',
        'Equal means both sides have the same value.',
        '$s = $a + □',
        b,
        'Both sides make $s.',
      );
    case (5, 1):
      return pick(
        'Find an equal sum',
        'Check each side separately.',
        'Which equals $a + $b?',
        s,
        'Both make $s.',
        [if (legacy || s < 20) s + 1, s - 1, s - 2],
      );
    case (5, 2):
      return number(
        'Find the start',
        'Put back what was taken away.',
        '□ − $b = $a',
        s,
        '$a + $b = $s',
      );
    case (5, 3):
      return number(
        'Add three parts',
        'Find two parts that make ten first.',
        '$d + $a + ${10 - d} = ?',
        10 + a,
        '$d + ${10 - d} makes 10. Then add $a.',
      );
    case (5, 4):
      return number(
        'Balance the sides',
        'Moving one from one part to the other keeps the total.',
        '$a + $b = ${a - 1} + □',
        b + 1,
        'Both sides must make $s.',
      );
    case (6, 0):
      return number(
        'Sort a set',
        'Count only objects of the kind you want.',
        '${'● ' * a}${'▲ ' * b}\nHow many circles?',
        a,
        'There are $a circles and $b triangles.',
      );
    case (6, 1):
      return number(
        'Read tallies',
        'Each mark stands for one vote.',
        '${'| ' * d}\nHow many votes?',
        d,
        'Count each mark once to get $d.',
      );
    case (6, 2):
      return number(
        'Picture graphs',
        'Each picture stands for one pet.',
        '${'🐱' * a}\n${'🐶' * b}\nHow many pets in all?',
        s,
        '$a cats + $b dogs = $s pets.',
      );
    case (6, 3):
      return number(
        'Build a bar',
        'Use one block for each vote.',
        'A bar needs $s blocks. It has $a. How many more blocks?',
        b,
        '$s − $a = $b',
      );
    case (6, 4):
      return number(
        'Compare votes',
        'Line up bars at the same starting point.',
        'A  ${'■' * s}\nB  ${'■' * a}\nHow many more votes for A?',
        b,
        '$s − $a = $b',
      );
    case (7, 0):
      final k = 95 + variation % 25;
      return number(
        'Across a hundred',
        'Count one more, even at the end of a row.',
        'What follows $k?',
        k + 1,
        '$k + 1 = ${k + 1}',
      );
    case (7, 1):
      final k = variation % 10;
      return number(
        'Read hundreds',
        'A hundred has ten tens. Add the ones after it.',
        'One hundred and $k ones make what number?',
        100 + k,
        legacy
            ? '100 + $k = ${100 + k}'
            : 'Write 1 hundred, 0 tens and $k ones.',
      );
    case (7, 2):
    case (7, 3):
    case (7, 4):
      final step = [2, 5, 10][goal - 2], k = 1 + variation % (120 ~/ step - 2);
      return number(
        'Count by $step',
        'Jump the same amount each time.',
        '${k * step}, ${(k + 1) * step}, □',
        (k + 2) * step,
        legacy
            ? 'Add $step again to reach ${(k + 2) * step}.'
            : 'Count by $step again to reach ${(k + 2) * step}.',
      );
    case (8, 0):
      return number(
        'Bundle tens',
        'Every group of ten makes one bundle.',
        'How many full tens in $n?',
        n ~/ 10,
        '$n has ${n ~/ 10} tens and ${n % 10} ones.',
      );
    case (8, 1):
      return number(
        'Build hundreds',
        'Ten bundles of ten make a hundred.',
        '11 tens and $d ones make what number?',
        110 + d,
        '110 + $d = ${110 + d}',
      );
    case (8, 2):
      return number(
        'Take apart',
        'Separate the tens from the ones.',
        '$n = ${n ~/ 10 * 10} + □',
        n % 10,
        'The last digit shows ${n % 10} ones.',
      );
    case (8, 3):
      return number(
        'Add ones',
        'Keep the tens and fill the ones place.',
        '${10 * d} + $a = ?',
        10 * d + a,
        '$d tens and $a ones make ${10 * d + a}.',
      );
    case (8, 4):
      return number(
        'One more ten',
        'Change the tens. Keep the ones.',
        'What is 10 more than $n?',
        n + 10,
        '$n + 10 = ${n + 10}',
      );
    case (9, 0):
      return pick(
        'Compare tens',
        'Look at tens before ones.',
        legacy
            ? 'Which is greatest?'
            : 'Which is greatest: ${([n, n + 10, n - 10]..shuffle(r)).join(', ')}?',
        n + 10,
        'It has the most tens.',
        [n, n - 10],
      );
    case (9, 1):
      final k = 10 * a + b;
      return pick(
        'Compare ones',
        'When tens match, compare ones.',
        legacy
            ? 'Which is least?'
            : 'Which is least: ${([k, k + 2, k + 4]..shuffle(r)).join(', ')}?',
        k,
        '$b is the fewest ones.',
        [k + 2, k + 4],
      );
    case (9, 2):
      return number(
        'Between numbers',
        'Equal steps make a number line.',
        '${n - 1} — □ — ${n + 1}',
        n,
        'One more than ${n - 1} is $n.',
      );
    case (9, 3):
      final z = n + variation % 3 - 1;
      return pick(
        'Choose a sign',
        'The open side faces the bigger number. Use = for a match.',
        '$n □ $z',
        n == z
            ? '='
            : n > z
            ? '>'
            : '<',
        'Compare the two numbers on a line.',
        ['<', '=', '>'],
      );
    case (9, 4):
      return pick(
        'Order three numbers',
        'Count from smallest to largest.',
        legacy
            ? 'Which comes in the middle?'
            : 'Which comes between ${n - 2} and ${n + 3}?',
        n,
        '${n - 2}, $n, ${n + 3}',
        [n - 2, n + 3],
      );
    case (10, 0):
    case (10, 1):
    case (10, 2):
    case (10, 3):
    case (10, 4):
      final i = variation % 3;
      final shape = ['triangle', 'square', 'hexagon'][i], sides = [3, 4, 6][i];
      if (goal == 0) {
        return number(
          'Sort by sides',
          'Count straight edges all the way around.',
          'How many sides on a $shape?',
          sides,
          'A $shape has $sides sides.',
        );
      }
      if (goal == 1) {
        return pick(
          'Name a shape',
          'A corner is where two sides meet.',
          'Which has $sides corners?',
          shape,
          'A $shape has $sides corners.',
          ['triangle', 'square', 'hexagon'],
        );
      }
      if (goal == 2) {
        return pick(
          'Turn a shape',
          'Color and direction do not change a shape.',
          'I turn a $shape. What is it now?',
          shape,
          'The same $sides sides remain.',
          ['triangle', 'square', 'hexagon'],
        );
      }
      if (goal == 3) {
        return pick(
          'Solid shapes',
          'Compare a ball, a can and a box.',
          'What solid looks like ${['a ball', 'a soup can', 'a sugar cube'][i]}?',
          ['sphere', 'cylinder', 'cube'][i],
          'Match the flat and curved surfaces.',
          ['sphere', 'cylinder', 'cube'],
        );
      }
      return number(
        'Join shapes',
        'Shared edges are inside the new shape.',
        'Join $a small squares in one straight row. How many corners on the outside?',
        4,
        'The row makes a rectangle with four corners.',
      );
    case (11, 0):
      final i = variation % 3;
      return number(
        'Know your coins',
        'A penny is 1 cent, a nickel 5 and a dime 10.',
        'How many cents in one ${['penny', 'nickel', 'dime'][i]}?',
        [1, 5, 10][i],
        'Use the coin name to find its value.',
      );
    case (11, 1):
      return number(
        'Count coins',
        'Count nickels by fives.',
        'How many cents in $a nickels?',
        5 * a,
        '$a groups of 5 make ${5 * a} cents.',
      );
    case (11, 2):
      return number(
        'Share in half',
        'Two equal shares make halves.',
        'Split ${2 * a} tiles equally between two people. How many each?',
        a,
        '$a and $a make ${2 * a}.',
      );
    case (11, 3):
      return number(
        'Fourth parts',
        'Four equal parts make a whole.',
        'A pie has four equal slices. I take ${a - 2}. How many remain?',
        6 - a,
        '4 − ${a - 2} = ${6 - a}',
      );
    case (11, 4):
      final h = 1 + variation % 12, half = (variation ~/ 3).isOdd;
      return pick(
        'Read a clock',
        'The long hand on 6 means half past. On 12 it means o’clock.',
        half
            ? 'The short hand is just past $h. Long hand on 6. What time?'
            : 'Short hand on $h. Long hand on 12. What time?',
        half ? '$h:30' : '$h:00',
        'The long hand tells the minutes.',
        [half ? '$h:00' : '$h:30', '${h % 12 + 1}:00'],
      );
    case (12, 0):
      return number(
        'Line up the ends',
        'Start measuring at zero.',
        'A ribbon starts at 0 and ends at $d on a ruler. How many units long?',
        d,
        'From 0 to $d is $d units.',
      );
    case (12, 1):
      return number(
        'Equal units',
        'Put matching cubes end to end.',
        '${'■' * d}\nHow many cubes long is the row?',
        d,
        'Each cube counts once.',
      );
    case (12, 2):
      return number(
        'Find the gaps',
        'Fill spaces with matching blocks.',
        'A row has $a blocks and space for $b more. How many blocks fill the row?',
        s,
        '$a + $b = $s',
      );
    case (12, 3):
      return number(
        'Change units',
        'Smaller units take more steps.',
        'One stick spans 2 cubes. How many cubes span $a sticks in a row?',
        2 * a,
        'Count by twos $a times.',
      );
    case (12, 4):
      return number(
        'Measure a curve',
        'Lay string along the curve and straighten it.',
        'My string covers $s cubes. $b cubes of string hang past the trail. How many cubes long is the trail?',
        a,
        'Take off the extra length. $s − $b = $a',
      );
    case (13, 0):
      return number(
        'Work and income',
        'Income is money you earn.',
        'I earn $a dollars one day and $b the next. How many dollars did I earn?',
        s,
        '$a + $b = $s',
      );
    case (13, 1):
      return pick(
        'Needs',
        'A need keeps us safe or healthy.',
        [
          'You are thirsty. What do you need?',
          'You are hungry. What do you need?',
          'What do you need in the snow?',
        ][variation % 3],
        ['Clean water', 'Food', 'A warm coat in snow'][variation % 3],
        'Choose something that meets a basic need.',
        ['Toy train', 'Stickers'],
      );
    case (13, 2):
      return pick(
        'Wants',
        'A want is something extra you would enjoy.',
        [
          'Which is a toy you want?',
          'Which is a game you want?',
          'Which is a decoration you want?',
        ][variation % 3],
        ['A toy car', 'A new game', 'A fancy sticker'][variation % 3],
        'A treat can wait while you pay for needs.',
        ['Drinking water', 'A place to live'],
      );
    case (13, 3):
      return number(
        'Save for a goal',
        'Compare what you saved with the price.',
        'A book costs $s dollars. I saved $a. How many more dollars do I need?',
        b,
        '$s − $a = $b',
      );
    case (13, 4):
      return number(
        'Plan a gift',
        'Giving uses part of what you have.',
        'I have $s dollars and give $b to help animals. How many dollars do I keep?',
        a,
        '$s − $b = $a',
      );
    default:
      throw ArgumentError('Unknown goal');
  }
}

class UnitRecord {
  final done = <int>{};
  final scores = <int>[];
  final responses = <int>[];
  int seed = 0;
  final first = <int>[];
  final reports = <ChapterReport>[];
  int cursor = 0, touched = 0;
  int? draft;
  bool finished = false;
  final practiceStatus = <int, String>{};
  int get answered => responses.where((v) => v >= 0).length;
  bool correct(int unit, int index, [List<int>? selections]) {
    final choice = (selections ?? responses)[index];
    final q = quiz(unit, index);
    return choice >= 0 && q.options[choice] == q.key;
  }

  void move(int index) {
    cursor = index;
    draft = index < responses.length && responses[index] >= 0
        ? responses[index]
        : null;
    touched = DateTime.now().microsecondsSinceEpoch;
  }

  void commit(int unit, {bool skip = false}) {
    if (finished || cursor >= 10) return;
    final value = skip ? -1 : draft!;
    if (value >= 0) {
      RangeError.checkValidIndex(value, quiz(unit, cursor).options);
    }
    if (cursor == responses.length) {
      first.add(value);
      responses.add(value);
    } else {
      responses[cursor] = value;
    }
    move(cursor + 1);
  }

  void submit(int unit) {
    if (finished || responses.length != 10) return;
    finished = true;
    final report = ChapterReport.fromQuiz(this, unit);
    scores.add(report.score);
    reports.add(report);
  }

  bool get active =>
      (responses.isNotEmpty || draft != null || touched != 0) && !finished;
  // Save the draw, including order, so reloads and review use the same keys.
  final _draw = <(int, int)>[];
  bool _legacy = false;
  int goalAt(int i) => _draw.isEmpty ? i % 5 : _draw[i].$1;
  CardTask quiz(int unit, int i) => taskFor(
    unit,
    goalAt(i),
    _draw.isEmpty ? seed + i ~/ 5 : _draw[i].$2,
    legacy: _legacy,
  );

  void startRound(int unit, {int? roundSeed}) {
    if (active) return;
    final previous = finished
        ? {for (int i = 0; i < 10; i++) quiz(unit, i).ask}
        : <String>{};
    seed = roundSeed ?? DateTime.now().microsecondsSinceEpoch;
    final random = Random(seed);
    final used = <String>{};
    responses.clear();
    first.clear();
    finished = false;
    move(0);
    _legacy = false;
    _draw.clear();
    for (int pass = 0; pass < 2; pass++) {
      final goals = [0, 1, 2, 3, 4]..shuffle(random);
      for (final goal in goals) {
        final start = random.nextInt(1000000);
        int? fallback;
        int? fresh;
        // A three-shape skill may have only one unseen prompt left.
        for (var offset = 0; offset < 48; offset++) {
          final variation = start + offset;
          final ask = taskFor(unit, goal, variation).ask;
          if (used.contains(ask)) continue;
          fallback ??= variation;
          if (!previous.contains(ask)) {
            fresh = variation;
            break;
          }
        }
        final chosen = fresh ?? fallback!;
        used.add(taskFor(unit, goal, chosen).ask);
        _draw.add((goal, chosen));
      }
    }
  }

  void answer(int unit, int choice) {
    if (finished) throw StateError('Already scored');
    final q = quiz(unit, responses.length);
    RangeError.checkValidIndex(choice, q.options);
    draft = choice;
    commit(unit);
    if (cursor == 10) submit(unit);
  }

  Map<String, Object?> encode() => {
    'first': first,
    'cursor': cursor,
    'draft': draft,
    'finished': finished,
    'touched': touched,
    'reports': [for (final r in reports) r.encode()],
    'status': {for (final e in practiceStatus.entries) '${e.key}': e.value},
    'done': done.toList(),
    'scores': scores,
    'answers': responses,
    'seed': seed,
    if (!_legacy)
      'drawV2': [
        for (final (goal, v) in _draw) [goal, v],
      ],
  };
  void restore(Map data) {
    done.addAll((data['done'] as List).cast<int>());
    scores.addAll((data['scores'] as List).cast<int>());
    responses.addAll((data['answers'] as List).cast<int>());
    first.addAll((data['first'] as List?)?.cast<int>() ?? responses);
    cursor = data['cursor'] ?? responses.length;
    draft = data['draft'];
    touched = data['touched'] ?? 0;
    finished = data['finished'] ?? responses.length == 10;
    for (final row in data['reports'] ?? []) {
      reports.add(ChapterReport.restore(row));
    }
    for (final e in (data['status'] as Map? ?? {}).entries) {
      practiceStatus[int.parse(e.key)] = e.value;
    }
    seed = data['seed'];
    _legacy = data['drawV2'] == null && responses.isNotEmpty;
    for (final pair in data['drawV2'] ?? []) {
      _draw.add((pair[0] as int, pair[1] as int));
    }
  }
}

// A compact record survives the next draw. -1 means skipped.
class ChapterReport {
  final int unit, date;
  final List<int> goals, variants, first, finals;
  final bool legacy;
  bool dismissed = false;
  FocusSet? focus;
  ChapterReport(
    this.unit,
    this.date,
    this.goals,
    this.variants,
    this.first,
    this.finals,
    this.legacy,
  );
  factory ChapterReport.fromQuiz(UnitRecord r, int unit) {
    final report = ChapterReport(
      unit,
      DateTime.now().millisecondsSinceEpoch,
      List.generate(10, r.goalAt),
      List.generate(
        10,
        (i) => r._draw.isEmpty ? r.seed + i ~/ 5 : r._draw[i].$2,
      ),
      [...r.first],
      [...r.responses],
      r._legacy,
    );
    if (report.misses.isNotEmpty) {
      report.focus = FocusSet.draw(unit, report.targets, report.date, {
        for (int i = 0; i < 10; i++) report.item(i).ask,
      });
    }
    return report;
  }
  CardTask item(int i) => taskFor(unit, goals[i], variants[i], legacy: legacy);
  bool right(int i, List<int> values) {
    final q = item(i);
    return values[i] >= 0 && q.options[values[i]] == q.key;
  }

  int get score => 10 - misses.length;
  int get initial => [
    for (int i = 0; i < 10; i++)
      if (right(i, first)) i,
  ].length;
  List<int> get misses => [
    for (int i = 0; i < 10; i++)
      if (!right(i, finals)) i,
  ];
  List<int> get targets {
    final all = [for (final i in misses) goals[i]];
    for (final g in all) {
      if (all.where((v) => g == v).length >= 2) return [g];
    }
    return all;
  }

  String get finding {
    if (misses.isEmpty) return 'All 10 correct';
    final focusGoals = targets;
    final relevant = misses.where((i) => focusGoals.contains(goals[i]));
    final skipped = relevant.where((i) => finals[i] < 0).length;
    final other = misses.length - relevant.length;
    final topic = targets.length == 1
        ? taskFor(unit, targets.first, 0).topic
        : 'Mixed review';
    return [
      topic,
      if (relevant.length > skipped) '${relevant.length - skipped} missed',
      if (skipped > 0) '$skipped skipped',
      if (other > 0) '$other other',
    ].join(' • ');
  }

  Map encode() => {
    'u': unit,
    'at': date,
    'goals': goals,
    'draw': variants,
    'first': first,
    'final': finals,
    'legacy': legacy,
    'dismissed': dismissed,
    'focus': focus?.encode(),
  };
  factory ChapterReport.restore(Map m) =>
      ChapterReport(
          m['u'],
          m['at'],
          List<int>.from(m['goals']),
          List<int>.from(m['draw']),
          List<int>.from(m['first']),
          List<int>.from(m['final']),
          m['legacy'],
        )
        ..dismissed = m['dismissed']
        ..focus = m['focus'] == null ? null : FocusSet.restore(m['focus']);
}

class FocusSet {
  final int unit;
  final List<int> goals, seeds;
  final List<bool> repeats;
  bool assigned = false;
  int? wrong, selected, completed, checked;
  bool? passed;
  final outcomes = <String>[];
  FocusSet(this.unit, this.goals, this.seeds, this.repeats);
  factory FocusSet.draw(
    int unit,
    List<int> targets,
    int seed,
    Set<String> used,
  ) {
    final rng = Random(seed);
    final goals = [for (int i = 0; i < 4; i++) targets[i % targets.length]];
    final set = FocusSet(unit, goals, [], []);
    for (final g in goals) {
      int v = rng.nextInt(1000000);
      for (int i = 0; i < 64 && used.contains(taskFor(unit, g, v).ask); i++) {
        v++;
      }
      set.seeds.add(v);
      set.repeats.add(!used.add(taskFor(unit, g, v).ask));
    }
    return set;
  }
  CardTask item(int i) {
    final q = taskFor(unit, goals[i], seeds[i]);
    if (unit != 1 || goals[i] != 2 || i == 0) return q;
    final b = q.model.b, total = q.model.a + b;
    final (token, story) = switch (i) {
      1 => ('🐸', '$total frogs sit on a log. $b hop off. How many stay?'),
      2 => ('🐟', '$total fish swim together. $b swim away. How many stay?'),
      _ => ('🐰', '$total rabbits play. $b hop home. How many stay?'),
    };
    return CardTask(
      q.topic,
      q.tip,
      story,
      q.key,
      q.reason,
      q.options,
      model: q.model,
      token: token,
    );
  }

  String get title =>
      goals.toSet().length == 1 ? item(0).topic : 'Mixed review';
  bool get started =>
      assigned || outcomes.isNotEmpty || wrong != null || selected != null;
  bool due(DateTime now) =>
      completed != null &&
      checked == null &&
      now.millisecondsSinceEpoch >=
          completed! + const Duration(hours: 48).inMilliseconds;
  int get independent => outcomes.where((v) => v == 'On my own').length;
  void answer(DateTime now) {
    if (selected == null || checked != null) return;
    final q = item(outcomes.length);
    final right = q.options[selected!] == q.key;
    if (completed != null) {
      if (!due(now)) return;
      passed = right;
      checked = now.millisecondsSinceEpoch;
    } else if (!right && wrong == null) {
      wrong = selected;
      selected = null;
      return;
    } else {
      outcomes.add(
        !right
            ? 'Tried'
            : wrong == null
            ? 'On my own'
            : 'With help',
      );
      if (outcomes.length == 3) completed = now.millisecondsSinceEpoch;
    }
    selected = null;
    wrong = null;
  }

  Map encode() => {
    'u': unit,
    'g': goals,
    's': seeds,
    'repeat': repeats,
    'assigned': assigned,
    'wrong': wrong,
    'selected': selected,
    'completed': completed,
    'checked': checked,
    'passed': passed,
    'outcomes': outcomes,
  };
  factory FocusSet.restore(Map m) =>
      FocusSet(
          m['u'],
          List<int>.from(m['g']),
          List<int>.from(m['s']),
          List<bool>.from(m['repeat']),
        )
        ..assigned = m['assigned']
        ..wrong = m['wrong']
        ..selected = m['selected']
        ..completed = m['completed']
        ..checked = m['checked']
        ..passed = m['passed']
        ..outcomes.addAll(List<String>.from(m['outcomes']));
}
