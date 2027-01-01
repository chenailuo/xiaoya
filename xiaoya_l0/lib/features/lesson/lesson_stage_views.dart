import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/audio/shadow_recorder.dart';
import '../../core/audio/voice_prompt_player.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_fonts.dart';
import '../../data/models/course_pack.dart';
import '../../widgets/big_cta.dart';
import '../../widgets/safe_asset_image.dart';
import '../../widgets/sticker.dart';
import '../../widgets/picture.dart';
import '../../widgets/story.dart';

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

/// Give the picture most of the space. Landscape phones put the controls
/// beside it so the child never needs to scroll to reach the microphone.
class _LessonFocus extends StatelessWidget {
  const _LessonFocus({
    required this.visual,
    required this.controls,
    this.caption,
  });
  final Widget visual, controls;
  final String? caption;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, b) {
      final wide = b.maxWidth > b.maxHeight * 1.38;
      final controlsBox = Padding(
        padding: EdgeInsets.all(wide ? 10 : 14),
        child: FittedBox(fit: BoxFit.scaleDown, child: controls),
      );
      final hero = Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: AspectRatio(
                  aspectRatio: 1,
                  child: TweenAnimationBuilder<double>(
                    curve: Curves.easeOutBack,
                    duration: const Duration(milliseconds: 500),
                    tween: Tween(begin: .78, end: 1),
                    builder: (_, v, child) =>
                        Transform.scale(scale: v, child: child),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: .75),
                        borderRadius: BorderRadius.circular(46),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x171e6464),
                            blurRadius: 19,
                            offset: Offset(0, 9),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(38),
                        child: visual,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (caption != null)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    caption!,
                    style: AppFonts.display(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: AppColors.ink900,
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
      return wide
          ? Row(
              children: [
                Expanded(flex: 6, child: hero),
                Expanded(flex: 5, child: controlsBox),
              ],
            )
          : Column(
              children: [
                Expanded(child: hero),
                ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: b.maxHeight * .39),
                  child: controlsBox,
                ),
              ],
            );
    },
  );
}

class IntroStageView extends StatefulWidget {
  const IntroStageView({
    this.labels = false,
    super.key,
    required this.step,
    required this.onPlay,
    required this.onNext,
  });
  final bool labels;
  final IntroStep step;
  final Future<void> Function() onPlay;
  final VoidCallback onNext;

  @override
  State<IntroStageView> createState() => _IntroStageViewState();
}

class _IntroStageViewState extends State<IntroStageView> {
  bool _didAdvance = false;
  int _playId = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) repeat();
    });
  }

  Future<void> repeat() async {
    if (_didAdvance) return;
    final id = ++_playId;
    await widget.onPlay();
    if (!mounted || _didAdvance || id != _playId) return;
    await Future<void>.delayed(const Duration(milliseconds: 400));
    if (!mounted || _didAdvance || id != _playId) return;
    _didAdvance = true;
    widget.onNext();
  }

  @override
  Widget build(BuildContext context) => _LessonFocus(
    caption: widget.labels ? widget.step.voiceText ?? "Let's learn!" : null,
    visual: GestureDetector(
      onTap: repeat,
      child: SafeAssetImage(
        fit: BoxFit.contain,
        path: widget.step.image,
        label: '🐥',
      ),
    ),
    controls: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        StoryButton(Icons.volume_up_rounded, '再听一次', repeat, size: 76),
        const SizedBox(width: 24),
        StoryButton(
          Icons.arrow_forward_rounded,
          '下一步',
          () {
            if (!_didAdvance) {
              _didAdvance = true;
              widget.onNext();
            }
          },
          color: AppColors.coral500,
          size: 86,
        ),
      ],
    ),
  );
}

class WordStageView extends StatefulWidget {
  const WordStageView({
    this.labels = false,
    super.key,
    required this.step,
    required this.index,
    required this.onSpeak,
    required this.onNextWord,
    this.playsPerWord = 3,
  });
  final bool labels;
  final WordStep step;
  final int index;
  final Future<void> Function(String? audio) onSpeak;
  final VoidCallback onNextWord;

  /// Play the model audio this many times before advancing.
  final int playsPerWord;

  @override
  State<WordStageView> createState() => _WordStageViewState();
}

