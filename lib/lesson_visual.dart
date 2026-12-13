import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'coin_lab.dart';
import 'course.dart';

extension VisualPrompt on CardTask {
  String get prompt => switch ((model.unit, model.goal)) {
    (11, 0) => 'How many cents is this coin worth?',
    (11, 1) => 'How many cents in all?',
    (11, 4) => 'What time does the clock show?',
    (10, 0) => 'How many sides does this shape have?',
    (10, 2) => 'What shape do you see after the turn?',
    (12, 0) => 'How many units long is the ribbon?',
    (12, 1) || (6, 0) || (6, 1) || (6, 2) || (6, 4) => ask.split('\n').last,
    _ => ask,
  };
  String get spoken {
    final m = model;
    final data = switch ((m.unit, m.goal)) {
      (10, 2) =>
        'This shape has ${[3, 4, 6][m.v % 3]} straight sides. Its corners stay the same when turned.',
      (11, 0) => Coin.values[m.v % 3].heads,
      (6, 0) => [
        ...List.filled(m.a, 'circle'),
        ...List.filled(m.b, 'triangle'),
      ].join(', '),
      (6, 1) => List.filled(m.d, 'mark').join(', '),
      (6, 2) => '${m.a} cats and ${m.b} dogs.',
      (6, 4) => 'A has ${m.a + m.b} votes. B has ${m.a}.',
      (12, 1) => List.filled(m.d, 'cube').join(', '),
      _ => null,
    };
    return data == null ? ask : '$data $prompt';
  }

  String get explanation => switch ((model.unit, model.goal)) {
    (11, 0) =>
      'A ${Coin.values[model.v % 3].name} is worth $key¢. ${Coin.values[model.v % 3].tails}',
    (1, 0) =>
      'Start at ${math.max(model.a, model.b)}. Count on ${math.min(model.a, model.b)} hops to reach $key frogs.',
    (6, 1) when model.d >= 5 =>
      'The slanted mark makes a group of 5. Then count ${model.d - 5} more.',
    (9, 0) => '$key has the most tens. Each blue bar stands for ten.',
    (9, 1) =>
      'The blue bars match. Count the yellow ones to find the smallest number.',
    (10, 1) || (10, 2) =>
      'Trace around the $key. Count a corner each time your finger turns.',
    (10, 3) => [
      'A sphere is round all over. It can roll in any direction.',
      'A cylinder has two flat circles and a curved side.',
      'A cube has six square faces.',
    ][model.v % 3],
    (13, 1) => [
      'Water helps when you are thirsty.',
      'Food gives you energy when you are hungry.',
      'A coat keeps your body warm in snow.',
    ][model.v % 3],
    (13, 2) => 'You need water and a safe home. A treat can wait.',
    (11, 4) =>
      'The short hand shows the hour. The long hand points to ${(model.v ~/ 3).isOdd ? "6 for 30 minutes" : "12 for o’clock"}.',
    _ => reason,
  };
}

const _ink = Color(0xff183f5c),
    _blue = Color(0xff3574cb),
    _mint = Color(0xff0a997f),
    _gold = Color(0xffffba42),
    _berry = Color(0xffd84e67),
    _line = Color(0xff96b4c6);
const _sky = Color(0xffe2f4ff),
    _foam = Color(0xffddf8ee),
    _cream = Color(0xfffff1d3),
    _lilac = Color(0xffeeeaff);
Color chapterTint(int u) => [_sky, _foam, _cream, _lilac][(u - 1) % 4];

