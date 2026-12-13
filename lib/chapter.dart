// Chapter 1 v1. Keep this blueprint stable for saved quiz attempts.
enum LessonGoal {
  patterns(
    'Spot small groups',
    'A pattern helps you see how many.',
    'Look at the solid dots. Add the ringed dots. Can you see two groups?',
    'Show another dot',
    4,
    3,
    '4 + 3 = 7',
    'See 4 and 3 together. You can count on from 4.',
    'I see ___ here and ___ there.',
    'How many dots are in the new picture?',
    8,
    'Two rows of three make 6. Count the last row too.',
    '5 + 3 = 8',
  ),
  ten(
    'Fill a ten-frame',
    'Two rows of five hold ten.',
    'One row is full. Fill the other row. How many dots fit?',
    'Fill one space',
    5,
    5,
    '5 + 5 = 10',
    'Two full rows make 10.',
    'A full row holds ___.',
    'How many dots are missing from this ten-frame?',
    1,
    'Count the empty spaces.',
    '9 + 1 = 10',
  ),
  sixSeven(
    'Build 6 and 7',
    'Two parts make a whole.',
    '4 green beads and 2 gold beads make 6. Add the gold beads.',
    'Add a gold bead',
    4,
    2,
    '4 + 2 = 6',
    'One more gold bead would make 7.',
    'I made 6 with ___ and ___.',
    '3 + □ = 7. How many beads go in the box?',
    4,
    'Count from 3 to 7. Hold up a finger for each step.',
    '3 + 4 = 7',
  ),
  eightNine(
    'Build 8 and 9',
    'A number can be made in different ways.',
    'Put 3 gold tiles next to 5 green tiles. How many tiles now?',
    'Add a tile',
    5,
    3,
    '5 + 3 = 8',
    'One more tile makes 9. We can also make 9 with 6 and 3.',
    'Another way to make 8 is ___ plus ___.',
    '6 + □ = 9. What fits in the box?',
    3,
    'Start with 6 and tap your knee until you reach 9. Count the taps.',
    '6 + 3 = 9',
  ),
  pictureSum(
    'Read a picture equation',
    'Plus joins parts. Equals means both sides are worth the same.',
    'Start with 2 solid dots. Add 4 ringed dots. What number sentence fits?',
    'Add a ring',
    2,
    4,
    '2 + 4 = 6',
    'The numbers before the equals sign describe the two groups. The number after it is the total.',
    'The two parts are ___ and ___. The total is ___.',
    'Use the new picture. What number belongs in 3 + 5 = □?',
    8,
    'Count the solid dots and the rings together.',
    '3 + 5 = 8',
  ),
  arrivals(
    'When more arrive',
    'Joining makes a group larger.',
    '3 rabbits eat grass. 4 more hop over. Act it out with the dots.',
    'Hop one over',
    3,
    4,
    '3 + 4 = 7',
    'Start with 3. Say 4, 5, 6, 7 as each rabbit arrives.',
    'There were ___. Then ___ joined.',
    '5 ants walk on a twig. 3 more climb on. How many now?',
    8,
    'Keep the first 5 and count 3 more.',
    '5 + 3 = 8',
  ),
  collections(
    'Two kinds, one total',
    'Groups can go together even if nothing moves.',
    'A basket holds 4 pears and 5 plums. Show all the fruit.',
    'Show one plum',
    4,
    5,
    '4 + 5 = 9',
    'Pears and plums are both fruit. Count both kinds.',
    'I counted both kinds because ___.',
    'A box has 2 big buttons and 4 small buttons. How many buttons are in the box?',
    6,
    'Big and small buttons both belong in the total.',
    '2 + 4 = 6',
  ),
  swap(
    'Switch the groups',
    'Changing the order keeps the total.',
    'Build 2 + 5. Then swap the two parts and check the total.',
    'Add a ring',
    2,
    5,
    '2 + 5 = 5 + 2',
    'We moved the groups. No dots were added or lost.',
    'Both groups still make ___ because ___.',
    '3 + 6 = 9. What is 6 + 3?',
    9,
    'The same two groups are still there.',
    '6 + 3 = 9',
  ),
  explain(
    'Explain your thinking',
    'An explanation tells what each number means.',
    '4 robins sit in a tree. 2 more arrive. Build the story.',
    'Add a robin',
    4,
    2,
    '4 + 2 = 6',
    'I added because more robins joined. The 4 and the 2 are the two groups. The 6 counts every robin.',
    'Write or tell: I added ___ and ___ because ___.',
    'Draw 3 blue boats and 4 red boats on paper. Write why you add. How many boats in all?',
    7,
    'Say what each group shows. Count both colors.',
    '3 + 4 = 7',
  ),

