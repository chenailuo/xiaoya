import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/audio/shadow_recorder.dart';
import '../../core/audio/voice_prompt_player.dart';
import '../../data/providers.dart';
import '../../widgets/story.dart';
import 'adventures.dart';

const actions = ['jump', 'wave', 'fly', 'dance', 'spin', 'sleep'];

class EchoScene extends ConsumerStatefulWidget {
  const EchoScene({
    super.key,
    required this.exit,
    required this.finish,
    this.practice = false,
  });
  final bool practice;
  final VoidCallback exit, finish;
  @override
  ConsumerState<EchoScene> createState() => _EchoState();
}

enum _Phase { idle, asking, recording, playback, denied, finished }

class _EchoState extends ConsumerState<EchoScene>
    with SingleTickerProviderStateMixin {
  final voice = VoicePromptPlayer();
  ShadowRecorder? recorder;
  late final clock = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2500),
  )..repeat();
  int index = 0, session = 0;
  _Phase phase = _Phase.idle;
  List<String> get steps =>
      widget.practice ? const ['jump', 'wave', 'dance'] : actions;
  String get action => steps[index];
  bool get ready => phase == _Phase.idle || phase == _Phase.denied;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) model(welcome: true);
    });
  }

  @override
  void dispose() {
    session++;
    clock.dispose();
    voice.dispose();
    recorder?.dispose();
    super.dispose();
  }

  Future<void> model({bool welcome = false}) async {
    if (!ready) return;
    final id = ++session;
    if (welcome) await voice.playAsset(line('echo'));
    if (!mounted || id != session) return;
    clock.value = 0;
    clock.repeat();
    await voice.playAsset(line(action));
    if (!mounted || id != session) return;
    await Future<void>.delayed(const Duration(milliseconds: 550));
    if (mounted && id == session) await voice.playAsset(line('turn'));
  }

  Future<void> speak() async {
    if (!ready) return;
    session++;
    setState(() => phase = _Phase.asking);
    try {
      await voice.stop();
      if (!mounted) return;
      final mic = recorder ??= ShadowRecorder();
      final granted = await mic.ensureMicPermission();
      if (!mounted) return;
      if (!granted) {
        setState(() => phase = _Phase.denied);
        return;
      }
      setState(() => phase = _Phase.recording);
      final take = await mic.recordTake(
        duration: const Duration(milliseconds: 3500),
      );
      if (!mounted) return;
      if (take == null) {
        setState(() => phase = _Phase.denied);
        return;
      }
      ref.read(activityLogProvider).complete('record', action);
      setState(() => phase = _Phase.playback);
      await voice.playAsset(line('listen'));
      if (!mounted) return;
      await mic.playLast();
      if (!mounted) return;
      setState(() => phase = _Phase.idle);
      next();
    } catch (e) {
      if (mounted) setState(() => phase = _Phase.denied);
    }
  }

  void next() {
    if (!ready) return;
    session++;
    voice.stop();
    if (index == steps.length - 1) {
      setState(() => phase = _Phase.finished);
      widget.finish();
      return;
    }
    setState(() {
      index++;
      phase = _Phase.idle;
    });
    model();
  }

  @override
  Widget build(BuildContext context) {
    final micEnabled =
        ref.watch(profileProvider).valueOrNull?.readAloudEnabled ?? false;
    final recording = phase == _Phase.recording;
    return Meadow(
      child: SafeArea(
        child: Column(
          children: [
            SceneHeader(
              exit: widget.exit,
              listen: model,
              total: steps.length,
              done: phase == _Phase.finished ? steps.length : index,
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, b) {
                  final size = min(b.maxWidth * .9, b.maxHeight * .79);
                  return AnimatedBuilder(
                    animation: clock,
                    child: Semantics(
                      button: true,
                      label: 'I can $action!',
                      child: GestureDetector(
                        key: const ValueKey('echo-model'),
                        onTap: model,
                        child: SizedBox.square(
                          dimension: size,
                          child: Friend(react: action),
                        ),
                      ),
                    ),
                    builder: (_, child) {
                      final t = clock.value, angle = t * 2 * pi;
                      final jump = 1 - pow(2 * ((t * 2) % 1) - 1, 2).toDouble();
                      final height = switch (action) {
                        'jump' => jump * .30,
                        'fly' => .19 - .11 * cos(angle * 2),
                        'dance' => .05 * jump,
                        _ => 0.0,
                      };
                      final turn = switch (action) {
                        'dance' => .26 * sin(angle * 3),
                        'sleep' => -.18,
                        'wave' => .08 * sin(angle * 2),
                        _ => 0.0,
                      };
                      final shift = action == 'dance'
                          ? .15 * sin(angle)
                          : action == 'fly'
                          ? .1 * sin(angle)
                          : 0.0;
                      return Stack(
                        fit: StackFit.expand,
                        alignment: Alignment.center,
                        children: [
                          Positioned(
                            bottom: b.maxHeight * .065,
                            child: Container(
                              width: size * (.52 - height * .68),
                              height: size * .065,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: RadialGradient(
                                  colors: [
                                    Color(0x604a541e),
                                    Color(0x004a541e),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          Center(
                            child: Transform.translate(
                              offset: Offset(
                                shift * size,
                                size * (.087 - height),
                              ),
                              child: Transform(
                                alignment: Alignment.center,
                                transform: Matrix4.identity()
                                  ..setEntry(3, 2, .00045)
                                  ..rotateZ(turn)
                                  ..rotateY(action == 'spin' ? angle : 0),
                                child: child,
                              ),
                            ),
                          ),
                          if (action == 'sleep')
                            Positioned(
                              right: b.maxWidth * .18,
                              top: b.maxHeight * (.12 + .06 * cos(angle)),
                              child: Text(
                                '💤',
                                style: TextStyle(fontSize: size * .18),
                              ),
                            ),
                          if (recording || phase == _Phase.playback)
                            Align(
                              alignment: Alignment.bottomCenter,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  for (int i = 0; i < 7; i++)
                                    Container(
                                      margin: const EdgeInsets.all(3),
                                      width: 9,
                                      height:
                                          20 + 20 * sin(angle * 4 + i).abs(),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(9),
                                        color: recording ? orange : purple,
                                      ),
                                    ),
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
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 4, 14, 14),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (micEnabled) ...[
                      StoryButton(
                        switch (phase) {
                          _Phase.recording => Icons.graphic_eq_rounded,
                          _Phase.playback => Icons.hearing_rounded,
                          _Phase.denied => Icons.mic_off_rounded,
                          _Phase.asking => Icons.more_horiz_rounded,
                          _ => Icons.mic_rounded,
                        },
                        '跟读并回放',
                        speak,
                        size: 92,
                        color: recording ? orange : purple,
                      ),
                      const SizedBox(width: 30),
                    ],
                    Opacity(
                      opacity: ready ? 1 : .55,
                      child: StoryButton(
                        Icons.arrow_forward_rounded,
                        '下一句',
                        next,
                        size: 78,
                        color: orange,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
