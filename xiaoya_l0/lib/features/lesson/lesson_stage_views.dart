import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/audio/shadow_recorder.dart';
import '../../core/audio/voice_prompt_player.dart';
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

class IntroStageView extends StatefulWidget {
  const IntroStageView({
    super.key,
    required this.step,
    required this.onPlay,
    required this.onNext,
  });
  final IntroStep step;
  final Future<void> Function() onPlay;
  final VoidCallback onNext;

  @override
  State<IntroStageView> createState() => _IntroStageViewState();
}

class _IntroStageViewState extends State<IntroStageView> {
  bool _didAdvance = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      await widget.onPlay();
      if (!mounted || _didAdvance) return;
      await Future<void>.delayed(const Duration(milliseconds: 400));
      if (!mounted || _didAdvance) return;
      _didAdvance = true;
      widget.onNext();
    });
  }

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
                    child: SafeAssetImage(path: widget.step.image, label: '🐥'),
                  ),
                ),
                const SizedBox(height: 16),
                GestureDetector(
                  onTap: () => widget.onPlay(),
                  child: const VoiceWave(size: 64),
                ),
                Text(
                  widget.step.voiceText ?? "Let's learn!",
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
          child: BigCTA(onPressed: widget.onNext),
        ),
      ],
    );
  }
}

