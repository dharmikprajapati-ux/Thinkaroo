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
