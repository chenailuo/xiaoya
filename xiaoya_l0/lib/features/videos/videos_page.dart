import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/models/film.dart';
import '../../data/providers.dart';
import '../../widgets/story.dart';
import '../play/quiz.dart';

const theaterBlue = Color(0xff163452);
const cinemaPink = Color(0xfff05974);

/// Local films only. Opening a poster plays one clip, never a playlist.
class VideosPage extends ConsumerWidget {
  const VideosPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plan = ref.watch(todayPlanProvider).valueOrNull;
    final films = ref.watch(filmsProvider);
    final seen = ref.watch(watchedFilmsProvider).valueOrNull ?? {};
    if (plan == null) return const Center(child: CircularProgressIndicator());
    if (!plan.localVideoEnabled || plan.softCapHit) {
      return Center(
        child: StoryButton(
          Icons.home_rounded,
          '回家',
          () => context.go('/today'),
        ),
      );
    }
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xff214c70), theaterBlue, Color(0xff202955)],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: films.when(
          error: (_, _) => Center(
            child: StoryButton(
              Icons.refresh,
              '重新载入',
              () => ref.invalidate(filmsProvider),
            ),
          ),
          loading: () => const Center(child: CircularProgressIndicator()),
          data: (items) => CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 10),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.movie_filter_rounded,
                        color: Color(0xffffdc85),
                        size: 42,
                      ),
                      const SizedBox(width: 10),
                      if (plan.childTextLabels)
                        const Text(
                          '小芽放映厅',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                for (final film in items)
                                  Icon(
                                    Icons.star_rounded,
                                    size: 22,
                                    color: seen.contains(film.id)
                                        ? const Color(0xffffcb48)
                                        : Colors.white24,
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(14, 6, 14, 18),
                sliver: SliverLayoutBuilder(
                  builder: (context, b) {
                    final cols = b.crossAxisExtent < 520
                        ? 1
                        : b.crossAxisExtent < 1000 ||
                              MediaQuery.orientationOf(context) ==
                                  Orientation.portrait
                        ? 2
                        : 3;
                    return SliverGrid.builder(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: cols,
                        childAspectRatio: 16 / 9,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 17,
                      ),
                      itemCount: items.length,
                      itemBuilder: (_, i) {
                        final film = items[i];
                        final watched = seen.contains(film.id);
                        return Semantics(
                          button: true,
                          label: film.title,
                          child: GestureDetector(
                            key: ValueKey('film-${film.id}'),
                            onTap: () {
                              ref.read(bookVoice).stop();
                              context.push('/watch/${film.id}');
                            },
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(26),
                                color: Colors.white,
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x39000000),
                                    blurRadius: 9,
                                    offset: Offset(0, 5),
                                  ),
                                ],
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(4),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(22),
                                  child: Stack(
                                    fit: StackFit.expand,
                                    children: [
                                      Image.asset(
                                        film.poster,
                                        fit: BoxFit.cover,
                                        cacheWidth: 768,
                                      ),
                                      const DecoratedBox(
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            begin: Alignment.topCenter,
                                            end: Alignment.bottomCenter,
                                            stops: [.61, 1],
                                            colors: [
                                              Colors.transparent,
                                              Color(0x6a102645),
                                            ],
                                          ),
                                        ),
                                      ),
                                      if (watched)
                                        const Positioned(
                                          top: 9,
                                          right: 10,
                                          child: CircleAvatar(
                                            radius: 18,
                                            backgroundColor: Colors.white,
                                            child: Icon(
                                              Icons.star_rounded,
                                              color: Color(0xffffad27),
                                              size: 30,
                                            ),
                                          ),
                                        ),
                                      Positioned(
                                        left: 12,
                                        bottom: 10,
                                        right: 10,
                                        child: Row(
                                          children: [
                                            Container(
                                              width: 50,
                                              height: 50,
                                              decoration: BoxDecoration(
                                                color: cinemaPink,
                                                border: Border.all(
                                                  color: Colors.white,
                                                  width: 3,
                                                ),
                                                shape: BoxShape.circle,
                                              ),
                                              child: const Icon(
                                                Icons.play_arrow_rounded,
                                                color: Colors.white,
                                                size: 38,
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            if (plan.childTextLabels)
                                              Expanded(
                                                child: Text(
                                                  film.name,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 18,
                                                    fontWeight: FontWeight.w800,
                                                  ),
                                                ),
                                              ),
                                            if (!plan.childTextLabels)
                                              const Spacer(),
                                            StoryButton(
                                              Icons.record_voice_over_rounded,
                                              '跟着说 · ${film.title}',
                                              () {
                                                ref.read(bookVoice).stop();
                                                context.push(
                                                  '/talk/${film.id}',
                                                );
                                              },
                                              key: ValueKey('talk-${film.id}'),
                                              size: 52,
                                              color: const Color(0xff8461d5),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
