import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:video_player/video_player.dart';

import '../../core/audio/shadow_recorder.dart';
import '../../core/audio/voice_prompt_player.dart';
import '../../data/models/film.dart';
import '../../data/providers.dart';
import '../../widgets/story.dart';
import '../adventures/adventures.dart';
import 'videos_page.dart';

class SayAlongPage extends ConsumerWidget {
  const SayAlongPage({super.key, required this.id});
  final String id;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plan = ref.watch(todayPlanProvider).valueOrNull;
    final items = ref.watch(filmsProvider);
    final film = items.valueOrNull?.where((f) => f.id == id).firstOrNull;
    final mic =
        ref.watch(profileProvider).valueOrNull?.readAloudEnabled == true;
    return Scaffold(
      backgroundColor: theaterBlue,
      body: SafeArea(
        child: plan == null || items.isLoading
            ? const Center(child: CircularProgressIndicator())
            : !plan.localVideoEnabled || plan.softCapHit || film == null
            ? Center(
                child: StoryButton(
                  Icons.home_rounded,
                  '回到首页',
                  () => context.go('/today'),
                ),
              )
            : SpeakAlong(
                key: ValueKey(film.id),
                film: film,
                microphone: mic,
                labels: plan.childTextLabels,
              ),
      ),
    );
  }
}

/// Each example has a deliberate gap before the next line in the original
/// movie. Stop inside that gap so the next utterance never overlaps the child.
class SpeakAlong extends ConsumerStatefulWidget {
  const SpeakAlong({
    super.key,
    required this.film,
    required this.microphone,
    required this.labels,
  });
  final Film film;
  final bool microphone, labels;
  @override
  ConsumerState<SpeakAlong> createState() => _SpeakAlongState();
}

enum _Mode {
  loading,
  starting,
  model,
  waiting,
  permission,
  recording,
  playback,
  denied,
  done,
  failed,
}

