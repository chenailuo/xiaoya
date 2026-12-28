import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/audio/voice_prompt_player.dart';
import '../play/quiz.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/course_pack.dart';
import '../../data/providers.dart';
import '../../widgets/stage_dots.dart';
import 'lesson_stage_views.dart';
import 'listening_game.dart';
import 'bear_lesson.dart';

class LessonPlayerPage extends ConsumerStatefulWidget {
  const LessonPlayerPage({
    super.key,
    required this.lessonId,
    this.focusGame = false,
    this.review = false,
    this.initialStep,
    this.initialWordIndex,
    this.autoClaim = false,
  });
  final String lessonId;

  /// 玩玩学入口：直接跳到游戏段（index 3），不记新课进度直到发奖。
  final bool focusGame;
  final bool review;

  /// Optional absolute step index (AUTO_WALK / deep link).
  final int? initialStep;

  /// Jump into word step at this index (from theme word strip).
  final int? initialWordIndex;

  /// When true and on reward step, claim stars once after first frame.
  final bool autoClaim;

  @override
  ConsumerState<LessonPlayerPage> createState() => _LessonPlayerPageState();
}

class _LessonPlayerPageState extends ConsumerState<LessonPlayerPage>
    with TickerProviderStateMixin {
  late int _stepIndex;
  int _wordIndex = 0;
  int _readIndex = 0;
  bool _rewardClaimed = false;
  bool _showStars = false;
  final _player = VoicePromptPlayer();
  late final AnimationController _starPop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  );
  late final AnimationController _confetti = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );

  @override
  void initState() {
    super.initState();
    if (widget.initialStep != null) {
      _stepIndex = widget.initialStep!;
    } else if (widget.focusGame) {
      _stepIndex = 3;
    } else if (widget.initialWordIndex != null) {
      // Skip intro → land on word teaching for the tapped card.
      _stepIndex = 1;
      _wordIndex = widget.initialWordIndex!;
    } else {
      _stepIndex = 0;
    }
  }

  @override
  void didUpdateWidget(covariant LessonPlayerPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialStep != null &&
        widget.initialStep != oldWidget.initialStep) {
      setState(() {
        _stepIndex = widget.initialStep!;
        _wordIndex = widget.initialWordIndex ?? 0;
        _readIndex = 0;
      });
    } else if (widget.initialWordIndex != null &&
        widget.initialWordIndex != oldWidget.initialWordIndex) {
      setState(() {
        _stepIndex = 1;
        _wordIndex = widget.initialWordIndex!;
        _readIndex = 0;
      });
    }
  }

  @override
  void dispose() {
    _starPop.dispose();
    _confetti.dispose();
    _player.dispose();
    super.dispose();
  }

  Future<void> _finishLesson(
    Lesson lesson,
    Unit unit,
    RewardStep reward,
  ) async {
    if (_rewardClaimed) return;
    _rewardClaimed = true;
    await ref
        .read(progressRepositoryProvider)
        .completeLesson(
          lessonId: lesson.lessonId,
          unitId: unit.unitId,
          stars: reward.stars,
          stickerId: reward.sticker,
          minutesSpent: 0,
        );
    if (!mounted) return;
    ref.invalidate(todayPlanProvider);
    final praise = _player.playAsset(
      'audio/book/great_job.wav',
      fallback: reward.encourageAudio,
    );
    setState(() => _showStars = true);
    await _starPop.forward(from: 0);
    if (!mounted) return;
    _confetti.forward(from: 0);
    await praise;
    await Future<void>.delayed(const Duration(milliseconds: 1600));
    if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
    if (widget.review || widget.focusGame) {
      context.go('/play');
      return;
    }
    final plan = await ref.read(todayPlanProvider.future);
    if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
    if (plan.softCapHit) {
      context.go('/today');
    } else if (plan.todayComplete || plan.nextLessonId == null) {
      ref.read(bookVoice).playAsset('audio/book/tap_a_picture.wav');
      context.go('/play');
    } else {
      context.pushReplacement('/lesson/${plan.nextLessonId}');
    }
  }

  void _observe(String word, bool correct, bool helped) {
    ref.read(progressRepositoryProvider).recordChoice(word, correct, helped);
  }

  void _next(int max) {
    if (_stepIndex < max - 1) {
      _player.stop();
      setState(() {
        _stepIndex++;
        _wordIndex = 0;
        _readIndex = 0;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final curriculum = ref.watch(curriculumProvider);
    final labels =
        ref.watch(profileProvider).valueOrNull?.childTextLabels ?? false;
    final microphone = ref.watch(profileProvider).valueOrNull?.readAloudEnabled;
    return DecoratedBox(
      decoration: const BoxDecoration(gradient: AppColors.kidGradient),
      child: SafeArea(
        child: curriculum.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('$e')),
          data: (bundle) {
            final unit = bundle.pack.findUnitForLesson(widget.lessonId);
            final lesson = bundle.pack.findLesson(widget.lessonId);
            if (unit == null || lesson == null) {
              return Center(child: Text('找不到课时 ${widget.lessonId}'));
            }
            final steps = lesson.steps;
            if (widget.lessonId == 'u_body_l1' && _stepIndex == 0) {
              return BearLesson(
                onChoice: _observe,
                onExit: () => context.go('/today'),
                onDone: () => setState(() => _stepIndex = 4),
              );
            }
            final step = steps[_stepIndex.clamp(0, steps.length - 1)];
            if (step is ReadAloudStep && microphone != true) {
              if (microphone == false) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted &&
                      _stepIndex < steps.length &&
                      steps[_stepIndex] == step) {
                    _next(steps.length);
                  }
                });
              }
              return const Center(child: CircularProgressIndicator());
            }
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  child: Row(
                    children: [
                      LessonRoundIcon(
                        icon: Icons.close_rounded,
                        onTap: () => context.canPop()
                            ? context.pop()
                            : context.go('/today'),
                      ),
                      const Spacer(),
                      StageDots(total: steps.length, current: _stepIndex),
                      const Spacer(),
                      const SizedBox(width: 52),
                    ],
                  ),
                ),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 160),
                    layoutBuilder: (current, previous) =>
                        current ?? const SizedBox.shrink(),
                    child: KeyedSubtree(
                      key: ValueKey('$_stepIndex-$_wordIndex-$_readIndex'),
                      child: switch (step) {
                        IntroStep s => IntroStageView(
                          labels: labels,
                          step: s,
                          onPlay: () => _player.playAsset(
                            s.audio,
                            fallback: 'audio/prompts/lets_learn.wav',
                          ),
                          onNext: () => _next(steps.length),
                        ), // intro auto-advances after audio
                        WordStep s => WordStageView(
                          labels: labels,
                          step: s,
                          index: _wordIndex,
                          playsPerWord: 2,
                          onSpeak: _player.playAsset,
                          onNextWord: () {
                            final items = s.displayItems;
                            if (_wordIndex < items.length - 1) {
                              setState(() => _wordIndex++);
                            } else {
                              _next(steps.length);
                            }
                          },
                        ),
                        ReadAloudStep s => ReadStageView(
                          labels: labels,
                          step: s,
                          index: _readIndex,
                          onTake: () => ref
                              .read(activityLogProvider)
                              .complete(
                                'record',
                                'lesson_${widget.lessonId}_$_readIndex',
                              ),
                          onSpeak: _player.playAsset,
                          promptPlayer: _player,
                          onAdvance: () {
                            if (_readIndex < s.targets.length - 1) {
                              setState(() => _readIndex++);
                            } else {
                              _next(steps.length);
                            }
                          },
                        ),
                        GameStep s => GameStageView(
                          onChoice: _observe,
                          step: s,
                          onDone: () => _next(steps.length),
                        ),
                        RewardStep s => Builder(
                          builder: (context) {
                            // Always auto-claim so kids don't keep tapping.
                            if (!_rewardClaimed) {
                              WidgetsBinding.instance.addPostFrameCallback((_) {
                                if (mounted) _finishLesson(lesson, unit, s);
                              });
                            }
                            return RewardStageView(
                              step: s,
                              showStars: _showStars,
                              starPop: _starPop,
                              confetti: _confetti,
                              onClaim: () => _finishLesson(lesson, unit, s),
                              onHome: () {
                                ref.invalidate(todayPlanProvider);
                                context.go(
                                  s.sticker == null ? '/today' : '/garden',
                                );
                              },
                            );
                          },
                        ),
                      },
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
