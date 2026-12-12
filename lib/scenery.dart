import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

// Decorative landscape. The foreground objects are laid out independently
// so their size and count stay legible on narrow screens.
class Landscape extends CustomPainter {
  const Landscape({this.pond = false, this.meadow = false, this.fruit = false});
  final bool pond, meadow, fruit;
  @override
  void paint(Canvas c, Size size) {
    final w = size.width, h = size.height;
    final p = Paint();
    void oval(double x, double y, double rx, double ry, int color) {
      c.drawOval(
        Rect.fromCenter(center: Offset(x, y), width: rx * 2, height: ry * 2),
        p..color = Color(color),
      );
    }

    void cloud(double x, double y, double r) {
      for (final o in [(-1.0, .0, .64), (.0, -.35, 1.0), (.92, .0, .71)]) {
        oval(x + o.$1 * r, y + o.$2 * r, o.$3 * r, o.$3 * r * .8, 0xddffffff);
      }
      oval(x, y + .2 * r, 1.8 * r, .4 * r, 0xddffffff);
    }

    if (!pond && !meadow) {
      c.drawRect(
        Offset.zero & size,
        p
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xffe7f5ff), Color(0xfff5faff), Color(0xffe1f6ec)],
          ).createShader(Offset.zero & size),
      );
      p.shader = null;
      cloud(w * .07, h * .19, 25);
      cloud(w * .91, h * .27, 33);
      cloud(w * .18, h * .78, 29);
      oval(w * .9, h * 1.1, w * .66, h * .25, 0xffc5ecdf);
      oval(w * .06, h * 1.12, w * .72, h * .24, 0xffacdeda);
      oval(w * .8, h * 1.15, w * .6, h * .22, 0xff8fcec1);
      for (final x in [.025, .066, .925, .968]) {
        final y = h * (x < .5 ? 0.91 : .95);
        final r = math.min(w * .036, 32.0) * (x > .03 && x < .96 ? 0.76 : 1);
        oval(w * x, y, r * .13, r * 1.55, 0xff53998c);
        oval(w * x, y - r, r, r * 1.64, 0xff77bcac);
        oval(w * x - .26 * r, y - 1.6 * r, .34 * r, .58 * r, 0xff9dd8b9);
      }
      return;
    }
    c.drawColor(const Color(0xffb9eaff), BlendMode.srcOver);
    final r = math.min(h * .107, w * .055);
    oval(w * .83, h * .18, r * 1.45, r * 1.45, 0x66fff7c0);
    oval(w * .83, h * .18, r, r, 0xffffcf55);
    cloud(w * .23, h * .15, r * .82);
    cloud(w * .67, h * .2, r * .54);
    oval(w * .15, h * .7, w * .59, h * .49, 0xff8ecfa4);
    oval(w * .82, h * .78, w * .55, h * .54, 0xff63b393);
    oval(w * .5, h * .73, w * .8, h * .44, 0xffbbe880);
    final water = Rect.fromLTWH(0, h * .34, w, h * .66);
    c.drawRect(
      water,
      p
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: pond
              ? const [Color(0xff99e4ed), Color(0xff58c4db)]
              : const [Color(0xffdcf4ae), Color(0xffa7dc99)],
        ).createShader(water),
    );
    p.shader = null;
    for (int i = 0; i < 16; i++) {
      oval(
        w * ((i * 37) % 100) / 100,
        h * (.39 + (i * 7 % 19) * .031),
        r * (i % 3 + 1) * .46,
        1.4,
        0x80ffffff,
      );
    }
    if (fruit) {
      oval(w * .5, h * .68, w * .454, h * .317, 0x662e8165);
      oval(w * .5, h * .645, w * .454, h * .317, 0xff86b4cc);
      oval(w * .5, h * .631, w * .454, h * .31, 0xfffdfcf7);
      oval(w * .5, h * .635, w * .41, h * .276, 0xffd8ecf5);
      oval(w * .5, h * .646, w * .394, h * .26, 0xfff5fcff);
    }
    for (final side in [0, 1]) {
      c.save();
      if (side == 1) {
        c.translate(w, 0);
        c.scale(-1, 1);
      }
      for (int i = 0; i < 6; i++) {
        c.save();
        c.translate(3.0 + i * r * .39, h + 3);
        c.rotate((i - 1) * .22);
        oval(
          0,
          -r * .84,
          r * .26,
          r * (1.8 - i * .17),
          i.isEven ? 0xff238676 : 0xff49ac76,
        );
        c.restore();
      }
      c.restore();
    }
  }

  @override
  bool shouldRepaint(Landscape old) =>
      fruit != old.fruit || pond != old.pond || meadow != old.meadow;
}