  join(
    'Put groups together',
    'Join means two groups become one group.',
    '4 frogs sit on a log. 2 more hop up. How many frogs are there now?',
    'Add a frog',
    4,
    2,
    '4 + 2 = 6',
    'I counted on from 4. I said 5, then 6.',
    'I joined ___ and ___ to make ___.',
    '3 red kites and 5 blue kites fly together. How many kites fly?',
    8,
    'Count on five steps from 3.',
    '3 + 5 = 8',
  ),
  separate(
    'Find what stays',
    'Take away means some of the group leave.',
    '7 turtles rest on a rock. 3 slide off. How many stay?',
    'Take one away',
    7,
    3,
    '7 − 3 = 4',
    'Cross out the 3 that left. Count the 4 still here.',
    'There were ___. Then ___ left. Now there are ___.',
    '9 leaves float past. 4 sink. How many still float?',
    5,
    'Start with 9. Count back four steps.',
    '9 − 4 = 5',
  ),
  missing(
    'Find the hidden part',
    'A whole can be split into two parts.',
    'There are 8 fish in all. You see 5. How many are hiding behind a rock?',
    'Reveal one fish',
    5,
    3,
    '5 + 3 = 8',
    '5 are easy to see. I counted on to 8 with 3 more. So 8 − 5 = 3.',
    'I know the whole is ___. The two parts are ___ and ___.',
    '7 stones fit in a bag. 3 are already inside. How many more will fill it?',
    4,
    'Start at 3 and count how many steps it takes to reach 7.',
    '3 + 4 = 7',
  );

  const LessonGoal(
    this.title,
    this.word,
    this.story,
    this.action,
    this.start,
    this.steps,
    this.equation,
    this.strategy,
    this.talk,
    this.exit,
    this.key,
    this.hint,
    this.solution,
  );
  final String title,
      word,
      story,
      action,
      equation,
      strategy,
      talk,
      exit,
      hint,
      solution;
  final int start, steps, key;
}

class ChapterItem {
  const ChapterItem(
    this.goal,
    this.prompt,
    this.answer,
    this.why, {
    this.choices = const [],
    this.dots,
  });
  final LessonGoal goal;
  final String prompt, answer, why;
  final List<String> choices;
  final (int, int)? dots;
  bool accepts(String answer) => choices.isEmpty
      ? [for (var i = 0; i <= 10; i++) '$i'].contains(answer)
      : choices.contains(answer);
}

// Three small forms rotate numbers without changing the target skills.
List<ChapterItem> chapterItems(int round) {
  final k = round % 3;
  final a = 2 + k, b = 4 - k, c = 8 + k, d = 3 + k, e = [7, 9, 8][k];
  final left = 2 + k, right = 3;
  final equations = ['$c + 2', '$c − 1', '$c − 2'];
  return [
    ChapterItem(
      LessonGoal.join,
      'How many dots are there in all?',
      '${left + right}',
      'The two groups make $left + $right = ${left + right}.',
      dots: (left, right),
    ),
    ChapterItem(
      LessonGoal.separate,
      '$c ducks paddle by. 2 leave. Which expression shows how many stay?',
      '$c − 2',
      'Take 2 away from $c. That leaves ${c - 2}.',
      choices: [...equations.skip(k), ...equations.take(k)],
    ),
    ChapterItem(
      LessonGoal.missing,
      'There are $e ladybugs. $a are on a leaf. The rest are under it. How many are under the leaf?',
      '${e - a}',
      '$a + ${e - a} = $e. The hidden group has ${e - a} ladybugs.',
    ),
    ChapterItem(
      LessonGoal.join,
      '$d birds land. Then 4 more land. How many birds are there now?',
      '${d + 4}',
      'Join the groups. $d + 4 = ${d + 4}.',
      choices: ['${d + 4}', '$d', '${d + 3}']..shuffleWithOffset(k),
    ),
    ChapterItem(
      LessonGoal.separate,
      '$c reeds stand tall. The wind bends $b down. How many are still tall?',
      '${c - b}',
      'Only the reeds still standing count. $c − $b = ${c - b}.',
    ),
    ChapterItem(
      LessonGoal.missing,
      '$a + □ = $c. How can you find the missing part?',
      'Count the steps from $a up to $c.',
      'The box is the gap. $a + ${c - a} = $c.',
      choices: [
        'Add $a and $c together.',
        'Count the steps from $a up to $c.',
        'Copy the whole number $c.',
      ]..shuffleWithOffset(k),
    ),
  ];
}

extension on List<String> {
  void shuffleWithOffset(int k) {
    for (var i = 0; i < k; i++) {
      add(removeAt(0));
    }
  }
}

class ChapterProgress {
  ChapterProgress({this.addition = false});
  final bool addition;
  List<LessonGoal> get lessons => addition ? additionPath : pondPath;
  String get label => addition ? 'Topic 1 • Addition' : 'Chapter 1 • Pond pals';
  int get length => addition ? 9 : 6;
  final Set<LessonGoal> completed = {};
  int round = 0, index = 0;
  bool submitted = false;
  final Map<int, List<String>> answers = {};
  final List<({int first, int finalScore})> history = [];
  List<ChapterItem> get items =>
      addition ? additionItems(round) : chapterItems(round);
  int get score => _score(false);
  int get firstScore => _score(true);
  int _score(bool first) {
    final questions = items;
    return answers.entries
        .where(
          (entry) =>
              questions[entry.key].answer ==
              (first ? entry.value.first : entry.value.last),
        )
        .length;
  }