class LessonVisual extends StatelessWidget {
  const LessonVisual(
    this.q, {
    super.key,
    required this.still,
    this.worked = false,
    this.speak,
  });
  final CardTask q;
  final bool still, worked;
  final ValueChanged<String>? speak;
  @override
  Widget build(BuildContext context) {
    final m = q.model;
    final coin = m.unit == 11 && m.goal < 2;
    final id = ValueKey((m, worked));
    final child = switch ((m.unit, m.goal)) {
      (11, 0) => CoinExplorer(
        key: id,
        still: still,
        testCoin: worked ? null : Coin.values[m.v % 3],
        speak: speak,
      ),
      (11, 1) => NickelCounter(m.a, key: id, worked: worked),
      _ => Semantics(
        image: true,
        label: q.spoken,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 490),
            child: AspectRatio(
              aspectRatio: 360 / 176,
              child: CustomPaint(painter: _MathPicture(q)),
            ),
          ),
        ),
      ),
    };
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: EdgeInsets.symmetric(
        vertical: coin ? 14 : 6,
        horizontal: coin ? 8 : 4,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            coin ? _sky : chapterTint(m.unit),
            coin ? _foam : Colors.white,
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xffd5e6ea)),
      ),
      child: still
          ? child
          : TweenAnimationBuilder<double>(
              key: ValueKey((m, worked, 'entrance')),
              duration: const Duration(milliseconds: 320),
              curve: Curves.easeOutCubic,
              tween: Tween(begin: .93, end: 1),
              builder: (_, v, w) => Transform.scale(scale: v, child: w),
              child: child,
            ),
    );
  }
}

// One 360 × 176 drawing surface keeps positions and equal lengths proportional
// on both phones and tablets. Counts come from the question's original draw.
class _MathPicture extends CustomPainter {
  _MathPicture(this.task);
  final CardTask task;
  LessonModel get m => task.model;
  late Canvas c;
  @override
  bool shouldRepaint(_MathPicture old) =>
      old.m != m || old.task.options.join() != task.options.join();
  void label(
    Object value,
    num x,
    num y, [
    double size = 20,
    Color color = _ink,
  ]) {
    final p = TextPainter(
      text: TextSpan(
        text: '$value',
        style: TextStyle(
          color: color,
          fontSize: size,
          fontWeight: FontWeight.w800,
          height: 1.05,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    p.paint(c, Offset(x - p.width / 2, y - p.height / 2));
  }

  void box(num x, num y, num w, num h, Color color, [double radius = 7]) {
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x.toDouble(), y.toDouble(), w.toDouble(), h.toDouble()),
        Radius.circular(radius),
      ),
      Paint()..color = color,
    );
  }

  void line(
    num x,
    num y,
    num a,
    num b, [
    Color color = _ink,
    double width = 3,
  ]) {
    c.drawLine(
      Offset(x.toDouble(), y.toDouble()),
      Offset(a.toDouble(), b.toDouble()),
      Paint()
        ..color = color
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round,
    );
  }

  void dot(num x, num y, num radius, Color color) {
    c.drawCircle(
      Offset(x.toDouble(), y.toDouble()),
      radius.toDouble(),
      Paint()..color = color,
    );
  }

  void token(num x, num y, Color color, [double radius = 13]) {
    dot(x, y + 2, radius, _ink.withAlpha(48));
    dot(x, y, radius, color);
    dot(
      x - radius * .3,
      y - radius * .35,
      radius * .24,
      Colors.white.withAlpha(140),
    );
  }

  void joinGroups(int a, int b, String icon, String first, String next) {
    for (int i = 0; i < 2; i++) {
      final count = i == 0 ? a : b;
      final center = 91 + i * 178;
      box(center - 77, 10, 154, 156, i == 0 ? _foam : _cream, 18);
      label(i == 0 ? first : next, center, 32, 17);
      final cols = count <= 4
          ? 2
          : count <= 9
          ? 3
          : count <= 16
          ? 4
          : 5;
      final rows = (count / cols).ceil();
      final gap = math.min(44.0, math.min(144 / cols, 108 / rows));
      for (int j = 0; j < count; j++) {
        final width = math.min(cols, count - j ~/ cols * cols);
        label(
          icon,
          center + (j % cols - (width - 1) / 2) * gap,
          102 + (j ~/ cols - (rows - 1) / 2) * gap,
          gap * .87,
        );
      }
    }
    label('+', 180, 88, 28);
  }

