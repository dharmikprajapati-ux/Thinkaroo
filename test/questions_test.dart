import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:thinkaroo/learning.dart';
import 'package:thinkaroo/progress.dart';

void main() {
  test('Every pair is valid, distinct, reproducible and scored correctly', () {
    final seen = <String>{};
    for (final quiz in [false, true]) {
      for (var round = 0; round < variantsPerFamily; round++) {
        final items = generateRound(quiz: quiz, round: round);
        final replay = generateRound(quiz: quiz, round: round);
        expect(items.length, 3);
        expect(items.map((s) => s.worked).toSet().length, 3);
        for (final (i, s) in items.indexed) {
          expect(seen.add(s.text), isTrue);
          expect(s.text + s.hint, isNot(contains('{')));
          expect(s.answer, inInclusiveRange(1, 10));
          expect(s.join ? s.answer - s.change : s.answer + s.change, s.start);
          expect(s.choices.toSet(), {s.start, s.change, s.answer});
          expect(s.choices.toSet().length, 3);
          expect(s.choices, replay[i].choices);
        }
      }
      expect(
        generateRound(quiz: quiz, round: 40).first.text,
        generateRound(quiz: quiz, round: 0).first.text,
      );
    }
    expect(seen.length, 240);
  });
  test('Singular forms and invalid operands', () {
    final duck = practiceFamilies.first.make((3, 1), 1);
    expect(duck.text, contains('1 swims away'));
    expect(duck.hint, contains('1 duck?'));
    expect(() => practiceFamilies.first.make((8, 4), 1), throwsArgumentError);
    expect(() => practiceFamilies[1].make((8, 3), 1), throwsArgumentError);
  });
  test('New and legacy saved questions keep their original presentation', () {
    final p = Progress();
    p.sessions[Mode.quiz] = Session(Mode.quiz, round: 13);
    final restored = Progress.decode(p.encode());
    expect(restored.encode(), p.encode());
    final legacy = jsonDecode(p.encode());
    for (final m in Mode.values) {
      final data = legacy[m.name]['session'];
      data.remove('round');
      for (final item in data['items']) {
        item.remove('family');
        item.remove('order');
      }
    }
    final old = Progress.decode(jsonEncode(legacy));
    expect(old.sessions[Mode.practice]!.attempts.first.story.choices, [
      3,
      5,
      8,
    ]);
  });
}
