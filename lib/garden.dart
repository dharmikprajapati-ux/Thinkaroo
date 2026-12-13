import 'dart:math';

import 'course.dart';

enum Flower {
  sunny('Sunny'),
  berry('Berry'),
  sky('Sky');

  const Flower(this.label);
  final String label;
}

// Only the latest bloom and one review cue per chapter are needed.
class Plot {
  Plot(this.flower, this.review, this.variant, this.due);
  final Flower flower;
  final int? review;
  final int variant, due;
  bool ready(int now) => review != null && now >= due;
}

class Garden {
  final plots = <int, Plot>{};
  final goals = <int>[];
  final variants = <int>[];
  int chapter = 1, turn = 0;
  Flower flower = Flower.sunny;
  int? pick, revisit;
  bool retry = false;
  bool get active => goals.isNotEmpty;
  CardTask get question => taskFor(chapter, goals[turn], variants[turn]);
  bool get correct => pick != null && question.options[pick!] == question.key;
  bool get feedback => pick != null && (retry || correct);
  int get growth => turn + (feedback ? 1 : 0);

  int suggest(List<UnitRecord> course, DateTime now) {
    if (active) return chapter;
    for (final e in plots.entries) {
      if (e.value.ready(now.millisecondsSinceEpoch)) return e.key;
    }
    for (final (i, record) in course.indexed) {
      if (!plots.containsKey(i + 1) &&
          (record.finished || record.done.isNotEmpty)) {
        return i + 1;
      }
    }
    for (int u = 1; u <= course.length; u++) {
      if (!plots.containsKey(u)) return u;
    }
    return chapter;
  }

  void plant(int unit, Flower seed, UnitRecord record, DateTime now) {
    if (active) return;
    chapter = unit;
    flower = seed;
    turn = 0;
    pick = revisit = null;
    retry = false;
    final random = Random(now.microsecondsSinceEpoch);
    final plot = plots[unit];
    final due = plot != null && plot.ready(now.millisecondsSinceEpoch);
    final recent = <String>{};
    final focus = <int>{};
    if (due) {
      focus.add(plot.review!);
      recent.add(taskFor(unit, plot.review!, plot.variant).ask);
    }
    // Never inspect correctness for a quiz in progress or give away its prompts.
    if (record.active || record.finished) {
      for (int i = 0; i < 10; i++) {
        final q = record.quiz(unit, i);
        recent.add(q.ask);
        if (record.finished && q.options[record.responses[i]] != q.key) {
          focus.add(record.goalAt(i));
        }
      }
    }
    focus.addAll(record.done.toList()..shuffle(random));
    focus.addAll([0, 1, 2, 3, 4]..shuffle(random));
    for (final goal in focus.take(3)) {
      final start = random.nextInt(1000000);
      var v = start;
      while (v < start + 48 && recent.contains(taskFor(unit, goal, v).ask)) {
        v++;
      }
      goals.add(goal);
      variants.add(v);
      recent.add(taskFor(unit, goal, v).ask);
    }
  }

  void answer(int index) {
    if (!active || feedback || pick == index) return;
    RangeError.checkValidIndex(index, question.options);
    retry = pick != null;
    pick = index;
    if (!correct) revisit ??= turn;
  }

  // Return true only on the transition that plants the finished flower.
  bool advance(DateTime now) {
    if (!active || !feedback) return false;
    pick = null;
    retry = false;
    if (turn < 2) {
      turn++;
      return false;
    }
    final old = plots[chapter];
    final keep =
        old != null &&
        old.review != null &&
        !old.ready(now.millisecondsSinceEpoch);
    final missed = revisit;
    plots[chapter] = Plot(
      flower,
      keep
          ? old.review
          : missed == null
          ? null
          : goals[missed],
      keep ? old.variant : variants[missed ?? 0],
      keep
          ? old.due
          : now.add(const Duration(hours: 48)).millisecondsSinceEpoch,
    );
    goals.clear();
    variants.clear();
    turn = 0;
    revisit = null;
    return true;
  }

  Map<String, Object?> encode() => {
    'plots': [
      for (final e in plots.entries)
        [
          e.key,
          e.value.flower.name,
          e.value.review,
          e.value.variant,
          e.value.due,
        ],
    ],
    'chapter': chapter,
    'flower': flower.name,
    'goals': goals,
    'variants': variants,
    'turn': turn,
    'pick': pick,
    'retry': retry,
    'revisit': revisit,
  };
  void restore(Map data) {
    for (final row in data['plots']) {
      plots[row[0]] = Plot(
        Flower.values.byName(row[1]),
        row[2],
        row[3],
        row[4],
      );
    }
    chapter = data['chapter'];
    flower = Flower.values.byName(data['flower']);
    goals.addAll((data['goals'] as List).cast<int>());
    variants.addAll((data['variants'] as List).cast<int>());
    turn = data['turn'];
    pick = data['pick'];
    retry = data['retry'];
    revisit = data['revisit'];
  }
}