  Set<LessonGoal> get review {
    final questions = items;
    return {
      for (final (i, q) in questions.indexed)
        if (answers[i]?.last != q.answer) q.goal,
    };
  }

  void select(String value) {
    if (submitted) throw StateError('Submitted quiz');
    if (!items[index].accepts(value)) throw ArgumentError.value(value);
    final values = answers.putIfAbsent(index, () => []);
    if (values.lastOrNull != value) values.add(value);
  }

  void submit() {
    if (submitted) return;
    submitted = true;
    history.add((first: firstScore, finalScore: score));
  }

  void retry() {
    if (!submitted) throw StateError('Unfinished quiz');
    round++;
    answers.clear();
    index = 0;
    submitted = false;
  }

  Map<String, Object> toJson() => {
    'done': [for (final goal in completed) goal.name],
    'round': round,
    'index': index,
    'submitted': submitted,
    'answers': {for (final e in answers.entries) '${e.key}': e.value},
    'history': [
      for (final h in history) [h.first, h.finalScore],
    ],
  };
  void restore(Map<String, dynamic> data) {
    for (final name in data['done']) {
      completed.add(LessonGoal.values.byName(name));
    }
    round = data['round'];
    index = data['index'];
    submitted = data['submitted'];
    for (final e in (data['answers'] as Map).entries) {
      answers[int.parse(e.key)] = List<String>.from(e.value);
    }
    for (final h in data['history']) {
      history.add((first: h[0] as int, finalScore: h[1] as int));
    }
  }
}

const pondPath = [LessonGoal.join, LessonGoal.separate, LessonGoal.missing];
const additionPath = [
  LessonGoal.patterns,
  LessonGoal.ten,
  LessonGoal.sixSeven,
  LessonGoal.eightNine,
  LessonGoal.pictureSum,
  LessonGoal.arrivals,
  LessonGoal.collections,
  LessonGoal.swap,
  LessonGoal.explain,
];

List<ChapterItem> additionItems(int round) {
  final k = round % 3;
  final a = 2 + k, b = 4 + k, c = 3 + k, t = 6 + k % 2, u = 9 - k % 2;
  final total = b + 3;
  final equation = '$a + 4 = ${a + 4}';
  final reason = 'Both groups are flowers, so count them together.';
  return [
    ChapterItem(
      LessonGoal.patterns,
      'How many dots can you spot?',
      '${a + 3}',
      'See $a solid dots and 3 rings. Together they make ${a + 3}.',
      dots: (a, 3),
    ),
    ChapterItem(
      LessonGoal.ten,
      'How many more dots will fill the frame?',
      '${5 - c}',
      'A full frame holds 10. There are ${5 + c} dots and ${5 - c} empty spaces.',
      dots: (5, c),
    ),
    ChapterItem(
      LessonGoal.sixSeven,
      'Build $t with two parts. $a + □ = $t. What goes in the box?',
      '${t - a}',
      '$a + ${t - a} = $t. Count on from $a.',
    ),
    ChapterItem(
      LessonGoal.eightNine,
      'Which pair makes $u?',
      '$b + ${u - b}',
      'The two parts are $b and ${u - b}. They total $u.',
      choices: ['$b + ${u - b - 1}', '$b + ${u - b}', '$b + ${u - b + 1}']
        ..shuffleWithOffset(k),
    ),
    ChapterItem(
      LessonGoal.pictureSum,
      'Which number sentence matches the two groups?',
      equation,
      'The solid dots and rings together show $equation.',
      dots: (a, 4),
      choices: [equation, '$a + 4 = ${a + 3}', '$a + 3 = ${a + 3}']
        ..shuffleWithOffset(k),
    ),
    ChapterItem(
      LessonGoal.arrivals,
      '$b kids are on a trail. 3 more join them. How many kids walk together now?',
      '$total',
      'Keep the first $b and count on 3. $b + 3 = $total.',
      dots: (b, 3),
    ),
    ChapterItem(
      LessonGoal.collections,
      'A shelf holds $c tall cups and 2 short cups. How many cups are there in all?',
      '${c + 2}',
      'Count both sizes. $c + 2 = ${c + 2}.',
    ),
    ChapterItem(
      LessonGoal.swap,
      '$a + 5 = ${a + 5}. Swap the groups. 5 + □ = ${a + 5}. What is missing?',
      '$a',
      'The same two groups trade places. 5 + $a = ${a + 5}.',
    ),
    ChapterItem(
      LessonGoal.explain,
      'A garden has $c daisies and 4 roses. Why does $c + 4 give the number of flowers?',
      reason,
      'Every daisy and every rose counts once. $c + 4 = ${c + 4}.',
      choices: [
        'Only roses count as flowers.',
        'The roses leave the garden.',
        reason,
      ]..shuffleWithOffset(k),
    ),
  ];
}
