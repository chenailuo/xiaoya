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
  bool _recycleHighlight = false;

  Sticker? _stickerMeta(CoursePack pack, String id) {
    for (final s in pack.stickers) {
      if (s.id == id) return s;
    }
    return null;
  }

  void _onDragEnd(String stickerId, Offset globalTopLeft) {
    final box = _gardenKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;
    const size = 80.0;
    // Draggable reports feedback top-left; garden stores center fractions.
    final centerGlobal = globalTopLeft + const Offset(size / 2, size / 2);
    final local = box.globalToLocal(centerGlobal);
    final inside = local.dx >= 0 &&
        local.dy >= 0 &&
        local.dx <= box.size.width &&
        local.dy <= box.size.height;

    final repo = ref.read(progressRepositoryProvider);
    if (!inside || local.dy > box.size.height * 0.88) {
      // Dropped outside or onto the recycle strip → back to tray.
      repo.removeStickerFromGarden(stickerId);
      setState(() => _recycleHighlight = false);
      return;
    }

    final x = (local.dx / box.size.width).clamp(0.08, 0.92);
    final y = (local.dy / box.size.height).clamp(0.08, 0.82);
    repo.updateGardenItemPosition(stickerId: stickerId, x: x, y: y);
    setState(() => _recycleHighlight = false);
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
                final trayHasFree = unlocked.any((id) => !placedIds.contains(id));

                return Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Text('🌼', style: AppFonts.display(fontSize: 34)),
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
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          unlocked.isEmpty
                              ? '学完一课主题会送贴纸，点贴纸摆进花园'
                              : '点上面贴纸放进花园，拖一拖换位置',
                          style: AppFonts.parent(
                            color: AppColors.ink500,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 92,
                        child: unlocked.isEmpty
                            ? _EmptyHint(
                                emoji: '⭐',
                                imagePath: 'images/mascot/chick_wave.webp',
                                showText: true,
                                text: '先去「今天」学完一课，贴纸会出现在这里',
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
                                    onTap: () {
                                      if (already) {
                                        repo.removeStickerFromGarden(id);
                                      } else {
                                        repo.placeStickerInGarden(id);
                                      }
                                    },
                                  );
                                },
                              ),
                      ),
                      const SizedBox(height: 10),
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
                                return _EmptyHint(
                                  emoji: trayHasFree ? '👆' : '🌱',
                                  imagePath: 'images/mascot/chick_wave.webp',
                                  showText: true,
                                  text: unlocked.isEmpty
                                      ? '先去「今天」学一课吧'
                                      : trayHasFree
                                          ? '点上面贴纸摆进来'
                                          : '拖一拖换位置',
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
                                      onDragStarted: () => setState(
                                        () => _recycleHighlight = true,
                                      ),
                                      onDragEnd: (global) =>
                                          _onDragEnd(item.id, global),
                                      onDoubleTap: () =>
                                          repo.removeStickerFromGarden(item.id),
                                    ),
                                  Positioned(
                                    left: 12,
                                    right: 12,
                                    bottom: 10,
                                    child: AnimatedOpacity(
                                      duration:
                                          const Duration(milliseconds: 160),
                                      opacity: _recycleHighlight ? 1 : 0.55,
                                      child: Container(
                                        height: 52,
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: _recycleHighlight
                                              ? AppColors.coral400
                                                  .withValues(alpha: 0.85)
                                              : AppColors.surface
                                                  .withValues(alpha: 0.72),
                                          borderRadius: BorderRadius.circular(
                                            AppRadii.pill,
                                          ),
                                          border: Border.all(
                                            color: AppColors.coral500
                                                .withValues(alpha: 0.45),
                                            width: 2,
                                          ),
                                        ),
                                        child: Icon(
                                          Icons.keyboard_return_rounded,
                                          size: 28,
                                          color: _recycleHighlight
                                              ? Colors.white
                                              : AppColors.ink500,
                                        ),
                                      ),
                                    ),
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

class _EmptyHint extends StatelessWidget {
  const _EmptyHint({
    required this.emoji,
    required this.imagePath,
    required this.showText,
    required this.text,
  });

  final String emoji;
  final String imagePath;
  final bool showText;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 88,
            height: 88,
            child: SafeAssetImage(path: imagePath, label: emoji),
          ),
          const SizedBox(height: 8),
          Text(emoji, style: const TextStyle(fontSize: 28)),
          if (showText) ...[
            const SizedBox(height: 6),
            Text(
              text,
              textAlign: TextAlign.center,
              style: AppFonts.parent(color: AppColors.ink700, fontSize: 15),
            ),
          ],
        ],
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
    return Semantics(
      button: true,
      label: dimmed ? '收回贴纸' : '摆进花园',
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 160),
          opacity: dimmed ? 0.4 : 1,
          child: Container(
            width: 84,
            height: 84,
            decoration: BoxDecoration(
              color: AppColors.sun300.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(AppRadii.md),
              border: Border.all(
                color: dimmed ? AppColors.ink300 : AppColors.sun500,
                width: 3,
              ),
            ),
            padding: const EdgeInsets.all(6),
            child: Stack(
              children: [
                SafeAssetImage(path: imagePath, label: '⭐'),
                if (dimmed)
                  const Align(
                    alignment: Alignment.bottomRight,
                    child: Icon(
                      Icons.undo_rounded,
                      size: 22,
                      color: AppColors.ink700,
                    ),
                  ),
              ],
            ),
          ),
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
    required this.onDragStarted,
    required this.onDoubleTap,
  });

  final GardenItem item;
  final String imagePath;
  final Size area;
  final void Function(Offset global) onDragEnd;
  final VoidCallback onDragStarted;
  final VoidCallback onDoubleTap;

  @override
  Widget build(BuildContext context) {
    const size = 80.0;
    final left = (item.x * area.width - size / 2).clamp(0.0, area.width - size);
    final top =
        (item.y * area.height - size / 2).clamp(0.0, area.height - size);
    return Positioned(
      left: left,
      top: top,
      child: GestureDetector(
        onDoubleTap: onDoubleTap,
        child: Draggable<String>(
          data: item.id,
          onDragStarted: onDragStarted,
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
      ),
    );
  }
}
