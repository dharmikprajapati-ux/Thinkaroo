import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'garage.dart';

import 'package:flutter/scheduler.dart' show Ticker;

part 'garage_art.dart';
part 'rally_finish.dart';
part 'rally_scenery.dart';

enum Circuit {
  meadow('To 10'),
  coast('To 20'),
  city('Tricks to 20');

  const Circuit(this.range);
  final String range;
}

enum RallyWorld {
  meadow('🌲 Pine Valley'),
  candy('🍭 Candy Canyon'),
  ice('❄️ Glacier Pass'),
  orbit('🪐 Saturn Sprint'),
  coast('🌴 Sunset Bay'),
  city('🌃 Neon City');

  const RallyWorld(this.label);
  final String label;

  static RallyWorld tour(int start, int answered) =>
      values[(start + answered.clamp(0, 9) ~/ 3) % values.length];
}

const paints = [
  Color(0xff29f2c2),
  Color(0xffffc43d),
  Color(0xffc3a2ff),
  Color(0xffff5845),
  Color(0xff3992ff),
  Color(0xffff63bd),
];

// Project mph into road segments per second. Keep the first turn readable.
double roadRate(double mph) => .60 + mph * .022;

class RallyTrack extends StatefulWidget {
  const RallyTrack({
    super.key,
    this.vehicle = Vehicle.car,
    this.tires = 0,
    this.jets = 0,
    this.aero = 0,
    this.ultimate = false,
    this.speed = 0,
    this.moving = false,
    required this.circuit,
    required this.color,
    required this.name,
    required this.score,
    required this.streak,
    required this.boost,
    this.rocketBurst = false,
    required this.still,
  });
  final Vehicle vehicle;
  final int tires, jets, aero;
  final bool ultimate;
  final int speed;
  final bool moving, rocketBurst;
  final RallyWorld circuit;
  final Color color;
  final String name;
  final int score, streak, boost;
  final bool still;

  @override
  State<RallyTrack> createState() => _RallyTrackState();
}

// Keep the driver tag and car together as the road bends, even between turns.
double _steer(double travel) => 32 * math.sin(travel * 1.45);

