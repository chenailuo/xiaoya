import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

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
                        lessonTitle: lesson.titleEn ?? lesson.lessonId,
                        gameType: game.gameType,
                        iconPath: unit.icon,
                      ),
                    );
                  }
                }

                return Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text('🎮', style: AppFonts.display(fontSize: 32)),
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
                      const SizedBox(height: 8),
                      Text(
                        tiles.isEmpty ? '学完一课后，游戏会出现在这里' : '点大图再玩已解锁游戏',
                        style: AppFonts.parent(
                          color: AppColors.ink500,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Expanded(
                        child: tiles.isEmpty
                            ? Center(
                                child: Container(
                                  margin: const EdgeInsets.all(12),
                                  padding: const EdgeInsets.all(28),
                                  decoration: BoxDecoration(
                                    color: AppColors.surface,
                                    borderRadius:
                                        BorderRadius.circular(AppRadii.xl),
                                  ),
                                  child: Text(
                                    '还没有解锁的游戏\n先去「今天」学一课吧',
                                    textAlign: TextAlign.center,
                                    style: AppFonts.parent(
                                      color: AppColors.ink700,
                                      height: 1.5,
                                    ),
                                  ),
                                ),
                              )
                            : GridView.builder(
                                gridDelegate:
                                    const SliverGridDelegateWithMaxCrossAxisExtent(
                                  maxCrossAxisExtent: 200,
                                  mainAxisSpacing: 14,
                                  crossAxisSpacing: 14,
                                  childAspectRatio: 0.92,
                                ),
                                itemCount: tiles.length,
                                itemBuilder: (context, i) {
                                  final tile = tiles[i];
                                  return _PlayTile(
                                    data: tile,
                                    emoji: _gameEmoji[tile.gameType] ?? '🎯',
                                    onTap: () => context.push(
                                      '/lesson/${tile.lessonId}?focus=game',
                                    ),
                                  );
                                },
                              ),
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

class _PlayTileData {
  const _PlayTileData({
    required this.lessonId,
    required this.unitTitle,
    required this.lessonTitle,
    required this.gameType,
    required this.iconPath,
  });

  final String lessonId;
  final String unitTitle;
  final String lessonTitle;
  final String gameType;
  final String iconPath;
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
                  fontSize: 16,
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
