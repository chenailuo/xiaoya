import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/audio/voice_prompt_player.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/course_pack.dart';
import '../../data/providers.dart';
import '../../widgets/stage_dots.dart';
import 'lesson_stage_views.dart';

class LessonPlayerPage extends ConsumerStatefulWidget {
  const LessonPlayerPage({
    super.key,
    required this.lessonId,
    this.focusGame = false,
    this.initialStep,
    this.initialWordIndex,
    this.autoClaim = false,
  });
  final String lessonId;
  /// 玩玩学入口：直接跳到游戏段（index 3），不记新课进度直到发奖。
  final bool focusGame;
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

  Future<void> _finishLesson(Lesson lesson, Unit unit, RewardStep reward) async {
    if (_rewardClaimed) return;
    _rewardClaimed = true;
    await ref.read(progressRepositoryProvider).completeLesson(
          lessonId: lesson.lessonId,
          unitId: unit.unitId,
          stars: reward.stars,
          stickerId: reward.sticker,
        );
    ref.invalidate(todayPlanProvider);
    setState(() => _showStars = true);
    await _starPop.forward(from: 0);
    _confetti.forward(from: 0);
  }

  void _next(int max) {
    if (_stepIndex < max - 1) {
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
            final step = steps[_stepIndex.clamp(0, steps.length - 1)];
            return Column(
              children: [
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Row(
                    children: [
                      LessonRoundIcon(
                        icon: Icons.close_rounded,
                        onTap: () => context.pop(),
                      ),
                      const Spacer(),
                      StageDots(total: steps.length, current: _stepIndex),
                      const Spacer(),
                      LessonRoundIcon(
                        icon: Icons.volume_up_rounded,
                        onTap: () {
                          switch (step) {
                            case IntroStep s:
                              _player.playAsset(
                                s.audio,
                                fallback: 'audio/prompts/lets_learn.wav',
                              );
                            case WordStep s:
                              final items = s.displayItems;
                              if (items.isEmpty) return;
                              final item = items[
                                  _wordIndex.clamp(0, items.length - 1)];
                              _player.playAsset(item.audio);
                            case ReadAloudStep s:
                              if (s.targets.isEmpty) return;
                              final t = s.targets[
                                  _readIndex.clamp(0, s.targets.length - 1)];
                              _player.playAsset(t.audio);
                            default:
                              break;
                          }
                        },
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 280),
                    child: KeyedSubtree(
                      key: ValueKey('$_stepIndex-$_wordIndex-$_readIndex'),
                      child: switch (step) {
                        IntroStep s => IntroStageView(
                            step: s,
                            onPlay: () => _player.playAsset(
                              s.audio,
                              fallback: 'audio/prompts/lets_learn.wav',
                            ),
                            onNext: () => _next(steps.length),
                          ), // intro auto-advances after audio
                        WordStep s => WordStageView(
                            step: s,
                            index: _wordIndex,
                            playsPerWord: 3,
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
                            step: s,
                            index: _readIndex,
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
                            step: s,
                            onDone: () => _next(steps.length),
                          ),
                        RewardStep s => Builder(
                            builder: (context) {
                              // Always auto-claim so kids don't keep tapping.
                              if (!_rewardClaimed) {
                                final nav = GoRouter.of(context);
                                WidgetsBinding.instance
                                    .addPostFrameCallback((_) async {
                                  await _finishLesson(lesson, unit, s);
                                  await Future<void>.delayed(
                                    const Duration(milliseconds: 1600),
                                  );
                                  if (!mounted) return;
                                  ref.invalidate(todayPlanProvider);
                                  nav.go('/today');
                                });
                              }
                              return RewardStageView(
                                step: s,
                                showStars: _showStars,
                                starPop: _starPop,
                                confetti: _confetti,
                                onClaim: () =>
                                    _finishLesson(lesson, unit, s),
                                onHome: () {
                                  ref.invalidate(todayPlanProvider);
                                  context.go('/today');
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
