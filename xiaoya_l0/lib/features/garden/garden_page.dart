import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_fonts.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/course_pack.dart';
import '../../data/providers.dart';
import '../../data/repositories/progress_repository.dart';
import '../../widgets/safe_asset_image.dart';
import '../../widgets/star_wallet.dart';

class GardenPage extends ConsumerStatefulWidget {
  const GardenPage({super.key});

  @override
  ConsumerState<GardenPage> createState() => _GardenPageState();
}

class _GardenPageState extends ConsumerState<GardenPage> {
  final GlobalKey _gardenKey = GlobalKey();

  Sticker? _stickerMeta(CoursePack pack, String id) {
    for (final s in pack.stickers) {
      if (s.id == id) return s;
    }
    return null;
  }

  void _onDragEnd(String stickerId, Offset global) {
    final box = _gardenKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;
    final local = box.globalToLocal(global);
    final x = (local.dx / box.size.width).clamp(0.05, 0.9);
    final y = (local.dy / box.size.height).clamp(0.05, 0.9);
    ref.read(progressRepositoryProvider).updateGardenItemPosition(
          stickerId: stickerId,
          x: x,
          y: y,
        );
  }

  @override
  Widget build(BuildContext context) {
    final rewards = ref.watch(rewardsProvider);
    final packAsync = ref.watch(coursePackProvider);

    return DecoratedBox(
      decoration: const BoxDecoration(gradient: AppColors.kidGradient),
      child: SafeArea(
        child: packAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('$e')),
          data: (pack) {
            return rewards.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('$e')),
              data: (reward) {
                final repo = ref.read(progressRepositoryProvider);
                final unlocked = repo.decodeStickers(reward);
                final placed = repo.decodeGardenItems(reward);
                final placedIds = placed.map((e) => e.id).toSet();
                final trayEmpty = unlocked.every(placedIds.contains);

                return Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Text('🌼', style: AppFonts.display(fontSize: 32)),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '花园',
                              style: AppFonts.display(
                                fontSize: 22,
                                fontWeight: FontWeight.w600,
                                color: AppColors.ink900,
                              ),
                            ),
                          ),
                          StarWallet(stars: reward.starsTotal),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 84,
                        child: unlocked.isEmpty
                            ? Center(
                                child: Text(
                                  '完成课时收集贴纸后，点这里摆进花园',
                                  style: AppFonts.parent(
                                    color: AppColors.ink500,
                                    fontSize: 14,
                                  ),
                                ),
                              )
                            : ListView.separated(
                                scrollDirection: Axis.horizontal,
                                itemCount: unlocked.length,
                                separatorBuilder: (context, _) =>
                                    const SizedBox(width: 10),
                                itemBuilder: (context, i) {
                                  final id = unlocked[i];
                                  final meta = _stickerMeta(pack, id);
                                  final already = placedIds.contains(id);
                                  return _TraySticker(
                                    imagePath: meta?.image ??
                                        'images/stickers/$id.webp',
                                    dimmed: already,
                                    onTap: already
                                        ? null
                                        : () => repo.placeStickerInGarden(id),
                                  );
                                },
                              ),
                      ),
                      const SizedBox(height: 12),
                      Expanded(
                        child: Container(
                          key: _gardenKey,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: AppColors.mint300.withValues(alpha: 0.4),
                            borderRadius: BorderRadius.circular(AppRadii.xl),
                            border: Border.all(
                              color: AppColors.teal400.withValues(alpha: 0.35),
                              width: 2,
                            ),
                          ),
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              if (placed.isEmpty) {
                                return Center(
                                  child: Text(
                                    unlocked.isEmpty
                                        ? '先去学一课，解锁贴纸吧'
                                        : trayEmpty
                                            ? '拖一拖贴纸换位置'
                                            : '点上方贴纸，摆进花园',
                                    textAlign: TextAlign.center,
                                    style: AppFonts.parent(
                                      color: AppColors.ink700,
                                      fontSize: 16,
                                    ),
                                  ),
                                );
                              }
                              return Stack(
                                children: [
                                  for (final item in placed)
                                    _PlacedSticker(
                                      item: item,
                                      imagePath: _stickerMeta(pack, item.id)
                                              ?.image ??
                                          'images/stickers/${item.id}.webp',
                                      area: Size(
                                        constraints.maxWidth,
                                        constraints.maxHeight,
                                      ),
                                      onDragEnd: (global) =>
                                          _onDragEnd(item.id, global),
                                    ),
                                ],
                              );
                            },
                          ),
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

class _TraySticker extends StatelessWidget {
  const _TraySticker({
    required this.imagePath,
    required this.dimmed,
    this.onTap,
  });

  final String imagePath;
  final bool dimmed;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: dimmed ? 0.35 : 1,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 76,
          height: 76,
          decoration: BoxDecoration(
            color: AppColors.sun300.withValues(alpha: 0.55),
            borderRadius: BorderRadius.circular(AppRadii.md),
            border: Border.all(color: AppColors.sun500, width: 2),
          ),
          padding: const EdgeInsets.all(6),
          child: SafeAssetImage(path: imagePath, label: '⭐'),
        ),
      ),
    );
  }
}

class _PlacedSticker extends StatelessWidget {
  const _PlacedSticker({
    required this.item,
    required this.imagePath,
    required this.area,
    required this.onDragEnd,
  });

  final GardenItem item;
  final String imagePath;
  final Size area;
  final void Function(Offset global) onDragEnd;

  @override
  Widget build(BuildContext context) {
    const size = 72.0;
    final left = (item.x * area.width - size / 2).clamp(0.0, area.width - size);
    final top =
        (item.y * area.height - size / 2).clamp(0.0, area.height - size);
    return Positioned(
      left: left,
      top: top,
      child: Draggable<String>(
        data: item.id,
        feedback: Material(
          color: Colors.transparent,
          child: SizedBox(
            width: size,
            height: size,
            child: SafeAssetImage(path: imagePath, label: '⭐'),
          ),
        ),
        childWhenDragging: Opacity(
          opacity: 0.2,
          child: SizedBox(
            width: size,
            height: size,
            child: SafeAssetImage(path: imagePath, label: '⭐'),
          ),
        ),
        onDragEnd: (details) => onDragEnd(details.offset),
        child: SizedBox(
          width: size,
          height: size,
          child: SafeAssetImage(path: imagePath, label: '⭐'),
        ),
      ),
    );
  }
}
