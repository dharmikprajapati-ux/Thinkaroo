part of 'rally_track.dart';

// Reuse the race renderer so previews show the actual paint and silhouette.
class _GarageArt extends _Course {
  const _GarageArt(Vehicle v, Color paint, int tires, int jets, int aero)
    : super(
        RallyWorld.meadow,
        paint,
        0,
        0,
        0,
        0,
        0,
        false,
        v,
        0,
        tires,
        jets,
        aero,
        false,
        0,
      );
  @override
  void paint(Canvas c, Size size) {
    c.save();
    c.translate(size.width / 2, size.height * .82);
    c.scale(math.min(size.width / 186, size.height / 152));
    if (size.width > 100) {
      _halo(
        c,
        const Rect.fromLTWH(-118, -130, 236, 158),
        color.withValues(alpha: .22),
      );
      const floor = Rect.fromLTWH(-89, -17, 178, 35);
      c.drawOval(floor.shift(const Offset(0, 6)), Paint()..color = _carbon);
      c.drawOval(floor.shift(const Offset(0, 3)), Paint()..color = color);
      c.drawOval(
        floor,
        _gradient(floor, const [
          Color(0xff7799c1),
          Color(0xff334c74),
          Color(0xff142542),
        ]),
      );
      c.drawOval(
        floor.deflate(4),
        Paint()
          ..color = _chrome.withValues(alpha: .4)
          ..style = PaintingStyle.stroke
          ..strokeWidth = .8,
      );
    }
    _halo(c, const Rect.fromLTWH(-90, -16, 180, 38), const Color(0xff020a19));
    _halo(
      c,
      const Rect.fromLTWH(-74, -9, 148, 23),
      color.withValues(alpha: .48),
    );
    _car(c, color, 0, vehicle);
    c.restore();
  }
}

Widget garageArt(
  Vehicle vehicle,
  Color color,
  double width,
  int tires,
  int jets,
  int aero,
) => CustomPaint(
  size: Size(width, width * .79),
  painter: _GarageArt(vehicle, color, tires, jets, aero),
);

