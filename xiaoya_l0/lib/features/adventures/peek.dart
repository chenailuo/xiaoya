import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/audio/voice_prompt_player.dart';
import '../../core/picture_book.dart';
import '../../data/providers.dart';
import '../../widgets/picture.dart';
import '../play/quiz.dart';
import 'adventures.dart';

/// Make three discoveries in the current book, beginning with the child's choice.
class PeekScene extends ConsumerStatefulWidget {
  const PeekScene({super.key, required this.exit, required this.finish});
  final VoidCallback exit, finish;

  @override
  ConsumerState<PeekScene> createState() => _PeekState();
}

class _PeekState extends ConsumerState<PeekScene>
    with SingleTickerProviderStateMixin {
  final voice = VoicePromptPlayer();
  final effect = VoicePromptPlayer();
  late final Topic topic;
  late final List<String> words;
  late final clock = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 3),
  )..repeat();
  final points = <Offset>[];
  double travel = 0;
  int round = 0, taps = 0;
  bool revealed = false, guide = false;
  Timer? reminder;
  String get word => words[round];

  @override
  void initState() {
    super.initState();
    topic = topics[ref.read(selectedTopic)];
    final pool = topic.words.keys.toList()..shuffle();
    final first = ref.read(lastWord);
    if (pool.remove(first)) pool.insert(0, first!);
    words = pool.take(3).toList();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      voice.playAsset('audio/studio/peek.wav');
      invite();
    });
  }

  void invite() {
    reminder?.cancel();
    reminder = Timer(Duration(milliseconds: points.isEmpty ? 800 : 3200), () {
      if (mounted && !revealed) setState(() => guide = true);
    });
  }

  void rub(Offset position, double side, {bool tap = false}) {
    if (revealed || side <= 0) return;
    final p = position / side;
    if (p.dx < 0 || p.dy < 0 || p.dx > 1 || p.dy > 1) return;
    final distance = points.isEmpty || tap ? 0.0 : (points.last - p).distance;
    if (!tap && distance < .018) return;
    if (tap) {
      taps++;
      effect.playAsset('audio/studio/slide.wav');
    }
    travel += distance;
    setState(() {
      guide = false;
      points.add(p);
    });
    if (taps >= 3 || travel >= .43) {
      reveal();
    } else {
      invite();
    }
  }

  Future<void> reveal() async {
    reminder?.cancel();
    setState(() => revealed = true);
    await voice.stop();
    if (!mounted) return;
    effect.playAsset('audio/studio/pop.wav');
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (!mounted) return;
    await voice.playAsset(bookAudio(word));
    if (!mounted) return;
    ref.read(activityLogProvider).complete('word', word);
    final example = examples[word];
    if (example != null) await voice.playAsset(bookAudio(example));
    if (!mounted) return;
    await Future<void>.delayed(const Duration(milliseconds: 1450));
    if (!mounted) return;
    if (round + 1 == words.length) {
      widget.finish();
      return;
    }
    setState(() {
      round++;
      taps = 0;
      travel = 0;
      points.clear();
      revealed = false;
    });
    invite();
  }

  @override
  void dispose() {
    reminder?.cancel();
    voice.dispose();
    effect.dispose();
    clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xff4cb8ed), Color(0xffbbebff), Color(0xfffff2be)],
      ),
    ),
    child: SafeArea(
      child: Column(
        children: [
          SceneHeader(
            exit: widget.exit,
            listen: () {
              if (!revealed) voice.playAsset('audio/studio/peek_again.wav');
            },
            total: words.length,
            done: round + (revealed ? 1 : 0),
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, b) {
                final side = min(680.0, b.biggest.shortestSide * .86);
                return Stack(
                  alignment: Alignment.center,
                  children: [
                    for (final (x, y, k) in const [
                      (-.95, -.95, .34),
                      (.93, -.64, .48),
                      (-.98, .72, .47),
                      (.83, .94, .26),
                    ])
                      Align(
                        alignment: Alignment(x, y),
                        child: AnimatedBuilder(
                          animation: clock,
                          builder: (_, child) => Transform.translate(
                            offset: Offset(
                              sin(clock.value * 2 * pi + y) * side * .042,
                              0,
                            ),
                            child: child,
                          ),
                          child: Icon(
                            Icons.cloud_rounded,
                            size: side * k,
                            color: const Color(0x88ffffff),
                          ),
                        ),
                      ),
                    Semantics(
                      button: true,
                      label: revealed ? word : '擦一擦云朵，或点三下',
                      child: GestureDetector(
                        key: const ValueKey('cloud-window'),
                        behavior: HitTestBehavior.opaque,
                        dragStartBehavior: DragStartBehavior.down,
                        onPanDown: (d) => rub(d.localPosition, side, tap: true),
                        onPanUpdate: (d) => rub(d.localPosition, side),
                        child: Container(
                          width: side,
                          height: side,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(side * .18),
                            boxShadow: const [
                              BoxShadow(
                                blurRadius: 38,
                                color: Color(0x383a6c92),
                                offset: Offset(0, 13),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(side * .18),
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                Padding(
                                  padding: EdgeInsets.all(
                                    side * (topic.colors ? .012 : .10),
                                  ),
                                  child: AnimatedScale(
                                    scale: revealed ? 1 : .91,
                                    duration: const Duration(milliseconds: 520),
                                    curve: Curves.easeOutBack,
                                    child: Picture(
                                      word,
                                      example: true,
                                      symbol: topic.colors
                                          ? null
                                          : topic.words[word],
                                    ),
                                  ),
                                ),
                                AnimatedOpacity(
                                  key: ValueKey(round),
                                  opacity: revealed ? 0 : 1,
                                  duration: const Duration(milliseconds: 450),
                                  child: CustomPaint(
                                    painter: _Fog(points, points.length, taps),
                                  ),
                                ),
                                if (guide)
                                  IgnorePointer(
                                    child: AnimatedBuilder(
                                      animation: clock,
                                      builder: (_, child) => Align(
                                        alignment: Alignment(
                                          sin(clock.value * 2 * pi) * .57,
                                          .13 + cos(clock.value * 4 * pi) * .14,
                                        ),
                                        child: child,
                                      ),
                                      child: Icon(
                                        Icons.touch_app_rounded,
                                        size: side * .19,
                                        color: const Color(0xff316b9b),
                                        shadows: const [
                                          Shadow(
                                            color: Colors.white,
                                            blurRadius: 12,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                if (revealed)
                                  Align(
                                    alignment: const Alignment(.90, -.88),
                                    child: Icon(
                                      Icons.stars_rounded,
                                      color: const Color(0xffffb11e),
                                      size: side * .14,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    ),
  );
}

/// Erase only the fog layer. Strokes are normalized so rotating the device
/// keeps the uncovered parts of the picture in the same place.
class _Fog extends CustomPainter {
  const _Fog(this.points, this.count, this.taps);
  final List<Offset> points;
  final int count, taps;

  @override
  void paint(Canvas c, Size size) {
    final s = size.shortestSide;
    c.saveLayer(Offset.zero & size, Paint());
    c.scale(s);
    const rect = Rect.fromLTWH(0, 0, 1, 1);
    c.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xffebfbff), Color(0xff97d4fa)],
        ).createShader(rect),
    );
    final p = Paint();
    for (int j = 0; j < 6; j++) {
      for (int i = -1; i < 5; i++) {
        final o = Offset(
          i * .26 + (j.isEven ? .07 : .21),
          j * .18 + .18 + .035 * sin(i * 3.9 + j),
        );
        c.drawCircle(o, .188, p..color = Colors.white);
        c.drawCircle(
          o + const Offset(0, .019),
          .188,
          p
            ..color = Color.lerp(
              const Color(0xffedfaff),
              const Color(0xffc5e9ff),
              j / 6,
            )!,
        );
      }
    }
    p.color = Colors.white;
    for (int i = 0; i < 18; i++) {
      final o = Offset(.5 + .44 * sin(11 * i + .2), .5 + .45 * cos(7 * i + .4));
      c.drawOval(Rect.fromCenter(center: o, width: .042, height: .012), p);
      c.drawOval(Rect.fromCenter(center: o, width: .012, height: .054), p);
    }
    final eraser = Paint()..blendMode = BlendMode.clear;
    for (final point in points) {
      c.drawCircle(point, .147 + .027 * taps, eraser);
    }
    c.restore();
  }

  @override
  bool shouldRepaint(_Fog old) => count != old.count || taps != old.taps;
}
