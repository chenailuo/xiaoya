import 'dart:math';

import 'package:flutter/material.dart';

class Meadow extends StatelessWidget {
  const Meadow({super.key, required this.child, this.haze = false});
  final Widget child;
  final bool haze;
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: const Color(0xffb5e79b),
      image: DecorationImage(
        image: const AssetImage('assets/images/scenes/meadow.png'),
        fit: BoxFit.cover,
        opacity: haze ? .42 : 1,
      ),
    ),
    child: child,
  );
}

class StoryButton extends StatelessWidget {
  const StoryButton(
    this.icon,
    this.label,
    this.tap, {
    super.key,
    this.size = 72,
    this.color = const Color(0xff20afab),
  });
  final IconData icon;
  final String label;
  final VoidCallback tap;
  final double size;
  final Color color;
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    child: Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        boxShadow: const [
          BoxShadow(
            color: Color(0x400e4837),
            blurRadius: 10,
            offset: Offset(0, 6),
          ),
        ],
      ),
      padding: EdgeInsets.all(size * .055),
      child: Material(
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        color: color,
        child: InkWell(
          onTap: tap,
          child: DecoratedBox(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x35ffffff),
                  Colors.transparent,
                  Color(0x23000000),
                ],
              ),
            ),
            child: Icon(icon, color: Colors.white, size: size * .59),
          ),
        ),
      ),
    ),
  );
}

// Coordinates are in a 400 x 400 design space, shared with the lesson touch areas.
class Friend extends StatefulWidget {
  const Friend({super.key, this.bear = false, this.react});
  final bool bear;
  final String? react;
  @override
  State<Friend> createState() => _FriendState();
}

class _FriendState extends State<Friend> with SingleTickerProviderStateMixin {
  late final clock = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3200),
  )..repeat();
  @override
  void dispose() {
    clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      size: Size.infinite,
      painter: _FriendPainter(clock, widget.bear, widget.react),
    ),
  );
}

class _FriendPainter extends CustomPainter {
  _FriendPainter(this.clock, this.bear, this.react) : super(repaint: clock);
  final Animation<double> clock;
  final bool bear;
  final String? react;
  @override
  bool shouldRepaint(_FriendPainter old) =>
      old.react != react || old.bear != bear;
  @override
  void paint(Canvas c, Size size) {
    final s = size.shortestSide / 400;
    c.translate((size.width - 400 * s) / 2, (size.height - 400 * s) / 2);
    c.scale(s);
    final t = clock.value * 2 * pi;
    void oval(
      double x,
      double y,
      double a,
      double b,
      int light, [
      int? dark,
      double r = 0,
    ]) {
      c.save();
      c.translate(x, y);
      c.rotate(r);
      final rect = Rect.fromCenter(
        center: Offset.zero,
        width: a * 2,
        height: b * 2,
      );
      final p = Paint()..color = Color(light);
      if (dark != null) {
        p.shader = RadialGradient(
          center: const Alignment(-.26, -.45),
          radius: .77,
          colors: [Color(light), Color(dark)],
        ).createShader(rect);
      }
      c.drawOval(rect, p);
      c.restore();
    }

    const ink = 0xff442731, cream = 0xfffff4d2;
    final light = bear ? 0xfff9bf80 : 0xfffff997,
        dark = bear ? 0xffb66538 : 0xffffad17;
    if (bear || react == null) {
      oval(200, 367, 114, 16, 0x66455622, 0x00455622);
    }
    c.translate(0, bear ? 2 * sin(t) : 5 * sin(t));
    for (final i in [-1.0, 1.0]) {
      if (bear) {
        oval(200 + i * 113, 97, 65, 65, light, dark);
        oval(200 + i * 113, 96, 42, 42, 0xfff59878, 0xff9a4b33);
      } else {
        oval(200 + i * 47, 348, 38, 21, 0xffffba4d, 0xffea6120, .18 * i);
        oval(202 + i * 17, 77, 18, 43, 0xffabed52, 0xff37974c, i * .76);
      }
    }
    if (!bear) {
      oval(200, 267, 106, 87, light, dark);
      oval(200, 283, 78, 61, cream, 0xffffe7a1);
      if (react == 'fly') {
        c.save();
        c.translate(116, 249);
        c.rotate(-1.58 + .8 * sin(t * 6));
        oval(0, -37, 30, 59, light, dark);
        c.restore();
      } else {
        oval(95, 266, 31, 56, light, dark, .55);
      }
      c.save();
      c.translate(284, 249);
      c.rotate(switch (react) {
        'fly' => 1.58 - .8 * sin(t * 6),
        'wave' => .78 + .66 * sin(t * 5),
        'sleep' => 2.7,
        _ => .93 + .38 * sin(t * 3),
      });
      oval(0, -37, 30, 59, light, dark);
      c.restore();
    }
    oval(
      200,
      bear ? 216 : 166,
      bear ? 174 : 124,
      bear ? 149 : 103,
      light,
      dark,
    );
    if (!bear) {
      oval(200, 252, 91, 19, 0xff60e4c4, 0xff008980);
      oval(259, 272, 17, 34, 0xff60e4c4, 0xff008980, -.75);
    }
    for (final i in [-1.0, 1.0]) {
      final x = 200 + i * (bear ? 77 : 51), y = bear ? 174.0 : 161.0;
      oval(200 + i * (bear ? 115 : 79), y + 36, 24, 14, 0xffff9081, 0x22ff7867);
      if (react == 'eye' || react == 'sleep' || clock.value > .955) {
        c.drawArc(
          Rect.fromCenter(center: Offset(x, y + 6), width: 32, height: 22),
          pi,
          pi,
          false,
          Paint()
            ..color = const Color(ink)
            ..strokeWidth = 8
            ..strokeCap = StrokeCap.round
            ..style = PaintingStyle.stroke,
        );
      } else {
        oval(x, y, 17, 22, 0xff704232, 0xff271823);
        oval(x - 5, y - 8, 6, 6, 0xffffffff);
        oval(x + 6, y + 6, 3, 3, 0xffffedb4);
      }
    }
    if (bear) {
      oval(200, 264, 88, 69, cream, 0xffffdaab);
      if (react == 'eat') {
        oval(200, 289, 39, 23 + 5 * sin(4 * t), 0xff492130, 0xff702733);
        oval(200, 301, 22, 8, 0xffff9b87, 0xffe86176);
      } else {
        for (final i in [-1, 1]) {
          c.drawArc(
            Rect.fromLTWH(200 + i * 19 - 19, 245, 38, 38),
            0,
            pi,
            false,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 6
              ..strokeCap = StrokeCap.round
              ..color = const Color(ink),
          );
        }
      }
      final k = react == 'nose' ? 1.24 + .08 * sin(10 * t) : 1.0;
      oval(200, 236, 36 * k, 25 * k, 0xff85503f, ink);
      oval(190, 227, 10, 5, 0x99ffffff);
    } else {
      oval(200, 204, 25, 16, 0xffeb6c29, 0xffad3e18);
      oval(200, 192, 32, 16, 0xffffc032, 0xffff8121);
      oval(193, 186, 10, 3, 0xffffe38a);
    }
  }
}
