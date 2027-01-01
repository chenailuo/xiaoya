import 'dart:math';

import 'package:flutter/material.dart';

/// Mia's face, wave and the floating props share one animation clock.
class MiaPainter extends CustomPainter {
  MiaPainter(this.clock, this.talking, this.waving) : super(repaint: clock);
  final Animation<double> clock;
  final bool talking, waving;
  @override
  bool shouldRepaint(MiaPainter old) =>
      old.talking != talking || old.waving != waving || clock != old.clock;
  @override
  void paint(Canvas c, Size size) {
    final t = clock.value * 2 * pi;
    final s = size.shortestSide / 240;
    c.scale(s);
    c.translate(0, 3 * sin(t));
    void oval(double x, double y, double a, double b, int color) {
      c.drawOval(
        Rect.fromCenter(center: Offset(x, y), width: a * 2, height: b * 2),
        Paint()..color = Color(color),
      );
    }

    const hair = 0xff573238,
        skin = 0xffffd6ad,
        coral = 0xffff695a,
        cream = 0xfffff8df;
    oval(120, 226, 78, 8, 0x20224e59);
    oval(120, 122, 82, 89, hair);
    for (final d in [-1, 1]) {
      oval(120 + d * 65, 53, 32, 32, hair);
      oval(120 + d * 59, 66, 33, 15, coral);
      oval(120 + d * 71, 118, 14, 15, skin);
    }
    oval(120, 200, 53, 29, 0xff009a97);
    oval(120, 187, 29, 13, cream);
    oval(120, 207, 5, 5, 0xffffce44);
    oval(120, 111, 71, 69, skin);
    for (final d in [-1, 1]) {
      c.save();
      c.translate(120 + d * 37, 62);
      c.rotate(d * .58);
      oval(0, 0, 47, 22, hair);
      oval(-4, -7, 24, 4, 0xff75434a);
      c.restore();
      final x = 120.0 + d * 29;
      final blink = cos(t) > .993;
      oval(x, 121, 8, blink ? 1 : 11, hair);
      if (!blink) oval(x - 2, 117, 3, 3, 0xffffffff);
      oval(x + d * 13, 140, 12, 6, 0xffff9d8d);
    }
    if (talking) {
      oval(120, 148, 11, 9 + 4 * sin(t * 9), 0xff943c43);
      oval(120, 151, 7, 3, 0xffff8983);
    } else {
      c.drawPath(
        Path()
          ..moveTo(109, 145)
          ..quadraticBezierTo(120, 157, 131, 145),
        Paint()
          ..color = const Color(0xff943c43)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4
          ..strokeCap = StrokeCap.round,
      );
    }
    oval(170, 79, 13, 13, 0xffffcf38);
    oval(170, 79, 6, 6, cream);
    c.save();
    c.translate(158, 209);
    c.rotate(waving ? .45 + .37 * sin(4 * t) : 1.2);
    oval(0, -19, 15, 34, 0xff009a97);
    oval(0, -54, 15, 16, skin);
    for (int i = -1; i <= 1; i++) {
      oval(i * 9.0, -68, 4, 10 - i.abs() * 3.0, skin);
    }
    oval(-13, -52, 7, 5, skin);
    c.restore();
  }
}
