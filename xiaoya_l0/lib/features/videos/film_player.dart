import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:video_player/video_player.dart';

import '../../core/audio/voice_prompt_player.dart';
import '../../data/models/film.dart';
import '../../data/providers.dart';
import '../../widgets/story.dart';
import 'videos_page.dart';

class FilmPlayerPage extends ConsumerWidget {
  const FilmPlayerPage({super.key, required this.id});
  final String id;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plan = ref.watch(todayPlanProvider).valueOrNull;
    final movies = ref.watch(filmsProvider);
    Widget back() => Center(
      child: StoryButton(
        Icons.home_rounded,
        '回到首页',
        () => context.go('/today'),
      ),
    );
    return Scaffold(
      backgroundColor: theaterBlue,
      body: SafeArea(
        child: plan == null
            ? const Center(child: CircularProgressIndicator())
            : plan.softCapHit || !plan.localVideoEnabled
            ? back()
            : movies.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, _) => back(),
                data: (items) {
                  final film = items.where((e) => e.id == id).firstOrNull;
                  if (film == null) return back();
                  return Movie(
                    key: ValueKey(film.id),
                    film: film,
                    labels: plan.childTextLabels,
                  );
                },
              ),
      ),
    );
  }
}

class Movie extends ConsumerStatefulWidget {
  const Movie({super.key, required this.film, required this.labels});
  final Film film;
  final bool labels;
  @override
  ConsumerState<Movie> createState() => _MovieState();
}

