import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thinkaroo/fluency.dart';
import 'package:thinkaroo/main.dart';
import 'package:thinkaroo/progress.dart';

void main() {
  test('All 396 facts have unique choices and a valid answer', () {
    final prompts = <String>{};
    for (var a = 0; a <= 10; a++) {
      for (var b = 0; b <= 10; b++) {
        for (final plus in [true, false]) {
          if (plus ? a + b > 10 : b > a) continue;
          for (var i = 0; i < 3; i++) {
            final f = Fact(a, b, plus, i, Random(1));
            expect(f.choices.toSet().length, 3);
            expect(f.choices, contains([a, b, plus ? a + b : a - b][i]));
            prompts.add(f.prompt);
          }
        }
      }
    }
    expect(prompts.length, 396);
  });
  test('Only correct answers earn speed bonuses and completed sets count', () {
    for (final drill in Drill.values) {
      final g = Sprint(22, drill: drill);
      expect(g.items.map((f) => f.prompt).toSet().length, 10);
      expect(
        g.items.where((f) => f.plus).length,
        drill == Drill.mixed
            ? 5
            : drill == Drill.plus
            ? 10
            : 0,
      );
      for (var i = 0; i < 8; i++) {
        g.pick(g.current.answer, Duration(seconds: i == 0 ? 5 : 6));
      }
      expect(g.won, isFalse);
      g.pick(g.current.answer, Sprint.limit);
      g.pick(
        g.current.choices.firstWhere((v) => v != g.current.answer),
        Duration.zero,
      );
      expect(g.won, isTrue);
      expect(g.stars, 9);
    }
  });
  testWidgets('Third quiz win opens the named car from a locked race', (
    t,
  ) async {
    final p = Progress()
      ..sprintWins = 2
      ..driver = 'Sam';
    await t.pumpWidget(Thinkaroo(initial: p));
    Future<void> tap(String s) async {
      final target = find.text(s);
      await t.ensureVisible(target);
      await t.pumpAndSettle();
      await t.tap(target);
      await t.pumpAndSettle();
    }

    await tap('Play');
    await tap('Race');
    expect(find.text('Start race'), findsNothing);
    await tap('Try Star Sprint');
    await tap('Start timed quiz');
    for (var i = 0; i < 10; i++) {
      final parts = t.widget<Text>(find.textContaining('□')).data!.split(' ');
      final a = int.tryParse(parts[0]),
          b = int.tryParse(parts[2]),
          c = int.tryParse(parts[4]);
      final plus = parts[1] == '+';
      final value = a == null
          ? (plus ? c! - b! : c! + b!)
          : b == null
          ? (plus ? c! - a : a - c!)
          : (plus ? a + b : a - b);
      await t.tap(find.text('$value'));
      await t.pump(const Duration(milliseconds: 500));
      await t.pumpAndSettle();
    }
    expect(p.victories, 3);
    expect(p.stars, 20);
    await tap('Go to race');
    expect(find.text('Sam'), findsOneWidget);
  });
}
