enum Mode { practice, quiz }

class Story {
  const Story(
    this.start,
    this.change,
    this.picture,
    this.text,
    this.hint, {
    this.join = false,
  }) : assert(start > 0 && change > 0 && start != change),
       assert(
         join
             ? start + change <= 10
             : start <= 10 && start > change && start != 2 * change,
       );

  final int start, change;
  final String picture, text, hint;
  final bool join;
  int get answer => join ? start + change : start - change;
  String get worked => '$start ${join ? "+" : "−"} $change = $answer';
  List<int> get choices => [start, change, answer]..sort();
}

const stories = [
  Story(
    8,
    3,
    '🦆',
    '8 ducks are on a pond. 3 swim away. How many are left?',
    'What happened to the 3 ducks?',
  ),
  Story(
    4,
    2,
    '🐞',
    '4 bugs sit on a leaf. 2 more land. How many bugs are there now?',
    'Do the new bugs join the others?',
    join: true,
  ),
  Story(
    7,
    5,
    '🍓',
    '7 berries are in a bowl. Mia eats 5. How many are left?',
    'Which berries are still in the bowl?',
  ),
];

const quizStories = [
  Story(
    6,
    2,
    "🍎",
    "6 apples are on a plate. I eat 2. How many are left?",
    "How many stayed on the plate?",
  ),
  Story(
    3,
    5,
    "🐝",
    "3 bees are on a flower. 5 more come. How many bees are there now?",
    "Count both groups.",
    join: true,
  ),
  Story(
    10,
    6,
    "🎈",
    "10 balloons are tied up. 6 fly away. How many are left?",
    "How many stayed tied up?",
  ),
];

class Attempt {
  Attempt(this.story, this.mode);
  final Story story;
  final Mode mode;
  final _answers = <int>[];
  List<int> get answers => List.unmodifiable(_answers);
  int? get last => _answers.lastOrNull;
  bool get firstCorrect => _answers.firstOrNull == story.answer;
  bool get correct => last == story.answer;
  bool get hinted => mode == Mode.practice && last != null && !firstCorrect;
  bool get complete =>
      mode == Mode.practice && (correct || _answers.length == 2);
  String get prompt => !story.join && last == story.change
      ? 'You picked how many went away. How many stayed?'
      : story.hint;
}

class Session {
  Session(Mode mode)
    : this.withItems(mode, mode == Mode.quiz ? quizStories : stories);
  Session.withItems(this.mode, List<Story> items)
    : attempts = List.unmodifiable(items.map((s) => Attempt(s, mode))) {
    if (items.isEmpty) throw ArgumentError('Empty session');
  }
  final Mode mode;
  final List<Attempt> attempts;
  bool _submitted = false;
  bool get submitted => _submitted;
  int get score => attempts.where((a) => a.correct).length;
  int get firstScore => attempts.where((a) => a.firstCorrect).length;

  void answer(int index, int value) {
    final a = attempts[index];
    if (submitted || a.complete) throw StateError('Answer locked');
    if (!a.story.choices.contains(value)) throw ArgumentError.value(value);
    if (mode == Mode.practice || a.last != value) a._answers.add(value);
  }

  void submit() {
    if (mode == Mode.practice && attempts.any((a) => !a.complete)) {
      throw StateError('Finish practice first');
    }
    _submitted = true;
  }
}
