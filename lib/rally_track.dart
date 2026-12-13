import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

enum Circuit {
  meadow('Pine Valley', 'To 10'),
  coast('Sunset Bay', 'To 20'),
  city('Neon City', 'Two digits');

  const Circuit(this.name, this.range);
  final String name, range;
}

const paints = [Color(0xff29f2c2), Color(0xffffc43d), Color(0xffc3a2ff)];

class RallyTrack extends StatelessWidget {
  const RallyTrack({
    super.key,
    required this.circuit,
    required this.color,
    required this.name,
    required this.score,
    required this.streak,
    required this.boost,
    required this.still,
  });
  final Circuit circuit;
  final Color color;
  final String name;
  final int score, streak, boost;
  final bool still;

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height;
    return LayoutBuilder(
      builder: (context, box) {
        final h = math.min(
          (box.maxWidth * .58).clamp(174.0, 345.0),
          height * .33,
        );
        return RepaintBoundary(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: SizedBox(
              width: double.infinity,
              height: h,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: (score + streak).toDouble()),
                    duration: still
                        ? Duration.zero
                        : Duration(milliseconds: 970 - boost * 24),
                    curve: Curves.easeInOutCubic,
                    builder: (_, lap, child) {
                      // Bonus turns charge a final dash. Rank changes only on the third.
                      final passed = streak == 3
                          ? score +
                                (10 - score) * (lap - score - 2).clamp(0.0, 1.0)
                          : math.min(lap, score.toDouble());
                      return CustomPaint(
                        painter: _Course(circuit, color, lap, passed, boost),
                      );
                    },
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: h * .019,
                    child: Center(
                      child: Container(
                        constraints: BoxConstraints(
                          maxWidth: box.maxWidth * .48,
                          maxHeight: h * .118,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xff0a2037),
                          border: Border.all(color: color, width: 1.8),
                          borderRadius: BorderRadius.circular(30),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 1,
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            name,
                            maxLines: 1,
                            style: const TextStyle(
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              fontSize: 17,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Course extends CustomPainter {
  const _Course(this.track, this.color, this.lap, this.passed, this.boost);
  final Circuit track;
  final Color color;
  final double lap, passed;
  final int boost;

  @override
  void paint(Canvas c, Size size) {
    c.save();
    c.scale(size.width / 600, size.height / 330);
    // Keep the cars proportional while the road fills the viewport.
    final aspect = size.height * 600 / (330 * size.width);
    final p = Paint();
    void rect(
      double x,
      double y,
      double w,
      double h,
      int fill, [
      double r = 0,
    ]) {
      c.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(r)),
        p..color = Color(fill),
      );
    }

    void oval(double x, double y, double w, double h, int fill) {
      c.drawOval(
        Rect.fromCenter(center: Offset(x, y), width: w, height: h),
        p..color = Color(fill),
      );
    }

    void poly(List<Offset> pts, int fill) {
      c.drawPath(Path()..addPolygon(pts, true), p..color = Color(fill));
    }

    final night = track == Circuit.city;
    final bay = track == Circuit.coast;
    final sky = switch (track) {
      Circuit.meadow => const [Color(0xff47bdff), Color(0xffcbf7ff)],
      Circuit.coast => const [
        Color(0xff985ebf),
        Color(0xffffa78b),
        Color(0xffffdb82),
      ],
      Circuit.city => const [
        Color(0xff201854),
        Color(0xff7739a6),
        Color(0xfffe86ac),
      ],
    };
    const skyRect = Rect.fromLTWH(0, 0, 600, 120);
    c.drawRect(
      skyRect,
      p
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: sky,
        ).createShader(skyRect),
    );
    p.shader = null;
    oval(430, 51, 94, 94, 0x44fff3bf);
    oval(430, 51, 63, 63, night ? 0xffd0ecff : 0xffffec95);
    if (night) {
      for (int i = 0; i < 60; i++) {
        oval(
          (i * 67 % 599).toDouble(),
          (i * 19 % 88).toDouble(),
          2,
          2,
          0xccffffff,
        );
      }
      for (int i = 0; i < 32; i++) {
        final x = (i * 21 - lap * 3) % 651 - 25;
        final y = 36.0 + (i * 37) % 54;
        rect(x, y, 24, 119 - y, 0xff252855, 2);
        rect(x, y, 22, 3, i.isEven ? 0xff61f4fb : 0xfffa74c5);
        for (double j = y + 7; j < 104; j += 10) {
          rect(x + 4, j, 5, 4, 0xff8b76df);
          rect(x + 13, j, 5, 4, 0xfff3c889);
        }
      }
    } else {
      for (int i = 0; i < 5; i++) {
        final x = (i * 147 + 50 - lap * 4) % 735 - 45, y = 22.0 + (i * 33) % 44;
        oval(x, y, 52, 13, 0xccffffff);
        oval(x + 5, y - 6, 27, 18, 0xbbffffff);
      }
      for (int i = 0; i < 8; i++) {
        final x = (i * 110 - lap * 6) % 880 - 130;
        final y = 42.0 + (i * 27) % 41;
        poly([
          Offset(x - 105, 116),
          Offset(x, y),
          Offset(x + 88, 116),
        ], bay ? 0xffac6481 : 0xff5496b2);
        poly([
          Offset(x, y),
          Offset(x + 88, 116),
          Offset(x + 12, 116),
        ], bay ? 0xff914d74 : 0xff347e9e);
        if (!bay) {
          poly([
            Offset(x - 26, y + (116 - y) * .25),
            Offset(x, y),
            Offset(x + 22, y + (116 - y) * .25),
            Offset(x + 6, y + 10),
            Offset(x - 3, y + 15),
          ], 0xffedfcff);
        }
      }
      if (!bay) {
        for (int i = 0; i < 6; i++) {
          oval(
            (i * 160 - lap * 10) % 960 - 160,
            118,
            238,
            68,
            i.isEven ? 0xff33987f : 0xff47b888,
          );
        }
      }
    }
    rect(
      0,
      109,
      600,
      230,
      night
          ? 0xff45356d
          : bay
          ? 0xff3aaac8
          : 0xff76cc61,
    );
    if (bay) {
      for (int i = 0; i < 54; i++) {
        rect(
          (i * 41.0) % 600,
          113 + (i * 17 + lap * 9) % 64,
          15,
          2,
          0x89d5ffff,
        );
      }
      rect(0, 174, 600, 156, 0xffffc585);
    }
    // Project every stripe, curb, tree and car onto the same stretch of road.
    double mid(double z) => 300 + math.sin(lap * .47) * 62 * math.pow(1 - z, 2);
    double y(double z) => 109 + 221 * z;
    double x(double z, double lane) => mid(z) + (24 + 305 * z) * lane;
    void strip(double start, double end, double left, double right, int fill) {
      final points = <Offset>[];
      for (int i = 0; i <= 14; i++) {
        final z = start + (end - start) * i / 14;
        points.add(Offset(x(z, left), y(z)));
      }
      for (int i = 14; i >= 0; i--) {
        final z = start + (end - start) * i / 14;
        points.add(Offset(x(z, right), y(z)));
      }
      poly(points, fill);
    }

    strip(0, 1, -1.09, 1.09, 0xfff8f3e8);
    strip(0, 1, -1, 1, night ? 0xff20213d : 0xff37435a);
    strip(0, 1, -.31, .31, night ? 0xff343163 : 0xff43516b);
    final pulse = math.sin(math.pi * (lap % 1));
    for (int i = 18; i >= 0; i--) {
      final depth = i + 1 - (lap * 5) % 1;
      final z = 1 / (depth + .5);
      final end = 1 / (depth + 1);
      for (final side in [-1.0, 1.0]) {
        strip(end, z, side, side * 1.084, night ? 0xfffa53aa : 0xfff45254);
        strip(end, z, side * .322, side * .342, 0xcaffffff);
        if (i.isOdd) {
          c.save();
          c.translate(x(z, side * 1.32), y(z));
          final scale = .13 + z * 1.45;
          c.scale(scale);
          oval(0, 0, 50, 9, 0x3305222f);
          if (night) {
            rect(-4, -98, 8, 98, 0xff19233a);
            rect(-6, -96, 12, 68, side < 0 ? 0xff63f1ff : 0xffff65bb, 5);
          } else if (bay) {
            rect(-4, -67, 8, 67, 0xff914936);
            for (int j = 0; j < 6; j++) {
              c.save();
              c.translate(0, -68);
              c.rotate(j * math.pi / 3);
              oval(16, 0, 47, 12, j.isEven ? 0xff145a60 : 0xff277867);
              c.restore();
            }
          } else {
            rect(-5, -43, 10, 43, 0xff784232);
            for (int j = 0; j < 3; j++) {
              final h = -9.0 - j * 19;
              poly([
                Offset(-34.0 + j * 5, h),
                Offset(0, h - 48),
                Offset(34.0 - j * 5, h),
              ], [0xff10665c, 0xff15856b, 0xff27ab74][j]);
            }
          }
          c.restore();
        }
      }
    }
    if (passed >= 9) {
      final z = .07 + .89 * (passed - 9);
      for (int j = 0; j < 2; j++) {
        for (int i = 0; i < 18; i++) {
          strip(
            z + j * .04,
            z + (j + 1) * .04,
            i / 9 - 1,
            (i + 1) / 9 - 1,
            (i + j).isEven ? 0xffffffff : 0xff171d2e,
          );
        }
      }
    }
    const rivals = [0xffff5460, 0xfffbbb37, 0xffb798ff, 0xff5dbeff, 0xfffa7ca8];
    for (int i = 9; i >= 0; i--) {
      final delta = i - passed;
      if (delta < -.86) continue;
      final z = 1 / (1.95 + 1.44 * delta);
      final side = i.isEven ? -1.0 : 1.0;
      c.save();
      c.translate(x(z, side * .66), y(z));
      c.scale(z * 1.23 * aspect, z * 1.23);
      _car(c, Color(rivals[i % 5]), 0);
      c.restore();
    }
    if (pulse > .02) {
      for (int i = 0; i < 18; i++) {
        final z = (i * .137 + lap * 2) % 1;
        final lane = (i.isEven ? 1 : -1) * (.42 + (i % 7) * .13);
        c.drawLine(
          Offset(x(z, lane), y(z)),
          Offset(x(z + .16 * pulse, lane), y(z + .16 * pulse)),
          p
            ..color = const Color(0x99f8ffff)
            ..strokeWidth = 1 + z * 3,
        );
      }
    }
    c.translate(300, 273 - pulse * 8);
    c.scale(1.12 * aspect, 1.12);
    _car(c, color, pulse * boost / 10);
    c.restore();
  }

  void _car(Canvas c, Color body, double flame) {
    final p = Paint();
    void box(double x, double y, double w, double h, double r, Color color) {
      c.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(r)),
        p..color = color,
      );
    }

    const dark = Color(0xff101729), white = Color(0xffebfcff);
    final low = Color.lerp(body, dark, .44)!;
    c.drawOval(
      const Rect.fromLTWH(-63, -11, 126, 15),
      p..color = const Color(0x99081122),
    );
    for (final x in [-52.0, 33.0]) {
      box(x, -32, 19, 32, 5, dark);
    }
    box(-38, -56, 76, 42, 16, body);
    box(-32, -52, 64, 32, 12, dark);
    box(-28, -49, 56, 14, 6, const Color(0xff446493));
    box(-51, -39, 102, 34, 10, low);
    box(-54, -38, 108, 25, 9, body);
    box(-46, -32, 92, 15, 6, dark);
    box(-40, -13, 80, 9, 4, dark);
    box(-6, -37, 12, 21, 1, white);
    for (final sign in [-1.0, 1.0]) {
      c.save();
      c.scale(sign, 1);
      box(43, -44, 15, 7, 3, body);
      box(15, -29, 27, 8, 3, const Color(0xffff234b));
      box(18, -28, 22, 3, 2, const Color(0xffffd0c7));
      box(19, -13, 15, 10, 4, const Color(0xff9ea9b6));
      box(21, -11, 11, 7, 3, dark);
      box(30, -46, 5, 9, 1, dark);
      if (flame > .01) {
        final jet = Path()
          ..moveTo(20, -8)
          ..lineTo(26, 32 * flame)
          ..lineTo(33, -8)
          ..close();
        c.drawPath(jet, p..color = const Color(0xffff9b34));
        c.drawOval(Rect.fromLTWH(22, -8, 9, 16 * flame), p..color = white);
      }
      c.restore();
    }
    box(-50, -48, 100, 6, 2, dark);
    box(-50, -48, 100, 2, 1, body);
  }

  @override
  bool shouldRepaint(_Course old) =>
      old.lap != lap ||
      old.track != track ||
      old.color != color ||
      old.passed != passed;
}
