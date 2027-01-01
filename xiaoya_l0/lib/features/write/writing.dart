import 'dart:async';
import 'dart:math';
import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/audio/voice_prompt_player.dart';
import '../../core/picture_book.dart';
import '../../data/providers.dart';
import '../../widgets/story.dart';
import '../../widgets/picture.dart';
import 'letters.dart';

const ink = Color(0xff205278),
    green = Color(0xff089b84),
    orange = Color(0xffff864b);

class WritingPage extends ConsumerStatefulWidget {
  const WritingPage({super.key});
  @override
  ConsumerState<WritingPage> createState() => _WritingState();
}

class _WritingState extends ConsumerState<WritingPage>
    with SingleTickerProviderStateMixin {
  final voice = VoicePromptPlayer();
  late final demo = AnimationController(vsync: this);
  int group = 0, index = -1, letter = 0, stroke = 0;
  List<PathMetric> paths = [];
  double progress = 0;
  bool busy = false, showing = false;
  int generation = 0;
  Timer? reminder;
  void remind() {
    reminder?.cancel();
    reminder = Timer(const Duration(seconds: 5), () {
      if (mounted &&
          index >= 0 &&
          !busy &&
          !showing &&
          ModalRoute.isCurrentOf(context) == true) {
        model();
      }
    });
  }

  List<String> get items => group == 2
      ? practiceWords
      : models.keys.skip(group * 26).take(26).toList();
  String get word => items[index];
  String get glyph => word[letter];
  @override
  void dispose() {
    generation++;
    reminder?.cancel();
    demo.dispose();
    voice.dispose();
    super.dispose();
  }

  void back() {
    if (index >= 0) {
      generation++;
      reminder?.cancel();
      demo.stop();
      voice.stop();
      setState(() => index = -1);
    } else if (context.canPop()) {
      context.pop();
    } else {
      context.go('/today');
    }
  }

  void start(int i) {
    index = i;
    letter = 0;
    prepare();
  }

  void prepare() {
    paths = strokes(glyph);
    stroke = 0;
    progress = 0;
    voice.playAsset(bookAudio(glyph));
    model();
  }

  Future<void> model() async {
    reminder?.cancel();
    final id = ++generation;
    setState(() {
      showing = true;
      busy = false;
    });
    demo.duration = Duration(
      milliseconds: (650 + paths[stroke].length * 7).round(),
    );
    try {
      await demo.forward(from: 0).orCancel;
    } on TickerCanceled {
      return;
    }
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (mounted && generation == id) {
      setState(() => showing = false);
      remind();
    }
  }

  Future<void> completeStroke() async {
    reminder?.cancel();
    final id = ++generation;
    final last = stroke == paths.length - 1;
    setState(() {
      progress = paths[stroke].length;
      busy = true;
    });
    await voice.playAsset(last ? bookAudio(glyph) : 'audio/studio/pop.wav');
    await Future<void>.delayed(const Duration(milliseconds: 320));
    if (!mounted || id != generation) return;
    if (!last) {
      stroke++;
      progress = 0;
      model();
      return;
    }
    if (letter + 1 < word.length) {
      letter++;
      prepare();
      return;
    }
    ref.read(activityLogProvider).complete('write', word);
    if (word.length > 1) await voice.playAsset(bookAudio(word));
    if (!mounted || id != generation) return;
    await voice.playAsset(bookAudio('Great job'));
    await Future<void>.delayed(const Duration(milliseconds: 650));
    if (!mounted || id != generation) return;
    if (index + 1 == items.length) {
      back();
    } else {
      start(index + 1);
    }
  }

  void trace(Offset p) {
    if (busy || index < 0) return;
    final line = paths[stroke];
    final from = line.getTangentForOffset(progress)!.position;
    if (showing) {
      if ((from - p).distance > 12) return;
      generation++;
      demo.stop();
      showing = false;
    }
    final next = advanceTrace(line, progress, p);
    if (next >= line.length) {
      completeStroke();
    } else {
      setState(() => progress = next);
      remind();
    }
  }

  @override
  Widget build(BuildContext context) {
    final writing = index >= 0;
    return Scaffold(
      backgroundColor: const Color(0xfffff5df),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              child: Row(
                children: [
                  StoryButton(
                    writing ? Icons.grid_view_rounded : Icons.close_rounded,
                    '返回',
                    back,
                    size: 54,
                  ),
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: writing
                          ? Row(
                              children: [
                                SizedBox.square(
                                  dimension: 60,
                                  child: group == 2
                                      ? Picture(word)
                                      : letterArt(glyph),
                                ),
                                for (int n = 0; n < word.length; n++)
                                  Text(
                                    word[n],
                                    style: TextStyle(
                                      fontSize: 45,
                                      fontWeight: FontWeight.w900,
                                      color: n == letter
                                          ? orange
                                          : n < letter
                                          ? green
                                          : ink,
                                    ),
                                  ),
                              ],
                            )
                          : Row(
                              children: [
                                for (final (i, s) in [
                                  'ABC',
                                  'abc',
                                  '🐱 cat',
                                ].indexed)
                                  Padding(
                                    padding: const EdgeInsets.all(4),
                                    child: ChoiceChip(
                                      label: Text(
                                        s,
                                        style: const TextStyle(
                                          fontSize: 23,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      showCheckmark: false,
                                      selected: group == i,
                                      selectedColor: const Color(0xffffcf68),
                                      onSelected: (_) =>
                                          setState(() => group = i),
                                    ),
                                  ),
                              ],
                            ),
                    ),
                  ),
                  if (writing)
                    StoryButton(Icons.volume_up_rounded, '听发音', () {
                      if (!busy) voice.playAsset(bookAudio(word));
                    }, size: 54)
                  else
                    const Icon(Icons.edit_rounded, size: 44, color: orange),
                ],
              ),
            ),
            Expanded(
              child: writing
                  ? board()
                  : GridView.extent(
                      key: ValueKey(group),
                      maxCrossAxisExtent:
                          MediaQuery.orientationOf(context) ==
                              Orientation.portrait
                          ? (group == 2 ? 275 : 215)
                          : 164,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      padding: const EdgeInsets.all(16),
                      children: [
                        for (final (i, name) in items.indexed)
                          Material(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(23),
                            child: InkWell(
                              key: ValueKey('write-$name'),
                              borderRadius: BorderRadius.circular(23),
                              onTap: () => start(i),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Expanded(
                                    flex: group == 2 ? 3 : 2,
                                    child: group == 2
                                        ? Picture(name)
                                        : letterArt(name),
                                  ),
                                  Flexible(
                                    child: FittedBox(
                                      child: Text(
                                        name,
                                        style: TextStyle(
                                          fontWeight: FontWeight.w900,
                                          fontSize: group == 2 ? 34 : 60,
                                          color: [
                                            ink,
                                            green,
                                            const Color(0xff8b63bf),
                                          ][i % 3],
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
            ),
            if (writing)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      StoryButton(
                        Icons.replay_rounded,
                        '重写这个字母',
                        prepare,
                        size: 54,
                        color: orange,
                      ),
                      const SizedBox(width: 12),
                      StoryButton(
                        Icons.visibility_rounded,
                        '再看这一笔',
                        () {
                          if (!busy) model();
                        },
                        size: 54,
                        color: ink,
                      ),
                      for (int i = 0; i < paths.length; i++)
                        Padding(
                          padding: const EdgeInsets.all(5),
                          child: CircleAvatar(
                            radius: 15,
                            backgroundColor: i <= stroke ? green : Colors.white,
                            child: Text(
                              '${i + 1}',
                              style: TextStyle(
                                color: i <= stroke ? Colors.white : ink,
                              ),
                            ),
                          ),
                        ),
                      StoryButton(
                        Icons.arrow_forward_rounded,
                        '换一个',
                        () => start((index + 1) % items.length),
                        size: 54,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget letterArt(String name) {
    final example = examples[name.toUpperCase()]!;
    return Picture(example, symbol: pictures[example]);
  }

  Widget board() => LayoutBuilder(
    builder: (_, b) {
      final scale = min(b.maxHeight / 120, b.maxWidth / 100);
      return Center(
        child: Listener(
          key: const ValueKey('trace-board'),
          behavior: HitTestBehavior.opaque,
          onPointerDown: (e) => trace(e.localPosition / scale),
          onPointerMove: (e) => trace(e.localPosition / scale),
          child: AnimatedBuilder(
            animation: demo,
            builder: (_, _) => CustomPaint(
              size: Size(scale * 100, scale * 120),
              painter: _Paper(
                paths,
                stroke,
                progress,
                showing ? demo.value : null,
                busy && stroke == paths.length - 1,
              ),
            ),
          ),
        ),
      );
    },
  );
}

// Only advance near the next section. A tap at the end cannot bypass a stroke.
double advanceTrace(PathMetric path, double distance, Offset point) {
  double best = distance, error = 12;
  for (double d = distance; d <= min(path.length, distance + 16); d += 1) {
    final gap = (path.getTangentForOffset(d)!.position - point).distance;
    if (gap < error) {
      error = gap;
      best = d;
    }
  }
  return error < 12 && path.length - best < 4 ? path.length : best;
}

class _Paper extends CustomPainter {
  _Paper(this.paths, this.current, this.progress, this.demo, this.done);
  final List<PathMetric> paths;
  final int current;
  final double progress;
  final double? demo;
  final bool done;
  @override
  void paint(Canvas c, Size size) {
    c.scale(size.width / 100);
    c.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(0, 0, 100, 120),
        const Radius.circular(7),
      ),
      Paint()..color = Colors.white,
    );
    for (final y in [12.0, 40.0, 90.0, 110.0]) {
      for (double x = 3; x < 96; x += 6) {
        c.drawLine(
          Offset(x, y),
          Offset(x + 3, y),
          Paint()
            ..strokeWidth = .45
            ..color = const Color(0xffbedee7),
        );
      }
    }
    void draw(PathMetric p, double d, Color color, double w) {
      if (d <= 0) return;
      c.drawPath(
        p.extractPath(0, d),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = w
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..color = color,
      );
    }

    for (final p in paths) {
      draw(p, p.length, const Color(0xffe0edf3), 10);
    }
    final path = paths[current];
    draw(path, path.length, const Color(0xfface1da), 10);
    for (int i = 0; i < current; i++) {
      draw(paths[i], paths[i].length, green, 8);
    }
    draw(path, progress, green, 8);
    if (demo != null) {
      draw(path, progress + demo! * (path.length - progress), orange, 6);
    }
    final tip = path.getTangentForOffset(
      demo == null ? progress : progress + (path.length - progress) * demo!,
    )!;
    if (!done) {
      c.drawCircle(tip.position, 6, Paint()..color = Colors.white);
      c.drawCircle(tip.position, 4.8, Paint()..color = orange);
      if (path.length > 3) {
        c.save();
        c.translate(tip.position.dx, tip.position.dy);
        c.rotate(tip.angle * -1);
        c.drawPath(
          Path()
            ..moveTo(-1.3, -2.6)
            ..lineTo(1.6, 0)
            ..lineTo(-1.3, 2.6),
          Paint()
            ..color = Colors.white
            ..strokeWidth = 1.3
            ..style = PaintingStyle.stroke,
        );
        c.restore();
      }
    } else {
      final star = TextPainter(
        text: const TextSpan(text: '⭐', style: TextStyle(fontSize: 14)),
        textDirection: TextDirection.ltr,
      )..layout();
      star.paint(c, const Offset(80, 0));
    }
  }

  @override
  bool shouldRepaint(_Paper old) => true;
}
