import 'questions.dart';
export 'questions.dart';

enum Mode { practice, quiz }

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
  Session(Mode mode, {int round = 0})
    : this.withItems(
        mode,
        generateRound(quiz: mode == Mode.quiz, round: round),
        round: round,
      );
  final int round;
  final FocusSkill? focus;
  final Topic? assignment;
  Session.withItems(
    this.mode,
    List<Story> items, {
    this.round = 0,
    this.focus,
    this.assignment,
  }) : attempts = List.unmodifiable(items.map((s) => Attempt(s, mode))) {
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

enum FocusSkill {
  start(
    false,
    'What changed?',
    'Twice you chose the starting number.',
    '6 ducks swim. 2 leave. Count back two steps from 6 to get 4.',
  ),
  removed(
    false,
    'What stayed?',
    'Twice you chose how many went away.',
    '6 ducks swim. 2 leave. The 2 are gone. The other 4 stay.',
  ),
  join(
    true,
    'Put both groups together',
    'Twice you counted just one group.',
    '3 bugs land. 2 more join. Start at 3 and count on two steps to 5.',
  );

  const FocusSkill(this.addition, this.title, this.reason, this.example);
  final bool addition;
  final String title, reason, example;
}

// Read submitted sessions newest first. A retry is part of the original
// attempt, never another observation. Keep only the latest evidence per sum.
FocusSkill? recommend(Iterable<Session> recent) {
  final seen = <(bool, int, int)>{};
  final windows = {true: <FocusSkill?>[], false: <FocusSkill?>[]};
  final candidates = <FocusSkill>[];
  for (final session in recent) {
    if (!session.submitted) continue;
    for (final a in session.attempts.reversed) {
      final s = a.story;
      final window = windows[s.join]!;
      if (a.last == null ||
          window.length >= 4 ||
          !seen.add((s.join, s.start, s.change))) {
        continue;
      }
      final error = a.firstCorrect
          ? null
          : s.join
          ? FocusSkill.join
          : a.answers.first == s.start
          ? FocusSkill.start
          : FocusSkill.removed;
      window.add(error);
      if (error != null) candidates.add(error);
    }
  }
  for (final skill in candidates) {
    final window = windows[skill.addition]!;
    if (window.take(2).every((e) => e == null)) continue;
    if (window.where((e) => e == skill).length >= 2) return skill;
  }
  return null;
}