class _SpeakAlongState extends ConsumerState<SpeakAlong>
    with WidgetsBindingObserver {
  late final player = VideoPlayerController.asset(widget.film.video);
  late bool captions = widget.labels;
  final voice = VoicePromptPlayer();
  ShadowRecorder? microphone;
  int index = 0, epoch = 0;
  bool active = true, closed = false;
  _Mode mode = _Mode.loading;
  bool get waiting => mode == _Mode.waiting || mode == _Mode.denied;
  bool current(int id) => mounted && !closed && id == epoch && active;
  Film get film => widget.film;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    start();
  }

  Future<void> start() async {
    try {
      await VoicePromptPlayer.ensurePlaybackSession();
      if (!mounted || closed) return;
      await player.initialize();
      if (!mounted || closed) return;
      player.addListener(check);
      if (active) {
        await model();
      } else {
        setState(() => mode = _Mode.waiting);
      }
    } catch (e) {
      fail(e);
    }
  }

  void fail(Object e) {
    debugPrint('Speak along: $e');
    if (mounted && !closed) setState(() => mode = _Mode.failed);
  }

  void check() {
    if (!mounted || closed || !active || mode != _Mode.model) return;
    if (player.value.hasError) {
      fail(player.value.errorDescription ?? 'Video error');
      return;
    }
    if (player.value.position >= film.pauseAt(index)) {
      setState(() => mode = _Mode.waiting);
      pauseAndInvite(epoch);
    }
  }

  Future<void> pauseAndInvite(int id) async {
    await player.pause();
    if (current(id) && waiting) await voice.playAsset(line('turn'));
  }

  Future<void> model() async {
    if (!mounted || closed || !active) return;
    final id = ++epoch;
    setState(() => mode = _Mode.starting);
    try {
      await voice.stop();
      if (!current(id)) return;
      await player.pause();
      if (!current(id)) return;
      await player.seekTo(film.startAt(index));
      if (!current(id)) return;
      setState(() => mode = _Mode.model);
      await player.play();
    } catch (e) {
      if (current(id)) fail(e);
    }
  }

  Future<void> record() async {
    if (!waiting || !widget.microphone || !active) return;
    final id = ++epoch;
    setState(() => mode = _Mode.permission);
    try {
      await voice.stop();
      if (!current(id)) return;
      final mic = microphone ??= ShadowRecorder();
      final granted = await mic.ensureMicPermission();
      if (!mounted || closed || id != epoch) return;
      if (!active) {
        setState(() => mode = _Mode.waiting);
        return;
      }
      if (!granted) {
        setState(() => mode = _Mode.denied);
        return;
      }
      setState(() => mode = _Mode.recording);
      final take = await mic.recordTake(
        duration: const Duration(milliseconds: 3800),
      );
      if (!current(id)) return;
      if (take == null) {
        setState(() => mode = _Mode.denied);
        return;
      }
      ref.read(activityLogProvider).complete('record', '${film.id}_$index');
      setState(() => mode = _Mode.playback);
      await voice.playAsset(line('listen'));
      if (!current(id)) return;
      await mic.playLast();
      if (!current(id)) return;
      setState(() => mode = _Mode.waiting);
      next();
    } catch (e) {
      if (current(id)) setState(() => mode = _Mode.denied);
    }
  }

  Future<void> next() async {
    if (!waiting || !active) return;
    if (index + 1 < film.practice.length) {
      index++;
      model();
      return;
    }
    final id = ++epoch;
    setState(() => mode = _Mode.done);
    ref.read(activityLogProvider).complete('talk', film.id);
    await voice.playAsset(line('done'));
    if (current(id)) close();
  }

  void close() {
    if (closed) return;
    closed = true;
    epoch++;
    voice.stop();
    if (player.value.isInitialized) player.pause();
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/videos');
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    active = state == AppLifecycleState.resumed;
    if (active) {
      if (mode == _Mode.done) close();
      return;
    }
    // iOS temporarily becomes inactive while it presents the permission sheet.
    if (state == AppLifecycleState.inactive && mode == _Mode.permission) return;
    if (mode == _Mode.loading || mode == _Mode.failed || mode == _Mode.done) {
      return;
    }
    epoch++;
    if (player.value.isInitialized) player.pause();
    voice.stop();
    microphone?.dispose();
    microphone = null;
    if (mounted) setState(() => mode = _Mode.waiting);
  }

  @override
  void dispose() {
    closed = true;
    epoch++;
    WidgetsBinding.instance.removeObserver(this);
    player.removeListener(check);
    player.dispose();
    microphone?.dispose();
    voice.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).height < 460;
    final recording = mode == _Mode.recording;
    final replaying = mode == _Mode.playback;
    final size = compact ? 52.0 : 74.0;
    final phrase = film.example(index).text;
    final completed = mode == _Mode.done;
    final controls = FittedBox(
      fit: BoxFit.scaleDown,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            StoryButton(
              Icons.replay_rounded,
              '再听一句',
              () => waiting ? model() : null,
              size: size,
            ),
            if (widget.microphone) ...[
              const SizedBox(width: 26),
              Opacity(
                opacity: waiting || recording || replaying ? 1 : .53,
                child: StoryButton(
                  switch (mode) {
                    _Mode.recording => Icons.graphic_eq_rounded,
                    _Mode.playback => Icons.hearing_rounded,
                    _Mode.denied => Icons.mic_off_rounded,
                    _Mode.permission => Icons.more_horiz_rounded,
                    _ => Icons.mic_rounded,
                  },
                  '跟读并回听',
                  record,
                  size: size * 1.18,
                  color: recording ? cinemaPink : purple,
                ),
              ),
            ],
            const SizedBox(width: 26),
            Opacity(
              opacity: waiting ? 1 : .5,
              child: StoryButton(
                index + 1 == film.practice.length
                    ? Icons.check_rounded
                    : Icons.arrow_forward_rounded,
                '下一句',
                next,
                size: size,
                color: orange,
              ),
            ),
          ],
        ),
      ),
    );
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Row(
          children: [
            const SizedBox(width: 12),
            StoryButton(
              Icons.close_rounded,
              '回到放映厅',
              close,
              size: compact ? 48 : 60,
              color: const Color(0xff48759d),
            ),
            Expanded(
              child: Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (int i = 0; i < film.practice.length; i++)
                      Icon(
                        Icons.star_rounded,
                        size: compact ? 32 : 42,
                        color: i < index || completed
                            ? Colors.amber
                            : Colors.white30,
                      ),
                  ],
                ),
              ),
            ),
            IconButton(
              tooltip: '英文字幕',
              onPressed: () => setState(() => captions = !captions),
              icon: Icon(
                captions
                    ? Icons.closed_caption_rounded
                    : Icons.closed_caption_off_rounded,
                color: captions ? Colors.amber : Colors.white70,
                size: 32,
              ),
            ),
            const SizedBox(width: 12),
          ],
        ),
        const SizedBox(height: 6),
        Flexible(
          child: AspectRatio(
            aspectRatio: 16 / 9,
            child: GestureDetector(
              onTap: () => waiting ? model() : null,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (player.value.isInitialized)
                    VideoPlayer(player)
                  else
                    Image.asset(film.poster, fit: BoxFit.contain),
                  if (mode == _Mode.loading)
                    const Center(child: CircularProgressIndicator()),
                  if (mode == _Mode.failed)
                    Center(
                      child: StoryButton(Icons.close_rounded, '退出', close),
                    ),
                  if (captions)
                    Align(
                      alignment: const Alignment(0, .88),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black54,
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: Text(
                              phrase,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  Positioned(
                    left: 12,
                    top: 12,
                    child: CircleAvatar(
                      backgroundColor: waiting ? purple : theaterBlue,
                      radius: compact ? 20 : 27,
                      child: Icon(
                        completed
                            ? Icons.check_rounded
                            : waiting
                            ? Icons.record_voice_over_rounded
                            : recording
                            ? Icons.mic_rounded
                            : Icons.volume_up_rounded,
                        color: Colors.white,
                        size: compact ? 24 : 34,
                      ),
                    ),
                  ),
                  if (recording)
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: TweenAnimationBuilder<double>(
                        duration: const Duration(milliseconds: 3800),
                        tween: Tween(begin: 0, end: 1),
                        builder: (_, v, _) => LinearProgressIndicator(
                          minHeight: 8,
                          value: v,
                          color: cinemaPink,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        if (mode != _Mode.failed) controls,
      ],
    );
  }
}
