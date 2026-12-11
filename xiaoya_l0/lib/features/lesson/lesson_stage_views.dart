import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_fonts.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/course_pack.dart';
import '../../widgets/big_cta.dart';
import '../../widgets/safe_asset_image.dart';
import '../../widgets/voice_wave.dart';

class LessonRoundIcon extends StatelessWidget {
  const LessonRoundIcon({super.key, required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return IconButton.filledTonal(
      onPressed: onTap,
      icon: Icon(icon),
      style: IconButton.styleFrom(
        backgroundColor: AppColors.surface.withValues(alpha: 0.95),
        foregroundColor: AppColors.ink700,
        minimumSize: const Size(52, 52),
      ),
    );
  }
}

class CircleAction extends StatelessWidget {
  const CircleAction({
    super.key,
    required this.color,
    required this.icon,
    required this.onTap,
    this.size,
    this.glow = false,
  });

  final Color color;
  final IconData icon;
  final VoidCallback onTap;
  final double? size;
  final bool glow;

  @override
  Widget build(BuildContext context) {
    final s = size ?? AppTouch.kidCta(context) * 0.85;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: s,
        height: s,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: glow ? 0.45 : 0.28),
              blurRadius: glow ? 18 : 10,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Icon(icon, color: Colors.white, size: s * 0.42),
      ),
    );
  }
}

class IntroStageView extends StatelessWidget {
  const IntroStageView({
    super.key,
    required this.step,
    required this.onPlay,
    required this.onNext,
  });
  final IntroStep step;
  final VoidCallback onPlay;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadii.xl),
                  child: SizedBox(
                    height: 240,
                    width: double.infinity,
                    child: SafeAssetImage(path: step.image, label: '🐥'),
                  ),
                ),
                const SizedBox(height: 16),
                GestureDetector(onTap: onPlay, child: const VoiceWave(size: 64)),
                Text(
                  step.voiceText ?? "Let's learn!",
                  style: AppFonts.display(
                    fontSize: 28,
                    fontWeight: FontWeight.w600,
                    color: AppColors.ink900,
                  ),
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 28),
          child: BigCTA(onPressed: onNext),
        ),
      ],
    );
  }
}

class WordStageView extends StatelessWidget {
  const WordStageView({
    super.key,
    required this.step,
    required this.index,
    required this.onSpeak,
    required this.onNextWord,
  });
  final WordStep step;
  final int index;
  final Future<void> Function(String? audio) onSpeak;
  final VoidCallback onNextWord;

  @override
  Widget build(BuildContext context) {
    final items = step.displayItems;
    if (items.isEmpty) {
      return Center(child: BigCTA(onPressed: onNextWord));
    }
    final item = items[index.clamp(0, items.length - 1)];
    return Column(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadii.xl),
                  child: SizedBox(
                    height: 260,
                    width: 260,
                    child: SafeAssetImage(path: item.image, label: item.en),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  item.en,
                  style: AppFonts.display(
                    fontSize: 36,
                    fontWeight: FontWeight.w600,
                    color: AppColors.ink900,
                  ),
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 28),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAction(
                color: AppColors.sky500,
                icon: Icons.volume_up_rounded,
                onTap: () => onSpeak(item.audio),
              ),
              const SizedBox(width: 24),
              BigCTA(onPressed: onNextWord),
            ],
          ),
        ),
      ],
    );
  }
}

class ReadStageView extends StatefulWidget {
  const ReadStageView({
    super.key,
    required this.step,
    required this.index,
    required this.onSpeak,
    required this.onSimulateRead,
  });
  final ReadAloudStep step;
  final int index;
  final Future<void> Function(String? audio) onSpeak;
  final VoidCallback onSimulateRead;

  @override
  State<ReadStageView> createState() => _ReadStageViewState();
}

