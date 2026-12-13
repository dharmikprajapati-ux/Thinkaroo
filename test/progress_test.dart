import 'package:material_ui/material_ui.dart' show ValueKey;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:thinkaroo/learning.dart';
import 'package:thinkaroo/main.dart';
import 'package:thinkaroo/progress.dart';

void main() {
  late Directory dir;
  late ProgressStore db;
  late DateTime now;
  ProgressStore open() =>
      ProgressStore('${dir.path}/test.sqlite', now: () => now);
  setUp(() {
    now = DateTime(2026, 12, 1, 10);
    dir = Directory.systemTemp.createTempSync('thinkaroo');
    db = open();
  });
  tearDown(() {
    db.close();
    dir.deleteSync(recursive: true);
  });

  testWidgets('Choose an emoji, reload and restore Pip', (t) async {
    await t.pumpWidget(Thinkaroo(store: db, initial: db.load()));
    for (final (name, emoji) in [('Fox', '🦊'), ('Pip', '')]) {
      await t.tap(find.byTooltip('Choose mascot'));
      await t.pumpAndSettle();
      await t.tap(find.byTooltip(name));
      await t.pumpAndSettle();
      expect(db.load().mascot, emoji);
      expect(find.text('🦊'), emoji.isEmpty ? findsNothing : findsNWidgets(2));
    }
  });

  test('Wins combine across quizzes and survive repeated saves', () {
    final p = db.load()
      ..sprintWins = 1
      ..stars = 17
      ..driver = 'Sky';
    p.chapter.history.add((first: 5, finalScore: 5));
    expect(p.unlocked, isFalse);
    final quiz = p.sessions[Mode.quiz]!;
    for (final (i, a) in quiz.attempts.indexed) {
      quiz.answer(i, a.story.answer);
    }
    quiz.submit();
    db.save(p);
    db.save(p);
    db.close();
    db = open();
    final saved = db.load();
    expect(saved.victories, 3);
    expect(saved.unlocked, isTrue);
    expect(saved.driver, 'Sky');
    expect(saved.stars, 17);
  });

  test('Restart retains both modes, including hint, draft and revisions', () {
    final p = db.load();
    p.sessions[Mode.practice]!.answer(0, 8);
    p.removed = 3;
    p.selection = 5;
    p.mode = Mode.quiz;
    p.sessions[Mode.quiz]!
      ..answer(0, 6)
      ..answer(0, 4);
    p.go(1);
    db.save(p);
    db.close();
    db = open();
    final r = db.load();
    expect(r.mode, Mode.quiz);
    expect(r.positions[Mode.quiz], 1);
    expect(r.sessions[Mode.quiz]!.attempts.first.answers, [6, 4]);
    expect(r.removed, 3);
    expect(r.selection, 5);
    expect(r.sessions[Mode.practice]!.attempts.first.hinted, isTrue);
    expect(db.recent(), isEmpty);
  });

  test('Retry preserves completed results and skips, saves are idempotent', () {
    final p = db.load();
    p.sessions[Mode.practice]!
      ..answer(0, 8)
      ..answer(0, 5)
      ..answer(1, 6)
      ..answer(2, 2)
      ..submit();
    db.save(p);
    db.save(p);
    p.sessions[Mode.practice] = Session(Mode.practice);
    db.save(p);
    p.sessions[Mode.quiz]!
      ..answer(0, 6)
      ..answer(0, 4)
      ..submit();
    db.save(p);
    db.close();
    db = open();
    final history = db.recent();
    expect(history.length, 2);
    expect(history.first.session.attempts.last.last, isNull);
    expect(history.first.session.firstScore, 0);
    expect(history.last.session.firstScore, 2);
    expect(history.last.session.score, 3);
    expect(history.last.session.attempts.first.hinted, isTrue);
    expect(db.load().sessions[Mode.practice]!.submitted, isFalse);
    expect(() => db.load().sessions[Mode.quiz]!.answer(1, 8), throwsStateError);
  });

  testWidgets('Resume, submit, try again and view saved history', (t) async {
    Future<void> start() async =>
        t.pumpWidget(Thinkaroo(store: db, initial: db.load()));
    Future<void> tap(String label) async {
      final f = find.text(label);
      await t.ensureVisible(f);
      await t.pumpAndSettle();
      await t.tap(f);
      await t.pumpAndSettle();
    }

    await start();
    await tap('Use Pip');
    await tap('Quiz');
    await tap('4');
    await tap('Next');
    await t.pumpWidget(const Thinkaroo(key: ValueKey(1)));
    db.close();
    db = open();
    await start();
    await tap('Let’s go');
    expect(
      find.text(generateRound(quiz: true, round: 0)[1].text),
      findsOneWidget,
    );
    await tap('Next');
    await tap('Submit quiz');
    await tap('Try again');
    expect(db.load().sessions[Mode.quiz]!.round, 1);
    expect(find.text(quizFamilies.first.make((6, 2), 0).text), findsNothing);
    await tap('History');
    expect(find.textContaining('First try: 1/3'), findsOneWidget);
  });

  void practice() {
    final p = db.load();
    p.sessions[Mode.practice]!
      ..answer(0, 8)
      ..answer(0, 5)
      ..answer(1, 6)
      ..answer(2, 2)
      ..submit();
    db.save(p);
  }

  test('Coached attempt then independent success after 48 hours', () {
    expect(db.pending(), isNull);
    practice();
    final task = db.pending()!;
    expect(task.story.answer, 7);
    now = now.add(const Duration(hours: 48) - const Duration(seconds: 1));
    expect(() => db.completeCheck(task, 7), throwsStateError);
    db.close();
    db = open();
    now = now.add(const Duration(seconds: 1));
    db.completeCheck(db.pending()!, 7);
    expect(() => db.completeCheck(task, 7), throwsStateError);
    expect(db.pending(), isNull);
    expect(db.recent().length, 2);
    expect(db.recent().first.session.firstScore, 1);
    expect(db.recent().last.session.firstScore, 2);
    expect(db.load().sessions[Mode.quiz]!.submitted, isFalse);
  });

  test('Exclude seen pairs and stop when contexts run out', () {
    final other = freshCheck({}, {(9, 2)})!;
    expect((other.start, other.change), isNot((9, 2)));
    expect(freshCheck(checkFamilies.map((f) => f.id).toSet(), {}), isNull);
  });

  for (final hours in [72, 73]) {
    testWidgets('One uncoached answer and history at $hours hours', (t) async {
      practice();
      await t.pumpWidget(Thinkaroo(store: db, initial: db.load()));
      await t.tap(find.text('Use Pip'));
      await t.pumpAndSettle();
      await t.tap(find.text('Practice'));
      await t.pumpAndSettle();
      expect(find.textContaining('Independent check opens'), findsOneWidget);
      now = now.add(Duration(hours: hours));
      await t.pump(Duration(hours: hours));
      await t.pumpAndSettle();
      await t.tap(find.text('Try one on your own'));
      await t.pumpAndSettle();
      expect(find.text('9 − 2 = 7'), findsNothing);
      await t.tap(find.text('9'));
      await t.pumpAndSettle();
      expect(find.text('9 − 2 = 7'), findsOneWidget);
      expect(db.recent().first.session.firstScore, 0);
      await t.tap(find.text('Done'));
      await t.pumpAndSettle();
      await t.ensureVisible(find.text('History'));
      await t.tap(find.text('History'));
      await t.pumpAndSettle();
      expect(
        find.textContaining(
          hours == 72 ? 'Independent check ·' : 'Independent check (late)',
        ),
        findsOneWidget,
      );
    });
  }
}
