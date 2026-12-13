part of 'rally_track.dart';

// Procedural materials in local model coordinates. No offscreen blur passes.
const _carbon = Color(0xff091427), _chrome = Color(0xffe9fcff);
Color _light(Color base, double t) => Color.lerp(base, _chrome, t)!;
Color _shade(Color base, double t) => Color.lerp(base, _carbon, t)!;

Paint _gradient(
  Rect rect,
  List<Color> colors, {
  bool across = false,
  List<double>? stops,
}) => Paint()
  ..shader = LinearGradient(
    begin: across ? Alignment.centerLeft : Alignment.topCenter,
    end: across ? Alignment.centerRight : Alignment.bottomCenter,
    colors: colors,
    stops: stops,
  ).createShader(rect);

void _halo(Canvas c, Rect area, Color center) {
  c.save();
  c.translate(area.center.dx, area.center.dy);
  c.scale(area.width / 2, area.height / 2);
  const bounds = Rect.fromLTWH(-1, -1, 2, 2);
  c.drawOval(
    bounds,
    Paint()
      ..shader = RadialGradient(
        colors: [
          center,
          center.withValues(alpha: center.a * .52),
          center.withValues(alpha: 0),
        ],
        stops: const [0, .48, 1],
      ).createShader(bounds),
  );
  c.restore();
}

void _panel(Canvas c, Rect r, double radius, Color color) {
  final shape = RRect.fromRectAndRadius(r, Radius.circular(radius));
  if (r.height < 5 || r.width < 7) {
    c.drawRRect(shape, Paint()..color = color);
    return;
  }
  c.drawRRect(
    shape,
    _gradient(
      r,
      [_light(color, .34), color, _shade(color, .14), _shade(color, .58)],
      stops: const [0, .18, .6, 1],
    ),
  );
  if (r.width >= 24 && r.height >= 10) {
    c.drawRRect(
      shape,
      _gradient(r, const [
        Color(0x55020922),
        Color(0x00ffffff),
        Color(0x15ffffff),
        Color(0x00ffffff),
        Color(0x60081230),
      ], across: true),
    );
  }
}

// The far field uses a compact mesh. Only nearby cars need the full trim.
void _coupe(
  Canvas c,
  Color paint,
  double flame,
  double travel, {
  bool sport = false,
  bool far = false,
}) {
  final deep = _shade(paint, .65);
  final edge = _light(paint, .72);
  void panel(
    double x,
    double y,
    double w,
    double h,
    double radius,
    Color color,
  ) => _panel(c, Rect.fromLTWH(x, y, w, h), radius, color);
  void coat(Path shape, List<Color> colors, {bool across = false}) =>
      c.drawPath(shape, _gradient(shape.getBounds(), colors, across: across));
  void mirror(void Function() action) {
    for (final s in [-1.0, 1.0]) {
      c.save();
      c.scale(s, 1);
      action();
      c.restore();
    }
  }

  if (far) {
    panel(-43, -60, 86, 40, 15, paint);
    panel(-37, -55, 74, 24, 9, _carbon);
    panel(-57, -39, 114, 34, 8, paint);
    panel(-49, -30, 98, 17, 5, _carbon);
    mirror(() => panel(14, -27, 32, 10, 4, const Color(0xffff2642)));
    return;
  }
  if (sport) c.scale(1.06, .91);
  mirror(() {
    panel(32, -36, 23, 39, 6, _carbon);
    for (int i = 0; i < 4; i++) {
      panel(
        36,
        -19 + (i * 5 + travel * 50) % 20,
        15,
        1.6,
        .8,
        const Color(0xff304257),
      );
    }
    panel(43, -49, 19, 7, 3, paint);
    panel(40, -46, 9, 5, 2, _carbon);
  });
  // Swept roof, wraparound glazing and the reflection of the sky.
  coat(
    Path()
      ..moveTo(-50, -34)
      ..lineTo(-36, -60)
      ..quadraticBezierTo(-33, -67, 0, -67)
      ..quadraticBezierTo(33, -67, 36, -60)
      ..lineTo(50, -34)
      ..close(),
    [deep, paint, edge, paint, deep],
    across: true,
  );
  coat(
    Path()
      ..moveTo(-41, -37)
      ..lineTo(-32, -58)
      ..quadraticBezierTo(-29, -63, 0, -63)
      ..quadraticBezierTo(29, -63, 32, -58)
      ..lineTo(41, -37)
      ..close(),
    const [Color(0xff77b5d5), Color(0xff264361), _carbon],
  );
  coat(
    Path()
      ..moveTo(-31, -57)
      ..quadraticBezierTo(-21, -62, 9, -61)
      ..lineTo(-14, -43)
      ..lineTo(-37, -43)
      ..close(),
    const [Color(0xa0d9f9ff), Color(0x1898c4ff)],
  );
  panel(-11, -60, 22, 2, 1, const Color(0xffff3852));
  // Wide shoulders, undercut bumper and painted rear deck.
  final shell = Path()
    ..moveTo(-55, -12)
    ..quadraticBezierTo(-62, -37, -52, -41)
    ..quadraticBezierTo(-45, -46, -33, -44)
    ..quadraticBezierTo(0, -42, 33, -44)
    ..quadraticBezierTo(45, -46, 52, -41)
    ..quadraticBezierTo(62, -37, 55, -12)
    ..quadraticBezierTo(0, 4, -55, -12)
    ..close();
  coat(shell, [deep, paint, _light(paint, .25), paint, deep], across: true);
  coat(shell, const [
    Color(0xb5ffffff),
    Color(0x00ffffff),
    Color(0x03000000),
    Color(0x95001226),
  ]);
  coat(
    Path()
      ..moveTo(-55, -37)
      ..quadraticBezierTo(0, -40, 55, -37)
      ..lineTo(47, -22)
      ..quadraticBezierTo(0, -17, -47, -22)
      ..close(),
    const [Color(0xff03091b), Color(0xff203047), Color(0xff080b19)],
  );
  panel(-6, -34, 12, 3, 1.5, edge);
  panel(-10, -29, 20, 7, 2, _chrome);
  panel(-6, -27, 12, 2, 1, _carbon);
  coat(
    Path()
      ..moveTo(-52, -13)
      ..lineTo(-38, -17)
      ..lineTo(38, -17)
      ..lineTo(52, -13)
      ..lineTo(43, -4)
      ..lineTo(-43, -4)
      ..close(),
    const [Color(0xff475369), _carbon, Color(0xff030817)],
  );
  for (int i = -2; i <= 2; i++) {
    panel(i * 7.0 - 1, -13, 2, 10, 1, const Color(0xff556575));
  }
  mirror(() {
    panel(14, -35, 35, 11, 5, const Color(0xff910e2e));
    panel(15, -34, 33, 8, 4, const Color(0xffff183d));
    panel(18, -33, 27, 2.7, 1.3, const Color(0xfffff4de));
    _halo(c, const Rect.fromLTWH(4, -43, 54, 25), const Color(0x65ff354d));
    panel(22, -15, 16, 10, 4, const Color(0xffa5c5d8));
    panel(24, -13, 12, 6, 3, _carbon);
    if (flame > .01) {
      _halo(
        c,
        Rect.fromLTWH(13, -18, 34, 32 + flame * 27),
        const Color(0xaaff7421),
      );
      coat(
        Path()
          ..moveTo(24, -10)
          ..lineTo(30, -5 + flame * 29)
          ..lineTo(36, -10)
          ..close(),
        const [_chrome, Color(0xffffc33a), Color(0x00ff4d00)],
      );
    }
  });
  if (sport) {
    mirror(() => panel(32, -57, 5, 17, 1, _carbon));
    panel(-64, -59, 128, 7, 3, _carbon);
    panel(-61, -59, 122, 2, 1, edge);
  } else {
    panel(-50, -43, 100, 4, 2, paint);
    panel(-6, -44, 12, 6, 1, _chrome);
  }
}

