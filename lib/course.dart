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

class CardTask {
  CardTask(
    this.topic,
    this.tip,
    this.ask,
    this.key,
    this.reason,
    this.options, {
    this.pairs,
  });
  final String topic, tip, ask, key, reason;
  final List<String> options;
  final (int, int)? pairs;
}

CardTask taskFor(int unit, int goal, int variation) {
  final r = Random(variation * 101 + unit * 5 + goal);
  CardTask pick(
    String title,
    String tip,
    String ask,
    Object key,
    String reason,
    List<Object> wrong, {
    (int, int)? pairs,
  }) {
    final options = wrong
        .map((v) => '$v')
        .where((v) => '$key' != v)
        .toSet()
        .take(2)
        .toList();
    options.add('$key');
    options.shuffle(r);
    return CardTask(title, tip, ask, '$key', reason, options, pairs: pairs);
  }

  CardTask number(
    String title,
    String tip,
    String ask,
    int key,
    String reason, {
    (int, int)? pairs,
  }) => pick(title, tip, ask, key, reason, [
    key + 1,
    if (key > 0) key - 1,
    key + 2,
  ], pairs: pairs);
  final a = 2 + variation % 4, b = 1 + (variation ~/ 4) % 4, s = a + b;
  final x = 6 + variation % 4, y = 11 - x + (variation ~/ 4) % 4, t = x + y;
  final d = 2 + variation % 7, n = 12 + variation % 86;
  switch ((unit, goal)) {
    case (1, 0):
      return number(
        'Friends arrive',
        'When more arrive, count on from the first group.',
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
        pairs: (s, a),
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
        [s + 1, s - 1],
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
        '100 + $k = ${100 + k}',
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
        'Add $step again to reach ${(k + 2) * step}.',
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
        'Which is greatest?',
        n + 10,
        'It has the most tens.',
        [n, n - 10],
      );
    case (9, 1):
      final k = 10 * a + b;
      return pick(
        'Compare ones',
        'When tens match, compare ones.',
        'Which is least?',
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
        'Which comes in the middle?',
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
  bool get finished => responses.length == 10;
  bool get active => responses.isNotEmpty && !finished;
  CardTask quiz(int unit, int i) => taskFor(unit, i % 5, seed + (i ~/ 5));
  void answer(int unit, int choice) {
    if (finished) throw StateError('Already scored');
    final q = quiz(unit, responses.length);
    RangeError.checkValidIndex(choice, q.options);
    responses.add(choice);
    if (finished) {
      scores.add(
        [
          for (final (i, v) in responses.indexed)
            quiz(unit, i).options[v] == quiz(unit, i).key,
        ].where((v) => v).length,
      );
    }
  }

  Map<String, Object> encode() => {
    'done': done.toList(),
    'scores': scores,
    'answers': responses,
    'seed': seed,
  };
  void restore(Map data) {
    done.addAll((data['done'] as List).cast<int>());
    scores.addAll((data['scores'] as List).cast<int>());
    responses.addAll((data['answers'] as List).cast<int>());
    seed = data['seed'];
  }
}
