import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme_preview.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_fonts.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/course_pack.dart';
import '../../data/providers.dart';
import '../../widgets/safe_asset_image.dart';

class PlayPage extends ConsumerWidget {
  const PlayPage({super.key});

  static const _gameEmoji = {
    'find_object': '🔍',
    'flip_cards': '🃏',
    'match_pairs': '🔗',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final packAsync = ref.watch(coursePackProvider);
    final doneAsync = ref.watch(completedLessonIdsProvider);
    final planAsync = ref.watch(todayPlanProvider);

    return DecoratedBox(
      decoration: const BoxDecoration(gradient: AppColors.kidGradient),
      child: SafeArea(
        child: packAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('$e')),
          data: (pack) {
            return doneAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('$e')),
              data: (done) {
                final plan = planAsync.valueOrNull;
                return Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text('🎮', style: AppFonts.display(fontSize: 28)),
                          const SizedBox(width: 8),
                          Text(
                            '玩玩学',
                            style: AppFonts.display(
                              fontSize: 22,
                              fontWeight: FontWeight.w600,
                              color: AppColors.ink900,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '学完一课后，小游戏会出现在下面；也可点主题去上课',
                        style: AppFonts.parent(
                          color: AppColors.ink500,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (plan != null && plan.unitProgress.isNotEmpty)
                        SizedBox(
                          height: 88,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: plan.unitProgress.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(width: 8),
                            itemBuilder: (context, i) {
                              final u = plan.unitProgress[i];
                              final emojis =
                                  ThemePreview.emojis[u.unitId] ?? ['🐥'];
                              return Material(
                                color: AppColors.surface,
                                borderRadius:
                                    BorderRadius.circular(AppRadii.lg),
                                child: InkWell(
                                  borderRadius:
                                      BorderRadius.circular(AppRadii.lg),
                                  onTap: u.playLessonId == null
                                      ? null
                                      : () => context.push(
                                            '/lesson/${u.playLessonId}',
                                          ),
                                  child: Container(
                                    width: 120,
                                    padding: const EdgeInsets.all(10),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          emojis.take(3).join(),
                                          style: const TextStyle(fontSize: 16),
                                        ),
                                        const Spacer(),
                                        Text(
                                          u.title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: AppFonts.display(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        Text(
                                          '${u.completedLessons}/${u.totalLessons} · 点我学',
                                          style: AppFonts.kid(
                                            fontSize: 11,
                                            color: AppColors.ink500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      const SizedBox(height: 12),
                      Expanded(
                        child: _GameGrid(pack: pack, done: done),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _GameGrid extends StatelessWidget {
  const _GameGrid({required this.pack, required this.done});
  final CoursePack pack;
  final Set<String> done;

  @override
  Widget build(BuildContext context) {
    final tiles = <_PlayTileData>[];
    for (final unit in pack.units) {
      for (final lesson in unit.lessons) {
        if (!done.contains(lesson.lessonId)) continue;
        GameStep? game;
        for (final step in lesson.steps) {
          if (step is GameStep) {
            game = step;
            break;
          }
        }
        if (game == null) continue;
        tiles.add(
          _PlayTileData(
            lessonId: lesson.lessonId,
            unitTitle: unit.title,
            gameType: game.gameType,
            iconPath: unit.icon,
            preview:
                (ThemePreview.emojis[unit.unitId] ?? const ['🎯']).first,
          ),
        );
      }
    }

    if (tiles.isEmpty) {
      return Center(
        child: Container(
          margin: const EdgeInsets.all(12),
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadii.xl),
          ),
          child: Text(
            '还没有解锁的游戏\n先去「今天」把一课学完\n（听词 → 跟读 → 小游戏）\n再回到这里重玩',
            textAlign: TextAlign.center,
            style: AppFonts.parent(color: AppColors.ink700, height: 1.5),
          ),
        ),
      );
    }

    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 200,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.92,
      ),
      itemCount: tiles.length,
      itemBuilder: (context, i) {
        final tile = tiles[i];
        return _PlayTile(
          data: tile,
          emoji: PlayPage._gameEmoji[tile.gameType] ?? tile.preview,
          onTap: () => context.push('/lesson/${tile.lessonId}?focus=game'),
        );
      },
    );
  }
}

class _PlayTileData {
  const _PlayTileData({
    required this.lessonId,
    required this.unitTitle,
    required this.gameType,
    required this.iconPath,
    required this.preview,
  });

  final String lessonId;
  final String unitTitle;
  final String gameType;
  final String iconPath;
  final String preview;
}

class _PlayTile extends StatelessWidget {
  const _PlayTile({
    required this.data,
    required this.emoji,
    required this.onTap,
  });

  final _PlayTileData data;
  final String emoji;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadii.lg),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadii.lg),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadii.md),
                  child: SafeAssetImage(path: data.iconPath, label: emoji),
                ),
              ),
              const SizedBox(height: 8),
              Text(emoji, style: const TextStyle(fontSize: 22)),
              Text(
                data.unitTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppFonts.display(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.ink900,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
