import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../play/quiz.dart';
import '../../data/providers.dart';
import '../../widgets/sticker.dart';
import '../../widgets/story.dart';
import '../../widgets/star_wallet.dart';

class GardenPage extends ConsumerStatefulWidget {
  const GardenPage({super.key});
  @override
  ConsumerState<GardenPage> createState() => _GardenState();
}

class _GardenState extends ConsumerState<GardenPage> {
  final field = GlobalKey();
  @override
  Widget build(BuildContext context) {
    final voice = ref.watch(bookVoice);
    final reward = ref.watch(rewardsProvider).valueOrNull;
    final repo = ref.watch(progressRepositoryProvider);
    if (reward == null) return const Center(child: CircularProgressIndicator());
    final items = repo.decodeGardenItems(reward);
    final unlocked = repo.decodeStickers(reward).reversed.toList();
    Widget sticker(String id, double size) =>
        SizedBox.square(dimension: size, child: GardenSticker(id));
    void speak(String id) => voice.playAsset(stickerSound(id));
    double stickerSize(Size area) => min(
      136.0,
      area.shortestSide *
          (items.length < 5
              ? .32
              : items.length < 10
              ? .24
              : items.length < 20
              ? .15
              : .125),
    );
    void place(String id, Offset center) {
      final box = field.currentContext?.findRenderObject() as RenderBox?;
      if (box == null || !box.hasSize) return;
      final local = box.globalToLocal(center);
      if (!(Offset.zero & box.size).contains(local)) return;
      final side = stickerSize(box.size);
      final x = (local.dx - side / 2) / (box.size.width - side);
      final y = (local.dy - side / 2) / (box.size.height - side);
      if (items.any((e) => e.id == id)) {
        repo.updateGardenItemPosition(stickerId: id, x: x, y: y);
      } else {
        repo.placeStickerInGarden(id, x: x, y: y);
      }
      speak(id);
    }

    return Meadow(
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  StarWallet(stars: reward.starsTotal),
                  const Spacer(),
                  StoryButton(
                    Icons.play_arrow_rounded,
                    '和小熊玩听音游戏',
                    () => startQuiz(context, ref, topicIndex: 0),
                    color: const Color(0xffff7246),
                  ),
                ],
              ),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, b) {
                  final size = stickerSize(b.biggest);
                  return Stack(
                    key: field,
                    fit: StackFit.expand,
                    children: [
                      if (items.isEmpty)
                        Align(
                          alignment: Alignment.bottomCenter,
                          child: GestureDetector(
                            onTap: () {
                              if (unlocked.isNotEmpty) {
                                speak(unlocked.first);
                                repo.placeStickerInGarden(unlocked.first);
                              } else {
                                startQuiz(context, ref, topicIndex: 0);
                              }
                            },
                            child: SizedBox.square(
                              dimension: size * 1.5,
                              child: const Friend(),
                            ),
                          ),
                        ),
                      for (final item in items)
                        Positioned(
                          left: item.x * (b.maxWidth - size),
                          top: item.y * (b.maxHeight - size),
                          child: GestureDetector(
                            onTap: () => speak(item.id),
                            onDoubleTap: () =>
                                repo.removeStickerFromGarden(item.id),
                            child: Draggable<String>(
                              key: ValueKey('placed-${item.id}'),
                              data: item.id,
                              feedback: sticker(item.id, size),
                              childWhenDragging: SizedBox.square(
                                dimension: size,
                              ),
                              onDragEnd: (d) => place(
                                item.id,
                                d.offset + Offset(size / 2, size / 2),
                              ),
                              child: sticker(item.id, size),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
            if (unlocked.isNotEmpty)
              SizedBox(
                height: 94,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  shrinkWrap: true,
                  children: [
                    for (final id in unlocked)
                      Padding(
                        padding: const EdgeInsets.all(5),
                        child: Material(
                          color: Colors.white,
                          shape: const CircleBorder(),
                          child: Draggable<String>(
                            key: ValueKey('tray-$id'),
                            axis: null,
                            affinity: Axis.vertical,
                            data: id,
                            feedback: sticker(id, 84),
                            onDragEnd: (d) =>
                                place(id, d.offset + const Offset(42, 42)),
                            child: InkWell(
                              customBorder: const CircleBorder(),
                              onTap: () {
                                if (items.any((i) => i.id == id)) {
                                  repo.removeStickerFromGarden(id);
                                } else {
                                  speak(id);
                                  repo.placeStickerInGarden(id);
                                }
                              },
                              child: Stack(
                                children: [
                                  sticker(id, 84),
                                  if (items.any((i) => i.id == id))
                                    const Icon(
                                      Icons.check_circle,
                                      color: Colors.teal,
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
