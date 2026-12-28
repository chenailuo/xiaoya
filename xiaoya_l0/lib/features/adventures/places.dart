import 'dart:math';

import 'package:flutter/material.dart';

import 'studio.dart';
import 'workshop.dart';

/// The red ball is the subject of every instruction. Keep all three landing
/// areas fixed, with independent hit boxes even after an incorrect attempt.
class Places extends StatelessWidget {
  const Places(this.frame, {super.key});
  final StageFrame frame;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, b) {
      final f = frame;
      final w = b.maxWidth, h = b.maxHeight;
      final u = min(w * .955, h * 1.23);
      final origin = Offset(w * .5, (h - .21 * u) * .53);
      final size = u * .16;
      final start = Offset(w * .5, h - size * .67);
      final table = origin.translate(-u * .192, 0);
      final box = origin.translate(.262 * u, .12 * u);
      final zones = {
        'on': table.translate(0, -u * .139),
        'under': table.translate(0, .126 * u),
        'in': box.translate(0, -.08 * u),
      };
      final goal = zones[f.selection] ?? start;
      final t = f.busy ? (f.correct ? f.travel : sin(pi * f.phase)) : 0.0;
      final end = Offset.lerp(
        f.drop ?? start,
        goal,
        t,
      )!.translate(f.shake, -sin(pi * t) * size * .4);
      final ball = at(
        end,
        size,
        Transform.rotate(angle: t * 3.14, child: const Piece('ball')),
      );
      return Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fromRect(
            rect: Rect.fromCenter(
              center: table,
              width: u * .534,
              height: u * .45,
            ),
            child: CustomPaint(painter: _Table()),
          ),
          at(box, u * .388, const Piece('box_back')),
          if (f.busy && f.selection == 'in' && t > .84) ball,
          at(box, u * .388, const Piece('box_front')),
          for (final entry in zones.entries)
            at(
              entry.value,
              size * 1.41,
              DragTarget<String>(
                key: ValueKey('zone-${entry.key}'),
                onAcceptWithDetails: (d) => f.pick(entry.key, drop: d.offset),
                builder: (_, hovering, _) {
                  final focus =
                      hovering.isNotEmpty ||
                      (f.assist && entry.key == f.target && !f.busy);
                  return Semantics(
                    button: true,
                    label: entry.key,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => f.pick(entry.key),
                      child: Stack(
                        children: [
                          if (f.selection != entry.key)
                            Center(
                              child: Transform.scale(
                                scale: focus ? 1 + .06 * sin(f.time * 3) : 1,
                                child: SizedBox.square(
                                  dimension: size,
                                  child: CustomPaint(painter: _Ring(focus)),
                                ),
                              ),
                            ),
                          Align(
                            alignment: const Alignment(.9, .98),
                            child: f.hint(entry.key, size: size * .56),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          if (f.busy && !(f.selection == 'in' && t > .84))
            IgnorePointer(
              child: Stack(fit: StackFit.expand, children: [ball]),
            ),
          if (!f.busy)
            at(
              start,
              size * 1.19,
              Movable(
                word: 'ball',
                size: size,
                child: DecoratedBox(
                  decoration: glow(false),
                  child: Padding(
                    padding: EdgeInsets.all(size * .084),
                    child: const Piece('ball'),
                  ),
                ),
              ),
            ),
        ],
      );
    },
  );
}

class _Table extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    void bar(double x, double y, double width, double height, Color color) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * x, h * y, w * width, h * height),
          Radius.circular(h * .038),
        ),
        Paint()..color = color,
      );
    }

    for (final x in [.067, .829]) {
      bar(x, .43, .104, .57, const Color(0xff9c472b));
      bar(x + .008, .5, .073, .467, const Color(0xffdd7840));
    }
    bar(.106, .423, .789, .116, const Color(0xffba5024));
    bar(0, .36, 1, .14, const Color(0xffbb562e));
    bar(0, .35, 1, .103, const Color(0xffffaf48));
    bar(.03, .357, .94, .021, const Color(0xffffdf88));
  }

  @override
  bool shouldRepaint(_Table old) => false;
}

class _Ring extends CustomPainter {
  _Ring(this.focus);
  final bool focus;
  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero), r = size.width * .47;
    canvas.drawCircle(
      center,
      r,
      Paint()
        ..color = focus ? const Color(0x99ffe659) : const Color(0x8cffffff),
    );
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * .04
      ..strokeCap = StrokeCap.round
      ..color = focus ? const Color(0xffed7d00) : const Color(0xff4a81af);
    for (int i = 0; i < 12; i++) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: r),
        i * pi / 6,
        .28,
        false,
        p,
      );
    }
  }

  @override
  bool shouldRepaint(_Ring old) => focus != old.focus;
}