  void counters(
    int first,
    int second, {
    String? left,
    String? right,
    int removed = 0,
    int holes = 0,
    bool frame = false,
  }) {
    final total = first + second + holes;
    final slots = frame ? (total > 10 ? 20 : 10) : total;
    final cols = frame ? slots ~/ 2 : slots.clamp(1, 10);
    final rows = math.max(1, (slots / cols).ceil());
    final gap = math.min(46.0, 332 / cols);
    if (slots == 0) {
      label('0', 180, 88, 42);
      return;
    }
    for (int i = 0; i < slots; i++) {
      final local = frame ? i % 10 : i;
      final x =
          180 +
          (frame && slots == 20 ? (i < 10 ? -85 : 85) : 0) +
          (local % (frame ? 5 : cols) - ((frame ? 5 : cols) - 1) / 2) * gap;
      final y = 88 + (local ~/ (frame ? 5 : cols) - (rows - 1) / 2) * (gap + 4);
      if (frame || holes > 0) {
        box(x - gap / 2, y - gap / 2, gap, gap, _line, 4);
        box(
          x - gap / 2 + 1,
          y - gap / 2 + 1,
          gap - 2,
          gap - 2,
          Colors.white,
          4,
        );
      }
      if (i >= first + second) continue;
      final emoji = i < first ? left : right;
      if (emoji != null) {
        label(emoji, x, y, gap * .8);
      } else {
        token(x, y, i < first ? _blue : _gold, gap * .36);
      }
      if (i >= first + second - removed) {
        line(x - 12, y - 13, x + 12, y + 13, Colors.white, 7);
        line(x - 12, y - 13, x + 12, y + 13, _berry, 4);
      }
    }
  }

  void rows(
    int a,
    int b, {
    String? icon,
    String? other,
    String? top,
    String? bottom,
    bool bars = false,
  }) {
    final gap = math.min(
      43.0,
      (top == null ? 330 : 268) / math.max(1, math.max(a, b)),
    );
    final start = top == null
        ? 180 - (math.max(a, b) - 1) * gap / 2
        : 74 + gap / 2;
    for (int r = 0; r < 2; r++) {
      final y = 56 + 64 * r;
      if (top != null) label(r == 0 ? top : bottom!, 36, y, 18);
      for (int i = 0; i < (r == 0 ? a : b); i++) {
        final x = start + i * gap;
        final col = r == 0 ? _mint : _blue;
        if (bars) {
          box(x - gap / 2, y - 17, gap - 2, 34, col, 4);
        } else if (icon != null) {
          if (other == null) {
            box(
              x - gap * .48,
              y - 19,
              gap * .96,
              38,
              i < b ? _foam : _cream,
              5,
            );
          }
          label(r == 0 ? icon : other ?? icon, x, y, gap * .83);
        } else {
          token(x, y, col, gap * .36);
        }
      }
    }
  }

  void numberLine(
    int start,
    int steps, {
    bool back = false,
    bool distance = false,
  }) {
    final gap = math.min(62.0, 316 / math.max(steps, 1));
    final lo = 180 - gap * steps / 2;
    line(lo - 10, 100, 350 - lo, 100);
    for (int i = 0; i <= steps; i++) {
      final x = lo + gap * i;
      final value = start + (back ? i - steps : i);
      final end = i == (back ? 0 : steps);
      dot(x, 100, 6, end ? _berry : _blue);
      if (i == 0 || i == steps || gap >= 30 || value == 10) {
        label(
          end && !distance && steps != 0 ? '?' : value,
          x,
          126,
          gap < 25 ? 15 : 20,
        );
      }
      if (i == 0) continue;
      final path = Path()
        ..moveTo(x - gap, 92)
        ..quadraticBezierTo(x - gap / 2, 30, x, 92);
      c.drawPath(
        path,
        Paint()
          ..color = _mint
          ..strokeWidth = 2.6
          ..style = PaintingStyle.stroke,
      );
      final tip = back ? x - gap : x;
      line(tip, 92, tip + (back ? 6 : -6), 86, _mint, 2.5);
    }
    label(
      distance
          ? '+ ?'
          : back
          ? '− $steps'
          : '+ $steps',
      180,
      28,
      23,
    );
  }

  void steps(Object a, Object b, Object d, {String arrow = '→'}) {
    for (final (i, value) in [a, b, d].indexed) {
      final x = 60 + i * 120;
      box(x - 40, 58, 80, 66, value == '?' ? _gold : Colors.white, 18);
      label(value, x, 90, 29);
      if (i < 2) label(arrow, x + 60, 88, 24, _blue);
    }
  }