class Duck extends CustomPainter {
  const Duck();
  @override
  void paint(Canvas c, Size size) {
    c.scale(size.width / 68, size.height / 60);
    final p = Paint();
    void oval(double x, double y, double rx, double ry, int color) =>
        c.drawOval(
          Rect.fromCenter(center: Offset(x, y), width: rx * 2, height: ry * 2),
          p..color = Color(color),
        );
    oval(33, 53, 31, 4, 0xff45b6cd);
    oval(33, 52, 29, 3, 0xffe2fbff);
    c.drawPath(
      Path()
        ..moveTo(6, 24)
        ..quadraticBezierTo(13, 32, 37, 26)
        ..lineTo(56, 32)
        ..quadraticBezierTo(59, 54, 33, 53)
        ..quadraticBezierTo(5, 51, 6, 24),
      p..color = const Color(0xffffbd32),
    );
    oval(33, 38, 21, 12, 0xffffda4e);
    oval(44, 22, 16, 16, 0xffffda4e);
    oval(60, 25, 8, 4, 0xfff67c34);
    oval(49, 19, 2.9, 3.6, 0xff173451);
    oval(50, 18, 1, 1, 0xffffffff);
    oval(44, 26, 4, 2.5, 0xffffa54c);
    oval(26, 38, 11, 6.4, 0xffffad26);
    oval(25, 36, 10, 5.5, 0xffffeb88);
    oval(37, 13, 4, 2, 0xffffed9c);
  }

  @override
  bool shouldRepaint(Duck old) => false;
}

class CountingScene extends StatelessWidget {
  const CountingScene({
    super.key,
    required this.count,
    required this.picture,
    required this.removed,
    required this.still,
    this.move,
  });
  final int count, removed;
  final String picture;
  final bool still;
  final VoidCallback? move;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final w = box.maxWidth;
      final h = (w * .48).clamp(152.0, 300.0);
      final cols = count <= 5 ? count : (count + 1) ~/ 2;
      final rows = count <= 5 ? 1 : 2;
      final fruit = picture == '🍎' || picture == '🍓';
      final unit = math.min(
        w * (fruit ? 0.68 : .84) / cols,
        h * (fruit ? 0.48 : .62) / rows,
      );
      final pond = picture == '🦆';
      return Semantics(
        label: '$count objects at the start, $removed moved away',
        onTap: move,
        child: ExcludeSemantics(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: GestureDetector(
              onTap: move,
              behavior: HitTestBehavior.opaque,
              child: CustomPaint(
                painter: Landscape(pond: pond, meadow: !pond, fruit: fruit),
                child: SizedBox(
                  width: w,
                  height: h,
                  child: Padding(
                    padding: EdgeInsets.only(top: h * .30),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (int row = 0; row < rows; row++)
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              for (
                                int i = row * cols;
                                i < math.min(count, (row + 1) * cols);
                                i++
                              )
                                AnimatedOpacity(
                                  opacity: i < count - removed ? 1 : .15,
                                  duration: still
                                      ? Duration.zero
                                      : const Duration(milliseconds: 220),
                                  child: SizedBox.square(
                                    dimension: unit,
                                    child: Center(
                                      child: pond
                                          ? CustomPaint(
                                              size: Size(
                                                unit * .93,
                                                unit * .82,
                                              ),
                                              painter: const Duck(),
                                            )
                                          : Text(
                                              picture,
                                              style: TextStyle(
                                                fontSize: unit * .72,
                                                height: 1.1,
                                              ),
                                              textScaler: TextScaler.noScaling,
                                            ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}