class _WordStageViewState extends State<WordStageView> {
  bool _advancing = false;
  int _ticket = 0;
  void next() {
    if (_advancing) return;
    _advancing = true;
    _ticket++;
    widget.onNextWord();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _autoSpeakThenNext());
  }

  @override
  void didUpdateWidget(covariant WordStageView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index != widget.index) {
      _advancing = false;
      WidgetsBinding.instance.addPostFrameCallback((_) => _autoSpeakThenNext());
    }
  }

  Future<void> _autoSpeakThenNext() async {
    if (!mounted || _advancing) return;
    final items = widget.step.displayItems;
    if (items.isEmpty) {
      widget.onNextWord();
      return;
    }
    final item = items[widget.index.clamp(0, items.length - 1)];
    final ticket = ++_ticket;
    bool current() => mounted && !_advancing && ticket == _ticket;
    for (int i = 0; i < widget.playsPerWord.clamp(1, 5); i++) {
      if (!current()) return;
      await widget.onSpeak(item.audio);
      if (!current()) return;
      if (item.example != null) {
        await Future<void>.delayed(const Duration(milliseconds: 230));
        if (!current()) return;
        await widget.onSpeak(item.example!.audio);
      }
      await Future<void>.delayed(const Duration(milliseconds: 450));
    }
    if (current()) next();
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.step.displayItems;
    if (items.isEmpty) {
      return Center(child: BigCTA(onPressed: next));
    }
    final item = items[widget.index.clamp(0, items.length - 1)];
    return _LessonFocus(
      caption: item.example == null
          ? item.en
          : '${item.en} · ${item.example!.en}',
      visual: GestureDetector(
        onTap: _autoSpeakThenNext,
        child: item.example == null
            ? SafeAssetImage(path: item.image, label: item.en)
            : Picture(item.en, example: true, exampleWord: item.example?.en),
      ),
      controls: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          StoryButton(
            Icons.volume_up_rounded,
            '再听一次',
            _autoSpeakThenNext,
            size: 76,
          ),
          const SizedBox(width: 24),
          StoryButton(
            Icons.arrow_forward_rounded,
            '下一个',
            next,
            color: AppColors.coral500,
            size: 88,
          ),
        ],
      ),
    );
  }
}

enum _ShadowUi { idle, recording, denied, softRetry, celebrating }

class ReadStageView extends StatefulWidget {
  const ReadStageView({
    this.labels = false,
    super.key,
    required this.step,
    required this.index,
    required this.onSpeak,
    required this.onAdvance,
    this.onTake,
    this.recorder,
    this.promptPlayer,
  });
  final bool labels;
  final ReadAloudStep step;
  final int index;
  final Future<void> Function(String? audio) onSpeak;
  final VoidCallback onAdvance;
  final VoidCallback? onTake;
  final ShadowRecorder? recorder;
  final VoicePromptPlayer? promptPlayer;

  @override
  State<ReadStageView> createState() => _ReadStageViewState();
}

