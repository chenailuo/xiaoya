import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_fonts.dart';
import '../../core/theme/app_theme.dart';
import '../../data/providers.dart';
import '../../widgets/big_cta.dart';
import '../../widgets/safe_asset_image.dart';
import '../../widgets/stage_dots.dart';
import '../../widgets/star_wallet.dart';
import '../../widgets/voice_wave.dart';

class TodayHomePage extends ConsumerWidget {
  const TodayHomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final planAsync = ref.watch(todayPlanProvider);
    final rewardsAsync = ref.watch(rewardsProvider);
    final packAsync = ref.watch(curriculumProvider);
    final wide = MediaQuery.sizeOf(context).shortestSide >= 600 &&
        MediaQuery.sizeOf(context).width >
            MediaQuery.sizeOf(context).height * 0.9;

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
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: Column(
                children: [
                  Row(
                    children: [
                      _MascotChip(bob: true),
                      const SizedBox(width: 10),
                      StarWallet(stars: stars),
                      const Spacer(),
                      IconButton(
                        tooltip: '家长',
                        onPressed: () => context.push('/parent/gate'),
                        icon: const Icon(Icons.settings_rounded, size: 28),
                        style: IconButton.styleFrom(
                          backgroundColor: AppColors.surface.withValues(alpha: 0.9),
                          minimumSize: const Size(52, 52),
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
                            children: [
                              Expanded(
                                flex: 3,
                                child: _HeroCard(
                                  title: unit?.title ?? 'All done!',
                                  icon: unit?.icon,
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
                                  onTap: plan.nextLessonId == null
                                      ? null
                                      : () => context.push(
                                            '/lesson/${plan.nextLessonId}',
                                          ),
                                ),
                              ),
                              const SizedBox(height: 16),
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

class _MascotChip extends StatefulWidget {
  const _MascotChip({this.bob = false});
  final bool bob;

  @override
  State<_MascotChip> createState() => _MascotChipState();
}

class _MascotChipState extends State<_MascotChip>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))
        ..repeat(reverse: true);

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
        final dy = widget.bob ? (_c.value - 0.5) * 6 : 0.0;
        return Transform.translate(offset: Offset(0, dy), child: child);
      },
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: AppColors.sun300,
          borderRadius: BorderRadius.circular(AppRadii.lg),
        ),
        alignment: Alignment.center,
        child: const Text('🐥', style: TextStyle(fontSize: 30)),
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
  const _HeroCard({required this.title, this.icon, this.onTap});
  final String title;
  final String? icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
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
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(AppRadii.xl),
                  ),
                  child: SafeAssetImage(path: icon, label: '👀', fit: BoxFit.cover),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                child: Row(
                  children: [
                    const VoiceWave(size: 48),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        title,
                        style: AppFonts.display(
                          fontSize: 26,
                          fontWeight: FontWeight.w600,
                          color: AppColors.ink900,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SidePanel extends StatelessWidget {
  const _SidePanel({required this.plan});
  final dynamic plan;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        ProgressSoftDots(
          filled: plan.progressDotsFilled as int,
          total: plan.targetLessons as int,
        ),
        const SizedBox(height: 20),
        BigCTA(
          onPressed: plan.nextLessonId == null
              ? null
              : () => context.push('/lesson/${plan.nextLessonId}'),
          semanticLabel: '开始今日学习',
        ),
        const SizedBox(height: 18),
        if (plan.todayComplete as bool)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.mint300.withValues(alpha: 0.75),
              borderRadius: BorderRadius.circular(AppRadii.pill),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _PlayChip(Icons.sports_esports_rounded, () => context.go('/play')),
                const SizedBox(width: 8),
                _PlayChip(Icons.local_florist_rounded, () => context.go('/garden')),
              ],
            ),
          ),
      ],
    );
  }
}

class _PlayChip extends StatelessWidget {
  const _PlayChip(this.icon, this.onTap);
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadii.md),
      child: Ink(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadii.md),
        ),
        child: Icon(icon, color: AppColors.teal600, size: 28),
      ),
    );
  }
}