void _fantasyCar(
  Canvas c,
  Vehicle type,
  Color paint,
  double boost,
  double lap,
) {
  const ink = Color(0xff10243e),
      white = Color(0xfff7ffff),
      gold = Color(0xffffcb42);
  void box(
    double x,
    double y,
    double w,
    double h,
    Color color, [
    double r = 5,
  ]) {
    _panel(c, Rect.fromLTWH(x, y, w, h), r, color);
  }

  void dot(double x, double y, double radius, Color color) {
    final rect = Rect.fromCircle(center: Offset(x, y), radius: radius);
    c.drawOval(
      rect,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-.3, -.45),
          radius: .81,
          colors: [_light(color, .57), color, _shade(color, .55)],
        ).createShader(rect),
    );
  }

  void tri(Offset a, Offset b, Offset d, Color color) {
    final path = Path()..addPolygon([a, b, d], true);
    c.drawPath(
      path,
      _gradient(path.getBounds(), [
        _light(color, .36),
        color,
        _shade(color, .36),
      ]),
    );
  }

  void mirror(void Function() draw) {
    for (final side in [-1.0, 1.0]) {
      c.save();
      c.scale(side, 1);
      draw();
      c.restore();
    }
  }

  const red = Color(0xffff414b), blue = Color(0xff238aff);
  if (type == Vehicle.tractor || type == Vehicle.bulldozer) {
    final farm = type == Vehicle.tractor;
    final frame = farm ? paint : gold;
    box(-44, -45, 88, 38, ink);
    box(-32, -97, 64, 70, frame, 8);
    box(-26, -91, 52, 37, ink);
    box(-23, -88, 46, 16, const Color(0xff5281a5));
    box(-38, -101, 76, 9, frame);
    box(-7, -111, 14, 10, gold);
    box(32, -87, 6, 42, ink);
    mirror(() {
      box(33, -57, 36, 61, ink, 9);
      c.save();
      c.clipRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(33, -57, 36, 61),
          const Radius.circular(9),
        ),
      );
      for (int i = 0; i < 8; i++) {
        final y = -64 + i * 9 + (lap * 20) % 9;
        c.drawLine(
          Offset(34, y),
          Offset(68, y + (farm ? 9 : 0)),
          Paint()
            ..color = const Color(0xff53647a)
            ..strokeWidth = 5,
        );
      }
      c.restore();
      box(31, -61, 40, 9, frame);
      dot(43, -56, 5, red);
      dot(24, -98, 4, white);
    });
    if (farm) {
      tri(
        const Offset(-17, -43),
        const Offset(17, -43),
        const Offset(0, -16),
        gold,
      );
      tri(
        const Offset(-11, -40),
        const Offset(11, -40),
        const Offset(0, -23),
        red,
      );
      box(-5, -16, 10, 16, _chrome);
      dot(0, 0, 5, ink);
    } else {
      box(-48, -48, 96, 30, paint);
      box(-78, -34, 156, 36, ink);
      box(-75, -31, 150, 29, gold);
      for (int i = -3; i <= 3; i++) {
        final x = i * 19.0;
        c.drawLine(
          Offset(x - 4, -9),
          Offset(x + 4, -25),
          Paint()
            ..color = ink
            ..strokeWidth = 8,
        );
      }
      box(-77, -6, 154, 7, _chrome);
    }
    return;
  }
  if (type == Vehicle.police || type == Vehicle.ambulance) {
    final medic = type == Vehicle.ambulance;
    final roof = medic ? -91.0 : -71.0;
    if (!medic) {
      _coupe(c, ink, boost, lap);
      box(-45, -41, 90, 20, white);
      box(-42, -38, 84, 6, paint);
      dot(0, -32, 11, gold);
      tri(
        const Offset(-9, -33),
        const Offset(9, -33),
        const Offset(0, -20),
        gold,
      );
      dot(0, -32, 5, blue);
    } else {
      box(-44, -28, 88, 32, ink);
      box(-54, roof, 108, 84, white, 10);
      box(-54, -43, 108, 13, red);
      box(-52, -24, 104, 8, paint);
      box(-2, -86, 4, 70, ink);
      mirror(() {
        box(6, -82, 33, 34, ink);
        box(9, -79, 27, 12, blue);
        box(43, -61, 8, 24, red);
      });
      dot(0, -44, 17, blue);
      for (int i = 0; i < 3; i++) {
        c.save();
        c.translate(0, -44);
        c.rotate(i * math.pi / 3);
        box(-2, -12, 4, 24, white);
        c.restore();
      }
    }
    box(-36, roof - 10, 72, 13, ink);
    box(-32, roof - 8, 27, 9, red);
    box(5, roof - 8, 27, 9, blue);
    for (final side in [-1.0, 1.0]) {
      _halo(
        c,
        Rect.fromCenter(
          center: Offset(side * 18, roof - 4),
          width: 52,
          height: 26,
        ),
        (side < 0 ? red : blue).withValues(
          alpha: .42 + side * .22 * math.sin(lap * 1.3),
        ),
      );
      box(side * 18 - 8, roof - 7, 16, 3, white);
    }
    return;
  }
  if (type == Vehicle.saucer) {
    final hover = 3 * math.sin(lap * 5);
    c.translate(0, hover);
    dot(0, -50, 36, ink);
    dot(0, -50, 32, const Color(0xff80eaff));
    dot(-12, -66, 8, white);
    box(-73, -50, 146, 40, ink, 20);
    box(-70, -47, 140, 27, paint, 15);
    for (int i = -2; i <= 2; i++) {
      dot(i * 24.0, -34, 7, ink);
      dot(i * 24.0, -34, 4, i.isEven ? gold : white);
    }
    box(-36, -15, 72, 10, const Color(0xffcc87ff));
    mirror(() => box(18, -6, 12, 10 + boost * 12, white));
    return;
  }
  mirror(() {
    box(33, -34, 24, 38, ink);
    box(38, -23, 15, 4, const Color(0xff506381));
    box(22, -11, 10, 12 + boost * 21, gold);
  });
  final rescue = type == Vehicle.rescue;
  final van = rescue || type == Vehicle.sundae;
  final dragon = type == Vehicle.dragon;
  final accent = rescue
      ? const Color(0xfff74636)
      : type == Vehicle.sundae
      ? const Color(0xffff84bb)
      : dragon
      ? const Color(0xffad65ed)
      : const Color(0xff328ddd);
  if (!van) {
    mirror(() {
      tri(
        const Offset(23, -47),
        Offset(85, dragon ? -83 : -28),
        const Offset(46, -16),
        accent,
      );
      if (dragon) {
        tri(
          const Offset(39, -39),
          const Offset(74, -66),
          const Offset(56, -23),
          gold,
        );
      }
    });
    tri(
      const Offset(-14, -54),
      Offset(dragon ? 0 : 19, -99),
      const Offset(17, -54),
      dragon ? gold : accent,
    );
  }
  box(-55, van ? -86 : -63, 110, van ? 81 : 58, ink, 12);
  box(-51, van ? -82 : -59, 102, van ? 73 : 50, accent, 10);
  box(-43, van ? -73 : -54, 86, van ? 32 : 23, ink, 8);
  box(-37, van ? -69 : -51, 74, 8, paint);
  box(-54, -31, 108, 10, paint);
  mirror(() {
    box(36, -28, 14, 12, ink);
    box(38, -26, 10, 8, gold);
  });
  if (rescue) {
    box(-37, -95, 74, 11, ink);
    mirror(() {
      box(4, -93, 29, 7, white);
      box(16, -79, 5, 64, white);
    });
    for (int i = 0; i < 6; i++) {
      box(-16, -76 + i * 11.0, 32, 4, white);
    }
  } else if (van) {
    for (int i = -3; i <= 3; i++) {
      box(i * 14.0 - 7, -53, 14, 15, i.isEven ? white : accent);
    }
    tri(
      const Offset(-12, -89),
      const Offset(12, -89),
      const Offset(0, -66),
      gold,
    );
    dot(0, -96, 15, white);
    dot(0, -111, 5, const Color(0xffed3535));
  } else if (dragon) {
    mirror(
      () => tri(
        const Offset(20, -60),
        const Offset(35, -87),
        const Offset(33, -54),
        gold,
      ),
    );
    for (int i = 0; i < 3; i++) {
      dot(0, -51 + i * 14.0, 6, gold);
    }
  } else {
    box(-30, -29, 60, 16, ink, 8);
    for (int i = -2; i <= 2; i++) {
      tri(
        Offset(i * 10.0 - 5, -28),
        Offset(i * 10.0 + 5, -28),
        Offset(i * 10.0, -17),
        white,
      );
    }
  }
}
