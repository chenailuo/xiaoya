import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/audio/voice_prompt_player.dart';
import '../../data/providers.dart';
import '../../widgets/story.dart';
import '../lesson/bear_lesson.dart';
import 'echo.dart';
import 'studio.dart';
import '../../data/repositories/activity_log.dart';
import 'hunt.dart';
import 'peek.dart';

String line(String key) => 'audio/adventures/$key.wav';
const purple = Color(0xff8662d7);
const orange = Color(0xffff7245);

class Adventures extends ConsumerStatefulWidget {
  const Adventures({super.key, this.scene, this.practice = false});
  final bool practice;
  final String? scene;
  @override
  ConsumerState<Adventures> createState() => _AdventuresState();
}

class _AdventuresState extends ConsumerState<Adventures>
    with SingleTickerProviderStateMixin {
  late final clock = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 4300),
  )..repeat();
  final voice = VoicePromptPlayer();
  @override
  void initState() {
    super.initState();
    if (widget.scene == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && ModalRoute.isCurrentOf(context) == true) {
          voice.playAsset(line('welcome'));
        }
      });
    }
  }

  @override
  void dispose() {
    clock.dispose();
    voice.dispose();
    super.dispose();
  }

  void back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(widget.scene == null ? '/today' : '/adventures');
    }
  }

  Future<void> open(String id) async {
    voice.stop();
    if (id == 'cinema') {
      context.go('/videos');
      return;
    }
    await context.push('/adventures/$id');
  }

  bool finishing = false;

  Future<void> finish() async {
    if (finishing) return;
    setState(() => finishing = true);
    final sound = widget.scene == 'night'
        ? Future<void>.delayed(const Duration(milliseconds: 620))
        : voice.playAsset(line('done'));
    try {
      await ref.read(activityLogProvider).complete('game', widget.scene!);
      if (mounted) ref.invalidate(playedScenesProvider);
    } catch (e) {
      debugPrint('Activity could not be saved: $e');
    }
    await sound;
    if (mounted && ModalRoute.isCurrentOf(context) == true) back();
  }

  @override
  Widget build(BuildContext context) {
    final id = widget.scene;
    final seen =
        ref.watch(playedScenesProvider).valueOrNull ?? const <String>{};
    final plan = ref.watch(todayPlanProvider).valueOrNull;
    if (id != null && activityNames.containsKey(id)) {
      return Scaffold(
        body: Stack(
          fit: StackFit.expand,
          children: [
            switch (id) {
              'peek' => PeekScene(exit: back, finish: finish),
              'echo' => EchoScene(
                practice: widget.practice,
                exit: back,
                finish: finish,
              ),
              'bear' => BearLesson(
                onExit: back,
                onDone: finish,
                onChoice: (word, right, hint) => ref
                    .read(progressRepositoryProvider)
                    .recordChoice(word, right, hint),
              ),
              'feed' || 'sea' => Hunt(
                practice: widget.practice,
                sea: id == 'sea',
                exit: back,
                finish: finish,
              ),
              _ => Studio(
                key: ValueKey(id),
                scene: id,
                exit: back,
                finish: finish,
                familiar: !widget.practice && seen.contains(id),
              ),
            },
            if (finishing)
              ColoredBox(
                color: const Color(0x5514527a),
                child: Center(
                  child: TweenAnimationBuilder<double>(
                    duration: const Duration(milliseconds: 450),
                    curve: Curves.easeOutBack,
                    tween: Tween(begin: 0, end: 1),
                    builder: (_, t, child) =>
                        Transform.scale(scale: t, child: child),
                    child: Container(
                      width: 194,
                      height: 194,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                        border: Border.all(
                          color: const Color(0xffffce3e),
                          width: 9,
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.white54,
                            blurRadius: 25,
                            spreadRadius: 12,
                          ),
                        ],
                      ),
                      child: Text(
                        prizes[id]!,
                        style: const TextStyle(fontSize: 108),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
    }
    final entries = [
      ('echo', 0xffb49ae4, Icons.mic_rounded, '🐥'),
      ('train', 0xff84ceff, Icons.pan_tool_alt_rounded, 'engine'),
      ('feed', 0xffffb172, Icons.restaurant_rounded, '🐻'),
      ('sea', 0xff4acbdf, Icons.bubble_chart_rounded, '🐳'),
      ('tidy', 0xffefbc79, Icons.inventory_2_rounded, 'robot'),
      ('dress', 0xff9bcdf5, Icons.ac_unit_rounded, 'dressed'),
      ('balloons', 0xffeca8d9, Icons.touch_app_rounded, '🎈'),
      ('where', 0xff77dfbd, Icons.sports_soccer_rounded, 'ball'),
      ('count', 0xffa1e087, Icons.looks_3_rounded, '🐣'),
      ('shapes', 0xffffca80, Icons.category_rounded, '🏠'),
      ('bear', 0xffffafbc, Icons.touch_app_rounded, '🧸'),
      ('grow', 0xff9ee8b3, Icons.water_drop_rounded, 'flower'),
      ('pets', 0xffa3df83, Icons.pets_rounded, 'dog'),
      ('lunch', 0xffffad85, Icons.restaurant_rounded, '🥪'),
      ('weather', 0xff76d3ff, Icons.cloud_rounded, 'sun'),
      ('feel', 0xffc7a8ec, Icons.favorite_rounded, 'happy'),
      ('night', 0xff5364bc, Icons.bedtime_rounded, 'moon'),
      ('peek', 0xff7bc8ef, Icons.swipe_rounded, '☁️'),
    ];
    final labels = plan?.childTextLabels == true;
    return Scaffold(
      body: Meadow(
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    StoryButton(Icons.home_rounded, '返回', back, size: 60),
                    if (plan?.localVideoEnabled == true)
                      StoryButton(
                        Icons.smart_display_rounded,
                        '小芽放映厅',
                        () => open('cinema'),
                        color: const Color(0xfff05974),
                        size: 60,
                      ),
                    if (labels && MediaQuery.sizeOf(context).width > 420)
                      const Text(
                        '互动乐园',
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          color: Color(0xff235576),
                          fontSize: 24,
                        ),
                      ),
                    StoryButton(
                      Icons.volume_up_rounded,
                      '再听一遍',
                      () => voice.playAsset(line('welcome')),
                      size: 60,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: LayoutBuilder(
                  builder: (_, b) {
                    final cols = b.maxWidth / b.maxHeight > 1.16
                        ? 6
                        : b.maxWidth > b.maxHeight
                        ? 4
                        : 3;
                    final rows = (entries.length / cols).ceil();
                    final cell = min(
                      b.maxWidth / cols,
                      min(278.0, max(98.0, b.maxHeight / rows)),
                    );
                    final side = cell * (labels ? .86 : .99);
                    final width = min(b.maxWidth / cols, side * 1.4);
                    Widget globe(int i) {
                      final (scene, rgb, icon, pic) = entries[i];
                      final name = activityNames[scene]!;
                      final tint = Color(rgb);
                      return SizedBox(
                        width: width,
                        height: cell,
                        child: AnimatedBuilder(
                          animation: clock,
                          builder: (_, child) => Transform.translate(
                            offset: Offset(
                              0,
                              sin(clock.value * 2 * pi + i * 1.2) * side * .02,
                            ),
                            child: child,
                          ),
                          child: Semantics(
                            button: true,
                            label: name,
                            child: GestureDetector(
                              key: ValueKey('scene-$scene'),
                              behavior: HitTestBehavior.opaque,
                              onTap: () => open(scene),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SizedBox.square(
                                    dimension: side,
                                    child: Stack(
                                      children: [
                                        Positioned.fill(
                                          child: Container(
                                            alignment: Alignment.center,
                                            margin: EdgeInsets.all(side * .05),
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              border: Border.all(
                                                color: Colors.white,
                                                width: side * .029,
                                              ),
                                              gradient: RadialGradient(
                                                center: const Alignment(
                                                  -.18,
                                                  -.39,
                                                ),
                                                radius: .84,
                                                colors: [
                                                  Color.lerp(
                                                    tint,
                                                    Colors.white,
                                                    .63,
                                                  )!,
                                                  tint,
                                                ],
                                              ),
                                              boxShadow: const [
                                                BoxShadow(
                                                  color: Color(0x40214d42),
                                                  offset: Offset(0, 6),
                                                  blurRadius: 10,
                                                ),
                                              ],
                                            ),
                                            child: paintedPieces.contains(pic)
                                                ? Piece(pic, size: side * .70)
                                                : Text(
                                                    pic,
                                                    style: TextStyle(
                                                      fontSize: side * .475,
                                                      height: 1.19,
                                                    ),
                                                  ),
                                          ),
                                        ),
                                        Align(
                                          alignment: const Alignment(.84, .87),
                                          child: Container(
                                            width: side * .30,
                                            height: side * .30,
                                            decoration: BoxDecoration(
                                              color: const [
                                                purple,
                                                Color(0xff168da6),
                                                orange,
                                                Color(0xff4677d4),
                                              ][i % 4],
                                              shape: BoxShape.circle,
                                              border: Border.all(
                                                color: Colors.white,
                                                width: side * .017,
                                              ),
                                            ),
                                            child: Icon(
                                              icon,
                                              color: Colors.white,
                                              size: side * .178,
                                            ),
                                          ),
                                        ),
                                        if (seen.contains(scene))
                                          Align(
                                            alignment: const Alignment(
                                              -.91,
                                              -.84,
                                            ),
                                            child: Icon(
                                              Icons.star_rounded,
                                              size: side * .29,
                                              color: const Color(0xffffb510),
                                              shadows: const [
                                                Shadow(
                                                  color: Colors.white,
                                                  blurRadius: 5,
                                                ),
                                              ],
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                  if (labels)
                                    SizedBox(
                                      height: cell * .135,
                                      child: FittedBox(
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.white.withValues(
                                              alpha: .93,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              16,
                                            ),
                                          ),
                                          child: Text(
                                            name,
                                            style: const TextStyle(
                                              fontSize: 17,
                                              color: Color(0xff25516d),
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }

                    return SingleChildScrollView(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(minHeight: b.maxHeight),
                        child: Center(
                          child: Wrap(
                            alignment: WrapAlignment.center,
                            children: [
                              for (int i = 0; i < entries.length; i++) globe(i),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SceneHeader extends StatelessWidget {
  const SceneHeader({
    super.key,
    required this.exit,
    required this.listen,
    required this.total,
    required this.done,
  });
  final VoidCallback exit, listen;
  final int total, done;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    child: Row(
      children: [
        StoryButton(
          Icons.close_rounded,
          '回到互动乐园',
          exit,
          size: 64,
          color: const Color(0xff4a859f),
        ),
        Expanded(
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: .9),
                  borderRadius: BorderRadius.circular(38),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 5,
                  ),
                  child: Row(
                    children: [
                      for (int i = 0; i < total; i++)
                        Icon(
                          Icons.star_rounded,
                          color: i < done
                              ? const Color(0xffffad13)
                              : const Color(0xffd6e4ed),
                          size: 36,
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        StoryButton(Icons.volume_up_rounded, '重听句子', listen, size: 64),
      ],
    ),
  );
}
