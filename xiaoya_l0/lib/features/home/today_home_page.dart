import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_fonts.dart';
import '../../core/theme/app_theme.dart';
import '../../data/providers.dart';
import '../../data/repositories/plan_engine.dart';
import '../../widgets/big_cta.dart';
import '../../widgets/safe_asset_image.dart';
import '../../widgets/stage_dots.dart';
import '../../widgets/voice_wave.dart';

class TodayHomePage extends ConsumerWidget {
  const TodayHomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final planAsync = ref.watch(todayPlanProvider);
    final rewardsAsync = ref.watch(rewardsProvider);
    final packAsync = ref.watch(curriculumProvider);
    final size = MediaQuery.sizeOf(context);
    final wide = size.shortestSide >= 600 && size.width > size.height * 0.85;

    return DecoratedBox(
      decoration: const BoxDecoration(gradient: AppColors.kidGradient),
      child: SafeArea(
        child: planAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('$e')),
          data: (plan) {
            final pack = packAsync.valueOrNull?.pack;
            final unit = plan.nextUnitId == null
                ? null
                : pack?.units
                    .where((u) => u.unitId == plan.nextUnitId)
                    .firstOrNull;
            final stars = rewardsAsync.valueOrNull?.starsTotal ?? 0;

            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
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
                  const SizedBox(height: 12),
                  Expanded(
                    child: wide
                        ? Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(
                                flex: 3,
                                child: _HeroCard(
                                  title: unit?.title ?? 'All done!',
                                  icon: unit?.icon,
                                  unitId: unit?.unitId,
                                  onTap: plan.nextLessonId == null
                                      ? null
                                      : () => context.push(
                                            '/lesson/${plan.nextLessonId}',
                                          ),
                                ),
                              ),
                              const SizedBox(width: 20),
                              Expanded(
                                flex: 2,
                                child: _SidePanel(plan: plan),
                              ),
                            ],
                          )
                        : Column(
                            children: [
                              Expanded(
                                child: _HeroCard(
                                  title: unit?.title ?? 'All done!',
                                  icon: unit?.icon,
                                  unitId: unit?.unitId,
                                  onTap: plan.nextLessonId == null
                                      ? null
                                      : () => context.push(
                                            '/lesson/${plan.nextLessonId}',
                                          ),
                                ),
                              ),
                              const SizedBox(height: 14),
                              _SidePanel(plan: plan),
                            ],
                          ),
                  ),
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
    required this.title,
    this.icon,
    this.unitId,
    this.onTap,
  });
  final String title;
  final String? icon;
  final String? unitId;
  final VoidCallback? onTap;

  static const _bodyEmojis = ['👀', '👃', '👄', '👂', '✋', '🦶'];

  @override
  Widget build(BuildContext context) {
    final showBodyGrid = unitId == 'u_body';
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
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: showBodyGrid
                      ? _EmojiGrid(emojis: _bodyEmojis)
                      : ClipRRect(
                          borderRadius: BorderRadius.circular(AppRadii.lg),
                          child: SafeAssetImage(
                            path: icon,
                            label: '🐥',
                            fit: BoxFit.cover,
                          ),
                        ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.sky50,
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                  ),
                  child: Row(
                    children: [
                      const VoiceWave(size: 40),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          title,
                          style: AppFonts.display(
                            fontSize: 24,
                            fontWeight: FontWeight.w600,
                            color: AppColors.ink900,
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
        padding: const EdgeInsets.all(16),
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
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
              child: Text(e, style: const TextStyle(fontSize: 36)),
            ),
        ],
      ),
    );
  }
}

class _SidePanel extends StatelessWidget {
  const _SidePanel({required this.plan});
  final TodayPlan plan;

  @override
  Widget build(BuildContext context) {
    // Center + min-sized column: avoid Ink/Row expanding under the
    // unbounded max-height Column passes to non-flex children.
    return LayoutBuilder(
      builder: (context, constraints) {
        final body = Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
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
            const SizedBox(height: 18),
            BigCTA(
              onPressed: plan.nextLessonId == null
                  ? null
                  : () => context.push('/lesson/${plan.nextLessonId}'),
              semanticLabel: '开始今日学习',
            ),
            const SizedBox(height: 16),
            Opacity(
              opacity: plan.todayComplete ? 1 : 0.55,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadii.lg),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.ink900.withValues(alpha: 0.06),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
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
                    _PlayChip(Icons.tv_rounded, null),
                  ],
                ),
              ),
            ),
          ],
        );

        if (!constraints.hasBoundedHeight) {
          return body;
        }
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
          width: 48,
          height: 48,
          child: Icon(
            icon,
            color: onTap == null ? AppColors.ink300 : AppColors.teal600,
            size: 26,
          ),
        ),
      ),
    );
  }
}
