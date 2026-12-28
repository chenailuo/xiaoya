import 'dart:math';

import 'package:flutter/material.dart';

import 'studio.dart';

/// A child can release anywhere in the scene or simply tap a toy.
class Movable extends StatelessWidget {
  const Movable({
    super.key,
    required this.word,
    required this.size,
    required this.child,
    this.tap,
    this.enabled = true,
  });
  final String word;
  final double size;
  final Widget child;
  final VoidCallback? tap;
  final bool enabled;
  @override
  Widget build(BuildContext context) => Semantics(
    label: word,
    button: true,
    child: Draggable<String>(
      data: word,
      dragAnchorStrategy: pointerDragAnchorStrategy,
      maxSimultaneousDrags: enabled ? 1 : 0,
      feedback: Transform.translate(
        offset: Offset(-size / 2, -size * .67),
        child: Piece(word, size: size),
      ),
      childWhenDragging: Opacity(opacity: .18, child: child),
      child: GestureDetector(
        key: ValueKey('choice-$word'),
        behavior: HitTestBehavior.opaque,
        onTap: enabled ? tap : null,
        child: child,
      ),
    ),
  );
}

Widget at(Offset center, double side, Widget child) => Positioned.fromRect(
  rect: Rect.fromCenter(center: center, width: side, height: side),
  child: child,
);

BoxDecoration glow(bool light, {Color color = const Color(0xffffcf4f)}) =>
    BoxDecoration(
      shape: BoxShape.circle,
      color: light
          ? const Color(0xfffff3b4)
          : Colors.white.withValues(alpha: .83),
      border: Border.all(color: light ? color : Colors.white, width: 4),
      boxShadow: [
        BoxShadow(
          color: light ? color.withValues(alpha: .7) : const Color(0x30244252),
          blurRadius: light ? 21 : 10,
          offset: const Offset(0, 6),
        ),
      ],
    );

