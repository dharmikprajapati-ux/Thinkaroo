part of 'rally_track.dart';

void _daylight(Canvas c, double lap, RallyWorld world) {
  final pink = world == RallyWorld.candy,
      ice = world == RallyWorld.ice,
      coast = world == RallyWorld.coast;
  final ridge = pink
      ? const Color(0xffc555ac)
      : ice
      ? const Color(0xff4784c9)
      : coast
      ? const Color(0xff905384)
      : const Color(0xff2876a0);
  final meadow = pink
      ? const Color(0xfffc84b5)
      : ice
      ? const Color(0xffa6e5ff)
      : const Color(0xff169978);
  for (int i = 0; i < 6; i++) {
    final x = (i * 139 + 77 - lap * 3) % 834 - 96, y = 19.0 + (i * 37) % 34;
    c.save();
    c.translate(x, y);
    final cloud = Path()
      ..moveTo(-57, 7)
      ..quadraticBezierTo(-55, -3, -28, -1)
      ..cubicTo(-23, -17, -4, -22, 8, -8)
      ..quadraticBezierTo(27, -12, 31, 1)
      ..quadraticBezierTo(55, 1, 57, 6)
      ..quadraticBezierTo(0, 11, -57, 7);
    c.drawPath(
      cloud,
      _gradient(cloud.getBounds(), const [
        Color(0xfaffffff),
        Color(0xb8ffffff),
        Color(0x44e5f4ff),
      ]),
    );
    c.restore();
  }
  // Offset the two ridges so the near peaks move faster than the horizon.
  for (final far in [true, false]) {
    for (int i = 0; i < 7; i++) {
      final x = (i * 137 + (far ? 10 : 82) - lap * (far ? 3 : 6)) % 959 - 181;
      final y = (far ? 35.0 : 47.0) + (i * 37) % 29;
      final h = 115 - y, base = far ? _light(ridge, .44) : ridge;
      c.save();
      c.translate(x, y);
      final shape = Path()
        ..moveTo(-118, h)
        ..lineTo(-54, h * .42)
        ..lineTo(-42, h * .46)
        ..lineTo(-8, 3)
        ..lineTo(0, 0)
        ..lineTo(34, h * .32)
        ..lineTo(42, h * .29)
        ..lineTo(124, h)
        ..close();
      c.drawPath(
        shape,
        _gradient(shape.getBounds(), [
          _light(base, .27),
          base,
          _light(base, .46),
        ]),
      );
      final face = Path()
        ..moveTo(-118, h)
        ..lineTo(-54, h * .42)
        ..lineTo(-42, h * .46)
        ..lineTo(-8, 3)
        ..lineTo(0, 0)
        ..lineTo(-10, h * .47)
        ..lineTo(11, h * .77)
        ..lineTo(5, h)
        ..close();
      c.drawPath(
        face,
        _gradient(face.getBounds(), [base, _shade(base, .29), base]),
      );
      if (!coast) {
        c.drawPath(
          Path()
            ..moveTo(-31, h * .31)
            ..lineTo(-8, 3)
            ..lineTo(0, 0)
            ..lineTo(32, h * .30)
            ..lineTo(19, h * .26)
            ..lineTo(21, h * .4)
            ..lineTo(-2, h * .19)
            ..lineTo(-10, h * .38)
            ..lineTo(-11, h * .22)
            ..close(),
          Paint()..color = const Color(0xdceffbff),
        );
      }
      c.restore();
    }
  }
  if (!coast) {
    for (int i = 0; i < 6; i++) {
      final x = (i * 162 - lap * 11) % 972 - 186;
      final hill = Rect.fromCenter(
        center: Offset(x, 119),
        width: 268,
        height: i.isEven ? 76 : 55,
      );
      c.drawOval(
        hill,
        _gradient(hill, [_light(meadow, .33), meadow, _shade(meadow, .35)]),
      );
    }
    final trees = Path();
    for (int k = 0; k < 110; k++) {
      final x = (k * 6 - lap * 12) % 660 - 24, h = 4.0 + (k * 29 % 10);
      trees
        ..moveTo(x - 5, 112)
        ..lineTo(x, 109 - h)
        ..lineTo(x + 5, 112)
        ..close();
    }
    c.drawPath(trees, Paint()..color = _shade(meadow, .34));
  }
}

// A beveled fence follows the same projection as the track surface.
typedef _Strip = void Function(double, double, double, double, int);
void _barriers(
  Canvas c,
  double Function(double, double) x,
  double Function(double) y,
  double lap,
  bool night,
  _Strip strip,
) {
  for (final side in [-1.0, 1.0]) {
    strip(0, 1, side * 1.09, side * 1.19, 0x6605274a);
    Offset edge(double z, double lift) =>
        Offset(x(z, side * 1.16), y(z) - lift * (.06 + z));
    Path rail(double bottom, double top) {
      final shape = Path();
      shape.addPolygon([
        for (int j = 0; j <= 20; j++) edge(j / 20, bottom),
        for (int j = 20; j >= 0; j--) edge(j / 20, top),
      ], true);
      return shape;
    }

    final wall = rail(0, 19);
    c.drawPath(
      wall,
      _gradient(wall.getBounds(), [
        const Color(0xffadb5d0),
        const Color(0xff3e5470),
        const Color(0xff122137),
      ]),
    );
    c.drawPath(
      rail(16, 20),
      Paint()
        ..color = night ? const Color(0xff7bfbff) : const Color(0xfff5f9ff),
    );
    c.drawPath(
      rail(5, 8),
      Paint()
        ..color = night ? const Color(0xffba75ff) : const Color(0xff98b6ce),
    );
    for (int i = 0; i < 10; i++) {
      final z = 1 / (i + 1.6 - (lap * 2.5) % 1);
      final o = edge(z, 0);
      c.save();
      c.translate(o.dx, o.dy);
      c.scale(z);
      c.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(-4, -25, 8, 25),
          const Radius.circular(2),
        ),
        Paint()..color = const Color(0xff273858),
      );
      c.drawCircle(
        const Offset(0, -21),
        3,
        Paint()..color = const Color(0xffffcf63),
      );
      c.restore();
    }
  }
}

void _banner(
  Canvas c,
  double x,
  double y,
  double side,
  double scale,
  Color color,
) {
  c.save();
  c.translate(x, y);
  c.scale(side * scale, scale);
  c.drawRect(const Rect.fromLTWH(-2, -91, 4, 91), Paint()..color = _carbon);
  final flag = Path()
    ..moveTo(0, -94)
    ..lineTo(24, -90)
    ..lineTo(24, -34)
    ..lineTo(0, -27)
    ..close();
  c.drawPath(
    flag,
    _gradient(flag.getBounds(), [
      _light(color, .4),
      color,
      _shade(color, .3),
    ], across: true),
  );
  for (int i = 0; i < 3; i++) {
    for (int j = 0; j < 4; j++) {
      c.drawRect(
        Rect.fromLTWH(i * 8, -84 + j * 8, 8.1, 8.1),
        Paint()..color = (i + j).isEven ? _chrome : _carbon,
      );
    }
  }
  c.drawPath(
    Path()
      ..moveTo(3, -37)
      ..lineTo(12, -47)
      ..lineTo(21, -39),
    Paint()
      ..color = _chrome
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4,
  );
  c.restore();
}