class _RallyTrackState extends State<RallyTrack>
    with SingleTickerProviderStateMixin {
  final travel = ValueNotifier<double>(0);
  double mph = 0;
  Duration last = Duration.zero, launched = Duration.zero;
  late final Ticker ticker = createTicker((time) {
    final dt = (time - last).inMicroseconds.clamp(0, 50000) / 1000000;
    last = time;
    mph += (widget.speed - mph) * (1 - math.exp(-dt * 8));
    travel.value += dt * roadRate(mph);
  });
  void sync() {
    if (widget.moving && !widget.still) {
      if (!ticker.isActive) {
        last = Duration.zero;
        mph = widget.speed.toDouble();
        ticker.start();
      }
    } else if (ticker.isActive) {
      ticker.stop();
    }
  }

  @override
  void initState() {
    super.initState();
    sync();
  }

  @override
  void didUpdateWidget(RallyTrack old) {
    super.didUpdateWidget(old);
    if (widget.rocketBurst && !old.rocketBurst) launched = last;
    sync();
  }

  @override
  void dispose() {
    ticker.dispose();
    travel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final RallyTrack(
      :score,
      :streak,
      :still,
      :boost,
      :color,
      :circuit,
      :name,
      :vehicle,
    ) = widget;
    final height = MediaQuery.sizeOf(context).height;
    return LayoutBuilder(
      builder: (context, box) {
        final h = math.min(
          (box.maxWidth * .58).clamp(174.0, 421.0),
          height * (height >= 950 ? .37 : .33),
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
                        : widget.rocketBurst
                        ? const Duration(milliseconds: 1750)
                        : Duration(milliseconds: 970 - boost * 24),
                    curve: widget.rocketBurst
                        ? Curves.linear
                        : Curves.easeInOutCubic,
                    builder: (_, lap, child) {
                      // Bonus turns charge a final dash. Rank changes only on the third.
                      final passed = streak == 3
                          ? score +
                                (10 - score) * (lap - score - 2).clamp(0.0, 1.0)
                          : math.min(lap, score.toDouble());
                      return ValueListenableBuilder<double>(
                        valueListenable: travel,
                        builder: (_, distance, child) => CustomPaint(
                          painter: _Course(
                            circuit,
                            color,
                            lap + distance,
                            distance,
                            still ? 0 : mph,
                            passed,
                            boost,
                            widget.rocketBurst,
                            vehicle,
                            still ? 0 : math.sin(math.pi * (lap % 1)),
                            widget.tires,
                            widget.jets,
                            widget.aero,
                            widget.ultimate,
                            !widget.rocketBurst || still
                                ? 0
                                : ((last - launched).inMicroseconds / 2000000)
                                      .clamp(0.0, 1.0),
                          ),
                        ),
                      );
                    },
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: h * .019,
                    child: ValueListenableBuilder<double>(
                      valueListenable: travel,
                      builder: (_, distance, tag) => Transform.translate(
                        offset: Offset(
                          _steer(distance) * box.maxWidth / 600,
                          0,
                        ),
                        child: tag,
                      ),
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
  const _Course(
    this.track,
    this.color,
    this.lap,
    this.travel,
    this.mph,
    this.passed,
    this.boost,
    this.rocketBurst,
    this.vehicle,
    this.pulse,
    this.tires,
    this.jets,
    this.aero,
    this.ultimate,
    this.flight,
  );
  final Vehicle vehicle;
  final int tires, jets, aero;
  final bool ultimate;
  final double pulse, flight;
  final RallyWorld track;
  final Color color;
  final double lap, travel, mph, passed;
  final int boost;
  final bool rocketBurst;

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

    final orbit = track == RallyWorld.orbit;
    final ice = track == RallyWorld.ice;
    final candy = track == RallyWorld.candy;
    final night = track == RallyWorld.city || orbit;
    final bay = track == RallyWorld.coast;
    final sky = switch (track) {
      RallyWorld.orbit => const [Color(0xff080b31), Color(0xff6139b1)],
      RallyWorld.ice => const [Color(0xff196db9), Color(0xff7affe0)],
      RallyWorld.candy => const [Color(0xfff478b9), Color(0xffffedbb)],
      RallyWorld.meadow => const [Color(0xff2280f3), Color(0xffb3f6ff)],
      RallyWorld.coast => const [
        Color(0xff985ebf),
        Color(0xffffa78b),
        Color(0xffffdb82),
      ],
      RallyWorld.city => const [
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
    c.save();
    c.translate(445, 39);
    c.scale(aspect, 1);
    _halo(
      c,
      const Rect.fromLTWH(-88, -88, 176, 176),
      night ? const Color(0x55c6eeff) : const Color(0xafffffcb),
    );
    const disc = Rect.fromLTWH(-24, -24, 48, 48);
    c.drawOval(
      disc,
      _gradient(disc, [
        Colors.white,
        night ? const Color(0xffa1d8ff) : const Color(0xffffea76),
      ]),
    );
    c.restore();
    if (night) {
      for (int i = 0; i < 60; i++) {
        oval(
          (i * 67 - lap * 13) % 599,
          (i * 19 + i * i * 3.71 + lap * 6) % 88,
          2,
          2,
          0xccffffff,
        );
      }
      if (orbit) {
        c.save();
        c.translate(155, 55);
        c.rotate(-.3);
        const planet = Rect.fromLTWH(-38, -38, 76, 76);
        _halo(
          c,
          const Rect.fromLTWH(-62, -62, 124, 124),
          const Color(0xa4df599f),
        );
        c.drawOval(
          planet,
          _gradient(planet, const [
            Color(0xffffeda6),
            Color(0xffff9874),
            Color(0xffffdaa4),
            Color(0xffe4618d),
            Color(0xff541880),
          ]),
        );
        c.drawOval(
          planet,
          Paint()
            ..shader = const RadialGradient(
              center: Alignment(.45, -.6),
              radius: .82,
              colors: [Color(0x66fff5e4), Color(0x00ffffff), Color(0x8914166a)],
            ).createShader(planet),
        );
        c.drawArc(
          const Rect.fromLTWH(-70, -10, 140, 20),
          -1,
          math.pi + 2,
          false,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 6
            ..color = const Color(0xff98f8ff),
        );
        c.restore();
      } else {
        for (int i = 0; i < 32; i++) {
          final x = (i * 21 - lap * 3) % 651 - 25;
          final y = 36.0 + (i * 37) % 54;
          final tower = Rect.fromLTWH(x, y, 24, 119 - y);
          c.drawRect(
            tower,
            _gradient(tower, const [
              Color(0xff252855),
              Color(0xff493070),
              Color(0xff191d47),
            ], across: true),
          );
          rect(x + 19, y, 4, 119 - y, 0xff141f47);
          rect(x, y, 22, 3, i.isEven ? 0xff61f4fb : 0xfffa74c5);
          for (double j = y + 7; j < 104; j += 10) {
            rect(x + 4, j, 5, 4, 0xff8b76df);
            rect(x + 13, j, 5, 4, 0xfff3c889);
          }
        }
      }
    } else {
      _daylight(c, lap, track);
    }
    rect(
      0,
      109,
      600,
      230,
      ice
          ? 0xffddfaff
          : candy
          ? 0xffffbacc
          : orbit
          ? 0xff110e36
          : night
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
    const verge = Rect.fromLTWH(0, 109, 600, 221);
    c.drawRect(
      verge,
      _gradient(verge, [
        night ? const Color(0x66847aff) : const Color(0x77ffffca),
        const Color(0x0093d491),
        const Color(0x99123747),
      ]),
    );
    if (!bay) {
      for (int i = 0; i < 8; i++) {
        final t = (i + lap * 1.55 % 1) / 7;
        final z = t * t;
        c.drawRect(
          Rect.fromLTWH(0, 109 + z * 221, 600, t * 31),
          Paint()..color = const Color(0x10082347),
        );
      }
    }
    // Project every stripe, curb, tree and car onto the same stretch of road.
    final bend = switch (track) {
      RallyWorld.ice => math.sin(lap * .35) * 94,
      RallyWorld.candy => math.sin(lap * .64) * 78,
      RallyWorld.orbit => math.sin(lap * .4) * 82 + math.sin(lap * .87) * 27,
      _ => math.sin(lap * .47) * 62,
    };
    double mid(double z) => 300 + bend * math.pow(1 - z, 2);
    double y(double z) => 109 + 221 * z;
    double x(double z, double lane) => mid(z) + (24 + 305 * z) * lane;
    // Each edge is exactly quadratic in depth. Project it without tessellating it in Dart.
    Path band(double a, double b, double l, double r) {
      final midZ = (a + b) / 2;
      double control(double lane) =>
          2 * x(midZ, lane) - (x(a, lane) + x(b, lane)) / 2;
      return Path()
        ..moveTo(x(a, l), y(a))
        ..quadraticBezierTo(control(l), y(midZ), x(b, l), y(b))
        ..lineTo(x(b, r), y(b))
        ..quadraticBezierTo(control(r), y(midZ), x(a, r), y(a))
        ..close();
    }

    void strip(double start, double end, double left, double right, int fill) {
      c.drawPath(band(start, end, left, right), p..color = Color(fill));
    }

    strip(0, 1, -1.09, 1.09, 0xfff8f3e8);
    final asphalt = ice
        ? const Color(0xff4376ac)
        : candy
        ? const Color(0xff804272)
        : night
        ? const Color(0xff21213f)
        : const Color(0xff425571);
    final roadShape = band(0, 1, -1, 1);
    c.drawPath(
      roadShape,
      _gradient(
        verge,
        [_light(asphalt, night ? .23 : .45), asphalt, _shade(asphalt, .63)],
        stops: const [0, .23, 1],
      ),
    );
    c.drawPath(
      roadShape,
      _gradient(verge, const [
        Color(0x7803061b),
        Color(0x00ffffff),
        Color(0x15d9faff),
        Color(0x00ffffff),
        Color(0x7803061b),
      ], across: true),
    );
    for (final side in [-1.0, 1.0]) {
      strip(0, 1, .94 * side, .96 * side, 0xaaffffff);
      strip(0, 1, .85 * side, .94 * side, night ? 0x408265ff : 0x2034374a);
      for (final lane in [.16, .51, .78]) {
        strip(0, 1, lane * side, (lane + .065) * side, 0x19081123);
      }
    }
    // Pool the track lights towards the vanishing point.
    _halo(
      c,
      Rect.fromCenter(center: Offset(mid(0), 109), width: 620, height: 66),
      night ? const Color(0x807f7af3) : const Color(0x9afffcd9),
    );
    for (int i = 0; i < 128; i++) {
      final t = (i * .61803399 + lap * .31) % 1;
      final z = t * t;
      final lane = ((i * 59) % 127) / 64 - 1;
      c.drawLine(
        Offset(x(z, lane), y(z)),
        Offset(x(z + .018 * z, lane), y(z + .018 * z)),
        p
          ..strokeWidth = .6 + z
          ..color = i.isEven
              ? const Color(0x16c4e0fa)
              : const Color(0x1c04081d),
      );
    }
    // Long dashes sweep all the way through the foreground, even at coasting speed.
    final road = lap * 1.85;
    for (int i = 0; i < 6; i++) {
      final t = (i + road % 1) / 5;
      final z = t * t;
      final end = (t + .105) * (t + .105);
      for (final side in [-1.0, 1.0]) {
        strip(z, end, side * .318, side * .355, 0xfff7fbff);
      }
    }
    for (int i = 18; i >= 0; i--) {
      final depth = i + 1 - (lap * 5) % 1;
      final z = 1 / (depth + .5);
      final end = 1 / (depth + 1);
      for (final side in [-1.0, 1.0]) {
        strip(
          end,
          z,
          side,
          side * 1.084,
          ice
              ? 0xff168de3
              : candy
              ? 0xffff59af
              : orbit
              ? 0xff64f9ff
              : night
              ? 0xfffa53aa
              : 0xfff45254,
        );
        final marker = i + (lap * 5).floor();
        if (marker % 6 == 0) {
          _banner(
            c,
            x(z, side * 1.25),
            y(z),
            side,
            z * 1.55,
            night ? const Color(0xffed37b1) : const Color(0xffff632a),
          );
        }
        if (marker.isOdd) {
          c.save();
          c.translate(x(z, side * 1.32), y(z));
          final scale = .06 + z * 1.52;
          c.scale(scale * aspect, scale);
          if (z > .12) {
            _halo(
              c,
              const Rect.fromLTWH(-43, -9, 86, 18),
              const Color(0xaa102140),
            );
          } else {
            oval(0, 0, 50, 9, 0x4410223a);
          }
          if (candy) {
            rect(-4, -76, 8, 76, 0xfffff7e1, 4);
            for (int k = 0; k < 5; k++) {
              final d = 60.0 - k * 12;
              oval(
                0,
                -78,
                d,
                d,
                k.isEven
                    ? (marker % 3 == 0 ? 0xff7647da : 0xffed3876)
                    : 0xfffff2ca,
              );
            }
            if (z > .12) {
              c.drawCircle(
                const Offset(0, -78),
                30,
                Paint()
                  ..shader = const RadialGradient(
                    center: Alignment(-.28, -.34),
                    radius: .75,
                    colors: [
                      Color(0x88ffffff),
                      Color(0x00ffffff),
                      Color(0x660f0033),
                    ],
                  ).createShader(const Rect.fromLTWH(-30, -108, 60, 60)),
              );
              oval(-11, -92, 13, 9, 0xaeffffff);
            }
          } else if (ice) {
            for (final offset in [-19.0, 17.0, 0.0]) {
              final top = offset == 0 ? -99.0 : -58.0;
              poly([
                Offset(offset - 16, 0),
                Offset(offset - 13, top * .7),
                Offset(offset, top),
                Offset(offset + 15, 0),
              ], 0xff46b4f4);
              poly([
                Offset(offset, 0),
                Offset(offset, top),
                Offset(offset + 14, top * .65),
                Offset(offset + 15, 0),
              ], 0xffa7ffff);
            }
          } else if (orbit) {
            rect(-3, -62, 6, 62, 0xff69ecff);
            c.drawCircle(
              const Offset(0, -64),
              22,
              Paint()
                ..style = PaintingStyle.stroke
                ..strokeWidth = 7
                ..color = const Color(0xffffd65b),
            );
            oval(0, -64, 15, 15, 0xfffc8df0);
          } else if (night) {
            if (z > .16) {
              _halo(
                c,
                const Rect.fromLTWH(-36, -127, 72, 132),
                side < 0 ? const Color(0x9963f1ff) : const Color(0x99ff65bb),
              );
            }
            rect(-4, -98, 8, 98, 0xff19233a);
            rect(-6, -96, 12, 68, side < 0 ? 0xff63f1ff : 0xffff65bb, 5);
          } else if (bay) {
            rect(-4, -67, 8, 67, 0xff914936);
            for (int j = 0; j < 6; j++) {
              c.save();
              c.translate(0, -68);
              c.rotate(j * math.pi / 3);
              final frond = Path()
                ..moveTo(0, 0)
                ..quadraticBezierTo(19, -24, 44, 3)
                ..quadraticBezierTo(27, -3, 15, 5)
                ..close();
              c.drawPath(
                frond,
                Paint()..color = Color(j.isEven ? 0xff145a60 : 0xff269575),
              );
              poly(const [
                Offset.zero,
                Offset(18, -8),
                Offset(37, 0),
              ], 0x77b2ff93);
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
              ], [0xff075465, 0xff08846e, 0xff1daf75][j]);
              poly([
                Offset(0, h - 48),
                Offset(34 - j * 5.0, h),
                Offset(-6, h),
              ], [0xff0c404c, 0xff085859, 0xff0a8263][j]);
              poly([
                Offset(-34 + j * 5.0, h),
                Offset(0, h - 48),
                Offset(-12, h - 10),
              ], 0x55dcff80);
            }
          }
          c.restore();
        }
      }
    }
    _barriers(c, x, y, lap, night, strip);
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
      // Rivals jockey within their lane. Only a scored pass can change rank.
      final phase = travel * 2.2 + i * 1.7;
      final z = 1 / (1.95 + 1.44 * delta + .21 * math.sin(phase));
      final side = i.isEven ? -1.0 : 1.0;
      c.save();
      c.translate(x(z, side * (.68 + .065 * math.sin(phase * .7))), y(z));
      c.scale(z * 1.23 * aspect, z * 1.23);
      _halo(c, const Rect.fromLTWH(-88, -18, 176, 37), const Color(0xdf030c21));
      _coupe(c, Color(rivals[i % 5]), 0, lap, far: z < .39);
      c.restore();
    }
    c.drawRect(
      const Rect.fromLTWH(0, 0, 600, 330),
      Paint()
        ..shader = const RadialGradient(
          radius: 1.05,
          colors: [Color(0x00000000), Color(0x00000000), Color(0x66020828)],
          stops: [0, .55, 1],
        ).createShader(const Rect.fromLTWH(0, 0, 600, 330)),
    );
    // Edge trails build with sustained speed. Keep the driver's lane clear.
    final rush = ((mph - 20) / 110).clamp(0.0, 1.0);
    final surge = rocketBurst ? pulse : pulse * boost / 15;
    final wind = math.max(mph > 0 ? .22 + rush * .65 : 0.0, surge);
    if (wind > .02) {
      for (int i = 0; i < 4 + wind * 14; i++) {
        final depth = (i * .137 + lap * .74) % 1;
        final z = .1 + depth * depth;
        final lane = (i.isEven ? 1 : -1) * (.54 + (i % 7) * .105);
        final end = z + (.03 + .2 * wind) * depth;
        c.drawLine(
          Offset(x(z, lane), y(z)),
          Offset(x(end, lane), y(end)),
          p
            ..color = const Color(0xffc6faff)
                .withValues(alpha: wind * .7 * depth)
            ..strokeWidth = 1 + z * 2,
        );
      }
    }
    final lift = math.sin(math.pi * flight);
    if (rocketBurst) _launch(c, flight, ultimate, color);
    final steer = _steer(travel);
    final bounce = math.sin(travel * 7) * 2 + math.sin(travel * 2.6) * 6;
    c.translate(
      300 + steer,
      267 - rush * 14 - pulse * 21 + bounce - lift * (ultimate ? 26 : 12),
    );
    c.scale(1.18 * aspect, 1.18);
    c.rotate(steer * .002 + math.sin(lap * .47) * pulse * .09);
    c.scale(1 - .055 * pulse, 1 + .09 * pulse);
    _halo(c, const Rect.fromLTWH(-96, -18, 192, 42), const Color(0xfa02091c));
    _halo(
      c,
      const Rect.fromLTWH(-68, -9, 136, 30),
      color.withValues(alpha: night ? .6 : .24),
    );
    if (rocketBurst) {
      _halo(
        c,
        const Rect.fromLTWH(-87, -35, 174, 115),
        const Color(0x9961eaff),
      );
      // Keep the hot cores on either side of the driver's name.
      final length =
          44 +
          lift * (ultimate ? 46 : 20) +
          jets * 5 +
          pulse * 32 +
          math.sin(lap * 36) * 5;
      for (final side in [-1.0, 1.0]) {
        c.save();
        c.scale(side, 1);
        c.translate(
          jets > 0
              ? 33
              : vehicle == Vehicle.rocket
              ? 14
              : 27,
          -12,
        );
        for (final (width, scale, tint) in [
          (19.0, 1.0, 0x8845ddff),
          (13.0, .88, 0xff00dfff),
          (9.0, .7, 0xffffb224),
          (6.0, .52, 0xfffffee2),
        ]) {
          final h = length * scale;
          poly([
            Offset(-width, 0),
            Offset(width, 0),
            Offset(width + 6, h * .48),
            Offset(h * .34, h),
            Offset(-width + 4, h * .5),
          ], tint);
        }
        c.restore();
      }
    }
    _car(c, color, rocketBurst ? 0 : math.max(surge, rush * .58), vehicle);
    c.restore();
  }

  void _car(Canvas c, Color body, double flame, Vehicle type) {
    c.save();
    if (type.wheels && tires >= 2) c.translate(0, -6);
    _body(c, body, flame, type);
    c.restore();
    if (type.wheels && aero != 0) {
      final high = aero == 2;
      final y = high ? -68.0 : -49.0;
      for (final side in [-1.0, 1.0]) {
        _panel(c, Rect.fromLTWH(side * 32 - 3, y, 6, -y - 33), 2, _carbon);
        _panel(
          c,
          Rect.fromLTWH(side * 64 - 4, y - 7, 8, high ? 20 : 13),
          3,
          body,
        );
      }
      _panel(c, Rect.fromLTWH(-64, y - 4, 128, high ? 12 : 8), 3, _carbon);
      _panel(c, Rect.fromLTWH(-62, y - 4, 124, 3), 1, _light(body, .35));
    }
    for (final sign in [-1.0, 1.0]) {
      c.save();
      c.scale(sign, 1);
      if (type.wheels && tires != 0) {
        c.save();
        final big = type == Vehicle.monster;
        final mud = tires == 3;
        final w = tires == 1
            ? 17.0
            : mud
            ? 35.0
            : 30.0;
        final h = w * 1.48;
        c.translate(big || type == Vehicle.buggy ? 56 : 51, 5);
        final rect = Rect.fromLTWH(-w / 2, -h, w, h);
        _panel(c, rect, 6, const Color(0xff202b40));
        c.clipRRect(RRect.fromRectAndRadius(rect, const Radius.circular(6)));
        final tread = Paint()
          ..color = mud ? const Color(0xff9f774d) : const Color(0xff53627a)
          ..strokeWidth = mud ? 5 : 2
          ..style = PaintingStyle.stroke;
        for (double y = -h - 6 + (lap * 38) % 10; y < 5; y += 10) {
          c.drawPath(
            Path()
              ..moveTo(-w / 2, y)
              ..lineTo(0, y + 5)
              ..lineTo(w / 2, y),
            tread,
          );
        }
        c.restore();
      }
      if (jets > 0) {
        c.translate(33, -9);
        c.scale(.54 + jets * .22);
        const shell = Rect.fromLTWH(-10, -38, 20, 38);
        _panel(c, shell, 10, _chrome);
        _panel(c, const Rect.fromLTWH(-10, -24, 20, 13), 3, body);
        _panel(c, const Rect.fromLTWH(-11, -9, 22, 10), 3, _carbon);
        final fire = rocketBurst ? 1.0 : flame;
        _halo(
          c,
          Rect.fromLTWH(-17, -9, 34, 22 + fire * 28),
          const Color(0xdf00eaff),
        );
        c.drawOval(
          Rect.fromLTWH(-7, -4, 14, 6 + fire * 24),
          Paint()..color = const Color(0xffbaffff),
        );
      }
      c.restore();
    }
  }

  void _body(Canvas c, Color body, double flame, Vehicle type) {
    final p = Paint();
    void box(double x, double y, double w, double h, double r, Color color) {
      _panel(c, Rect.fromLTWH(x, y, w, h), r, color);
    }

    const dark = Color(0xff101729), white = Color(0xffebfcff);
    final low = Color.lerp(body, dark, .44)!;
    if (type == Vehicle.car || type == Vehicle.sport) {
      _coupe(c, body, flame, lap, sport: type == Vehicle.sport);
      return;
    }
    if (type.index >= Vehicle.shark.index) {
      _fantasyCar(c, type, body, flame, lap);
      return;
    }
    if (type == Vehicle.rocket) {
      c.translate(0, -12);
      for (final side in [-1.0, 1.0]) {
        c.save();
        c.scale(side, 1);
        c.drawPath(
          Path()
            ..moveTo(12, -50)
            ..lineTo(44, -11)
            ..lineTo(46, 4)
            ..lineTo(12, -9)
            ..close(),
          p..color = body,
        );
        c.drawOval(
          Rect.fromCenter(
            center: Offset(14, 9),
            width: 18,
            height: 29 + flame * 26 + 4 * math.sin(lap * 18),
          ),
          p..color = const Color(0xffff8840),
        );
        _halo(c, const Rect.fromLTWH(-6, -8, 40, 48), const Color(0xffffbd36));
        box(9, -4, 10, 19 + flame * 13, 5, white);
        c.restore();
      }
      final hull = Path()
        ..moveTo(0, -92)
        ..quadraticBezierTo(34, -60, 23, -6)
        ..lineTo(-23, -6)
        ..quadraticBezierTo(-34, -60, 0, -92);
      c.drawPath(
        hull,
        p
          ..shader = LinearGradient(colors: [low, white, body])
              .createShader(const Rect.fromLTWH(-25, -90, 50, 90)),
      );
      p.shader = null;
      c.drawCircle(const Offset(0, -48), 16, p..color = dark);
      c.drawCircle(
        const Offset(0, -48),
        11,
        p..color = const Color(0xff66eaff),
      );
      box(-23, -10, 46, 9, 3, dark);
      return;
    }
    if (type == Vehicle.tank) {
      for (final x in [-61.0, 34.0]) {
        box(x, -55, 27, 57, 8, dark);
        for (int i = 0; i < 6; i++) {
          box(
            x + 3,
            -52 + ((i + lap * 5) % 6) * 8,
            21,
            5,
            2,
            const Color(0xff586277),
          );
        }
      }
      box(-42, -47, 84, 42, 7, low);
      box(-38, -53, 76, 34, 9, body);
      box(-27, -72, 54, 29, 9, dark);
      box(-22, -68, 44, 20, 5, body);
      box(-16, -63, 32, 8, 3, dark);
      for (final x in [-32.0, 17.0]) {
        box(x, -30, 15, 6, 3, const Color(0xffff4646));
      }
      box(-12, -35, 24, 18, 5, white);
      box(-3, -33, 6, 14, 1, low);
      box(-9, -29, 18, 6, 1, low);
      return;
    }
    if (type == Vehicle.bee) {
      for (final sign in [-1.0, 1.0]) {
        c.drawOval(
          Rect.fromCenter(
            center: Offset(sign * 41, -51),
            width: 48,
            height: 31 + 6 * math.sin(lap * 14),
          ),
          p..color = const Color(0xddcaffff),
        );
        c.drawLine(
          Offset(sign * 12, -58),
          Offset(sign * 23, -85),
          p
            ..color = dark
            ..strokeWidth = 4,
        );
        c.drawCircle(Offset(sign * 23, -85), 6, p..color = body);
      }
      body = const Color(0xffffc532);
    }
    if (type == Vehicle.monster || type == Vehicle.buggy) {
      final big = type == Vehicle.monster;
      final w = big ? 36.0 : 25.0;
      box(-55, -25, 110, 10, 4, dark);
      for (final x in [-53.0, 53.0]) {
        box(x - w / 2, -w * 1.45, w, w * 1.6, 7, dark);
        for (int i = 0; i < 5; i++) {
          box(
            x - w / 2 + 2,
            -w * 1.4 + (i * .29 + lap * 2) % 1.45 * w,
            w - 4,
            4,
            2,
            const Color(0xff54617c),
          );
        }
      }
      c.translate(0, big ? -25 : -12);
      box(-36, -69, 72, 42, 10, body);
      box(-30, -63, 60, 30, 6, dark);
      for (int i = 0; i < 4; i++) {
        box(-29 + i * 16, -75, 10, 7, 3, const Color(0xffffdf71));
      }
      if (!big) c.scale(.81, 1);
    }
    if (type == Vehicle.comet) {
      for (final side in [-1.0, 1.0]) {
        c.save();
        c.scale(side, 1);
        c.drawPath(
          Path()
            ..moveTo(29, -8)
            ..lineTo(76, -67)
            ..lineTo(61, -4)
            ..close(),
          p..color = body,
        );
        box(55, -20, 12, 22 + flame * 18, 6, const Color(0xff89f6ff));
        c.restore();
      }
      box(-61, -53, 122, 8, 3, white);
    }
    if (type == Vehicle.suv) {
      box(-44, -78, 88, 66, 9, body);
      box(-38, -72, 76, 41, 6, dark);
      box(-32, -68, 64, 10, 3, const Color(0xff537aad));
    }
    if (type == Vehicle.ford || type == Vehicle.ram) {
      final ram = type == Vehicle.ram;
      final trim = ram ? const Color(0xff262534) : const Color(0xffcaddec);
      for (final side in [-1.0, 1.0]) {
        box(side * 48 - 14, -34, 28, 38, 6, dark);
        box(side * 53 - 9, -69, 18, 12, 4, trim);
      }
      box(-49, -86, 98, 60, ram ? 15 : 7, body);
      box(-41, -80, 82, 32, 6, dark);
      box(-37, -77, 74, 13, 4, const Color(0xff527897));
      box(-12, -85, 24, 4, 2, const Color(0xffff3945));
      box(-59, -57, 118, 49, 7, body);
      box(-51, -54, 102, 18, 4, low);
      for (double x = -43; x <= 43; x += 12) {
        box(x, -52, 4, 14, 2, dark);
      }
      box(-55, -32, 110, 23, 4, trim);
      box(-42, -30, 84, 18, 3, body);
      for (final x in [-54.0, 42.0]) {
        box(x, -32, 12, 20, 3, const Color(0xffff334d));
        box(x + 2, -23, 8, 4, 1, white);
      }
      if (ram) {
        for (double x = -18; x <= 18; x += 9) {
          box(x, -28, 5, 13, 1, dark);
        }
      } else {
        box(-14, -27, 28, 11, 6, const Color(0xff174b92));
        box(-8, -23, 16, 3, 1, white);
      }
      box(-54, -10, 108, 8, 3, trim);
      box(-12, -10, 24, 7, 2, white);
      for (final x in [-37.0, 28.0]) {
        box(x, -5, 9, 7 + flame * 21, 4, const Color(0xffffaa3e));
      }
      return;
    }
    if (type == Vehicle.stock) {
      c.scale(1.12, .95);
      box(-49, -64, 98, 43, 13, body);
      box(-42, -59, 84, 30, 7, dark);
      box(-59, -49, 118, 9, 2, dark);
      box(-59, -51, 118, 4, 2, const Color(0xffffc93b));
    }
    for (final x in [-52.0, 33.0]) {
      box(x, -32, 19, 32, 5, dark);
      for (int i = 0; i < 3; i++) {
        box(
          x + 2,
          -31 + (i * 10 + lap * 64) % 30,
          15,
          2,
          1,
          const Color(0xff53617a),
        );
      }
    }
    if (type == Vehicle.bee) box(-40, -66, 80, 39, 18, body);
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
    if (type == Vehicle.suv) {
      c.drawCircle(const Offset(0, -31), 21, p..color = dark);
      c.drawCircle(const Offset(0, -31), 13, p..color = white);
      c.drawCircle(const Offset(0, -31), 8, p..color = low);
      return;
    }
    if (type == Vehicle.bee) box(-44, -38, 88, 6, 2, dark);
    if (type == Vehicle.buggy) box(-60, -49, 120, 8, 3, body);
    if (type == Vehicle.stock) {
      for (final x in [-17.0, 10.0]) {
        box(x, -63, 7, 56, 1, const Color(0xffffc93b));
      }
      box(-11, -36, 22, 25, 4, white);
      for (final y in [-34.0, -25.0]) {
        box(-7, y, 14, 12, 3, dark);
        box(-3, y + 3, 6, 6, 1, white);
      }
      return;
    }
    box(-50, -48, 100, 6, 2, dark);
    box(-50, -48, 100, 2, 1, body);
  }

  @override
  bool shouldRepaint(_Course old) =>
      old.rocketBurst != rocketBurst ||
      old.vehicle != vehicle ||
      old.tires != tires ||
      old.jets != jets ||
      old.aero != aero ||
      old.ultimate != ultimate ||
      old.flight != flight ||
      old.pulse != pulse ||
      old.lap != lap ||
      old.travel != travel ||
      old.mph != mph ||
      old.track != track ||
      old.color != color ||
      old.passed != passed;
}
