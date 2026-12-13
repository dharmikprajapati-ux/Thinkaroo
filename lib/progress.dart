import 'dart:convert';

import 'package:sqlite3/sqlite3.dart' show Database, sqlite3;

import 'learning.dart';
import 'chapter.dart';
import 'course.dart';
import 'subtraction.dart';
import 'garden.dart';
import 'garage.dart';
import 'quiz_coach.dart';
import 'fluency.dart';

class Progress {
  final plans = <QuizPlan>[];
  final garage = Garage();
  final garden = Garden();
  final subtraction = SubtractionRound();
  final course = List.generate(units.length, (_) => UnitRecord());
  List<ChapterReport> get reports =>
      course.expand((r) => r.reports).toList()
        ..sort((a, b) => b.date.compareTo(a.date));
  final assignments = <FocusSet>[];
  Iterable<FocusSet> get sets => [
    ...assignments.reversed,
    ...reports.map((r) => r.focus).whereType<FocusSet>(),
  ];
  FocusSet? get pendingSet =>
      sets.where((s) => s.completed == null && s.started).firstOrNull;
  ChapterReport? get suggestion {
    final last = reports.firstOrNull;
    if (last == null ||
        last.dismissed ||
        last.focus == null ||
        last.focus!.completed != null) {
      return null;
    }
    return last;
  }

  List<int>? lessonDraft;
  bool welcomed = false;
  bool get needsWelcome => !welcomed && driver == 'Pip';
  String mascot = '';
  String driver = 'Pip';
  int storyWins = 0, sprintWins = 0, stars = 0;
  final bestFast = <Drill, int>{};
  int get victories =>
      course
          .expand((r) => r.scores)
          .where((score) => winsQuiz(score, 10))
          .length +
      storyWins +
      sprintWins +
      [chapter, addition].fold<int>(
        0,
        (sum, path) =>
            sum +
            path.history
                .where((h) => winsQuiz(h.finalScore, path.length))
                .length,
      );
  bool get unlocked => victories >= 3;
  String get rallyStatus =>
      unlocked ? 'Race unlocked' : '$victories of 3 wins • Race locked';
  final chapter = ChapterProgress();
  final addition = ChapterProgress(addition: true);
  Mode mode = Mode.practice;
  final sessions = {for (final m in Mode.values) m: Session(m)};
  final positions = {for (final m in Mode.values) m: 0};
  int? selection;
  int removed = 0;
  Session? queued;
  bool muted = false;
  bool music = false;
  int musicLevel = 35;
  bool still = false;

  bool get canStart {
    final p = sessions[Mode.practice]!;
    return p.submitted ||
        (p.assignment == null &&
            p.focus == null &&
            selection == null &&
            removed == 0 &&
            p.attempts.every((a) => a.last == null));
  }

  void startAssignment() {
    if (queued == null || !canStart) throw StateError('Finish practice first');
    mode = Mode.practice;
    sessions[mode] = queued!;
    queued = null;
    go(0);
  }

  void go(int position) {
    positions[mode] = position;
    if (mode == Mode.quiz) return;
    selection = null;
    removed = 0;
  }

  String encode() => jsonEncode({
    'coachV1': [for (final p in plans) p.encode()],
    'lessonDraft': lessonDraft,
    'skillSets': [for (final s in assignments) s.encode()],
    'garageV2': garage.encode(),
    'rallyKits': {
      for (final e in garage.kits.entries) e.key.name: e.value.encode(),
    },
    'raceBestsV1': garage.bestTimes,
    'rallyRep': garage.reputation,
    'warmDay': garage.warmDay,
    'warmStarts': garage.warmStarts,
    'rallyLimits': garage.limits,
    'rallyRemainingMs': garage.remaining.inMilliseconds,
    'gardenV1': garden.encode(),
    if (subtraction.started) 'subtractionV1': subtraction.encode(),
    'courseV1': [for (final r in course) r.encode()],
    'welcomed': welcomed,
    'mascot': mascot,
    'driver': driver,
    'storyWins': storyWins,
    'sprintWins': sprintWins,
    'stars': stars,
    'bestFast': {for (final e in bestFast.entries) e.key.name: e.value},
    'chapter1v1': chapter.toJson(),
    'additionV1': addition.toJson(),
    'mode': mode.name,
    'selection': selection,
    'removed': removed,
    'muted': muted,
    'music': music,
    'musicLevel': musicLevel,
    'still': still,
    if (queued != null) 'queued': _snapshot(queued!),
    for (final m in Mode.values)
      m.name: {'position': positions[m], 'session': _snapshot(sessions[m]!)},
  });