class Workshop extends StatelessWidget {
  const Workshop(this.frame, {super.key});
  final StageFrame frame;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, b) {
      final f = frame;
      final w = b.maxWidth, h = b.maxHeight;
      final side = min(186.0, min(w * .28, h * .295));
      final upper = h - side * 1.16;
      final mid = Offset(w * .5, upper * .52);
      final spacing = min(w * .317, side * 1.56);
      final pieces = <Widget>[], front = <Widget>[];
      final goals = <Offset>[], sizes = <double>[];
      final words = f.steps.map((s) => s.target).toList();
      final done = f.round + (f.placed ? 1 : 0);
      final celebrating = f.placed && f.last;
      final bounce = celebrating ? sin((f.phase - .73) / .27 * pi) : 0;
      void goal(Offset center, double size) {
        goals.add(center);
        sizes.add(size);
      }

      void shadow(Offset point, double width) => pieces.add(
        Positioned.fromRect(
          rect: Rect.fromCenter(
            center: point,
            width: width,
            height: width * .115,
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: const Color(0x24243832),
              borderRadius: BorderRadius.circular(width),
            ),
          ),
        ),
      );
      switch (f.scene) {
        case 'train':
          final unit = min(w * .234, upper * .53);
          final y = upper * .685;
          final x =
              mid.dx -
              1.5 * unit -
              (celebrating
                  ? Curves.easeInQuad.transform(f.finale) *
                        (w * .52 + unit * 2.2)
                  : 0);
          pieces.add(
            Positioned(
              top: y + unit * .35,
              bottom: -h * .2,
              left: 0,
              right: 0,
              child: const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xfff4cc8f), Color(0xffffe7b1)],
                  ),
                ),
              ),
            ),
          );
          for (int i = 0; i < 17; i++) {
            pieces.add(
              Positioned(
                top: y + unit * .33,
                left: w * i / 17,
                width: w / 32,
                height: unit * .073,
                child: const ColoredBox(color: Color(0xffad6231)),
              ),
            );
          }
          pieces.add(
            Positioned(
              top: y + unit * .31,
              left: 0,
              right: 0,
              height: unit * .042,
              child: const ColoredBox(color: Color(0xff985843)),
            ),
          );
          for (int i = 0; i < 4; i++) {
            final t = (f.time / pi + i / 4) % 1;
            pieces.add(
              at(
                Offset(
                  x - unit * .27 + unit * t * .6,
                  y - unit * (.65 + t * .55),
                ),
                unit * (.12 + t * .17),
                Opacity(
                  opacity: 1 - t,
                  child: const DecoratedBox(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            );
          }
          pieces.add(
            at(Offset(x, y - .096 * unit), unit, const Piece('engine')),
          );
          for (int i = 0; i < 3; i++) {
            final car = Offset(x + (i + 1) * unit, y);
            goal(
              car.translate(0, unit * (-.39 + .023 * sin(f.time * 3 + i))),
              unit * .76,
            );
            if (i == f.round && !f.placed) {
              pieces.add(
                at(
                  car.translate(0, -unit * .48),
                  unit * .53,
                  Icon(
                    Icons.arrow_downward_rounded,
                    size: unit * (.36 + .05 * sin(f.time * 3)),
                    color: Colors.white,
                    shadows: const [
                      Shadow(blurRadius: 8, color: Color(0xaa283c75)),
                    ],
                  ),
                ),
              );
            }
            front.add(at(car, unit, Piece('wagon_$i')));
          }
        case 'dress':
          final u = min(w * 1.06, upper * .87);
          final origin = mid.translate(0, .036 * u - bounce * 10);
          for (int i = 0; i < 22; i++) {
            final t = (i * .618 + f.time / (2 * pi)) % 1;
            pieces.add(
              at(
                Offset((i * .387 % 1) * w + 7 * sin(f.time + i), t * upper),
                6.0 + i % 9,
                const DecoratedBox(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            );
          }
          shadow(mid.translate(0, u * .46), u * .62);
          pieces.add(
            at(origin, u, Piece(celebrating ? 'happy_bear' : 'snow_bear')),
          );
          goal(origin.translate(0, -u * .412), .60 * u);
          goal(origin.translate(0, u * .263), .536 * u);
          goal(origin.translate(0, u * .382), .50 * u);
        case 'shapes':
          final u = min(upper * .56, w * .68);
          final center = mid.translate(0, u * .143 - bounce * 8);
          shadow(mid.translate(0, u * .59), u * 1.2);
          goal(center, u);
          goal(center.translate(0, -u * .636), 1.28 * u);
          goal(center, u * .50);
          for (int i = 0; i < 2; i++) {
            if (i >= done) {
              pieces.add(
                at(
                  goals[i],
                  sizes[i],
                  Opacity(
                    opacity: .43,
                    child: ColorFiltered(
                      colorFilter: const ColorFilter.mode(
                        Colors.white,
                        BlendMode.srcIn,
                      ),
                      child: Piece(words[i]),
                    ),
                  ),
                ),
              );
            }
          }
        case 'lunch':
          final u = min(upper, w * .95);
          final plate = mid.translate(0, u * .23);
          pieces.add(
            Positioned(
              top: plate.dy - u * .055,
              left: 0,
              right: 0,
              bottom: -10,
              child: const ColoredBox(color: Color(0xffeeb16c)),
            ),
          );
          pieces.add(
            at(
              plate.translate(-.295 * u, -.38 * u - bounce * 9),
              u * .397,
              const Piece('chick'),
            ),
          );
          pieces.add(
            Positioned.fromRect(
              rect: Rect.fromCenter(
                center: plate,
                width: u * .91,
                height: u * .295,
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xffc6f7ff),
                  border: Border.all(
                    width: u * .024,
                    color: const Color(0xff5fb5ca),
                  ),
                  borderRadius: BorderRadius.all(
                    Radius.elliptical(u * .455, u * .147),
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x5544300d),
                      blurRadius: 8,
                      offset: Offset(0, 7),
                    ),
                  ],
                ),
              ),
            ),
          );
          for (int i = 0; i < 3; i++) {
            goal(plate.translate(0, -u * (.031 + i * .106)), u * .585);
          }
          if (celebrating) {
            final t = Curves.easeIn.transform(
              ((f.phase - .73) / .27).clamp(0, 1),
            );
            front.add(
              at(
                plate.translate(0, -u * (.36 + (1 - t) * .28)),
                u * .585,
                Opacity(opacity: t, child: const Piece('bread')),
              ),
            );
          }
        case 'tidy':
          final u = min(w * .65, upper * .94);
          final box = mid.translate(w * .068, u * .16);
          shadow(box.translate(0, u * .24), u * 1.04);
          pieces.add(at(box, u, const Piece('box_back')));
          pieces.add(
            at(
              box.translate(
                -u * .56,
                -u * .14 + sin(f.time * 2) * 4 - bounce * 26,
              ),
              u * .42,
              const Piece('chick'),
            ),
          );
          for (int i = 0; i < 3; i++) {
            goal(
              box.translate((i - 1) * u * .278, -u * (i == 1 ? .225 : .19)),
              u * .32,
            );
          }
          front.add(at(box, u, const Piece('box_front')));
      }
      for (int i = 0; i < done; i++) {
        pieces.add(at(goals[i], sizes[i], Piece(words[i])));
      }
      if (f.scene == 'shapes' && done == 2) {
        pieces.add(
          at(
            goals[2],
            sizes[2],
            const Opacity(
              opacity: .4,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
        );
      }
      Offset source(int i) =>
          Offset(mid.dx + (i - 1) * spacing, h - side * .58);
      if (f.correct && !f.placed) {
        final start = f.drop ?? source(f.current.choices.indexOf(f.target));
        final t = f.travel;
        final point = Offset.lerp(
          start,
          goals[f.round],
          t,
        )!.translate(0, -sin(pi * t) * side * .46);
        final child = at(
          point,
          side * .81 * (1 - t) + sizes[f.round] * t,
          Transform.rotate(
            angle: .18 * sin(t * 2 * pi),
            child: Piece(f.target),
          ),
        );
        (t > .85 ? pieces : front).add(child);
      }
      return Stack(
        clipBehavior: Clip.none,
        children: [
          ...pieces,
          ...front,
          if (f.placed && f.scene != 'train')
            for (int j = 0; j < 7; j++)
              at(
                goals[f.round] +
                    Offset.fromDirection(
                      j * 2 * pi / 7 + f.time * .21,
                      sizes[f.round] * (.38 + .36 * (f.phase - .73) / .27),
                    ),
                side * .256,
                IgnorePointer(
                  child: Opacity(
                    opacity: sin(pi * ((f.phase - .73) / .27).clamp(0, 1)),
                    child: Icon(
                      Icons.star_rounded,
                      size: side * .254,
                      color: const Color(0xffffc32a),
                      shadows: const [
                        Shadow(color: Colors.white, blurRadius: 11),
                      ],
                    ),
                  ),
                ),
              ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: upper + side * .12,
            child: DragTarget<String>(
              key: const ValueKey('drop-zone'),
              onAcceptWithDetails: (d) => f.pick(d.data, drop: d.offset),
              builder: (_, hovering, _) => Stack(
                children: [
                  if (hovering.isNotEmpty && !f.busy)
                    at(
                      goals[f.round],
                      side * .65,
                      const Icon(
                        Icons.add_circle_rounded,
                        color: Colors.white,
                        size: 55,
                        shadows: [Shadow(color: Colors.green, blurRadius: 16)],
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (f.assist && !f.busy)
            Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(
                  painter: _Trail(
                    source(f.current.choices.indexOf(f.target))
                        .translate(0, -side * .54),
                    goals[f.round],
                    f.time,
                  ),
                ),
              ),
            ),
          if (f.finale == 0)
            for (final (i, word) in f.current.choices.indexed)
              at(
                source(i).translate(f.selection == word ? f.shake : 0, 0),
                side,
                Movable(
                  word: word,
                  size: side,
                  enabled: !f.busy,
                  tap: () => f.pick(word),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 210),
                        decoration: glow(
                          f.assist && word == f.target && !f.busy,
                        ),
                        child: Padding(
                          padding: EdgeInsets.all(side * .099),
                          child: f.correct && word == f.target
                              ? const Icon(
                                  Icons.check_rounded,
                                  size: 50,
                                  color: Color(0xff23af89),
                                )
                              : Piece(word),
                        ),
                      ),
                      Align(
                        alignment: const Alignment(.96, .95),
                        child: f.hint(word, size: side * .35),
                      ),
                    ],
                  ),
                ),
              ),
        ],
      );
    },
  );
}

class _Trail extends CustomPainter {
  const _Trail(this.start, this.end, this.t);
  final Offset start, end;
  final double t;
  @override
  void paint(Canvas canvas, Size size) {
    for (int i = 0; i < 9; i++) {
      final progress = (i / 9 + t / pi * 2) % 1;
      final point = Offset.lerp(
        start,
        end,
        progress,
      )!.translate(0, -sin(progress * pi) * 27);
      final k = sin(progress * pi);
      canvas.drawCircle(point, 6 * k, Paint()..color = Colors.white);
      canvas.drawCircle(
        point,
        3.7 * k,
        Paint()..color = const Color(0xffffbe24),
      );
    }
  }

  @override
  bool shouldRepaint(_Trail old) =>
      t != old.t || end != old.end || start != old.start;
}
