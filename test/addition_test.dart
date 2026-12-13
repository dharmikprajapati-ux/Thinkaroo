import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:thinkaroo/chapter.dart';
import 'package:thinkaroo/main.dart';
import 'package:thinkaroo/progress.dart';

void main() {
  test('Each form covers the nine skills with independently checked keys', () {
    final keys = [
      [
        '5',
        '2',
        '4',
        '4 + 5',
        '2 + 4 = 6',
        '7',
        '5',
        '2',
        'Both groups are flowers, so count them together.',
      ],
      [
        '6',
        '1',
        '4',
        '5 + 3',
        '3 + 4 = 7',
        '8',
        '6',
        '3',
        'Both groups are flowers, so count them together.',
      ],
      [
        '7',
        '0',
        '2',
        '6 + 3',
        '4 + 4 = 8',
        '9',
        '7',
        '4',
        'Both groups are flowers, so count them together.',
      ],
    ];
    for (var k = 0; k < 3; k++) {
      final p = ChapterProgress(addition: true)..round = k;
      expect(p.items.map((q) => q.goal), additionPath);
      for (final (i, q) in p.items.indexed) {
        expect(q.choices.toSet().length, q.choices.length);
        expect(q.answer, keys[k][i]);
        p.index = i;
        p.select(keys[k][i]);
      }
      p.submit();
      expect(p.score, 9);
      expect(p.review, isEmpty);
      expect(() => p.select('1'), throwsStateError);
    }
  });

  test('Legacy progress survives and quiz attempts stay separate', () {
    final legacy = Progress()..chapter.completed.add(LessonGoal.join);
    final data = jsonDecode(legacy.encode()) as Map;
    data.remove('additionV1');
    final p = Progress.decode(jsonEncode(data));
    expect(p.chapter.completed, {LessonGoal.join});
    expect(p.addition.completed, isEmpty);
    p.addition
      ..select('3')
      ..select('5')
      ..index = 2;
    final db = ProgressStore(':memory:');
    addTearDown(db.close);
    db.save(p);
    final restored = db.load();
    expect(restored.addition.index, 2);
    restored.addition.submit();
    expect(restored.addition.firstScore, 0);
    expect(restored.addition.score, 1);
    expect(restored.addition.review.length, 8);
    expect(restored.chapter.history, isEmpty);
    expect(restored.chapter.items.length, 6);
  });

  testWidgets(
    'Switching the addends leads to a new lesson and saved completion',
    (t) async {
      final db = ProgressStore(':memory:');
      addTearDown(db.close);
      await t.pumpWidget(Thinkaroo(store: db, initial: db.load()));
      Future<void> tap(String label) async {
        final f = find.text(label);
        await t.ensureVisible(f);
        await t.pumpAndSettle();
        await t.tap(f);
        await t.pumpAndSettle();
      }

      await tap('Let’s play');
      await tap('Play');
      await tap('Topic 1 • Addition');
      await tap('Switch the groups');
      for (var i = 0; i < 5; i++) {
        await tap('Add a ring');
      }
      await tap('Swap the groups');
      expect(find.textContaining('2 + 5 = 5 + 2'), findsOneWidget);
      await tap('9');
      await tap('Next lesson');
      expect(find.text('Explain your thinking'), findsOneWidget);
      expect(db.load().addition.completed, {LessonGoal.swap});
    },
  );
}