  static Progress decode(String data) {
    final map = jsonDecode(data);
    final p = Progress()
      ..welcomed = map['welcomed'] ?? false
      ..mascot = map['mascot'] ?? ''
      ..driver = map['driver'] ?? 'Pip'
      ..storyWins = map['storyWins'] ?? 0
      ..sprintWins = map['sprintWins'] ?? 0
      ..stars = map['stars'] ?? 0
      ..mode = Mode.values.byName(map['mode'])
      ..selection = map['selection']
      ..removed = map['removed']
      ..queued = map['queued'] == null ? null : _restore(map['queued'])
      ..muted = map['muted'] ?? false
      ..music = map['music'] ?? false
      ..musicLevel = ((map['musicLevel'] as int?) ?? 35).clamp(1, 100)
      ..still = map['still'] ?? false;
    p.lessonDraft = (map['lessonDraft'] as List?)?.cast<int>();
    for (final v in map['skillSets'] ?? []) {
      p.assignments.add(FocusSet.restore(v));
    }
    if (map['raceBestsV1'] case final Map records) {
      for (final entry in records.entries) {
        if (entry.key is String && entry.value is int && entry.value >= 0) {
          p.garage.bestTimes[entry.key] = entry.value;
        }
      }
    }
    if (map['coachV1'] case final List plans) {
      for (final plan in plans) {
        p.plans.add(QuizPlan.read(plan));
      }
    }
    p.garage.readLimits(map['rallyLimits']);
    if (map['rallyRemainingMs'] case final int ms) {
      p.garage.remaining = Duration(
        milliseconds: ms.clamp(
          0,
          Duration(minutes: p.garage.minutes).inMilliseconds,
        ),
      );
    }
    p.garage.warmDay = map['warmDay'] ?? 0;
    p.garage.warmStarts = map['warmStarts'] ?? 0;
    p.garage.reputation = map['rallyRep'] ?? 0;
    final kits = map['rallyKits'];
    if (kits is Map) {
      for (final e in p.garage.kits.entries) {
        e.value.restore(kits[e.key.name]);
      }
    }
    if (map['garageV2'] case final Map access) {
      p.garage.readAccess(access);
    } else if (map['garageV1'] is List) {
      p.garage.restore(map['garageV1']);
    }
    if (map['gardenV1'] != null) p.garden.restore(map['gardenV1']);
    if (map['subtractionV1'] != null) {
      p.subtraction.restore(map['subtractionV1']);
    }
    final saved = map["courseV1"] as List? ?? [];
    for (final (i, row) in saved.indexed) {
      p.course[i].restore(row);
    }
    for (final drill in Drill.values) {
      final int? best = map['bestFast']?[drill.name];
      if (best != null) p.bestFast[drill] = best;
    }
    if (map['additionV1'] != null) p.addition.restore(map['additionV1']);
    if (map['chapter1v1'] != null) p.chapter.restore(map['chapter1v1']);
    for (final m in Mode.values) {
      final row = map[m.name];
      p.sessions[m] = _restore(row['session']);
      final int index = row['position'];
      if (p.sessions[m]!.mode != m ||
          index < 0 ||
          index >= p.sessions[m]!.attempts.length) {
        throw const FormatException('Invalid session position');
      }
      p.positions[m] = index;
    }
    return p;
  }
}

// Freeze story content with each run so editing the catalog cannot change past results.
Map<String, Object> _snapshot(Session s) => {
  'mode': s.mode.name,
  'round': s.round,
  if (s.assignment != null) 'assignment': s.assignment!.name,
  if (s.focus != null) 'focus': s.focus!.name,
  'submitted': s.submitted,
  'items': [
    for (final a in s.attempts)
      {
        'family': a.story.family,
        'order': a.story.choices,
        'start': a.story.start,
        'change': a.story.change,
        'join': a.story.join,
        'picture': a.story.picture,
        'text': a.story.text,
        'hint': a.story.hint,
        'answers': a.answers,
      },
  ],
};