class _MovieState extends ConsumerState<Movie> with WidgetsBindingObserver {
  late final VideoPlayerController player = VideoPlayerController.asset(
    widget.film.video,
  );
  late bool captions = widget.labels;
  bool ready = false,
      broken = false,
      ended = false,
      leaving = false,
      active = true;
  Timer? advance;
  final voice = VoicePromptPlayer();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    start();
  }

  Future<void> start() async {
    try {
      await VoicePromptPlayer.ensurePlaybackSession();
      if (!mounted) return;
      await player.initialize();
      if (!mounted) return;
      player.addListener(check);
      setState(() => ready = true);
      if (active) await player.play();
    } catch (e) {
      if (mounted) setState(() => broken = true);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    active = state == AppLifecycleState.resumed;
    if (!active) {
      advance?.cancel();
      if (ready) player.pause();
      voice.stop();
    }
  }

  void check() {
    if (!mounted || leaving) return;
    if (player.value.hasError) {
      if (!broken) setState(() => broken = true);
      return;
    }
    if (!player.value.isCompleted || ended) return;
    setState(() => ended = true);
    mark();
    if (active) {
      voice.playAsset('audio/studio/now_you.wav');
      advance = Timer(const Duration(milliseconds: 3400), () {
        if (mounted &&
            active &&
            ended &&
            ModalRoute.of(context)?.isCurrent == true) {
          playGame();
        }
      });
    }
  }

  Future<void> mark() async {
    await ref.read(activityLogProvider).complete('film', widget.film.id);
    if (mounted) ref.invalidate(watchedFilmsProvider);
  }

  void close() {
    if (leaving) return;
    leaving = true;
    advance?.cancel();
    voice.stop();
    if (ready) player.pause();
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/videos');
    }
  }

  void playGame() {
    if (leaving) return;
    leaving = true;
    advance?.cancel();
    voice.stop();
    if (ready) player.pause();
    final route = '/adventures/${widget.film.game}?movie=1';
    if (context.canPop()) {
      context.pushReplacement(route);
    } else {
      context.go(route);
    }
  }

  Future<void> rewind(Duration target) async {
    if (!ready || leaving) return;
    advance?.cancel();
    await voice.stop();
    if (!mounted) return;
    await player.seekTo(target);
    if (!mounted) return;
    setState(() => ended = false);
    if (active) await player.play();
  }

  void toggle() {
    if (!ready || leaving) return;
    if (ended) {
      rewind(Duration.zero);
    } else if (player.value.isPlaying) {
      player.pause();
    } else {
      player.play();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    advance?.cancel();
    voice.dispose();
    player.removeListener(check);
    player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final film = widget.film;
    if (broken) {
      return Center(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            StoryButton(Icons.close_rounded, '离开', close),
            const SizedBox(width: 25),
            StoryButton(Icons.sports_esports_rounded, '进入配套游戏', playGame),
          ],
        ),
      );
    }
    if (!ready) {
      return Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(film.poster, fit: BoxFit.contain),
          const Center(child: CircularProgressIndicator()),
          Positioned(
            top: 8,
            left: 8,
            child: StoryButton(Icons.close_rounded, '退出', close),
          ),
        ],
      );
    }
    return ValueListenableBuilder<VideoPlayerValue>(
      valueListenable: player,
      builder: (context, v, _) {
        final text = captions ? film.captionAt(v.position) : null;
        final compact = MediaQuery.sizeOf(context).height < 500;
        final iconSize = compact ? 55.0 : 68.0;
        final controls = FittedBox(
          fit: BoxFit.scaleDown,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                StoryButton(
                  Icons.close_rounded,
                  '回到放映厅',
                  close,
                  size: iconSize,
                  color: const Color(0xff457698),
                ),
                const SizedBox(width: 16),
                StoryButton(
                  Icons.replay_rounded,
                  '从头看',
                  () => rewind(Duration.zero),
                  size: iconSize,
                ),
                const SizedBox(width: 16),
                StoryButton(
                  v.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                  v.isPlaying ? '暂停' : '继续播放',
                  toggle,
                  size: iconSize * 1.18,
                  color: cinemaPink,
                ),
                const SizedBox(width: 16),
                StoryButton(Icons.record_voice_over_rounded, '重听这句', () {
                  final cue = film.cueAt(v.position);
                  rewind(
                    cue == null
                        ? Duration.zero
                        : cue.at - const Duration(milliseconds: 140),
                  );
                }, size: iconSize),
                const SizedBox(width: 16),
                StoryButton(
                  Icons.sports_esports_rounded,
                  '配套游戏',
                  playGame,
                  size: iconSize,
                  color: const Color(0xffff8441),
                ),
              ],
            ),
          ),
        );
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (!compact)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 6,
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.movie_filter_rounded,
                      color: Color(0xffffcd69),
                      size: 34,
                    ),
                    const SizedBox(width: 10),
                    if (widget.labels)
                      Expanded(
                        child: Text(
                          film.name,
                          style: const TextStyle(
                            fontSize: 20,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      )
                    else
                      const Spacer(),
                    IconButton(
                      onPressed: () => setState(() => captions = !captions),
                      tooltip: '英文字幕',
                      icon: Icon(
                        captions
                            ? Icons.closed_caption_rounded
                            : Icons.closed_caption_off_rounded,
                        size: 36,
                        color: captions ? Colors.amber : Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
            Flexible(
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: GestureDetector(
                  onTap: toggle,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      VideoPlayer(player),
                      if (text != null && !ended)
                        Align(
                          alignment: const Alignment(0, .88),
                          child: FractionallySizedBox(
                            widthFactor: .94,
                            child: Center(
                              heightFactor: 1,
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 4,
                                    horizontal: 16,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(16),
                                    color: Colors.black54,
                                  ),
                                  child: Text(
                                    text,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 29,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      if (!v.isPlaying && !ended)
                        const Center(
                          child: Icon(
                            Icons.play_circle_fill_rounded,
                            size: 88,
                            color: Colors.white,
                          ),
                        ),
                      if (ended)
                        ColoredBox(
                          color: Colors.black38,
                          child: Center(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                StoryButton(
                                  Icons.replay_rounded,
                                  '再看一次',
                                  () => rewind(Duration.zero),
                                ),
                                const SizedBox(width: 30),
                                StoryButton(
                                  Icons.sports_esports_rounded,
                                  '轮到你啦',
                                  playGame,
                                  size: 96,
                                  color: const Color(0xffff7847),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            LinearProgressIndicator(
              value: (v.position.inMilliseconds / v.duration.inMilliseconds)
                  .clamp(0, 1),
              backgroundColor: const Color(0xff426485),
              color: const Color(0xffffd673),
              minHeight: 5,
            ),
            controls,
          ],
        );
      },
    );
  }
}