  void blocks(int tens, int ones, {bool addTen = false}) {
    final count = tens + (addTen ? 1 : 0);
    final left = 180 - (count * 19 + (ones > 0 ? 58 : 0)) / 2;
    for (int i = 0; i < count; i++) {
      final x = left + i * 19;
      for (int j = 0; j < 10; j++) {
        box(x, 23 + j * 13, 14, 12, i == tens ? _berry : _blue, 2);
      }
    }
    for (int j = 0; j < ones; j++) {
      box(
        left + count * 19 + 12 + j ~/ 5 * 18,
        52 + j % 5 * 16,
        14,
        14,
        _gold,
        3,
      );
    }
  }

  void pieces(Object total, Object a, Object b) {
    box(34, 22, 292, 52, _blue, 15);
    label(total, 180, 48, 25, Colors.white);
    for (int i = 0; i < 2; i++) {
      line(180, 74, 105 + i * 150, 101, _ink, 2);
      box(34 + i * 150, 101, 142, 52, i == 0 ? _foam : _cream, 15);
      label(i == 0 ? a : b, 105 + i * 150, 127, 25);
    }
  }

  void shape(int sides, double x, double turn, {double r = 65}) {
    final points = [
      for (int i = 0; i < sides; i++)
        Offset(x, 88) +
            Offset.fromDirection(
              turn +
                  (sides == 4 ? math.pi / 4 : -math.pi / 2) +
                  i * 2 * math.pi / sides,
              r,
            ),
    ];
    final p = Path()..addPolygon(points, true);
    c.drawPath(p, Paint()..color = _gold);
    c.drawPath(
      p,
      Paint()
        ..color = _ink
        ..strokeWidth = 4
        ..style = PaintingStyle.stroke,
    );
    for (final pt in points) {
      dot(pt.dx, pt.dy, 5, _berry);
    }
  }

  void solid(int index) {
    label(['⚽', '🥫', '📦'][index], 80, 84, 76);
    label('→', 167, 88, 30, _blue);
    if (index == 0) {
      c.drawCircle(
        const Offset(265, 87),
        56,
        Paint()
          ..shader = const RadialGradient(
            center: Alignment(-.4, -.5),
            radius: .8,
            colors: [Color(0xffadeffa), _blue, _ink],
          ).createShader(const Rect.fromLTWH(209, 31, 112, 112)),
      );
    } else if (index == 1) {
      box(218, 42, 94, 92, _blue, 0);
      for (final y in [134.0, 42.0]) {
        c.drawOval(
          Rect.fromCenter(center: Offset(265, y), width: 94, height: 32),
          Paint()..color = y == 42 ? const Color(0xff79c8ff) : _blue,
        );
      }
    } else {
      box(207, 59, 88, 88, _blue, 0);
      c.drawPath(
        Path()
          ..moveTo(207, 59)
          ..lineTo(240, 28)
          ..lineTo(328, 28)
          ..lineTo(295, 59)
          ..close(),
        Paint()..color = const Color(0xff79c8ff),
      );
      c.drawPath(
        Path()
          ..moveTo(295, 59)
          ..lineTo(328, 28)
          ..lineTo(328, 116)
          ..lineTo(295, 147)
          ..close(),
        Paint()..color = _ink,
      );
    }
  }

  void clock(int hour, bool half) {
    const center = Offset(180, 88);
    dot(180, 88, 86, _blue);
    dot(180, 88, 80, Colors.white);
    for (int i = 1; i <= 12; i++) {
      final p = center + Offset.fromDirection(math.pi * (i / 6 - .5), 67);
      label(i, p.dx, p.dy, 17);
    }
    void hand(double hours, double length, double width, Color color) {
      final end =
          center + Offset.fromDirection(math.pi * (hours / 6 - .5), length);
      line(180, 88, end.dx, end.dy, color, width);
    }

    hand(hour + (half ? 0.5 : 0), 36, 8, _ink);
    hand(half ? 6 : 0, 56, 4, _berry);
    dot(180, 88, 6, _gold);
  }

  void ruler(int d) {
    final gap = 36;
    box(36, 82, 288, 53, _gold, 4);
    for (int i = 0; i <= 8; i++) {
      final x = 36 + i * gap;
      line(x, 82, x, 98);
      label(i, x, 116, 16);
    }
    box(36, 44, d * gap, 31, _berry, 2);
    for (int i = 0; i < d; i++) {
      label('✦', 54 + i * gap, 60, 17, Colors.white);
    }
  }