class WordStageView extends StatefulWidget {
  const WordStageView({
    super.key,
    required this.step,
    required this.index,
    required this.onSpeak,
    required this.onNextWord,
    this.playsPerWord = 3,
  });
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
    final times = widget.playsPerWord.clamp(1, 5);
    for (var i = 0; i < times; i++) {
      if (!mounted || _advancing) return;
      await widget.onSpeak(item.audio);
      if (!mounted || _advancing) return;
      await Future<void>.delayed(const Duration(milliseconds: 450));
    }
    if (!mounted || _advancing) return;
    _advancing = true;
    widget.onNextWord();
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.step.displayItems;
    if (items.isEmpty) {
      return Center(child: BigCTA(onPressed: widget.onNextWord));
    }
    final item = items[widget.index.clamp(0, items.length - 1)];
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
                onTap: () => widget.onSpeak(item.audio),
              ),
              const SizedBox(width: 24),
              BigCTA(onPressed: widget.onNextWord),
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
    this.promptPlayer,
  });
  final ReadAloudStep step;
  final int index;
  final Future<void> Function(String? audio) onSpeak;
  final VoidCallback onAdvance;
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

  late final ShadowRecorder _recorder;
  late final bool _ownsRecorder;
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
    final injected = widget.recorder;
    _ownsRecorder = injected == null;
    _recorder = injected ?? ShadowRecorder();
    final injectedPlayer = widget.promptPlayer;
    _ownsPrompts = injectedPlayer == null;
    _prompts = injectedPlayer ?? VoicePromptPlayer();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _playModel();
    });
  }

  Future<void> _playModel() async {
    final targets = widget.step.targets;
    if (targets.isEmpty) return;
    final t = targets[widget.index.clamp(0, targets.length - 1)];
    // Model the word first so kids hear the teaching pronunciation.
    await _prompts.playAsset(t.audio);
    if (!mounted) return;
    await _prompts.playAsset('audio/prompts/say_with_me.wav');
  }

  @override
  void dispose() {
    _breath.dispose();
    _praise.dispose();
    if (_ownsRecorder) {
      _recorder.dispose();
    }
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

    final ok = await _recorder.ensureMicPermission();
    if (!mounted) return;
    if (!ok) {
      setState(() {
        _ui = _ShadowUi.denied;
        _hint = '家长开一下麦，或点跳过～';
      });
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
      return;
    }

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
      if (mounted) widget.onAdvance();
      return;
    }

    setState(() {
      _softFails += 1;
      _ui = _ShadowUi.softRetry;
      _hint = '再轻轻说～';
    });
    await _prompts.playAsset('audio/prompts/nice_try.wav');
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
    final denied = _ui == _ShadowUi.denied;
    final micSize = AppTouch.kidCta(context) * 1.22;
    final sideSize = AppTouch.kidCta(context) * 0.92;

    return Column(
      children: [
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadii.xl),
                    child: SizedBox(
                      height: 200,
                      width: 200,
                      child: SafeAssetImage(path: t.image, label: t.en),
                    ),
                  ),
                  if (celebrating)
                    ScaleTransition(
                      scale: CurvedAnimation(
                        parent: _praise,
                        curve: Curves.elasticOut,
                      ),
                      child: Container(
                        width: 88,
                        height: 88,
                        decoration: BoxDecoration(
                          color: AppColors.teal400.withValues(alpha: 0.92),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.teal400.withValues(alpha: 0.45),
                              blurRadius: 24,
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.favorite_rounded,
                          color: Colors.white,
                          size: 44,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                t.en,
                style: AppFonts.display(
                  fontSize: 34,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              VoiceWave(active: recording, size: 56),
              const SizedBox(height: 6),
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 180),
                style: AppFonts.kid(
                  fontSize: celebrating ? 22 : 18,
                  color: celebrating
                      ? AppColors.teal600
                      : recording
                          ? AppColors.coral600
                          : AppColors.ink700,
                ),
                child: Text(_hint, textAlign: TextAlign.center),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  targets.length,
                  (i) => AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 5),
                    width: i == widget.index ? 16 : 12,
                    height: i == widget.index ? 16 : 12,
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
          padding: const EdgeInsets.only(bottom: 24),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircleAction(
                    color: AppColors.sky500,
                    icon: Icons.volume_up_rounded,
                    size: sideSize,
                    onTap: recording || celebrating
                        ? () {}
                        : () => widget.onSpeak(t.audio),
                  ),
                  const SizedBox(width: 22),
                  AnimatedBuilder(
                    animation: _breath,
                    builder: (context, _) {
                      final scale = recording
                          ? 1.08 + _breath.value * 0.06
                          : celebrating
                              ? 1.0
                              : 1 + _breath.value * 0.1;
                      return Transform.scale(
                        scale: scale,
                        child: CircleAction(
                          color: recording
                              ? AppColors.coral600
                              : celebrating
                                  ? AppColors.teal400
                                  : AppColors.coral500,
                          icon: recording
                              ? Icons.graphic_eq_rounded
                              : celebrating
                                  ? Icons.favorite_rounded
                                  : Icons.mic_rounded,
                          size: micSize,
                          glow: true,
                          onTap: recording || celebrating ? () {} : _onMic,
                        ),
                      );
                    },
                  ),
                  const SizedBox(width: 22),
                  // Keep layout stable: placeholder or replay.
                  if (_hasClip && !celebrating)
                    CircleAction(
                      color: AppColors.mint500,
                      icon: Icons.play_arrow_rounded,
                      size: sideSize,
                      onTap: recording
                          ? () {}
                          : () => _recorder.playLast(),
                    )
                  else
                    SizedBox(width: sideSize, height: sideSize),
                ],
              ),
              if (denied || _ui == _ShadowUi.softRetry) ...[
                const SizedBox(height: 12),
                Semantics(
                  button: true,
                  label: '跳过',
                  child: GestureDetector(
                    onTap: widget.onAdvance,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 22,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surface.withValues(alpha: 0.9),
                        borderRadius: BorderRadius.circular(AppRadii.pill),
                        border: Border.all(
                          color: AppColors.ink300.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Icon(
                        Icons.skip_next_rounded,
                        size: 32,
                        color: AppColors.ink500,
                      ),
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
  final _prompts = VoicePromptPlayer();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _speakPrompt());
  }

  @override
  void dispose() {
    _prompts.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> _asMaps(dynamic raw) {
    if (raw is! List) return const [];
    return raw.map((e) {
      if (e is Map<String, dynamic>) return e;
      if (e is Map) return Map<String, dynamic>.from(e);
      return <String, dynamic>{};
    }).toList();
  }

  /// Curriculum uses choices / pairs / left — not a single "options" key.
  List<Map<String, dynamic>> get _options {
    final c = widget.step.config;
    final fromChoices = _asMaps(c['choices']);
    if (fromChoices.isNotEmpty) return fromChoices;
    final fromPairs = _asMaps(c['pairs']);
    if (fromPairs.isNotEmpty) return fromPairs;
    final fromLeft = _asMaps(c['left']);
    if (fromLeft.isNotEmpty) return fromLeft;
    return _asMaps(c['options'] ?? c['cards']);
  }

  String? get _targetId {
    final c = widget.step.config;
    final targets = _asMaps(c['targets']);
    if (targets.isNotEmpty) {
      final a = targets.first['answer'] ?? targets.first['id'];
      if (a != null) return '$a';
    }
    if (c['targetId'] != null) return '${c['targetId']}';
    final opts = _options;
    if (opts.isNotEmpty) return '${opts.first['id'] ?? opts.first['en']}';
    return null;
  }

  Map<String, dynamic>? get _targetOption {
    final id = _targetId;
    if (id == null) return null;
    for (final o in _options) {
      if ('${o['id']}' == id || '${o['en']}' == id) return o;
    }
    return null;
  }

  String? get _targetWordAudio {
    final opt = _targetOption;
    final fromOpt = opt?['audio'] as String?;
    if (fromOpt != null && fromOpt.isNotEmpty) return fromOpt;
    final id = _targetId;
    if (id == null || id.isEmpty) return null;
    return 'audio/words/$id.mp3';
  }

  Future<void> _speakPrompt() async {
    if (!mounted || _won) return;
    final c = widget.step.config;
    final prompt = c['promptAudio'] as String?;
    final wordAudio = _targetWordAudio;
    // Kids cannot read: always voice the target. Prefer "Find X" prompt,
    // then speak the word itself so they know what to tap.
    if (prompt != null && prompt.isNotEmpty) {
      await _prompts.playAsset(prompt, fallback: wordAudio);
      if (!mounted || _won) return;
      // Reinforce with the bare word after a find_* prompt.
      if (wordAudio != null && wordAudio != prompt) {
        await Future<void>.delayed(const Duration(milliseconds: 280));
        if (!mounted || _won) return;
        await _prompts.playAsset(wordAudio);
      }
      return;
    }
    await _prompts.playAsset(wordAudio);
  }

  @override
  Widget build(BuildContext context) {
    final options = _options;
    final target = _targetId;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Column(
            children: [
              Text(
                switch (widget.step.gameType) {
                  'flip_cards' => '🃏',
                  'match_pairs' => '🔗',
                  _ => '🔍',
                },
                style: const TextStyle(fontSize: 34),
              ),
              const SizedBox(height: 4),
              // No literacy: big speaker is the prompt, not English/Chinese text.
              Material(
                color: AppColors.sky50,
                borderRadius: BorderRadius.circular(AppRadii.pill),
                child: InkWell(
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                  onTap: _won ? null : _speakPrompt,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 10,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.volume_up_rounded,
                          color: AppColors.sky500,
                          size: 28,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '听一听，再点图',
                          style: AppFonts.display(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppColors.ink900,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: options.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '这关还在准备中',
                        style: AppFonts.parent(color: AppColors.ink500),
                      ),
                      const SizedBox(height: 16),
                      BigCTA(
                        onPressed: widget.onDone,
                        semanticLabel: '下一关',
                      ),
                    ],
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
                    final isCorrect = target != null &&
                        (id == target ||
                            '${opt['id']}' == target ||
                            '${opt['en']}' == target);
                    final selectedWrong = _wrongId == id;
                    final selectedGood = _won && isCorrect;
                    return GestureDetector(
                      onTap: _won
                          ? null
                          : () async {
                              if (isCorrect) {
                                setState(() => _won = true);
                                await _prompts.playAsset(
                                  opt['audio'] as String?,
                                  fallback: 'audio/words/$id.mp3',
                                );
                                if (!mounted) return;
                                Future.delayed(
                                  const Duration(milliseconds: 450),
                                  widget.onDone,
                                );
                              } else {
                                setState(() => _wrongId = id);
                                await _prompts.playAsset(
                                  'audio/prompts/nice_try.wav',
                                );
                                if (!mounted) return;
                                Future.delayed(
                                  const Duration(milliseconds: 450),
                                  () {
                                    if (mounted) {
                                      setState(() => _wrongId = null);
                                      _speakPrompt();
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
