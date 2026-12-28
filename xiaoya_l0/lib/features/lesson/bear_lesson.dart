import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/audio/voice_prompt_player.dart';
import '../../widgets/story.dart';
import '../../widgets/stage_dots.dart';

class BearLesson extends StatefulWidget {
  const BearLesson({
    super.key,
    required this.onDone,
    required this.onExit,
    this.onChoice,
  });
  final VoidCallback onDone, onExit;
  final void Function(String, bool, bool)? onChoice;
  @override
  State<BearLesson> createState() => _BearState();
}

class _BearState extends State<BearLesson> {
  final voice = VoicePromptPlayer();
  final quiz = ['eye', 'nose']..shuffle();
  int round = 0;
  Timer? timer;
  String? reaction;
  bool hint = true, busy = false;
  String get target => round == 0
      ? 'eye'
      : round == 1
      ? 'nose'
      : quiz[round - 2];
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) prompt();
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    voice.dispose();
    super.dispose();
  }

  void prompt() {
    timer?.cancel();
    voice.playAsset(
      round < 2 ? 'audio/words/$target.wav' : 'audio/prompts/touch_$target.wav',
    );
    timer = Timer(const Duration(seconds: 5), () {
      if (!mounted || busy) return;
      setState(() => hint = true);
      voice.playAsset('audio/words/$target.wav');
    });
  }

  Future<void> touch(String part) async {
    if (busy) return;
    timer?.cancel();
    if (round >= 2) widget.onChoice?.call(target, part == target, hint);
    setState(() {
      reaction = part;
      busy = true;
      hint = false;
    });
    await voice.playAsset(
      round >= 2 && part != target
          ? 'audio/book/miss.wav'
          : 'audio/words/$part.wav',
    );
    await Future<void>.delayed(const Duration(milliseconds: 520));
    if (!mounted) return;
    final correct = part == target;
    if (correct && round == 3) {
      setState(() => reaction = null);
      await voice.playAsset('audio/prompts/your_nose.wav');
      await Future<void>.delayed(const Duration(milliseconds: 2000));
      if (mounted) widget.onDone();
      return;
    }
    setState(() {
      if (correct) round++;
      hint = !correct || round < 2;
      busy = false;
      reaction = null;
    });
    prompt();
  }

  Widget spot(String id, double x, double y, double side) {
    // Avoid sending a tap on the inner edge of an eye to the nose.
    // Centres are 19.25% of the face apart horizontally.
    final d = side * .19;
    return Positioned(
      left: x * side - d / 2,
      top: y * side - d / 2,
      child: Semantics(
        label: id,
        button: true,
        child: GestureDetector(
          key: ValueKey('spot-$x'),
          behavior: HitTestBehavior.opaque,
          onTap: () => touch(id),
          child: SizedBox.square(
            dimension: d,
            child: hint && target == id
                ? TweenAnimationBuilder<double>(
                    key: ValueKey(round),
                    tween: Tween(begin: 1.10, end: 1),
                    duration: const Duration(milliseconds: 650),
                    curve: Curves.easeOutBack,
                    builder: (_, v, child) =>
                        Transform.scale(scale: v, child: child),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 5),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x66fff6a0),
                            blurRadius: 14,
                            blurStyle: BlurStyle.outer,
                          ),
                        ],
                      ),
                      child: Align(
                        alignment: Alignment(0, id == 'eye' ? -.74 : .74),
                        child: Icon(
                          Icons.touch_app_rounded,
                          color: Colors.white,
                          size: min(34.0, d * .58),
                        ),
                      ),
                    ),
                  )
                : null,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Meadow(
    haze: true,
    child: SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                StoryButton(
                  Icons.close_rounded,
                  '退出',
                  widget.onExit,
                  size: 64,
                  color: const Color(0xff608f99),
                ),
                StageDots(total: 4, current: round),
                StoryButton(Icons.volume_up_rounded, '再听一次', () {
                  if (!busy) prompt();
                }, size: 64),
              ],
            ),
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, b) {
                final s = min(b.maxWidth, b.maxHeight);
                return Center(
                  child: SizedBox.square(
                    dimension: s,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Positioned.fill(
                          child: Friend(bear: true, react: reaction),
                        ),
                        spot('eye', .3075, .435, s),
                        spot('eye', .6925, .435, s),
                        spot('nose', .5, .59, s),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: GestureDetector(
                            onTap: () {
                              if (!busy) prompt();
                            },
                            child: SizedBox.square(
                              dimension: s * .27,
                              child: const Friend(),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    ),
  );
}
