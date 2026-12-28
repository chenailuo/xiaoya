import 'package:flutter/material.dart';

import 'dart:math';

import '../core/picture_book.dart';

class Picture extends StatelessWidget {
  const Picture(
    this.word, {
    super.key,
    this.example = false,
    this.symbol,
    this.exampleWord,
  });
  final String word;
  final String? symbol, exampleWord;
  final bool example;
  @override
  Widget build(BuildContext context) {
    final letter = exampleWord ?? examples[word];
    if (_shapes.contains(word) && !(word == 'star' && symbol == '⭐')) {
      return Padding(
        padding: const EdgeInsets.all(7),
        child: CustomPaint(
          painter: _Shape(word),
          child: const SizedBox.expand(),
        ),
      );
    }
    final number = int.tryParse(symbol ?? pictures[word] ?? '');
    if (number != null && number >= 1 && number <= 10) {
      return FittedBox(
        fit: BoxFit.contain,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$number',
              style: const TextStyle(
                fontWeight: FontWeight.w900,
                color: Color(0xff265584),
                fontSize: 90,
                height: 1.08,
              ),
            ),
            for (int n = 0; n < number; n += 5)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (int i = n; i < min(n + 5, number); i++)
                    const Padding(
                      padding: EdgeInsets.all(2),
                      child: CircleAvatar(
                        radius: 13,
                        backgroundColor: Color(0xffed7246),
                      ),
                    ),
                ],
              ),
          ],
        ),
      );
    }
    final color = swatches[word];
    if (color != null && symbol == null) {
      return DecoratedBox(
        decoration: BoxDecoration(
          color: Color(color),
          border: Border.all(color: const Color(0x22000000), width: 1),
          borderRadius: BorderRadius.circular(18),
        ),
        child: const SizedBox.expand(),
      );
    }
    return Padding(
      padding: const EdgeInsets.all(6),
      child: FittedBox(
        fit: BoxFit.contain,
        child: letter == null
            ? Text(
                symbol ?? pictures[word] ?? word,
                style: const TextStyle(
                  fontSize: 92,
                  height: 1.14,
                  decoration: TextDecoration.none,
                ),
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '$word${word.toLowerCase()}',
                    style: const TextStyle(
                      fontSize: 86,
                      height: 1.14,
                      color: Color(0xff23566c),
                      fontWeight: FontWeight.w900,
                      decoration: TextDecoration.none,
                    ),
                  ),
                  if (example)
                    Text(
                      pictures[letter]!,
                      style: const TextStyle(
                        fontSize: 78,
                        height: 1.1,
                        decoration: TextDecoration.none,
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}

class PictureCard extends StatelessWidget {
  const PictureCard({
    super.key,
    required this.child,
    required this.tap,
    required this.label,
    this.active = false,
    this.color = const Color(0xff21b3a1),
    this.badge,
  });
  final Widget child;
  final String label;
  final VoidCallback tap;
  final bool active;
  final Color color;
  final IconData? badge;
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    excludeSemantics: true,
    child: GestureDetector(
      onTap: tap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedScale(
        scale: active ? .96 : 1,
        duration: const Duration(milliseconds: 140),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(
              color: active ? color : const Color(0xffe0eeeb),
              width: active ? 5 : 2,
            ),
            borderRadius: BorderRadius.circular(26),
            boxShadow: const [
              BoxShadow(
                color: Color(0x180a564b),
                offset: Offset(0, 4),
                blurRadius: 4,
              ),
            ],
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              child,
              if (badge != null)
                Align(
                  alignment: Alignment.topRight,
                  child: CircleAvatar(
                    radius: 20,
                    backgroundColor: color,
                    child: Icon(badge, color: Colors.white),
                  ),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}

const _shapes = {
  'circle',
  'square',
  'triangle',
  'rectangle',
  'oval',
  'diamond',
  'heart',
  'star',
  'crescent',
  'hexagon',
};

class _Shape extends CustomPainter {
  _Shape(this.word);
  final String word;
  @override
  void paint(Canvas c, Size size) {
    final u = size.shortestSide * .90;
    c.translate(size.width / 2, size.height / 2);
    c.scale(u);
    final p = Paint()..color = const Color(0xff3789de);
    final r = Rect.fromCenter(center: Offset.zero, width: 1, height: 1);
    Path polygon(int n, {bool star = false, double rotation = 0}) {
      final path = Path();
      for (int i = 0; i < n; i++) {
        final angle = i * 2 * pi / n - pi / 2 + rotation;
        final radius = star && i.isOdd ? .235 : .5;
        final x = cos(angle) * radius, y = sin(angle) * radius;
        if (i == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      return path..close();
    }

    switch (word) {
      case 'circle':
        c.drawCircle(Offset.zero, .48, p);
      case 'square':
        c.drawRect(r.deflate(.057), p);
      case 'triangle':
        c.translate(0, .098);
        c.drawPath(polygon(3), p);
      case 'rectangle':
        c.drawRect(
          Rect.fromCenter(center: Offset.zero, width: 1, height: .526),
          p,
        );
      case 'oval':
        c.drawOval(
          Rect.fromCenter(center: Offset.zero, width: .61, height: 1),
          p,
        );
      case 'diamond':
        c.scale(.8, 1);
        c.drawPath(polygon(4), p);
      case 'hexagon':
        c.drawPath(polygon(6, rotation: pi / 6), p);
      case 'star':
        c.drawPath(polygon(10, star: true), p);
      case 'crescent':
        c.drawPath(
          Path.combine(
            PathOperation.difference,
            Path()..addOval(r),
            Path()..addOval(r.shift(const Offset(.235, -.17)).deflate(.06)),
          ),
          p,
        );
      case 'heart':
        c.drawPath(
          Path()
            ..moveTo(0, .45)
            ..cubicTo(-.9, -.2, -.33, -.67, 0, -.29)
            ..cubicTo(.33, -.67, .9, -.2, 0, .45)
            ..close(),
          p,
        );
    }
  }

  @override
  bool shouldRepaint(_Shape old) => old.word != word;
}