Session _restore(Map<String, dynamic> data) {
  final List items = data['items'];
  final session = Session.withItems(
    Mode.values.byName(data['mode']),
    [
      for (final i in items)
        Story(
          i['start'],
          i['change'],
          i['picture'],
          i['text'],
          i['hint'],
          join: i['join'],
          family: i['family'] ?? 'legacy',
          order: (i['order'] as List?)?.cast<int>(),
        ),
    ],
    round: data['round'] ?? 0,
    assignment: data['assignment'] == null
        ? null
        : Topic.values.byName(data['assignment']),
    focus: data['focus'] == null
        ? null
        : FocusSkill.values.byName(data['focus']),
  );
  for (var n = 0; n < items.length; n++) {
    for (final value in items[n]['answers']) {
      session.answer(n, value);
    }
  }
  if (data['submitted']) session.submit();
  return session;
}

typedef Result = ({DateTime date, Session session, DateTime? practiceDate});

class FollowUp {
  FollowUp(this.practiceDate, this.story);
  final DateTime practiceDate;
  final Story story;
  DateTime get due => practiceDate.add(const Duration(hours: 48));
  bool ready(DateTime now) => !now.isBefore(due);
}

class ProgressStore {
  final DateTime Function() now;
  ProgressStore(String path, {this.now = DateTime.now})
    : _db = sqlite3.open(path) {
    try {
      if (_db.userVersion > 1) throw StateError('Newer database version');
      _db.execute(
        'CREATE TABLE IF NOT EXISTS active (id INTEGER PRIMARY KEY, data TEXT NOT NULL)',
      );
      _db.execute(
        'CREATE TABLE IF NOT EXISTS history (id INTEGER PRIMARY KEY, finished INTEGER NOT NULL, data TEXT NOT NULL)',
      );
      _db.execute(
        'CREATE TABLE IF NOT EXISTS school (id INTEGER PRIMARY KEY AUTOINCREMENT, day TEXT NOT NULL, topic TEXT NOT NULL, earned INTEGER NOT NULL, total INTEGER NOT NULL, retake INTEGER NOT NULL, prior INTEGER)',
      );
      if (_db.userVersion == 0) _db.userVersion = 1;
    } catch (_) {
      close();
      rethrow;
    }
  }
  final Database _db;
  void close() => _db.close();

  List<SchoolMark> school() => [
    for (final row in _db.select(
      'SELECT * FROM school ORDER BY day DESC,id DESC',
    ))
      SchoolMark(
        id: row['id'],
        day: DateTime.parse(row['day']),
        topic: Topic.values.byName(row['topic']),
        earned: row['earned'],
        total: row['total'],
        retake: row['retake'] == 1,
        prior: row['prior'],
      ),
  ];

  void changeMark(SchoolMark mark, {bool delete = false}) {
    if (!delete) {
      if (mark.total < 1 ||
          mark.earned < 0 ||
          mark.earned > mark.total ||
          mark.day.isAfter(now())) {
        throw ArgumentError('Invalid score');
      }
      if (mark.prior != null &&
          !school().any(
            (old) => mark.canCompare(old) && old.id == mark.prior,
          )) {
        throw ArgumentError('Invalid comparison');
      }
    }
    _db.execute('BEGIN IMMEDIATE');
    try {
      if (mark.id != null) {
        _db.execute('UPDATE school SET prior=NULL WHERE prior=?', [mark.id]);
        _db.execute('DELETE FROM school WHERE id=?', [mark.id]);
      }
      if (!delete) {
        _db.execute(
          'INSERT INTO school(id,day,topic,earned,total,retake,prior) VALUES(?,?,?,?,?,?,?)',
          [
            mark.id,
            mark.day.toIso8601String(),
            mark.topic.name,
            mark.earned,
            mark.total,
            mark.retake ? 1 : 0,
            mark.prior,
          ],
        );
      }
      _db.execute('COMMIT');
    } catch (_) {
      _db.execute('ROLLBACK');
      rethrow;
    }
  }

  void clearLearner() {
    _db.execute('BEGIN IMMEDIATE');
    try {
      for (final table in ['active', 'history', 'school']) {
        _db.execute('DELETE FROM $table');
      }
      _db.execute('COMMIT');
    } catch (_) {
      _db.execute('ROLLBACK');
      rethrow;
    }
  }

  Progress load() {
    final rows = _db.select('SELECT data FROM active WHERE id=1');
    if (rows.isEmpty) return Progress();
    final String data = rows.single['data'];
    final progress = Progress.decode(data);
    // Credit existing full quizzes once when upgrading older progress.
    if (!data.contains('"storyWins"')) {
      for (final row in _db.select('SELECT data FROM history')) {
        final snapshot = jsonDecode(row['data']);
        if (snapshot['mode'] != 'quiz' || snapshot['practiceDate'] != null) {
          continue;
        }
        final prior = _restore(snapshot);
        if (winsQuiz(prior.score, prior.attempts.length)) progress.storyWins++;
      }
    }
    return progress;
  }