class _ReadStageViewState extends State<ReadStageView>
    with TickerProviderStateMixin {
  late final AnimationController _breath = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat(reverse: true);

  late final AnimationController _praise = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
  );

  ShadowRecorder? _instance;
  ShadowRecorder get _recorder =>
      widget.recorder ?? (_instance ??= ShadowRecorder());
  late final VoicePromptPlayer _prompts;
  late final bool _ownsPrompts;

  _ShadowUi _ui = _ShadowUi.idle;
  int _softFails = 0;
  bool _hasClip = false;

  /// Short, pressure-free; prefer icons over long sentences.
  String _hint = '👉 🎤';

  @override
  void initState() {
    super.initState();
    final injectedPlayer = widget.promptPlayer;
    _ownsPrompts = injectedPlayer == null;
    _prompts = injectedPlayer ?? VoicePromptPlayer();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _playModel();
    });
  }

  Timer? _advance;
  bool _leaving = false;
  void advance() {
    if (!mounted || _leaving) return;
    _advance?.cancel();
    _model++;
    _leaving = true;
    widget.onAdvance();
  }

  void waitForChild() {
    _advance?.cancel();
    if (!mounted ||
        _leaving ||
        _ui == _ShadowUi.recording ||
        _ui == _ShadowUi.celebrating) {
      return;
    }
    _advance = Timer(const Duration(seconds: 8), () {
      if (!mounted) return;
      if (WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed ||
          ModalRoute.isCurrentOf(context) != true) {
        waitForChild();
      } else {
        advance();
      }
    });
  }

  int _model = 0;
  Future<void> _playModel() async {
    _advance?.cancel();
    final id = ++_model;
    final targets = widget.step.targets;
    if (targets.isEmpty) return;
    final t = targets[widget.index.clamp(0, targets.length - 1)];
    // Model the word first so kids hear the teaching pronunciation.
    await _prompts.playAsset(t.audio);
    if (!mounted || id != _model) return;
    await _prompts.playAsset('audio/prompts/say_with_me.wav');
    if (mounted && id == _model) waitForChild();
  }

  @override
  void dispose() {
    _advance?.cancel();
    _breath.dispose();
    _praise.dispose();
    _instance?.dispose();
    if (_ownsPrompts) {
      _prompts.dispose();
    }
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant ReadStageView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index != widget.index) {
      setState(() {
        _ui = _ShadowUi.idle;
        _leaving = false;
        _softFails = 0;
        _hasClip = false;
        _hint = '👉 🎤';
      });
      _praise.value = 0;
      _playModel();
    }
  }

  Future<void> _onMic() async {
    if (_ui == _ShadowUi.recording || _ui == _ShadowUi.celebrating) return;

    _advance?.cancel();
    _model++;
    setState(() => _ui = _ShadowUi.recording);
    await _prompts.stop();
    if (!mounted) return;
    final ok = await _recorder.ensureMicPermission();
    if (!mounted) return;
    if (!ok) {
      setState(() {
        _ui = _ShadowUi.denied;
        _hint = '家长开一下麦，或点跳过～';
      });
      waitForChild();
      return;
    }

    setState(() {
      _ui = _ShadowUi.recording;
      _hint = '🎙️ …';
    });

    final take = await _recorder.recordTake();
    if (!mounted) return;

    if (take == null) {
      setState(() {
        _ui = _ShadowUi.denied;
        _hasClip = false;
        _hint = '没关系，再试或跳过';
      });
      waitForChild();
      return;
    }

    widget.onTake?.call();
    final passed = _recorder.isSoftPass(take);
    _hasClip = true;

    if (passed || _softFails >= 1) {
      setState(() {
        _ui = _ShadowUi.celebrating;
        _hint = passed ? '🌟 真棒' : '💛 继续';
        _softFails = 0;
      });
      _praise.forward(from: 0);
      await _prompts.playAsset(
        passed
            ? 'audio/rewards/great_job.wav'
            : 'audio/rewards/you_are_great.wav',
      );
      await Future<void>.delayed(const Duration(milliseconds: 380));
      if (mounted) advance();
      return;
    }

    setState(() {
      _softFails += 1;
      _ui = _ShadowUi.softRetry;
      _hint = '再轻轻说～';
    });
    await _prompts.playAsset('audio/prompts/nice_try.wav');
    if (mounted) waitForChild();
  }

  @override
  Widget build(BuildContext context) {
    final targets = widget.step.targets;
    if (targets.isEmpty) {
      return Center(child: BigCTA(onPressed: widget.onAdvance));
    }
    final t = targets[widget.index.clamp(0, targets.length - 1)];
    final recording = _ui == _ShadowUi.recording;
    final celebrating = _ui == _ShadowUi.celebrating;

    final ready = !recording && !celebrating;
    return _LessonFocus(
      caption: t.en,
      visual: GestureDetector(
        onTap: ready ? _playModel : null,
        child: Stack(
          fit: StackFit.expand,
          children: [
            SafeAssetImage(path: t.image, label: t.en),
            if (celebrating)
              Center(
                child: ScaleTransition(
                  scale: CurvedAnimation(
                    parent: _praise,
                    curve: Curves.elasticOut,
                  ),
                  child: const Icon(
                    Icons.favorite_rounded,
                    size: 122,
                    color: AppColors.coral500,
                  ),
                ),
              ),
          ],
        ),
      ),
      controls: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.labels || _ui == _ShadowUi.idle)
            Text(_hint, style: AppFonts.kid(fontSize: 20)),
          const SizedBox(height: 12),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              StoryButton(
                Icons.volume_up_rounded,
                '听示范',
                () => ready ? _playModel() : null,
                size: 70,
              ),
              const SizedBox(width: 22),
              AnimatedBuilder(
                animation: _breath,
                builder: (_, child) => Transform.scale(
                  scale: 1 + .074 * _breath.value,
                  child: child,
                ),
                child: StoryButton(
                  recording
                      ? Icons.graphic_eq_rounded
                      : celebrating
                      ? Icons.favorite_rounded
                      : _ui == _ShadowUi.denied
                      ? Icons.mic_off_rounded
                      : Icons.mic_rounded,
                  '跟着说',
                  _onMic,
                  size: 100,
                  color: recording
                      ? AppColors.coral600
                      : const Color(0xff8662d7),
                ),
              ),
              if (_hasClip && ready) ...[
                const SizedBox(width: 22),
                StoryButton(Icons.hearing_rounded, '听自己的声音', () async {
                  _advance?.cancel();
                  await _recorder.playLast();
                  if (mounted) waitForChild();
                }, size: 68),
              ],
              const SizedBox(width: 22),
              Opacity(
                opacity: ready ? 1 : .35,
                child: StoryButton(
                  Icons.arrow_forward_rounded,
                  '下一步',
                  () {
                    if (ready) advance();
                  },
                  size: 76,
                  color: AppColors.coral500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (int i = 0; i < targets.length; i++)
                Padding(
                  padding: const EdgeInsets.all(4),
                  child: CircleAvatar(
                    radius: i == widget.index ? 8 : 6,
                    backgroundColor: i <= widget.index
                        ? AppColors.teal400
                        : AppColors.sky100,
                  ),
                ),
            ],
          ),
        ],
      ),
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
              child: FittedBox(
                fit: BoxFit.scaleDown,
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
                        child: GardenSticker(step.sticker!),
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
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 28),
              child: BigCTA(
                icon: showStars
                    ? (step.sticker == null
                          ? Icons.home_rounded
                          : Icons.local_florist_rounded)
                    : Icons.star_rounded,
                onPressed: showStars ? onHome : onClaim,
                semanticLabel: showStars
                    ? (step.sticker == null ? '回首页' : '去花园')
                    : '领取星星',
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
