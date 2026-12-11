import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/audio/shadow_recorder.dart';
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

enum _ShadowUi {
  idle,
  recording,
  denied,
  softRetry,
  celebrating,
}

class ReadStageView extends StatefulWidget {
  const ReadStageView({
    super.key,
    required this.step,
    required this.index,
    required this.onSpeak,
    required this.onAdvance,
    this.recorder,
  });
  final ReadAloudStep step;
  final int index;
  final Future<void> Function(String? audio) onSpeak;
  final VoidCallback onAdvance;
  final ShadowRecorder? recorder;

  @override
  State<ReadStageView> createState() => _ReadStageViewState();
}

class _ReadStageViewState extends State<ReadStageView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _breath = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat(reverse: true);

  late final ShadowRecorder _recorder;
  late final bool _ownsRecorder;

  _ShadowUi _ui = _ShadowUi.idle;
  int _softFails = 0;
  bool _hasClip = false;
  String _hint = '跟我说一说';

  @override
  void initState() {
    super.initState();
    final injected = widget.recorder;
    _ownsRecorder = injected == null;
    _recorder = injected ?? ShadowRecorder();
  }

  @override
  void dispose() {
    _breath.dispose();
    if (_ownsRecorder) {
      _recorder.dispose();
    }
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant ReadStageView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index != widget.index) {
      setState(() {
        _ui = _ShadowUi.idle;
        _softFails = 0;
        _hasClip = false;
        _hint = '跟我说一说';
      });
    }
  }

  Future<void> _onMic() async {
    if (_ui == _ShadowUi.recording || _ui == _ShadowUi.celebrating) return;

    final ok = await _recorder.ensureMicPermission();
    if (!mounted) return;
    if (!ok) {
      setState(() {
        _ui = _ShadowUi.denied;
        _hint = '请让家长打开麦克风，也可以先跳过';
      });
      return;
    }

    setState(() {
      _ui = _ShadowUi.recording;
      _hint = '大声说～';
    });

    final take = await _recorder.recordTake();
    if (!mounted) return;

    if (take == null) {
      setState(() {
        _ui = _ShadowUi.denied;
        _hasClip = false;
        _hint = '这次没录上，没关系，再试或跳过';
      });
      return;
    }

    final passed = _recorder.isSoftPass(take);
    _hasClip = true;

    if (passed || _softFails >= 1) {
      // First soft pass, or second try → always advance with praise.
      setState(() {
        _ui = _ShadowUi.celebrating;
        _hint = passed ? '说得真棒！' : '很棒，我们继续！';
        _softFails = 0;
      });
      await Future<void>.delayed(const Duration(milliseconds: 700));
      if (mounted) widget.onAdvance();
      return;
    }

    setState(() {
      _softFails += 1;
      _ui = _ShadowUi.softRetry;
      _hint = '再轻轻说一次也可以';
    });
  }

  @override
  Widget build(BuildContext context) {
    final targets = widget.step.targets;
    if (targets.isEmpty) {
      return Center(child: BigCTA(onPressed: widget.onAdvance));
    }
    final t = targets[widget.index.clamp(0, targets.length - 1)];
    final recording = _ui == _ShadowUi.recording;
    final denied = _ui == _ShadowUi.denied;

    return Column(
      children: [
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadii.xl),
                child: SizedBox(
                  height: 220,
                  width: 220,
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
              const SizedBox(height: 6),
              VoiceWave(active: recording, size: 44),
              const SizedBox(height: 4),
              Text(
                _hint,
                textAlign: TextAlign.center,
                style: AppFonts.kid(
                  fontSize: 16,
                  color: AppColors.ink700,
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
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircleAction(
                    color: AppColors.sky500,
                    icon: Icons.volume_up_rounded,
                    onTap: recording
                        ? () {}
                        : () => widget.onSpeak(t.audio),
                  ),
                  const SizedBox(width: 20),
                  AnimatedBuilder(
                    animation: _breath,
                    builder: (context, _) {
                      final scale = recording
                          ? 1.05
                          : 1 + _breath.value * 0.08;
                      return Transform.scale(
                        scale: scale,
                        child: CircleAction(
                          color: recording
                              ? AppColors.coral600
                              : AppColors.coral500,
                          icon: recording
                              ? Icons.graphic_eq_rounded
                              : Icons.mic_rounded,
                          size: AppTouch.kidCta(context),
                          glow: true,
                          onTap: recording ? () {} : _onMic,
                        ),
                      );
                    },
                  ),
                  if (_hasClip) ...[
                    const SizedBox(width: 20),
                    CircleAction(
                      color: AppColors.mint500,
                      icon: Icons.play_arrow_rounded,
                      onTap: recording
                          ? () {}
                          : () => _recorder.playLast(),
                    ),
                  ],
                ],
              ),
              if (denied || _ui == _ShadowUi.softRetry) ...[
                const SizedBox(height: 14),
                TextButton(
                  onPressed: widget.onAdvance,
                  child: Text(
                    denied ? '先跳过' : '继续下一张',
                    style: AppFonts.kid(
                      fontSize: 16,
                      color: AppColors.ink500,
                    ),
                  ),
                ),
              ],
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
