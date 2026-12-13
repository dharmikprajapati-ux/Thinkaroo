import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'garden.dart';
import 'scenery.dart';

// Grow stems, open petals and land a bee in a single, finite animation.
class GardenScene extends StatelessWidget {
  const GardenScene(
    this.garden, {
    super.key,
    required this.still,
    this.focus,
    this.compact = false,
  });
  final Garden garden;
  final bool still, compact;
  final int? focus;
  @override
  Widget build(BuildContext context) {
    final stage = garden.active ? garden.growth : 3;
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: SizedBox(
          width: double.infinity,
          height: compact ? 94 : 184,
          child: TweenAnimationBuilder<double>(
            key: ValueKey((focus, stage)),
            tween: Tween(begin: 0, end: 1),
            duration: still ? Duration.zero : const Duration(milliseconds: 950),
            builder: (_, t, child) => CustomPaint(
              painter: const Landscape(meadow: true),
              foregroundPainter: _Field(garden, focus, stage, t),
            ),
          ),
        ),
      ),
    );
  }
}

class FlowerIcon extends StatelessWidget {
  const FlowerIcon(this.flower, {super.key});
  final Flower flower;
  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: const Size(44, 44), painter: _Petals(flower));
}

class _Petals extends CustomPainter {
  const _Petals(this.flower);
  final Flower flower;
  @override
  void paint(Canvas c, Size size) {
    c.save();
    c.translate(size.width / 2, size.height / 2);
    c.scale(size.shortestSide / 44);
    draw(c, flower);
    c.restore();
  }

  static void draw(Canvas c, Flower flower) {
    final (count, main, shadow) = switch (flower) {
      Flower.sunny => (10, 0xffffdf4d, 0xffea8d1e),
      Flower.berry => (5, 0xffff88aa, 0xffcf406a),
      Flower.sky => (7, 0xffa7a0ff, 0xff644fbd),
    };
    final brush = Paint();
    c.save();
    for (int i = 0; i < count; i++) {
      c.rotate(math.pi * 2 / count);
      final petal = Rect.fromCenter(
        center: const Offset(0, -12),
        width: flower == Flower.berry ? 17 : 11,
        height: 17,
      );
      c.drawOval(petal.translate(0, -1), brush..color = Color(shadow));
      c.drawOval(petal, brush..color = Color(main));
      c.drawOval(
        const Rect.fromLTWH(-3, -18, 4, 3),
        brush..color = Colors.white54,
      );
    }
    c.restore();
    c.drawCircle(Offset.zero, 9.5, brush..color = const Color(0xfffff4b9));
    brush.color = const Color(0xff593422);
    for (final x in [-3.5, 3.5]) {
      c.drawCircle(Offset(x, -1), 1.25, brush);
    }
    c.drawArc(
      const Rect.fromLTWH(-3, 0, 6, 5),
      0,
      math.pi,
      false,
      brush
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );
  }

  @override
  bool shouldRepaint(_Petals old) => flower != old.flower;
}

class _Field extends CustomPainter {
  const _Field(this.garden, this.focus, this.stage, this.t);
  final Garden garden;
  final int? focus;
  final int stage;
  final double t;

  void plant(Canvas c, Offset at, Flower flower, double growth, double scale) {
    c.save();
    c.translate(at.dx, at.dy);
    c.scale(scale);
    final paint = Paint()..color = const Color(0x33135237);
    c.drawOval(const Rect.fromLTWH(-20, -4, 40, 9), paint);
    final h = 5 + growth * 15;
    c.drawLine(
      Offset.zero,
      Offset(0, -h),
      paint
        ..color = const Color(0xff176444)
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round,
    );
    for (final sign in [-1.0, 1.0]) {
      c.save();
      c.translate(0, -h * .24);
      c.scale(
        sign * math.min(1.0, .25 + growth * .56),
        math.min(1.0, .25 + growth * .56),
      );
      c.rotate(-.57);
      c.drawOval(
        const Rect.fromLTWH(-1, -5, 21, 11),
        paint
          ..color = sign > 0
              ? const Color(0xff218454)
              : const Color(0xff339940),
      );
      c.drawLine(
        Offset.zero,
        const Offset(14, 0),
        paint
          ..color = const Color(0xff93d969)
          ..strokeWidth = 1.5,
      );
      c.restore();
    }
    c.translate(0, -h);
    if (growth > 1) {
      c.drawCircle(Offset.zero, 6, paint..color = const Color(0xff308459));
    }
    if (growth > 2) {
      final open = growth - 2;
      c.scale(open);
      c.rotate((1 - open) * .55);
      _Petals.draw(c, flower);
    }
    c.restore();
  }

  @override
  void paint(Canvas c, Size size) {
    final w = size.width, h = size.height;
    final k = math.min(h / 138, w / 310);
    final eased = Curves.easeOutCubic.transform(t);
    for (int i = 0; i < 13; i++) {
      final back = i < 7;
      final at = Offset(
        w * ((back ? i + .5 : i - 6) / 7),
        h * (back ? 0.62 : .87),
      );
      final plot = garden.plots[i + 1];
      if (plot != null) {
        plant(c, at, plot.flower, 3, k * (back ? 0.68 : .86));
      } else {
        c.drawOval(
          Rect.fromCenter(center: at, width: 23 * k, height: 6 * k),
          Paint()..color = const Color(0x47256549),
        );
      }
    }
    if (focus != null) {
      final g = stage == 0 ? 0.0 : stage - 1 + eased;
      final base = Offset(w * .5, h * .83);
      final p = Paint();
      c.drawCircle(
        Offset(base.dx, h * .53),
        h * .33,
        p..color = const Color(0xccfff9db),
      );
      plant(c, base, garden.flower, g, h / 131);
      if (stage > 0 && stage < 3) {
        for (int i = 0; i < 5; i++) {
          final drop = t * 1.65 - i * .14;
          if (drop <= 0 || drop >= 1) continue;
          final point = Offset(
            base.dx + (i - 2) * h * .065,
            h * (.12 + .67 * drop),
          );
          c.drawOval(
            Rect.fromCenter(center: point, width: h * .032, height: h * .057),
            p..color = const Color(0xff23a6df),
          );
        }
      }
      if (stage == 3) {
        for (int j = 0; j < 8; j++) {
          final mid =
              Offset(base.dx, h * .42) +
              Offset.fromDirection(math.pi * j / 4, h * (.15 + .21 * eased));
          final r = math.sin(t * math.pi) * 5;
          c.drawCircle(
            mid,
            r,
            p..color = j.isEven ? Colors.white : const Color(0xffffb942),
          );
        }
      }
    }
    c.save();
    c.translate(
      w * (.12 + .16 * eased),
      h * (.29 - .08 * math.sin(math.pi * t)),
    );
    c.scale(k);
    final brush = Paint()..color = Colors.white;
    for (final x in [-9.0, 1.0]) {
      c.drawOval(
        Rect.fromLTWH(x, -17 - 2 * math.sin(6 * math.pi * t), 10, 15),
        brush,
      );
    }
    c.drawOval(
      const Rect.fromLTWH(-15, -9, 30, 19),
      brush..color = const Color(0xffffc134),
    );
    brush.color = const Color(0xff392d47);
    for (final x in [-9.0, -2.0]) {
      c.drawOval(Rect.fromLTWH(x, -8, 4, 17), brush);
    }
    c.drawCircle(const Offset(9, -2), 2, brush);
    c.drawCircle(
      const Offset(10, 3),
      2,
      brush..color = const Color(0xfffa8165),
    );
    c.restore();
  }

  @override
  bool shouldRepaint(_Field old) => true;
}
