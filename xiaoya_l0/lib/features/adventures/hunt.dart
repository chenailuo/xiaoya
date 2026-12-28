import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/audio/voice_prompt_player.dart';
import '../../core/picture_book.dart';
import '../../data/providers.dart';
import '../../widgets/story.dart';
import 'adventures.dart';
import 'studio.dart';

const snacks = ['apple', 'banana', 'carrot', 'cookie', 'pear', 'strawberry'];
const swimmers = [
  'fish',
  'crab',
  'turtle',
  'whale',
  'dolphin',
  'octopus',
  'shark',
  'seal',
];

class Hunt extends ConsumerStatefulWidget {
  const Hunt({
    super.key,
    required this.sea,
    this.practice = false,
    required this.exit,
    required this.finish,
  });
  final bool sea, practice;
  final VoidCallback exit, finish;
  @override
  ConsumerState<Hunt> createState() => _HuntState();
}

class _HuntState extends ConsumerState<Hunt> with TickerProviderStateMixin {
  final voice = VoicePromptPlayer();
  late final drift = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 8),
  )..repeat();
  late final motion = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 770),
  );
  late final pool = widget.practice
      ? widget.sea
            ? swimmers.take(3).toList()
            : const ['apple', 'banana', 'strawberry']
      : widget.sea
      ? swimmers
      : snacks;
  late final order = (pool.toList()..shuffle()).take(5).toList();
  int round = 0, generation = 0;
  String? selected;
  Timer? timer;
  bool helped = false;
  Offset? drop;
  String get answer => order[round];
  late List<String> options = deal();
  List<String> deal() {
    final others = pool.where((w) => w != answer).toList()..shuffle();
    return [answer, ...others.take(2)]..shuffle();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final initial = generation;
      await voice.playAsset(line(widget.sea ? 'pop' : 'hungry'));
      if (mounted && generation == initial) prompt();
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    drift.dispose();
    motion.dispose();
    voice.dispose();
    super.dispose();
  }

  Future<void> prompt() async {
    if (selected != null) return;
    timer?.cancel();
    final token = ++generation;
    await voice.playAsset(line('${widget.sea ? "find" : "feed"}_$answer'));
    if (!mounted || token != generation) return;
    timer = Timer(const Duration(seconds: 6), () {
      if (!mounted || selected != null) return;
      setState(() => helped = true);
      voice.playAsset(bookAudio(answer));
    });
  }

  Future<void> pick(String w, {Offset? from}) async {
    if (selected != null) return;
    timer?.cancel();
    generation++;
    final right = w == answer;
    ref.read(progressRepositoryProvider).recordChoice(answer, right, helped);
    setState(() {
      selected = w;
      drop = from;
    });
    final sound = voice.playAsset(right ? bookAudio(w) : 'audio/book/miss.wav');
    await motion.forward(from: 0);
    if (!mounted) return;
    await sound;
    if (!mounted) return;
    if (right) {
      await voice.playAsset(line(widget.sea ? 'found' : 'yummy'));
      if (!mounted) return;
      if (round == order.length - 1) {
        widget.finish();
        return;
      }
    }
    setState(() {
      if (right) {
        round++;
        options = deal();
      }
      selected = null;
      helped = !right;
      drop = null;
    });
    prompt();
  }

  Widget glyph(String w, double size) => Piece(w, size: size);
  Widget choice(String word, double size, double t) {
    final active = word == selected;
    final ok = word == answer;
    final hint = helped && ok && selected == null;
    final p = motion.value;
    final pop = active && ok && widget.sea;
    final scale = pop
        ? (p < .26 ? 1 + p : 1.26 * (1 - (p - .26) / .74)).clamp(0.0, 1.26)
        : hint
        ? 1 + .05 * sin(5 * t)
        : 1.0;
    final ball = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: widget.sea
            ? const RadialGradient(
                center: Alignment(-.3, -.4),
                radius: .89,
                colors: [
                  Color(0xefffffff),
                  Color(0x80b9f1ff),
                  Color(0xcdf8ffff),
                ],
              )
            : const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.white, Color(0xffffe9bc)],
              ),
        border: Border.all(
          width: hint ? 6 : 3,
          color: hint ? const Color(0xffffdc55) : Colors.white,
        ),
        boxShadow: [
          BoxShadow(
            color: hint ? const Color(0xffffc738) : const Color(0x3314486a),
            blurRadius: hint ? 24 : 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (widget.sea)
            Positioned(
              top: size * .08,
              left: size * .25,
              child: Container(
                width: size * .22,
                height: size * .08,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(40),
                ),
              ),
            ),
          if (!(active && ok && !widget.sea)) glyph(word, size * .68),
          if (hint)
            Positioned(
              bottom: 2,
              right: size * .12,
              child: Icon(
                Icons.touch_app_rounded,
                color: const Color(0xffe87827),
                size: size * .25,
              ),
            ),
        ],
      ),
    );
    final button = Semantics(
      button: true,
      label: word,
      child: GestureDetector(
        key: ValueKey('choose-$word'),
        behavior: HitTestBehavior.opaque,
        onTap: () => pick(word),
        child: Transform.scale(scale: scale, child: ball),
      ),
    );
    return Transform.translate(
      offset: Offset(active && !ok ? sin(p * 6 * pi) * 10 * (1 - p) : 0, 0),
      child: widget.sea
          ? button
          : Draggable<String>(
              data: word,
              maxSimultaneousDrags: selected == null ? 1 : 0,
              dragAnchorStrategy: pointerDragAnchorStrategy,
              feedback: Transform.translate(
                offset: Offset(-size * .36, -size * .36),
                child: glyph(word, size * .72),
              ),
              childWhenDragging: Opacity(opacity: .25, child: ball),
              child: button,
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hit = selected == answer;
    final body = SafeArea(
      child: Column(
        children: [
          SceneHeader(
            exit: widget.exit,
            listen: prompt,
            total: order.length,
            done: round + (hit ? 1 : 0),
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (ctx, b) {
                final w = b.maxWidth, h = b.maxHeight;
                final size = min(
                  widget.sea ? 224.0 : 175.0,
                  min(w * .285, h * (widget.sea ? .35 : .31)),
                );
                final bearSize = min(w * .84, (h - size) * .98);
                final bearTop = (h - size - bearSize) * .48;
                final mouth = Offset(w * .5, bearTop + bearSize * .72);
                return AnimatedBuilder(
                  animation: Listenable.merge([drift, motion]),
                  builder: (_, child) {
                    final t = drift.value * 2 * pi, p = motion.value;
                    Offset pos(int i) {
                      if (!widget.sea) {
                        return Offset(
                          w * .5 + (i - 1) * min(w * .32, size * 1.37),
                          h - size * .61,
                        );
                      }
                      return Offset(
                        w * (.19 + i * .31) + size * .085 * sin(t + i * 2),
                        h * (i == 1 ? .34 : .62) +
                            size * .23 * sin(t * 2 + i * 2.2),
                      );
                    }

                    final source = hit
                        ? (drop ?? pos(options.indexOf(answer)))
                        : Offset.zero;
                    final point =
                        Offset.lerp(
                          source,
                          mouth,
                          Curves.easeInOut.transform(min(1, p * 1.55)),
                        )! -
                        Offset(
                          0,
                          drop != null
                              ? 0
                              : sin(min(1, p * 1.55) * pi) * h * .13,
                        );
                    return Stack(
                      clipBehavior: Clip.none,
                      children: [
                        if (widget.sea)
                          Positioned.fill(
                            child: IgnorePointer(
                              child: CustomPaint(painter: Ocean(t)),
                            ),
                          )
                        else ...[
                          Positioned(
                            top: bearTop,
                            left: (w - bearSize) / 2,
                            width: bearSize,
                            height: bearSize,
                            child: DragTarget<String>(
                              onAcceptWithDetails: (d) {
                                final box = ctx.findRenderObject() as RenderBox;
                                pick(d.data, from: box.globalToLocal(d.offset));
                              },
                              builder: (_, hover, _) => AnimatedScale(
                                scale: hover.isEmpty ? 1 : 1.05,
                                duration: const Duration(milliseconds: 180),
                                child: Friend(
                                  bear: true,
                                  react: hit && p > .83
                                      ? 'eye'
                                      : hover.isNotEmpty || hit || helped
                                      ? 'eat'
                                      : null,
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: 0,
                            left: 0,
                            right: 0,
                            height: size * .75,
                            child: Container(
                              decoration: BoxDecoration(
                                color: const Color(0xffefae62),
                                border: Border.all(
                                  width: 6,
                                  color: const Color(0xffffd791),
                                ),
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(44),
                                ),
                              ),
                            ),
                          ),
                        ],
                        for (int i = 0; i < 3; i++)
                          Positioned(
                            left: pos(i).dx - size / 2,
                            top: pos(i).dy - size / 2,
                            child: choice(options[i], size, t),
                          ),
                        if (hit && !widget.sea && p < .85)
                          Positioned(
                            left: point.dx - size * .36,
                            top: point.dy - size * .36,
                            child: IgnorePointer(
                              child: Transform.scale(
                                scale: 1 - (p / .85).clamp(0, 1) * .72,
                                child: glyph(answer, size * .72),
                              ),
                            ),
                          ),
                        if (hit)
                          for (int i = 0; i < 9; i++)
                            Positioned(
                              left:
                                  (widget.sea ? source : mouth).dx +
                                  size * p * .91 * cos(i * 2 * pi / 9) -
                                  14,
                              top:
                                  (widget.sea ? source : mouth).dy +
                                  size * p * .91 * sin(i * 2 * pi / 9) -
                                  14,
                              child: IgnorePointer(
                                child: Opacity(
                                  opacity: sin(p * pi).clamp(0, 1),
                                  child: Icon(
                                    widget.sea
                                        ? Icons.bubble_chart
                                        : Icons.star_rounded,
                                    color: widget.sea
                                        ? Colors.white
                                        : const Color(0xffffe422),
                                    size: 30,
                                  ),
                                ),
                              ),
                            ),
                      ],
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
    return widget.sea
        ? DecoratedBox(
            decoration: const BoxDecoration(
              color: Color(0xff119fcc),
              image: DecorationImage(
                image: AssetImage('assets/images/scenes/lagoon.png'),
                fit: BoxFit.cover,
              ),
            ),
            child: body,
          )
        : Meadow(haze: true, child: body);
  }
}

class Ocean extends CustomPainter {
  Ocean(this.t);
  final double t;
  @override
  bool shouldRepaint(Ocean old) => old.t != t;
  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width, h = s.height;
    for (int i = 0; i < 24; i++) {
      final x = w * ((i * 137 % 97) / 97) + 8 * sin(t + i);
      final y = h * (1 - ((i * .37 + t / (2 * pi)) % 1));
      canvas.drawCircle(
        Offset(x, y),
        4.0 + i % 11,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = const Color(0x60ffffff),
      );
    }
  }
}
