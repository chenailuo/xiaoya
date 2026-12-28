import 'dart:math';

import 'package:flutter/material.dart';

import 'studio.dart';
import 'workshop.dart';

class Everyday extends StatelessWidget {
  const Everyday(this.f, {super.key});
  final StageFrame f;

  Widget hotspot(
    String word,
    Offset center,
    double size,
    Widget child, {
    bool plate = false,
    bool movable = false,
  }) {
    final selected = f.selection == word;
    final light = f.assist && !f.busy && word == f.target;
    final content = Stack(
      clipBehavior: Clip.none,
      fit: StackFit.expand,
      children: [
        if (plate || light) DecoratedBox(decoration: glow(light)),
        Padding(padding: EdgeInsets.all(plate ? size * .1 : 0), child: child),
        if (f.correct && selected)
          Align(
            alignment: const Alignment(.93, -.88),
            child: Icon(
              Icons.check_circle_rounded,
              color: const Color(0xff14b87e),
              size: size * .29,
              shadows: const [Shadow(blurRadius: 8, color: Colors.white)],
            ),
          ),
        Align(
          alignment: const Alignment(.88, .89),
          child: f.hint(word, size: size * .38),
        ),
      ],
    );
    return at(
      center.translate(selected ? f.shake : 0, 0),
      size,
      movable
          ? Movable(
              word: word,
              size: size,
              enabled: !f.busy,
              tap: () => f.pick(word),
              child: content,
            )
          : Semantics(
              button: true,
              label: word,
              child: GestureDetector(
                key: ValueKey('choice-$word'),
                behavior: HitTestBehavior.opaque,
                onTap: () => f.pick(word),
                child: content,
              ),
            ),
    );
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, b) {
      final w = b.maxWidth, h = b.maxHeight;
      return switch (f.scene) {
        'grow' => grow(w, h),
        'night' => bedtime(w, h),
        'weather' => weather(w, h),
        _ => friends(w, h),
      };
    },
  );

  Widget friends(double w, double h) {
    final tall = w < h;
    final u = min(tall ? w * .448 : w * .304, tall ? h * .392 : h * .648);
    final pets = f.scene == 'pets';
    Widget buddy(int index, String word) {
      final hit = f.correct && word == f.target;
      final x = tall
          ? w *
                (index == 2
                    ? .50
                    : index == 1
                    ? .737
                    : .263)
          : w * .5 + (index - 1) * u * 1.056;
      final y = tall
          ? h * (index == 2 ? .69 : .287)
          : h * (index == 1 ? .426 : .562);
      final phase = f.time * 2 + index * 2.1;
      final lift = hit ? sin(pi * f.phase) * u * .20 : 0;
      final dy = pets
          ? (sin(phase) * .091 + .007) * u - lift
          : sin(phase) * .044 * u - lift * .51;
      final scale = hit ? 1 + .18 * sin(pi * f.phase) : 1.0;
      final art = word == 'rabbit' ? 'bunny' : word;
      return hotspot(
        word,
        Offset(x, y),
        u,
        Stack(
          clipBehavior: Clip.none,
          fit: StackFit.expand,
          children: [
            if (!pets)
              Align(
                alignment: Alignment.bottomCenter,
                child: Container(
                  width: u * .62,
                  height: u * .065,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(u),
                    color: const Color(0x26905e37),
                  ),
                ),
              ),
            Transform.translate(
              offset: Offset(0, dy),
              child: Transform.rotate(
                angle: sin(phase) * .076,
                child: Transform.scale(
                  scale: scale * (pets ? .82 : .934),
                  child: Piece(art),
                ),
              ),
            ),
            if (pets) ...[
              for (int j = 0; j < 5; j++)
                Positioned(
                  left: u * (j * .17 + .009),
                  bottom: u * (j.isEven ? 0 : .036),
                  width: u * .305,
                  height: u * (j.isOdd ? .253 : .28),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          j.isEven
                              ? const Color(0xffb4de56)
                              : const Color(0xff8acc51),
                          const Color(0xff4d9f50),
                        ],
                      ),
                    ),
                  ),
                ),
              for (int j = 0; j < 3; j++)
                at(
                  Offset(u * (.21 + .293 * j), u * (.86 + sin(j * 3.7) * .04)),
                  u * .132,
                  const Piece('flower'),
                ),
            ],
            if (!pets && hit)
              for (int j = 0; j < 5; j++)
                at(
                  Offset(
                    u * (.16 + j * .17),
                    u * (.16 - .25 * f.phase + .064 * sin(j + phase)),
                  ),
                  u * .122,
                  Opacity(
                    opacity: sin(pi * f.phase).clamp(0, 1),
                    child: Icon(
                      word == 'sad'
                          ? Icons.favorite_rounded
                          : word == 'happy'
                          ? Icons.star_rounded
                          : Icons.bedtime_rounded,
                      color: word == 'sad' ? Colors.pinkAccent : Colors.amber,
                      size: u * .121,
                    ),
                  ),
                ),
          ],
        ),
      );
    }

    return Stack(
      clipBehavior: Clip.none,
      children: [for (final (i, w) in f.current.choices.indexed) buddy(i, w)],
    );
  }

  Widget weather(double w, double h) {
    final side = min(w * .29, min(h * .31, 205.0));
    final room = h - side * 1.2;
    final u = min(w * .64, room * .91);
    final center = Offset(w * .5, room * .56);
    final sky = f.correct
        ? f.target
        : f.round == 0
        ? null
        : f.steps[f.round - 1].target;
    final tint = switch (sky) {
      'snow' => const Color(0x91daebff),
      'rain' => const Color(0x58405d91),
      _ => Colors.transparent,
    };
    Widget symbol(String word) => word == 'sun'
        ? const Piece('sun')
        : Stack(
            fit: StackFit.expand,
            children: [
              const Align(
                alignment: Alignment(0, -.85),
                child: FractionallySizedBox(
                  heightFactor: .66,
                  widthFactor: 1,
                  child: Piece('cloud'),
                ),
              ),
              for (int j = 0; j < 3; j++)
                Align(
                  alignment: Alignment(
                    (j - 1) * .55,
                    .64 + .11 * sin(4 * f.time + j),
                  ),
                  child: Icon(
                    word == 'rain'
                        ? Icons.water_drop_rounded
                        : Icons.ac_unit_rounded,
                    size: side * .16,
                    color: word == 'rain'
                        ? const Color(0xff208fea)
                        : const Color(0xff479abb),
                  ),
                ),
            ],
          );
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 570),
            color: tint,
          ),
        ),
        if (sky == 'sun')
          at(
            Offset(w * .77, room * .18),
            u * .40,
            Transform.rotate(
              angle: .08 * sin(f.time),
              child: const Piece('sun'),
            ),
          ),
        if (sky == 'rain' || sky == 'snow')
          for (int i = 0; i < 4; i++)
            at(
              Offset((i + .5) * w / 4 + sin(f.time + i) * u * .04, .067 * room),
              min(w * .41, u * .46),
              const Piece('cloud'),
            ),
        at(center, u, Piece(sky == 'snow' ? 'dressed' : 'snow_bear')),
        if (sky == 'rain')
          at(center.translate(0, -.381 * u), u * .432, const Piece('hat')),
        if (sky == 'rain' || sky == 'snow')
          for (int j = 0; j < 39; j++)
            at(
              Offset(
                w * (j * .618 % 1) + sin(f.time + j) * 12,
                room *
                    ((j * .391 + f.time / (pi * 2) * (sky == 'rain' ? 5 : 2)) %
                        1),
              ),
              u * (.018 + .017 * (j % 3)),
              sky == 'rain'
                  ? Transform.rotate(
                      angle: .12,
                      child: FractionallySizedBox(
                        widthFactor: .245,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: const Color(0xaf6dd6ff),
                            borderRadius: BorderRadius.circular(24),
                          ),
                        ),
                      ),
                    )
                  : Icon(
                      Icons.ac_unit_rounded,
                      color: Colors.white,
                      size: u * .037,
                    ),
            ),
        for (final (i, word) in f.current.choices.indexed)
          hotspot(
            word,
            Offset(
              w * .5 + (i - 1) * min(w * .32, side * 1.46),
              h - side * .575,
            ),
            side,
            symbol(word),
            plate: true,
          ),
      ],
    );
  }

  Widget grow(double w, double h) {
    final side = min(180.0, min(w * .286, h * .29));
    final room = h - side * 1.17;
    final u = min(w * .93, room * .976);
    final pot = Offset(w * .5, room * .55 + u * .233);
    final seed = pot.translate(0, -.119 * u);
    final can = pot.translate(.272 * u, -.432 * u);
    final planted = f.round > 0 || f.placed;
    final watered = f.round > 1 || f.placed && f.round == 1;
    final watering = f.correct && f.round == 1;
    final growth = f.round > 1
        ? 1.0
        : watering
        ? Curves.easeOut.transform(((f.phase - .57) / .43).clamp(0, 1))
        : 0.0;
    final flower = pot.translate(sin(f.time * 2) * u * .018, -.597 * u);
    final positions = [
      for (int i = 0; i < 3; i++)
        Offset(w * .5 + (i - 1) * min(w * .32, side * 1.5), h - side * .594),
    ];
    String art(String word) => word == 'water' ? 'can' : word;
    final origin = f.drop ?? positions[f.current.choices.indexOf(f.target)];
    final travel = watering
        ? Curves.easeInOutCubic.transform((f.phase * 2).clamp(0, 1))
        : f.travel;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        at(pot, u * .527, const Piece('pot')),
        if (planted && !watered) at(seed, u * .095, const Piece('seed')),
        if (growth > 0)
          Positioned.fill(
            child: CustomPaint(painter: _Stem(seed, flower, u, growth)),
          ),
        if (f.correct && f.round < 2)
          at(
            Offset.lerp(
              origin,
              watering ? can : seed,
              travel,
            )!.translate(0, -sin(travel * pi) * side * .36),
            watering
                ? side * .84 * (1 - travel) + u * .326 * travel
                : side * .74 * (1 - travel) + u * .101 * travel,
            Transform.rotate(
              angle: watering
                  ? -min(1.0, 4.0 * (f.phase - .3).clamp(0, 1))
                  : .33,
              child: Piece(art(f.target)),
            ),
          ),
        if (watering && travel >= .97)
          for (int i = 0; i < 9; i++)
            at(
              Offset.lerp(
                can.translate(-.15 * u, .05 * u),
                seed,
                (i / 9 + f.phase * 3) % 1,
              )!.translate(7 * sin(i * 1.5), 0),
              u * .045,
              Icon(
                Icons.water_drop_rounded,
                color: const Color(0xff23adfe),
                size: u * .042,
              ),
            ),
        if (f.round < 2) ...[
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: room,
            child: DragTarget<String>(
              key: const ValueKey('drop-zone'),
              onAcceptWithDetails: (d) => f.pick(d.data, drop: d.offset),
              builder: (_, hover, _) => hover.isEmpty
                  ? const SizedBox.expand()
                  : Icon(
                      Icons.arrow_downward_rounded,
                      size: side * .44,
                      color: Colors.white,
                    ),
            ),
          ),
          for (final (i, word) in f.current.choices.indexed)
            hotspot(
              word,
              positions[i],
              side,
              Opacity(
                opacity: f.correct && word == f.target ? .15 : 1,
                child: Piece(art(word)),
              ),
              plate: true,
              movable: true,
            ),
        ] else ...[
          hotspot(
            'flower',
            flower,
            u * .371,
            Transform.scale(
              scale:
                  1 +
                  .08 * sin(f.time * 4) +
                  (f.correct ? .29 * sin(f.phase * pi) : 0),
              child: Transform.rotate(
                angle: sin(f.time * 2) * .128,
                child: const Piece('flower'),
              ),
            ),
          ),
          at(
            Offset(w * .25, h - side * .6),
            side,
            Transform.translate(
              offset: Offset(0, f.correct ? -18 * sin(f.phase * pi) : 0),
              child: const Piece('chick'),
            ),
          ),
          if (f.correct)
            for (int i = 0; i < 8; i++)
              at(
                flower +
                    Offset.fromDirection(i * pi / 4, u * (.18 + .21 * f.phase)),
                side * .35,
                Icon(Icons.star_rounded, color: Colors.amber, size: side * .3),
              ),
        ],
      ],
    );
  }

  Widget bedtime(double w, double h) {
    final u = min(w * .96, h * 1.25);
    final center = Offset(w * .5, h * .49);
    final open = f.round >= 1 || f.correct;
    final dark = f.round >= 2 || f.round == 1 && f.correct && f.phase > .38;
    final asleep = f.round == 2 && f.correct;
    final moon = center.translate(u * .265, -.255 * u);
    final lamp = center.translate(-u * .312, .002 * u);
    final book = center.translate(u * .073, u * .229);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        if (dark)
          for (int i = 0; i < 19; i++)
            at(
              Offset(w * (.057 + i * .563 % .88), h * (.082 + i * .328 % .48)),
              u * .038,
              Icon(
                Icons.star_rounded,
                color: const Color(0xffffedba),
                size: u * (.019 + .012 * sin(f.time * 2 + i)),
              ),
            ),
        if (!dark)
          at(
            lamp,
            u * .62,
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  colors: [Color(0xd5ffdc70), Colors.transparent],
                ),
              ),
            ),
          ),
        Positioned.fromRect(
          rect: Rect.fromCenter(
            center: center.translate(0, u * .21),
            width: u * .948,
            height: u * .264,
          ),
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xff924f40),
              borderRadius: BorderRadius.circular(u * .044),
            ),
          ),
        ),
        Positioned.fromRect(
          rect: Rect.fromCenter(
            center: center.translate(.127 * u, u * .104),
            width: u * .657,
            height: u * .296,
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: const Color(0xffffebce),
              borderRadius: BorderRadius.circular(u * .13),
            ),
          ),
        ),
        at(
          center.translate(u * .09, u * (.014 + .008 * sin(f.time * 3))),
          u * .365,
          Piece(asleep ? 'sleepy' : 'happy'),
        ),
        Positioned.fromRect(
          rect: Rect.fromCenter(
            center: center.translate(.14 * u, .226 * u),
            width: u * .678,
            height: u * .252,
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: const Color(0xff426bb0),
              borderRadius: BorderRadius.circular(u * .057),
              border: Border(
                top: BorderSide(
                  color: const Color(0xff78c4f8),
                  width: u * .037,
                ),
              ),
            ),
          ),
        ),
        hotspot('lamp', lamp, u * .325, Piece(dark ? 'lamp_off' : 'lamp_on')),
        hotspot(
          'moon',
          moon.translate(0, u * .009 * sin(f.time * 2)),
          u * .245,
          Transform.rotate(
            angle: asleep ? f.phase * .32 : 0,
            child: const Piece('moon'),
          ),
        ),
        hotspot(
          'book',
          book,
          u * .254,
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 450),
            child: open
                ? const Piece('storybook', key: ValueKey('open'))
                : const Piece('book', key: ValueKey('closed')),
          ),
        ),
      ],
    );
  }
}

class _Stem extends CustomPainter {
  _Stem(this.a, this.b, this.u, this.t);
  final Offset a, b;
  final double u, t;
  @override
  void paint(Canvas c, Size size) {
    final end = Offset.lerp(a, b, t)!;
    c.drawLine(
      a,
      end,
      Paint()
        ..color = const Color(0xff40924e)
        ..strokeWidth = u * .028
        ..strokeCap = StrokeCap.round,
    );
    for (int i = 0; i < 2; i++) {
      c.save();
      final p = Offset.lerp(a, end, .24 + .29 * i)!;
      c.translate(p.dx, p.dy);
      c.rotate(i == 0 ? .98 : -.98);
      c.drawOval(
        Rect.fromCenter(
          center: Offset(0, -u * .079 * t),
          width: u * .089 * t,
          height: u * .184 * t,
        ),
        Paint()..color = const Color(0xff6eba38),
      );
      c.restore();
    }
  }

  @override
  bool shouldRepaint(_Stem old) =>
      a != old.a || b != old.b || t != old.t || u != old.u;
}
