import "dart:ui";

import 'package:flutter_test/flutter_test.dart';
import 'package:thinkaroo/learning.dart';
import 'package:thinkaroo/main.dart';

void main() {
  test('Coached success stays separate from independent work', () {
    final s = Session(Mode.practice);
    s.answer(0, 8);
    expect(s.attempts.first.hinted, isTrue);
    s.answer(0, 5);
    expect(s.firstScore, 0);
    expect(s.score, 1);
    expect(() => s.answer(0, 5), throwsStateError);
    expect(s.submit, throwsStateError);
    s.answer(1, 6);
    s.answer(2, 5);
    s.answer(2, 5);
    s.submit();
    expect(s.firstScore, 1);
    expect(s.score, 2);
  });
  test('Quiz locks revisions and preserves blanks', () {
    final s = Session(Mode.quiz);
    expect(() => s.answer(0, -1), throwsArgumentError);
    s.answer(0, 6);
    s.answer(0, 4);
    expect(s.attempts.first.hinted, isFalse);
    s.submit();
    expect(s.firstScore, 0);
    expect(s.score, 1);
    expect(s.attempts.last.last, isNull);
    expect(() => s.answer(1, 8), throwsStateError);
  });
  test('Distinct choices and verified keys', () {
    final items = [
      ...generateRound(quiz: false, round: 0),
      ...generateRound(quiz: true, round: 0),
    ];
    expect(items.map((s) => s.answer), [5, 6, 2, 4, 8, 4]);
    for (final s in items) {
      expect(s.choices.toSet().length, 3);
    }
  });
  for (final width in [320.0, 390.0, 820.0, 1180.0]) {
    testWidgets('Practice and quiz at width $width', (t) async {
      await t.binding.setSurfaceSize(Size(width, 800));
      addTearDown(() => t.binding.setSurfaceSize(null));
      await t.pumpWidget(const Thinkaroo());
      Future<void> tap(String label) async {
        final f = find.text(label);
        await t.ensureVisible(f);
        await t.pumpAndSettle();
        await t.tap(f);
        await t.pumpAndSettle();
      }

      await tap('Let’s play');
      await tap('Play');
      await tap('Practice');
      await tap('8');
      await tap('Check');
      expect(
        find.text(practiceFamilies.first.make((8, 3), 0).hint),
        findsOneWidget,
      );
      await tap('5');
      await tap('Check');
      expect(find.textContaining('8 − 3 = 5'), findsOneWidget);
      await tap('Quiz');
      await tap('6');
      await tap('Next');
      await tap('Back');
      expect(find.textContaining('6 − 2 = 4'), findsNothing);
      await tap('4');
      await tap('Next');
      await tap('Next');
      await tap('Submit quiz');
      expect(find.text('6 − 2 = 4'), findsOneWidget);
      expect(find.text('Your answers: 6 → 4'), findsOneWidget);
      expect(find.text('Skipped'), findsNWidgets(2));
      await tap('Practice');
      expect(find.textContaining('8 − 3 = 5'), findsOneWidget);
    });
  }
}
