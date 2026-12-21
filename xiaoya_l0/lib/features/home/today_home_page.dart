import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants.dart';
import '../../core/theme_preview.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_fonts.dart';
import '../../core/theme/app_theme.dart';
import '../../core/unit_words.dart';
import '../../data/models/course_pack.dart';
import '../../data/providers.dart';
import '../../data/repositories/plan_engine.dart';
import '../../widgets/big_cta.dart';
import '../../widgets/safe_asset_image.dart';
import '../../widgets/stage_dots.dart';

class TodayHomePage extends ConsumerStatefulWidget {
  const TodayHomePage({super.key, this.initialUnitId});

  /// Optional unit to open first (deep link / simulator screenshots).
  final String? initialUnitId;

  @override
  ConsumerState<TodayHomePage> createState() => _TodayHomePageState();
}

class _TodayHomePageState extends ConsumerState<TodayHomePage> {
  String? _selectedUnitId;
  String? _appliedRouteUnit;

  @override
  void initState() {
    super.initState();
    _selectedUnitId = widget.initialUnitId;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final routeUnit = GoRouterState.of(context).uri.queryParameters['unit'];
    if (routeUnit != null &&
        routeUnit.isNotEmpty &&
        routeUnit != _appliedRouteUnit) {
      _appliedRouteUnit = routeUnit;
      _selectedUnitId = routeUnit;
    }
  }

  @override
  Widget build(BuildContext context) {
    final planAsync = ref.watch(todayPlanProvider);
    final rewardsAsync = ref.watch(rewardsProvider);
    final pack = ref.watch(coursePackProvider).valueOrNull;

    return DecoratedBox(
      decoration: const BoxDecoration(gradient: AppColors.kidGradient),
      child: SafeArea(
        child: planAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('$e')),
          data: (plan) {
            final stars = rewardsAsync.valueOrNull?.starsTotal ?? 0;
            final units = pack?.units ?? const <Unit>[];
            final selectedId = _selectedUnitId ??
                plan.nextUnitId ??
                (units.isEmpty ? null : units.first.unitId);
            Unit? selectedUnit;
            for (final u in units) {
              if (u.unitId == selectedId) {
                selectedUnit = u;
                break;
              }
            }
            final cards =
                selectedUnit == null ? const <UnitWordCard>[] : unitWordCards(selectedUnit);

            return Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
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
                  // Big category switch — scales when there are many units.
                  _CategoryChips(
                    units: units,
                    selectedId: selectedId,
                    onSelect: (id) => setState(() => _selectedUnitId = id),
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: _UnitBrowsePanel(
                      unit: selectedUnit,
                      cards: cards,
                      plan: plan,
                      onPlayToday: plan.nextLessonId == null
                          ? null
                          : () => context.push('/lesson/${plan.nextLessonId}'),
                      onTapWord: (card) => context.push(
                        '/lesson/${card.lessonId}?word=${card.wordIndex}',
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  _SidePanel(plan: plan),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _CategoryChips extends StatelessWidget {
  const _CategoryChips({
    required this.units,
    required this.selectedId,
    required this.onSelect,
  });

  final List<Unit> units;
  final String? selectedId;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    if (units.isEmpty) return const SizedBox.shrink();
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: units.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final u = units[i];
          final selected = u.unitId == selectedId;
          final emoji =
              (ThemePreview.emojis[u.unitId] ?? const ['🐥']).first;
          return Material(
            color: selected
                ? AppColors.coral400.withValues(alpha: 0.22)
                : AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadii.pill),
            child: InkWell(
              borderRadius: BorderRadius.circular(AppRadii.pill),
              onTap: () => onSelect(u.unitId),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                  border: Border.all(
                    color: selected ? AppColors.coral500 : AppColors.sky100,
                    width: selected ? 2 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Text(emoji, style: const TextStyle(fontSize: 18)),
                    const SizedBox(width: 6),
                    Text(
                      (u.titleZh != null && u.titleZh!.isNotEmpty)
                          ? u.titleZh!
                          : u.title,
                      style: AppFonts.display(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink900,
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

class _UnitBrowsePanel extends StatelessWidget {
  const _UnitBrowsePanel({
    required this.unit,
    required this.cards,
    required this.plan,
    required this.onTapWord,
    this.onPlayToday,
  });

  final Unit? unit;
  final List<UnitWordCard> cards;
  final TodayPlan plan;
  final ValueChanged<UnitWordCard> onTapWord;
  final VoidCallback? onPlayToday;

  @override
  Widget build(BuildContext context) {
    final title = unit?.title ?? '小芽';
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadii.xl),
        boxShadow: [
          BoxShadow(
            color: AppColors.ink900.withValues(alpha: 0.08),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: AppFonts.display(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink900,
                    ),
                  ),
                ),
                Text(
                  '点图片学这个词',
                  style: AppFonts.parent(
                    color: AppColors.ink500,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: cards.isEmpty
                ? Center(
                    child: Text(
                      '这个主题还在准备',
                      style: AppFonts.parent(color: AppColors.ink500),
                    ),
                  )
                : ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
                    itemCount: cards.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 12),
                    itemBuilder: (context, i) {
                      final card = cards[i];
                      // Center vertically so iPad height does not stretch
                      // tiles into empty "tall strip" cards.
                      return Align(
                        alignment: Alignment.center,
                        child: _WordTile(
                          card: card,
                          onTap: () => onTapWord(card),
                        ),
                      );
                    },
                  ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
            child: BigCTA(
              onPressed: onPlayToday,
              semanticLabel: '按顺序学今天的课',
            ),
          ),
        ],
      ),
    );
  }
}

class _WordTile extends StatelessWidget {
  const _WordTile({required this.card, required this.onTap});
  final UnitWordCard card;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.sky50,
      borderRadius: BorderRadius.circular(AppRadii.lg),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadii.lg),
        onTap: onTap,
        child: SizedBox(
          width: 156,
          height: 196,
          child: Column(
            children: [
              // Keep a square photo plane so realistic images are not
              // sliced into misleading vertical strips on tall tablets.
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 10, 10, 6),
                child: AspectRatio(
                  aspectRatio: 1,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadii.md),
                    child: SafeAssetImage(
                      path: card.image,
                      label: card.en,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
              // No literacy: hide English text on kid surface; image + tap is enough.
              const Icon(
                Icons.volume_up_rounded,
                color: AppColors.sky500,
                size: 22,
              ),
            ],
          ),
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
              style: AppFonts.display(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.ink900,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SidePanel extends StatelessWidget {
  const _SidePanel({required this.plan});
  final TodayPlan plan;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _MiniStat(
            icon: Icons.flag_rounded,
            label: '今日',
            value: '${plan.lessonsDoneToday}/${plan.targetLessons}',
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _MiniStat(
            icon: Icons.timer_outlined,
            label: '分钟',
            value: '${plan.minutesSpent}',
          ),
        ),
        const SizedBox(width: 10),
        StageDots(total: 5, current: plan.lessonsDoneToday.clamp(0, 4)),
      ],
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.icon,
    required this.label,
    required this.value,
  });
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(AppRadii.lg),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.coral500),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppFonts.parent(
                    fontSize: 11,
                    color: AppColors.ink500,
                  ),
                ),
                Text(
                  value,
                  style: AppFonts.display(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink900,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