  void save(Progress progress) {
    // Only the transition to submitted creates a history record.
    _db.execute('BEGIN IMMEDIATE');
    try {
      final previous = load();
      final quiz = progress.sessions[Mode.quiz]!;
      progress.storyWins =
          previous.storyWins +
          (quiz.submitted &&
                  !previous.sessions[Mode.quiz]!.submitted &&
                  winsQuiz(quiz.score, quiz.attempts.length)
              ? 1
              : 0);
      for (final m in Mode.values) {
        final next = progress.sessions[m]!;
        if (next.submitted && !previous.sessions[m]!.submitted) {
          _db.execute('INSERT INTO history(finished,data) VALUES (?,?)', [
            now().millisecondsSinceEpoch,
            jsonEncode(_snapshot(next)),
          ]);
        }
      }
      _db.execute('INSERT OR REPLACE INTO active(id,data) VALUES (1,?)', [
        progress.encode(),
      ]);
      _db.execute('COMMIT');
    } catch (_) {
      _db.execute('ROLLBACK');
      rethrow;
    }
  }

  // One pending check per practice window. Additional practice does not
  // postpone it. Scan only when opening the lesson or completing a run.
  FollowUp? pending() {
    DateTime? anchor;
    final used = <String>{};
    final pairs = <Pair>{};
    void include(Session s) {
      for (final a in s.attempts) {
        used.add(a.story.family);
        if (!a.story.join) pairs.add((a.story.start, a.story.change));
      }
    }

    for (final row in _db.select(
      'SELECT finished,data FROM history ORDER BY id',
    )) {
      final data = jsonDecode(row['data']);
      final session = _restore(data);
      include(session);
      if (data['practiceDate'] != null) {
        anchor = null;
      } else if (session.mode == Mode.practice) {
        anchor ??= DateTime.fromMillisecondsSinceEpoch(row['finished']);
      }
    }
    if (anchor == null) return null;
    load().sessions.values.forEach(include);
    final story = freshCheck(used, pairs);
    return story == null ? null : FollowUp(anchor, story);
  }

  void completeCheck(FollowUp check, int answer) {
    final finished = now();
    if (!check.ready(finished)) throw StateError('Too early');
    _db.execute('BEGIN IMMEDIATE');
    try {
      final current = pending();
      if (current?.practiceDate != check.practiceDate ||
          current?.story.text != check.story.text) {
        throw StateError('Check no longer current');
      }
      final session = Session.withItems(Mode.quiz, [check.story])
        ..answer(0, answer)
        ..submit();
      _db.execute('INSERT INTO history(finished,data) VALUES (?,?)', [
        finished.millisecondsSinceEpoch,
        jsonEncode({
          ..._snapshot(session),
          'practiceDate': check.practiceDate.millisecondsSinceEpoch,
        }),
      ]);
      _db.execute('COMMIT');
    } catch (_) {
      _db.execute('ROLLBACK');
      rethrow;
    }
  }

  List<Result> recent() => [
    for (final row in _db.select(
      'SELECT finished,data FROM history ORDER BY id DESC LIMIT 20',
    ))
      (
        date: DateTime.fromMillisecondsSinceEpoch(row['finished']),
        session: _restore(jsonDecode(row['data'])),
        practiceDate: switch (jsonDecode(row['data'])['practiceDate']) {
          int ms => DateTime.fromMillisecondsSinceEpoch(ms),
          _ => null,
        },
      ),
  ];
}

class SchoolMark {
  const SchoolMark({
    this.id,
    required this.day,
    required this.topic,
    required this.earned,
    required this.total,
    this.retake = false,
    this.prior,
  });
  final int? id, prior;
  final DateTime day;
  final Topic topic;
  final int earned, total;
  final bool retake;
  bool canCompare(SchoolMark old) =>
      old.id != id &&
      topic != Topic.mixed &&
      topic == old.topic &&
      !retake &&
      !old.retake &&
      old.day.isBefore(day);
  double? changeFrom(SchoolMark old) =>
      prior != null && old.id == prior && canCompare(old)
      ? 100 * (earned / total - old.earned / old.total)
      : null;
}
