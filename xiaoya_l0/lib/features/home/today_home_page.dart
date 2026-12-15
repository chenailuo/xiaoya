import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants.dart';
import '../../core/theme_preview.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_fonts.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/course_pack.dart';
import '../../data/providers.dart';
import '../../data/repositories/plan_engine.dart';
import '../../widgets/big_cta.dart';
import '../../widgets/stage_dots.dart';
import '../../widgets/voice_wave.dart';

class TodayHomePage extends ConsumerWidget {
  const TodayHomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final planAsync = ref.watch(todayPlanProvider);
    final rewardsAsync = ref.watch(rewardsProvider);
    final size = MediaQuery.sizeOf(context);
    final wide = size.shortestSide >= 600 && size.width > size.height * 0.85;

    return DecoratedBox(
      decoration: const BoxDecoration(gradient: AppColors.kidGradient),
      child: SafeArea(
        child: planAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('$e')),
          data: (plan) {
            final stars = rewardsAsync.valueOrNull?.starsTotal ?? 0;
            final current = plan.unitProgress
                .where((u) => u.isCurrent)
                .firstOrNull;
            final pack = ref.watch(coursePackProvider).valueOrNull;
            final nextLesson = plan.nextLessonId == null
                ? null
                : pack?.findLesson(plan.nextLessonId!);
            final lessonWords = <String>[];
            if (nextLesson != null) {
              for (final step in nextLesson.steps) {
                if (step is WordStep) {
                  for (final w in step.displayItems) {
                    if (w.en.isNotEmpty) lessonWords.add(w.en);
                  }
                  break;
                }
              }
            }

            return Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Column(
                children: [
                  Row(
                    children: [
                      _MascotStarChip(stars: stars),
                      const Spacer(),
                      IconButton(
                        tooltip: '家长',
                        onPressed: () => context.push('/parent/gate'),
                        icon: const Icon(Icons.settings_rounded, size: 26),
                        style: IconButton.styleFrom(
                          backgroundColor:
                              AppColors.surface.withValues(alpha: 0.92),
                          minimumSize: const Size(48, 48),
                        ),
                      ),
                    ],
                  ),
                  if (plan.softCapHit)
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: _SoftCapBanner(),
                    ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: wide
                        ? Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(
                                flex: 3,
                                child: _HeroCard(
                                  unit: current,
                                  fallbackTitle: 'All done!',
                                  lessonWords: lessonWords,
                                  onTap: plan.nextLessonId == null
                                      ? null
                                      : () => context.push(
                                            '/lesson/${plan.nextLessonId}',
                                          ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                flex: 2,
                                child: _SidePanel(plan: plan),
                              ),
                            ],
                          )
                        : Column(
                            children: [
                              Expanded(
                                flex: 5,
                                child: _HeroCard(
                                  unit: current,
                                  fallbackTitle: 'All done!',
                                  lessonWords: lessonWords,
                                  onTap: plan.nextLessonId == null
                                      ? null
                                      : () => context.push(
                                            '/lesson/${plan.nextLessonId}',
                                          ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              _SidePanel(plan: plan),
                            ],
                          ),
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      '主题墙 · 点卡片就能学（不用先读完）',
                      style: AppFonts.parent(
                        color: AppColors.ink500,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  _ThemeWall(plan: plan),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _MascotStarChip extends StatefulWidget {
  const _MascotStarChip({required this.stars});
  final int stars;

  @override
  State<_MascotStarChip> createState() => _MascotStarChipState();
}

class _MascotStarChipState extends State<_MascotStarChip>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (_, child) {
        final dy = (_c.value - 0.5) * 5;
        return Transform.translate(offset: Offset(0, dy), child: child);
      },
      child: Container(
        padding: const EdgeInsets.fromLTRB(8, 6, 14, 6),
        decoration: BoxDecoration(
          color: AppColors.surface.withValues(alpha: 0.95),
          borderRadius: BorderRadius.circular(AppRadii.pill),
          boxShadow: [
            BoxShadow(
              color: AppColors.sky500.withValues(alpha: 0.12),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.sun300,
                borderRadius: BorderRadius.circular(AppRadii.md),
              ),
              alignment: Alignment.center,
              child: const Text('🐥', style: TextStyle(fontSize: 26)),
            ),
            const SizedBox(width: 10),
            const Text('★',
                style: TextStyle(color: AppColors.star, fontSize: 20)),
            const SizedBox(width: 4),
            Text(
              '${widget.stars}',
              style: AppFonts.kid(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.ink900,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SoftCapBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.sun300.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(AppRadii.md),
      ),
      child: Text(
        AppConstants.softCapHintZh,
        style: AppFonts.parent(
          fontWeight: FontWeight.w600,
          color: AppColors.ink700,
          fontSize: 14,
        ),
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({
    required this.unit,
    required this.fallbackTitle,
    required this.lessonWords,
    this.onTap,
  });
  final UnitProgress? unit;
  final String fallbackTitle;
  final List<String> lessonWords;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final title = unit?.title ?? fallbackTitle;
    // Show THIS lesson's words (e.g. eye · nose), not the whole theme grid —
    // kids otherwise think tapping mouth/hand should teach that word.
    final wordLine =
        lessonWords.isEmpty ? '点大按钮开始' : '本课：${lessonWords.join(' · ')}';
    // Prefer theme emojis matched loosely: use first N theme emojis for N words.
    final themeEmojis =
        ThemePreview.emojis[unit?.unitId] ?? const ['🐥', '⭐', '🌈'];
    final showEmojis = lessonWords.isEmpty
        ? themeEmojis
        : themeEmojis.take(lessonWords.length.clamp(1, 6)).toList();
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadii.xl),
        onTap: onTap,
        child: Ink(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadii.xl),
            boxShadow: [
              BoxShadow(
                color: AppColors.ink900.withValues(alpha: 0.1),
                blurRadius: 28,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Column(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 14, 14, 6),
                  child: _EmojiGrid(emojis: showEmojis),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 4, 14, 14),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.sky50,
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                  ),
                  child: Row(
                    children: [
                      const VoiceWave(size: 36),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: AppFonts.display(
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                                color: AppColors.ink900,
                              ),
                            ),
                            Text(
                              wordLine,
                              style: AppFonts.kid(
                                fontSize: 13,
                                color: AppColors.ink500,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmojiGrid extends StatelessWidget {
  const _EmojiGrid({required this.emojis});
  final List<String> emojis;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.sky100, AppColors.mint300],
        ),
        borderRadius: BorderRadius.circular(AppRadii.lg),
      ),
      child: GridView.count(
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 3,
        padding: const EdgeInsets.all(12),
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        children: [
          for (final e in emojis)
            Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadii.md),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.ink900.withValues(alpha: 0.06),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: Text(e, style: const TextStyle(fontSize: 32)),
            ),
        ],
      ),
    );
  }
}

class _ThemeWall extends StatelessWidget {
  const _ThemeWall({required this.plan});
  final TodayPlan plan;

  @override
  Widget build(BuildContext context) {
    final units = plan.unitProgress;
    if (units.isEmpty) return const SizedBox.shrink();
    return SizedBox(
      height: 112,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: units.length,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (context, i) {
          final u = units[i];
          final emojis = ThemePreview.emojis[u.unitId] ?? const ['🐥'];
          final preview = emojis.take(3).join();
          return Material(
            color: u.isCurrent
                ? AppColors.coral400.withValues(alpha: 0.18)
                : AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadii.lg),
            child: InkWell(
              borderRadius: BorderRadius.circular(AppRadii.lg),
              onTap: u.playLessonId == null
                  ? null
                  : () => context.push('/lesson/${u.playLessonId}'),
              child: Container(
                width: 132,
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppRadii.lg),
                  border: Border.all(
                    color: u.isCurrent
                        ? AppColors.coral500
                        : AppColors.sky100,
                    width: u.isCurrent ? 2.5 : 1,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            preview,
                            style: const TextStyle(fontSize: 18),
                            maxLines: 1,
                            overflow: TextOverflow.clip,
                          ),
                        ),
                        if (!u.unlocked)
                          const Text('🔒', style: TextStyle(fontSize: 14)),
                        if (u.completedLessons >= u.totalLessons &&
                            u.totalLessons > 0)
                          const Text('✅', style: TextStyle(fontSize: 14)),
                      ],
                    ),
                    const Spacer(),
                    Text(
                      u.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppFonts.display(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink900,
                      ),
                    ),
                    Text(
                      '${u.completedLessons}/${u.totalLessons} · ${ThemePreview.blurb[u.unitId] ?? ''}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppFonts.kid(
                        fontSize: 11,
                        color: AppColors.ink500,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _SidePanel extends StatelessWidget {
  const _SidePanel({required this.plan});
  final TodayPlan plan;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final body = Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadii.lg),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.sky500.withValues(alpha: 0.1),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: ProgressSoftDots(
                filled: plan.progressDotsFilled,
                total: plan.targetLessons,
              ),
            ),
            const SizedBox(height: 12),
            BigCTA(
              onPressed: plan.nextLessonId == null
                  ? null
                  : () => context.push('/lesson/${plan.nextLessonId}'),
              semanticLabel: '开始今日学习',
            ),
            const SizedBox(height: 12),
            Opacity(
              opacity: plan.todayComplete ? 1 : 0.55,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadii.lg),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _PlayChip(
                      Icons.sports_esports_rounded,
                      plan.todayComplete ? () => context.go('/play') : null,
                    ),
                    const SizedBox(width: 6),
                    _PlayChip(
                      Icons.local_florist_rounded,
                      plan.todayComplete ? () => context.go('/garden') : null,
                    ),
                    const SizedBox(width: 6),
                    const _PlayChip(Icons.tv_rounded, null),
                  ],
                ),
              ),
            ),
          ],
        );

        if (!constraints.hasBoundedHeight) return body;
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(child: body),
          ),
        );
      },
    );
  }
}

class _PlayChip extends StatelessWidget {
  const _PlayChip(this.icon, this.onTap);
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.sky50,
      borderRadius: BorderRadius.circular(AppRadii.md),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.md),
        child: SizedBox(
          width: 44,
          height: 44,
          child: Icon(
            icon,
            color: onTap == null ? AppColors.ink300 : AppColors.teal600,
            size: 24,
          ),
        ),
      ),
    );
  }
}
