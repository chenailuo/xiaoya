import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/picture_book.dart';
import 'studio.dart';
import 'workshop.dart';

/// Three stable tap areas. The motion stays inside each area so the child
/// never has to chase a moving target.
class Outdoors extends StatelessWidget {
  const Outdoors(this.frame, {super.key});
  final StageFrame frame;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, b) {
      final f = frame;
      final w = b.maxWidth, h = b.maxHeight;
      final tall = w < h;
      final counting = f.scene == 'count';
      final side = min(w * (tall ? .445 : .302), h * (tall ? .428 : .714));
      final spacing = min(side * 1.12, w * .32);
      Widget choice(int i) {
        final name = f.current.choices[i];
        final selected = f.selection == name;
        final yes = selected && f.correct;
        final focus = f.assist && f.target == name && !f.busy;
        final phase = f.time + i * 2 * pi / 3;
        final center = tall
            ? Offset(
                w *
                    (i == 2
                        ? .50
                        : i == 1
                        ? .746
                        : .254),
                h * (i == 2 ? .68 : .27),
              )
            : Offset(w * .5 + spacing * (i - 1), h * (i == 1 ? .4 : .54));
        return at(
          center.translate(
            selected ? f.shake : 0,
            counting ? 0 : sin(phase) * side * .064,
          ),
          side,
          Semantics(
            button: true,
            label: name,
            child: GestureDetector(
              key: ValueKey('choice-$name'),
              behavior: HitTestBehavior.opaque,
              onTap: () => f.pick(name),
              child: Transform.scale(
                scale: focus ? 1 + .042 * sin(phase * 3) : 1,
                child: Stack(
                  fit: StackFit.expand,
                  clipBehavior: Clip.none,
                  children: [
                    if (counting)
                      _Nest(
                        numerals.indexOf(name) + 1,
                        time: phase,
                        bounce: yes ? f.phase : 0,
                        light: focus || yes,
                      )
                    else
                      CustomPaint(
                        painter: _Balloon(
                          Color(swatches[name]!),
                          phase,
                          yes ? f.phase : 0,
                          focus,
                        ),
                      ),
                    if (yes)
                      Align(
                        alignment: counting
                            ? const Alignment(.75, -.88)
                            : Alignment.center,
                        child: Transform.scale(
                          scale: Curves.easeOutBack.transform(
                            (f.phase * 2).clamp(0, 1),
                          ),
                          child: Icon(
                            Icons.check_circle_rounded,
                            size: side * .29,
                            color: const Color(0xff21b479),
                            shadows: const [
                              Shadow(color: Colors.white, blurRadius: 12),
                            ],
                          ),
                        ),
                      ),
                    Align(
                      alignment: const Alignment(.74, .65),
                      child: f.hint(name, size: side * .25),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }

      return Stack(
        clipBehavior: Clip.none,
        children: [for (int i = 0; i < 3; i++) choice(i)],
      );
    },
  );
}

class _Nest extends StatelessWidget {
  const _Nest(
    this.count, {
    required this.time,
    required this.bounce,
    required this.light,
  });
  final int count;
  final double time, bounce;
  final bool light;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, b) {
      final u = b.maxWidth;
      final cols = count <= 4
          ? 2
          : count <= 9
          ? 3
          : 4;
      final rows = (count / cols).ceil();
      final side =
          u *
          (count == 1
              ? .56
              : count == 2
              ? .42
              : .83 / max(cols, rows));
      Widget chick(int i) {
        final row = i ~/ cols;
        final n = min(cols, count - row * cols);
        final x = u * .5 + (i % cols - (n - 1) * .5) * side;
        final hop = max(0.0, sin((bounce * 1.8 - i * .056) * pi));
        final y =
            u * .49 +
            (row - (rows - 1) * .5) * side +
            sin(time * 2 + i) * side * .036 -
            (bounce > 0 ? hop * side * .26 : 0);
        return at(
          Offset(x, y),
          side,
          Transform.rotate(
            angle: sin(time + i) * .055,
            child: const Piece('chick'),
          ),
        );
      }

      return Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: Container(
              decoration: glow(light).copyWith(
                shape: BoxShape.rectangle,
                borderRadius: BorderRadius.circular(u * .23),
                color: light
                    ? const Color(0xfffff3cd)
                    : const Color(0xfff7ffe7),
              ),
            ),
          ),
          for (int i = 0; i < count; i++) chick(i),
        ],
      );
    },
  );
}

class _Balloon extends CustomPainter {
  _Balloon(this.color, this.time, this.pop, this.focus);
  final Color color;
  final double time, pop;
  final bool focus;
  @override
  void paint(Canvas c, Size size) {
    final u = size.width;
    c.translate(u * .5, u * .458);
    c.scale(u);
    if (pop > .12) {
      for (int i = 0; i < 15; i++) {
        final a = 2 * pi * i / 15;
        final d = (.24 + .38 * pop) * (i.isOdd ? 1 : .85);
        c.drawCircle(
          Offset(cos(a) * d, sin(a) * d + pop * pop * .3),
          .041 * (1 - pop),
          Paint()..color = i % 4 == 0 ? Colors.white : color,
        );
      }
      return;
    }
    final string = Path()
      ..moveTo(0, .43)
      ..cubicTo(
        .16 * sin(time),
        .56,
        -.17 * cos(time),
        .73,
        .09 * cos(time),
        .84,
      );
    c.drawPath(
      string,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = .009
        ..color = const Color(0xff7e6356),
    );
    c.scale(1 + pop);
    c.drawPath(
      Path()
        ..moveTo(0, .37)
        ..lineTo(.06, .46)
        ..lineTo(-.06, .46)
        ..close(),
      Paint()..color = color,
    );
    final oval = Rect.fromCenter(center: Offset.zero, width: .71, height: .818);
    if (focus) c.drawOval(oval.inflate(.022), Paint()..color = Colors.white);
    c.drawOval(
      oval,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-.32, -.4),
          radius: .85,
          colors: [
            Color.lerp(color, Colors.white, .13)!,
            color,
            Color.lerp(color, Colors.black, .22)!,
          ],
          stops: const [0, .57, 1],
        ).createShader(oval),
    );
    c.drawOval(
      oval,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = .009
        ..color = const Color(0x39314b5b),
    );
    c.rotate(.58);
    c.drawOval(
      Rect.fromCenter(
        center: const Offset(-.30, -.046),
        width: .058,
        height: .168,
      ),
      Paint()..color = const Color(0xc6ffffff),
    );
    c.drawCircle(
      const Offset(-.284, .085),
      .026,
      Paint()..color = const Color(0x99ffffff),
    );
  }

  @override
  bool shouldRepaint(_Balloon old) =>
      time != old.time ||
      pop != old.pop ||
      color != old.color ||
      focus != old.focus;
}
