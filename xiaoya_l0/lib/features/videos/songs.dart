import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:just_audio/just_audio.dart';

import '../../core/audio/voice_prompt_player.dart';
import '../../data/providers.dart';
import '../../widgets/story.dart';

const songs = [
  ('jump', 'I Can Jump!', 'move', 0xff268878),
  ('chicks', 'Count the Chicks', 'count', 0xffb76526),
  ('night', 'Good Night', 'night', 0xff6650ad),
];

class SongsPage extends StatefulWidget {
  const SongsPage({super.key});
  @override
  State<SongsPage> createState() => _SongsPageState();
}

class _SongsPageState extends State<SongsPage> {
  int? selected;
  void close() {
    if (selected != null) {
      setState(() => selected = null);
    } else if (context.canPop()) {
      context.pop();
    } else {
      context.go('/today');
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Meadow(
      haze: true,
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(8),
              child: Row(
                children: [
                  StoryButton(Icons.close_rounded, '返回', close, size: 56),
                  Expanded(
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(32),
                        ),
                        child: FittedBox(
                          child: Text(
                            selected == null ? '♫  儿歌' : songs[selected!].$2,
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w900,
                              color: Color(0xff245a75),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 56),
                ],
              ),
            ),
            Expanded(
              child: selected != null
                  ? SongPlayer(index: selected!)
                  : LayoutBuilder(
                      builder: (_, b) {
                        final wide = b.maxWidth > b.maxHeight;
                        return Center(
                          child: Flex(
                            direction: wide ? Axis.horizontal : Axis.vertical,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              for (final (i, song) in songs.indexed)
                                Flexible(
                                  child: Padding(
                                    padding: const EdgeInsets.all(8),
                                    child: AspectRatio(
                                      aspectRatio: 1.55,
                                      child: Material(
                                        color: Color(song.$4),
                                        clipBehavior: Clip.antiAlias,
                                        borderRadius: BorderRadius.circular(24),
                                        child: InkWell(
                                          key: ValueKey('song-${song.$1}'),
                                          onTap: () =>
                                              setState(() => selected = i),
                                          child: Column(
                                            children: [
                                              Expanded(
                                                flex: 4,
                                                child: Stack(
                                                  fit: StackFit.expand,
                                                  children: [
                                                    Image.asset(
                                                      'assets/movies/${song.$3}.jpg',
                                                      fit: BoxFit.cover,
                                                    ),
                                                    const Align(
                                                      alignment:
                                                          Alignment.bottomRight,
                                                      child: Icon(
                                                        Icons
                                                            .play_circle_fill_rounded,
                                                        size: 45,
                                                        color: Colors.white,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              Expanded(
                                                child: FittedBox(
                                                  child: Text(
                                                    song.$2,
                                                    style: const TextStyle(
                                                      color: Colors.white,
                                                      fontWeight:
                                                          FontWeight.w900,
                                                      fontSize: 24,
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
                                ),
                            ],
                          ),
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

class SongPlayer extends ConsumerStatefulWidget {
  const SongPlayer({super.key, required this.index, this.onFinished});
  final VoidCallback? onFinished;
  final int index;
  @override
  ConsumerState<SongPlayer> createState() => _SongState();
}

class _SongState extends ConsumerState<SongPlayer> with WidgetsBindingObserver {
  final player = AudioPlayer();
  late final song = songs[widget.index];
  List lines = [];
  bool failed = false, active = true, logged = false;
  StreamSubscription<PlayerState>? sub;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    load();
  }

  Future<void> load() async {
    try {
      final catalog = jsonDecode(
        await rootBundle.loadString('assets/audio/songs/songs.json'),
      ) as List;
      final row = catalog.singleWhere((r) => r['id'] == song.$1);
      await VoicePromptPlayer.ensurePlaybackSession();
      if (!mounted) return;
      await player.setAsset('assets/audio/songs/${song.$1}.wav');
      if (!mounted) return;
      sub = player.playerStateStream.listen((state) {
        if (!mounted) return;
        if (state.processingState == ProcessingState.completed && !logged) {
          logged = true;
          ref.read(activityLogProvider).complete('song', song.$1);
          widget.onFinished?.call();
        }
        setState(() {});
      });
      setState(() => lines = row['lines'] as List);
      if (active) play();
    } catch (_) {
      if (mounted) setState(() => failed = true);
    }
  }

  Future<void> play({bool restart = false}) async {
    try {
      if (restart || player.processingState == ProcessingState.completed) {
        logged = false;
        await player.seek(Duration.zero);
      }
      if (mounted && active) await player.play();
    } catch (_) {
      if (mounted) setState(() => failed = true);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    active = state == AppLifecycleState.resumed;
    if (!active) player.pause();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    sub?.cancel();
    player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (failed) return const Center(child: Text('播放失败，请返回重新选择'));
    if (lines.isEmpty) return const Center(child: CircularProgressIndicator());
    final running =
        player.playing && player.processingState != ProcessingState.completed;
    return StreamBuilder<Duration>(
      stream: player.positionStream,
      builder: (_, snapshot) {
        final ms = (snapshot.data ?? Duration.zero).inMilliseconds;
        final i = lines.lastIndexWhere((r) => r[0] <= ms);
        final line = i < 0 ? null : lines[i];
        final phase = ms * pi / 300;
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: AspectRatio(
                    aspectRatio: 1.6,
                    child: Container(
                      decoration: BoxDecoration(
                        color: song.$1 == 'night'
                            ? const Color(0xff344678)
                            : const Color(0xfffffaf0),
                        borderRadius: BorderRadius.circular(32),
                        border: Border.all(color: Colors.white, width: 5),
                      ),
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        children: [
                          Expanded(
                            flex: 3,
                            child: Center(
                              child: FractionallySizedBox(
                                heightFactor: .8,
                                child: Transform.rotate(
                                  angle: sin(phase) * .085,
                                  child: Transform.scale(
                                    scale: 1 + .065 * cos(phase),
                                    child: FittedBox(
                                      child: Text(
                                        line?[2] ?? '🎵',
                                        style: const TextStyle(fontSize: 120),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: FittedBox(
                              child: Text(
                                line?[1] ?? song.$2,
                                style: TextStyle(
                                  color: song.$1 == 'night'
                                      ? Colors.white
                                      : Color(song.$4),
                                  fontWeight: FontWeight.w900,
                                  fontSize: 40,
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
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: (ms / 24000).clamp(0.0, 1.0),
                minHeight: 6,
                color: Color(song.$4),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: min(72.0, MediaQuery.sizeOf(context).height * .16),
                child: FittedBox(
                  child: Row(
                    children: [
                      StoryButton(
                        Icons.replay_rounded,
                        '从头听',
                        () => play(restart: true),
                      ),
                      const SizedBox(width: 18),
                      StoryButton(
                        running
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        '播放或暂停',
                        () {
                          if (running) {
                            player.pause();
                          } else {
                            play();
                          }
                        },
                        color: Color(song.$4),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