// Two seconds from ignition to coast. A still frame keeps the glow and stars.
void _launch(Canvas c, double t, bool ultimate, Color paint) {
  const focus = Offset(300, 122);
  const screen = Rect.fromLTWH(0, 0, 600, 330);
  final energy = math.sin(math.pi * t);
  final hot = ultimate ? const Color(0xffffd65b) : const Color(0xff52edff);
  final tint = _light(paint, .35);
  c.drawRect(
    screen,
    Paint()
      ..shader = RadialGradient(
        center: const Alignment(0, -.25),
        radius: 1,
        colors: [
          const Color(0x00000000),
          const Color(0x00000000),
          hot.withValues(alpha: .35 + .25 * energy),
        ],
        stops: const [0, .46, 1],
      ).createShader(screen),
  );
  final beam = Paint()..strokeCap = StrokeCap.round;
  // Foreshortened gates rush past the camera from the vanishing point.
  for (int i = 0; i < 3; i++) {
    final f = (t * 2 + i / 3) % 1;
    final r = 32 + 355 * f * f;
    final gate = Rect.fromCenter(
      center: focus + Offset(0, r * .17),
      width: r * 2,
      height: r * 1.35,
    );
    c.drawOval(
      gate,
      beam
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1 + 7 * f
        ..color = (i == 1 ? tint : hot).withValues(
          alpha: .68 * math.sin(f * math.pi),
        ),
    );
  }
  for (int i = 0; i < (ultimate ? 40 : 22); i++) {
    final angle = i * 2.4;
    final dir = Offset(math.cos(angle), math.sin(angle) * .66);
    final z = (i * .379 + t * (3 + i % 3)) % 1;
    final start = focus + dir * (64 + z * z * 320);
    final tip = start + dir * (6 + z * 68);
    final ink = i % 3 == 0
        ? _chrome
        : i.isEven
        ? hot
        : tint;
    c.drawLine(
      start,
      tip,
      beam
        ..color = ink.withValues(alpha: math.sin(z * math.pi) * .88)
        ..strokeWidth = 1 + z * 3,
    );
    if (ultimate && i % 3 == 0) {
      final s = 3 + 6 * z;
      c.drawPath(
        Path()
          ..moveTo(tip.dx, tip.dy - s * 1.5)
          ..relativeLineTo(s * .3, s * 1.2)
          ..relativeLineTo(s * .8, s * .3)
          ..relativeLineTo(-s * .8, s * .3)
          ..relativeLineTo(-s * .3, s * 1.2)
          ..relativeLineTo(-s * .3, -s * 1.2)
          ..relativeLineTo(-s * .8, -s * .3)
          ..relativeLineTo(s * .8, -s * .3)
          ..close(),
        beam
          ..style = PaintingStyle.fill
          ..color = hot,
      );
    }
  }
}