  void strip(int count, {int empty = 0, bool sticks = false, int extra = 0}) {
    final gap = math.min(48.0, 320 / (count + empty));
    final start = 180 - (count + empty) * gap / 2;
    for (int i = 0; i < count + empty; i++) {
      final x = start + i * gap;
      box(x, 92, gap - 1, gap, _line, 4);
      box(
        x + 2,
        94,
        gap - 5,
        gap - 4,
        i >= count
            ? Colors.white
            : i >= count - extra
            ? _gold
            : _mint,
        3,
      );
    }
    if (sticks) {
      for (int i = 0; i < count; i += 2) {
        box(start + i * gap, 57, 2 * gap - 2, 23, _blue, 7);
      }
    } else if (extra > 0) {
      final split = start + (count - extra) * gap;
      line(start, 75, split, 75, _mint, 7);
      line(split, 75, 360 - start, 75, _gold, 7);
      label('Trail', (start + split) / 2, 48, 17);
      label('Extra', (360 - start + split) / 2, 48, 16);
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    c = canvas;
    c.save();
    c.scale(size.width / 360, size.height / 176);
    final (:unit, :goal, :a, :b, :x, :y, :d, :n, :v) = m;
    final s = a + b, t = x + y, k = 1 + v % 4;
    switch (unit) {
      case 1:
        switch (goal) {
          case 0:
            joinGroups(a, b, '🐸', 'On the log', 'Hop on');
          case 1:
            counters(b, a, left: '🍐', right: '🍎');
          case 2:
            counters(s, 0, left: task.token ?? '🐦', removed: b);
          case 3:
            rows(s, a, icon: '🐚', top: 'Mia', bottom: 'Leo');
          case 4:
            label('🛍️', 96, 84, 90);
            label('?', 96, 94, 36);
            label('+', 178, 88, 31);
            label('$b', 243, 88, 35);
            token(292, 88, _berry, 20);
        }
      case 2:
        switch (goal) {
          case 0:
            numberLine(a, b);
          case 1:
            rows(a, a);
          case 2:
            rows(k, k + 1);
          case 3:
            counters(d, 0, frame: true);
          case 4:
            counters(s, 0, removed: a, frame: true);
        }
      case 3:
        switch (goal) {
          case 0:
            counters(10, d, frame: true);
          case 1:
            numberLine(x, y);
          case 2:
            rows(x, x);
          case 3:
            counters(x, y, frame: true);
          case 4:
            counters(x, y, left: '🐠', right: '🐟');
        }
      case 4:
        switch (goal) {
          case 0:
            numberLine(10 + d, b, back: true);
          case 1:
            numberLine(x, y, distance: true);
          case 2:
            counters(t, 0, removed: y, frame: true);
          case 3:
            pieces(t, x, '?');
          case 4:
            counters(t, 0, left: '⭐', removed: x);
        }
      case 5:
        switch (goal) {
          case 0:
            pieces(s, a, '?');
          case 1:
            counters(a, b);
          case 2:
            pieces('?', b, a);
          case 3:
            counters(d, 10 - d, frame: true);
            label('+ $a', 180, 158, 22);
          case 4:
            for (int i = 0; i < s; i++) {
              final cx = 180 + (i - (s - 1) / 2) * math.min(30, 320 / s);
              final r = math.min(12.0, 144 / s);
              token(cx, 52, i < a ? _blue : _gold, r);
              token(cx, 124, i < a - 1 ? _blue : _gold, r);
              if (i == a - 1) label('↓', cx, 88, 28);
            }
        }
      case 6:
        switch (goal) {
          case 0:
            for (int i = 0; i < s; i++) {
              final cx = 180.0 + (i - (s - 1) / 2) * 35;
              if (i < a) {
                token(cx, 88, _blue, 14);
              } else {
                shape(3, cx, 0, r: 13);
              }
            }
          case 1:
            final left = 180 - (d - 1) * 14;
            for (int i = 0; i < d; i++) {
              final cx = left + i * 28;
              if (i == 4) {
                line(left - 10, 119, left + 94, 54, _berry, 6);
              } else {
                line(cx, 52, cx, 124, _blue, 6);
              }
            }
          case 2:
            rows(a, b, icon: '🐱', other: '🐶', top: 'Cats', bottom: 'Dogs');
          case 3:
            strip(a, empty: b);
          case 4:
            rows(s, a, top: 'A', bottom: 'B', bars: true);
        }
      case 7:
        if (goal == 0) {
          final start = 95 + v % 25;
          steps(start - 1, start, '?');
        } else if (goal == 1) {
          blocks(10, v % 10);
        } else {
          final step = [2, 5, 10][goal - 2], start = 1 + v % (120 ~/ step - 2);
          steps(start * step, (start + 1) * step, '?', arrow: '+$step');
        }
      case 8:
        switch (goal) {
          case 1:
            blocks(11, d);
          case 3:
            blocks(d, a);
          default:
            blocks(n ~/ 10, n % 10, addTen: goal == 4);
        }
      case 9:
        if (goal == 2) {
          steps(n - 1, '?', n + 1);
        } else if (goal == 3) {
          steps(n, '?', n + v % 3 - 1, arrow: '');
        } else {
          for (final (i, value) in task.options.indexed) {
            final z = int.parse(value), cx = 62 + i * 118;
            box(cx - 54, 16, 108, 144, Colors.white, 16);
            label(z, cx, 42, 25);
            for (int j = 0; j < z ~/ 10; j++) {
              box(cx - 47 + j * 9.5, 67, 7, 49, _blue, 2);
            }
            for (int j = 0; j < z % 10; j++) {
              dot(cx - 42 + j * 10, 135, 4, _gold);
            }
          }
        }
      case 10:
        final sides = [3, 4, 6][v % 3];
        if (goal == 2) {
          shape(sides, 86, 0);
          label('→', 180, 88, 32, _blue);
          shape(sides, 274, math.pi / 4);
        } else if (goal == 3) {
          solid(v % 3);
        } else if (goal == 4) {
          final start = 180 - 28 * a;
          box(start - 3, 57, a * 56 + 6, 62, _ink, 2);
          for (int i = 0; i < a; i++) {
            box(
              start + 56 * i,
              60,
              56,
              56,
              i.isEven ? _gold : const Color(0xffffd77d),
              0,
            );
          }
          for (final x in [start, start + 56 * a]) {
            dot(x, 60, 6, _berry);
            dot(x, 116, 6, _berry);
          }
        } else {
          shape(sides, 180, 0);
        }
      case 11:
        if (goal == 2) {
          rows(a, a, bars: true, top: '🙂', bottom: '🙂');
        } else if (goal == 3) {
          dot(180, 88, 76, Colors.white);
          for (int i = 0; i < 4; i++) {
            c.drawArc(
              const Rect.fromLTWH(106, 14, 148, 148),
              i * math.pi / 2 + .025,
              math.pi / 2 - .05,
              true,
              Paint()..color = i < a - 2 ? const Color(0xffdce4e9) : _gold,
            );
            final point =
                const Offset(180, 88) +
                Offset.fromDirection(i * math.pi / 2 + math.pi / 4, 44);
            if (i >= a - 2) label('🍓', point.dx, point.dy, 24);
          }
        } else {
          clock(1 + v % 12, (v ~/ 3).isOdd);
        }
      case 12:
        switch (goal) {
          case 0:
            ruler(d);
          case 1:
            strip(d);
          case 2:
            strip(a, empty: b);
          case 3:
            strip(2 * a, sticks: true);
          case 4:
            strip(s, extra: b);
        }
      case 13:
        switch (goal) {
          case 0:
            joinGroups(a, b, '💵', 'Day 1', 'Day 2');
          case 1:
          case 2:
            for (final (i, item) in task.options.indexed) {
              final icon = switch (item) {
                'Clean water' || 'Drinking water' => '💧',
                'Food' => '🍲',
                'A warm coat in snow' => '🧥',
                'Toy train' => '🚂',
                'A toy car' => '🚗',
                'A new game' => '🎮',
                'A place to live' => '🏡',
                _ => '🌟',
              };
              box(10 + 116 * i, 31, 108, 114, Colors.white, 18);
              label(icon, 64 + 116 * i, 88, 62);
            }
          case 3:
            label('📚  \$$s', 180, 16, 21);
            counters(a, 0, left: '💵', holes: b, frame: true);
          case 4:
            counters(s, 0, left: '💵', removed: b);
            label('🎁  \$$b', 180, 18);
        }
    }
    c.restore();
  }
}
