import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../play/quiz.dart';
import '../../core/audio/voice_prompt_player.dart';
import '../../data/providers.dart';
import '../../data/models/film.dart';
import '../../data/repositories/activity_log.dart';
import '../../widgets/story.dart';
import '../../widgets/star_wallet.dart';

class TodayHomePage extends ConsumerStatefulWidget {
  const TodayHomePage({super.key});
  @override
  ConsumerState<TodayHomePage> createState() => _HomeState();
}

class _HomeState extends ConsumerState<TodayHomePage> {
  VoicePromptPlayer get voice => ref.read(bookVoice);
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && ModalRoute.of(context)?.isCurrent == true) {
        voice.playAsset('audio/prompts/hello.wav');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final stars = ref.watch(rewardsProvider).valueOrNull?.starsTotal ?? 0;
    return Meadow(
      child: SafeArea(
        child: ref
            .watch(todayPlanProvider)
            .when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => Center(
                child: StoryButton(
                  Icons.refresh,
                  '重新加载',
                  () => ref.invalidate(todayPlanProvider),
                ),
              ),
              data: (plan) {
                void go(String path) {
                  voice.stop();
                  context.go(path);
                }

                void start() {
                  if (plan.softCapHit) {
                    voice.playAsset('audio/studio/rest.wav');
                    return;
                  }
                  if (plan.todayComplete) {
                    go('/adventures');
                    return;
                  }
                  voice.stop();
                  context.push('/lesson/${plan.nextLessonId}');
                }

                final done =
                    ref.watch(finishedStories).valueOrNull ?? <String>{};
                final next =
                    storyNames.keys
                        .where((id) => !done.contains(id))
                        .firstOrNull ??
                    storyNames.keys.elementAt(DateTime.now().day % 3);
                void story(String id) {
                  if (plan.softCapHit) return start();
                  voice.stop();
                  context.push('/mia/$id');
                }

                final films = plan.localVideoEnabled
                    ? ref.watch(filmsProvider).valueOrNull
                    : null;
                final seen = plan.localVideoEnabled
                    ? ref.watch(watchedFilmsProvider).valueOrNull
                    : null;
                final played = ref.watch(playedScenesProvider).valueOrNull;
                final film = films == null || films.isEmpty
                    ? null
                    : films
                              .where(
                                (item) => !(seen ?? const <String>{}).contains(
                                  item.id,
                                ),
                              )
                              .firstOrNull ??
                          films[DateTime.now().day % films.length];
                final game =
                    activityNames.keys
                        .where(
                          (id) =>
                              !(played ?? const <String>{}).contains(id) &&
                              id != film?.game,
                        )
                        .firstOrNull ??
                    activityNames.keys.elementAt(
                      DateTime.now().day % activityNames.length,
                    );
                void visit(String path) {
                  voice.stop();
                  context.push(path);
                }

                return LayoutBuilder(
                  builder: (context, b) {
                    final side = b.biggest.shortestSide;

                    final large = min(side * .298, 140.0);
                    final shortcut = min(b.maxWidth * .273, large * 1.22);
                    final space = min(48.0, b.maxWidth * .043);
                    final more = !plan.softCapHit && shortcut >= 60;
                    final label = plan.softCapHit
                        ? '休息一下'
                        : plan.todayComplete
                        ? '互动乐园'
                        : '开始今天的课';
                    return Stack(
                      children: [
                        Positioned(
                          top: 12,
                          left: 16,
                          child: Semantics(
                            label: '星星和贴纸',
                            button: !plan.softCapHit,
                            child: GestureDetector(
                              onTap: plan.softCapHit
                                  ? null
                                  : () => go('/garden'),
                              child: StarWallet(stars: stars),
                            ),
                          ),
                        ),
                        Positioned(
                          top: 10,
                          right: 14,
                          child: StoryButton(
                            Icons.settings_rounded,
                            '家长',
                            () {
                              voice.stop();
                              context.push('/parent/gate');
                            },
                            size: 58,
                            color: const Color(0xff679bb8),
                          ),
                        ),
                        Align(
                          alignment: const Alignment(0, -.22),
                          child: Semantics(
                            button: true,
                            label: plan.softCapHit
                                ? label
                                : 'Mia 故事课 ${storyNames[next]}',
                            child: GestureDetector(
                              onTap: () => story(next),
                              child: SizedBox.square(
                                dimension: min(
                                  b.maxWidth * .82,
                                  b.maxHeight * .49,
                                ),
                                child: Friend(
                                  react: plan.softCapHit ? 'sleep' : null,
                                ),
                              ),
                            ),
                          ),
                        ),
                        if (!plan.softCapHit)
                          Positioned(
                            top: 8,
                            left: 82,
                            right: 82,
                            child: Center(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Material(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(40),
                                  elevation: 3,
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const SizedBox(width: 16),
                                      const Text(
                                        'Mia 故事课',
                                        style: TextStyle(
                                          color: Color(0xff215471),
                                          fontWeight: FontWeight.w900,
                                          fontSize: 20,
                                        ),
                                      ),
                                      for (final (i, id)
                                          in storyNames.keys.indexed)
                                        Semantics(
                                          label: storyNames[id],
                                          button: true,
                                          child: InkWell(
                                            key: ValueKey('story-$id'),
                                            borderRadius: BorderRadius.circular(
                                              36,
                                            ),
                                            onTap: () => story(id),
                                            child: Container(
                                              margin: const EdgeInsets.all(4),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 12,
                                                    vertical: 4,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: id == next
                                                    ? const Color(0xffffe58f)
                                                    : Colors.transparent,
                                                borderRadius:
                                                    BorderRadius.circular(30),
                                              ),
                                              child: Text(
                                                ['🐶', '🎈', '🍎'][i],
                                                style: const TextStyle(
                                                  fontSize: 35,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        Positioned(
                          bottom: b.maxHeight * .055,
                          left: 0,
                          right: 0,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              if (more && film == null) ...[
                                _Preview(
                                  key: const ValueKey('home-book'),
                                  width: shortcut,
                                  name: '点读',
                                  icon: Icons.volume_up_rounded,
                                  color: const Color(0xff16ab9c),
                                  labels: plan.childTextLabels,
                                  onTap: () => go('/play'),
                                  art: ColoredBox(
                                    color: const Color(0xffc1f3e1),
                                    child: Center(
                                      child: Text(
                                        '📚',
                                        style: TextStyle(
                                          fontSize: shortcut * .41,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(width: space),
                              ],
                              if (more && film != null) ...[
                                _Preview(
                                  key: const ValueKey('home-movie'),
                                  width: shortcut,
                                  name: film.title,
                                  icon: Icons.play_arrow_rounded,
                                  color: const Color(0xfff45772),
                                  labels: plan.childTextLabels,
                                  onTap: () => visit('/watch/${film.id}'),
                                  art: Image.asset(
                                    film.poster,
                                    fit: BoxFit.cover,
                                    cacheWidth: 440,
                                  ),
                                ),
                                SizedBox(width: space),
                              ],
                              StoryButton(
                                plan.softCapHit
                                    ? Icons.bedtime_rounded
                                    : plan.todayComplete
                                    ? Icons.auto_awesome_rounded
                                    : Icons.play_arrow_rounded,
                                label,
                                start,
                                key: const ValueKey('home-plan'),
                                size: large,
                                color: const Color(0xffff643d),
                              ),
                              if (more) ...[
                                SizedBox(width: space),
                                _Preview(
                                  key: const ValueKey('home-game'),
                                  width: shortcut,
                                  name: activityNames[game]!,
                                  icon: game == 'echo'
                                      ? Icons.record_voice_over_rounded
                                      : Icons.sports_esports_rounded,
                                  color: const Color(0xff8960df),
                                  labels: plan.childTextLabels,
                                  onTap: () => visit('/adventures/$game'),
                                  art: DecoratedBox(
                                    decoration: const BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                        colors: [
                                          Color(0xffffebc1),
                                          Color(0xffffb17e),
                                        ],
                                      ),
                                    ),
                                    child: Center(
                                      child: Text(
                                        game == 'echo' ? '🐥' : prizes[game]!,
                                        style: TextStyle(
                                          fontSize: shortcut * .446,
                                          height: 1.1,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                );
              },
            ),
      ),
    );
  }
}

class _Preview extends StatelessWidget {
  const _Preview({
    super.key,
    required this.width,
    required this.name,
    required this.icon,
    required this.color,
    required this.labels,
    required this.onTap,
    required this.art,
  });
  final double width;
  final String name;
  final IconData icon;
  final Color color;
  final bool labels;
  final VoidCallback onTap;
  final Widget art;
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: name,
    child: GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: width,
        height: width * .76,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              bottom: width * .1,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(width * .168),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x40245842),
                      blurRadius: 10,
                      offset: Offset(0, 6),
                    ),
                  ],
                ),
                padding: EdgeInsets.all(width * .034),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(width * .137),
                  child: art,
                ),
              ),
            ),
            Align(
              alignment: Alignment.bottomLeft,
              child: Container(
                width: width * .326,
                height: width * .326,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color,
                  border: Border.all(color: Colors.white, width: width * .02),
                ),
                child: Icon(icon, size: width * .195, color: Colors.white),
              ),
            ),
            if (labels)
              Positioned(
                right: 0,
                bottom: 0,
                width: width * .68,
                child: FittedBox(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      color: Colors.white,
                    ),
                    child: Text(
                      name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Color(0xff204569),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}