class _ReadStageViewState extends State<ReadStageView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _breath = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _breath.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final targets = widget.step.targets;
    if (targets.isEmpty) {
      return Center(child: BigCTA(onPressed: widget.onSimulateRead));
    }
    final t = targets[widget.index.clamp(0, targets.length - 1)];
    return Column(
      children: [
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadii.xl),
                child: SizedBox(
                  height: 240,
                  width: 240,
                  child: SafeAssetImage(path: t.image, label: t.en),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                t.en,
                style: AppFonts.display(
                  fontSize: 32,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  targets.length,
                  (i) => Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: i <= widget.index
                          ? AppColors.teal400
                          : AppColors.sky100,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 28),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAction(
                color: AppColors.sky500,
                icon: Icons.volume_up_rounded,
                onTap: () => widget.onSpeak(t.audio),
              ),
              const SizedBox(width: 24),
              AnimatedBuilder(
                animation: _breath,
                builder: (context, _) {
                  final scale = 1 + _breath.value * 0.08;
                  return Transform.scale(
                    scale: scale,
                    child: CircleAction(
                      color: AppColors.coral500,
                      icon: Icons.mic_rounded,
                      size: AppTouch.kidCta(context),
                      glow: true,
                      onTap: widget.onSimulateRead,
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class GameStageView extends StatefulWidget {
  const GameStageView({super.key, required this.step, required this.onDone});
  final GameStep step;
  final VoidCallback onDone;

  @override
  State<GameStageView> createState() => _GameStageViewState();
}

class _GameStageViewState extends State<GameStageView> {
  String? _wrongId;
  bool _won = false;

  List<Map<String, dynamic>> get _options {
    final raw = widget.step.config['options'] as List? ??
        widget.step.config['cards'] as List? ??
        widget.step.config['pairs'] as List? ??
        [];
    return raw.map((e) {
      if (e is Map<String, dynamic>) return e;
      if (e is Map) return Map<String, dynamic>.from(e);
      return <String, dynamic>{};
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final options = _options;
    final target = widget.step.config['targetId'] ??
        widget.step.config['prompt'] ??
        (options.isNotEmpty ? options.first['id'] : null);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            switch (widget.step.gameType) {
              'flip_cards' => 'Flip!',
              'match_pairs' => 'Match!',
              _ => 'Find it!',
            },
            style: AppFonts.display(
              fontSize: 28,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Expanded(
          child: options.isEmpty
              ? Center(
                  child: BigCTA(
                    onPressed: widget.onDone,
                    semanticLabel: '下一关',
                  ),
                )
              : GridView.builder(
                  padding: const EdgeInsets.all(20),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 14,
                  ),
                  itemCount: options.length.clamp(0, 6),
                  itemBuilder: (context, i) {
                    final opt = options[i];
                    final id = '${opt['id'] ?? opt['en'] ?? i}';
                    final isCorrect = id == '$target' ||
                        opt['id'] == target ||
                        opt['en'] == target;
                    final selectedWrong = _wrongId == id;
                    final selectedGood = _won && isCorrect;
                    return GestureDetector(
                      onTap: _won
                          ? null
                          : () {
                              if (isCorrect) {
                                setState(() => _won = true);
                                Future.delayed(
                                  const Duration(milliseconds: 500),
                                  widget.onDone,
                                );
                              } else {
                                setState(() => _wrongId = id);
                                Future.delayed(
                                  const Duration(milliseconds: 450),
                                  () {
                                    if (mounted) {
                                      setState(() => _wrongId = null);
                                    }
                                  },
                                );
                              }
                            },
                      child: AnimatedScale(
                        scale: selectedGood ? 1.06 : 1,
                        duration: const Duration(milliseconds: 220),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(AppRadii.lg),
                            border: Border.all(
                              color: selectedGood
                                  ? AppColors.teal400
                                  : selectedWrong
                                      ? AppColors.dangerSoft
                                      : Colors.transparent,
                              width: 4,
                            ),
                          ),
                          padding: const EdgeInsets.all(10),
                          child: SafeAssetImage(
                            path: opt['image'] as String?,
                            label: '${opt['en'] ?? opt['id'] ?? '?'}',
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class RewardStageView extends StatelessWidget {
  const RewardStageView({
    super.key,
    required this.step,
    required this.showStars,
    required this.starPop,
    required this.confetti,
    required this.onClaim,
    required this.onHome,
  });

  final RewardStep step;
  final bool showStars;
  final AnimationController starPop;
  final AnimationController confetti;
  final VoidCallback onClaim;
  final VoidCallback onHome;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Column(
          children: [
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ScaleTransition(
                    scale: CurvedAnimation(
                      parent: starPop,
                      curve: Curves.elasticOut,
                    ),
                    child: Text(
                      '★' * step.stars.clamp(1, 5),
                      style: const TextStyle(
                        fontSize: 64,
                        color: AppColors.star,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    step.encourageVoiceText ?? 'Great job!',
                    style: AppFonts.display(
                      fontSize: 32,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (step.sticker != null) ...[
                    const SizedBox(height: 16),
                    SizedBox(
                      width: 120,
                      height: 120,
                      child: SafeAssetImage(
                        path: 'images/stickers/${step.sticker}.webp',
                        label: '🏅',
                      ),
                    ),
                  ],
                  if (step.encourageCanPic)
                    const Padding(
                      padding: EdgeInsets.only(top: 12),
                      child: Text('✨', style: TextStyle(fontSize: 28)),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 28),
              child: BigCTA(
                icon: showStars ? Icons.home_rounded : Icons.star_rounded,
                onPressed: showStars ? onHome : onClaim,
                semanticLabel: showStars ? '回首页' : '领取星星',
              ),
            ),
          ],
        ),
        if (showStars)
          IgnorePointer(
            child: AnimatedBuilder(
              animation: confetti,
              builder: (context, _) => CustomPaint(
                size: MediaQuery.sizeOf(context),
                painter: ConfettiPainter(confetti.value),
              ),
            ),
          ),
      ],
    );
  }
}

class ConfettiPainter extends CustomPainter {
  ConfettiPainter(this.t);
  final double t;
  final _rnd = Random(7);

  @override
  void paint(Canvas canvas, Size size) {
    final colors = [
      AppColors.coral400,
      AppColors.sun500,
      AppColors.teal400,
      AppColors.mint500,
      AppColors.sky300,
    ];
    for (var i = 0; i < 28; i++) {
      final x = _rnd.nextDouble() * size.width;
      final y = -20 + (size.height + 40) * ((t + _rnd.nextDouble() * 0.3) % 1);
      final paint = Paint()..color = colors[i % colors.length];
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(x, y), width: 10, height: 16),
          const Radius.circular(3),
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant ConfettiPainter oldDelegate) =>
      oldDelegate.t != t;
}
