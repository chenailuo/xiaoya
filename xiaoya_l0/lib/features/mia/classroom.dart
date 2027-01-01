import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/audio/shadow_recorder.dart';
import '../../core/audio/voice_prompt_player.dart';
import '../../data/providers.dart';
import '../../widgets/story.dart';

import '../videos/songs.dart';
import 'prompts.dart';
import 'teacher.dart';

final movementBreakProvider = Provider<Widget Function(VoidCallback)>(
  (ref) =>
      (finish) => SongPlayer(index: 0, onFinished: finish),
);

typedef Item = ({
  String word,
  String cover,
  String art,
  String gift,
  String receiver,
});
const stories = <String, List<Item>>{
  'pet': [
    (word: 'cat', cover: '🌳', art: '🐱', gift: '🐟', receiver: '🐱'),
    (word: 'rabbit', cover: '📦', art: '🐰', gift: '🥕', receiver: '🐰'),
    (word: 'dog', cover: '🏠', art: '🐶', gift: '🦴', receiver: '🐶'),
  ],
  'sky': [
    (word: 'red', cover: '☀️', art: 'red', gift: 'red', receiver: '🐻'),
    (word: 'blue', cover: '☁️', art: 'blue', gift: 'blue', receiver: '🐥'),
    (
      word: 'yellow',
      cover: '🌈',
      art: 'yellow',
      gift: 'yellow',
      receiver: '🐸',
    ),
  ],
  'shop': [
    (word: 'banana', cover: '🛍️', art: '🍌', gift: '🍌', receiver: '🧺'),
    (word: 'orange', cover: '🧺', art: '🍊', gift: '🍊', receiver: '🧺'),
    (word: 'apple', cover: '📦', art: '🍎', gift: '🍎', receiver: '🧺'),
  ],
};

enum Act { intro, reveal, repeat, give, dance, find, phone, reward }

typedef Beat = ({Act act, int target, List<String> lines});
List<Beat> script(String id) {
  final items = stories[id]!;
  Beat beat(Act act, List<String> lines, [int target = 2]) =>
      (act: act, target: target, lines: lines);
  final mix = [0, 1, 2]..shuffle();
  return [
    beat(Act.intro, ['hello', 'name']),
    beat(Act.intro, ['meet', id]),
    for (final (i, item) in items.indexed) ...[
      beat(Act.reveal, ['${item.word}Look'], i),
      beat(Act.repeat, [
        item.word,
        '${item.word}Pair',
        '${item.word}Say',
        'turn',
      ], i),
    ],
    for (final i in mix) beat(Act.give, ['${items[i].word}Give'], i),
    beat(Act.intro, ['${id}End', 'move']),
    beat(Act.dance, []),
    for (final i in mix.reversed) beat(Act.find, ['${items[i].word}Find'], i),
    beat(Act.phone, ['call']),
    for (final i in [1, 0, 2])
      beat(Act.phone, ['${id}Ask', '${items[i].word}Say', 'turn'], i),
    beat(Act.reward, ['bye']),
  ];
}

class Classroom extends ConsumerWidget {
  const Classroom({required this.id, super.key});
  final String id;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plan = ref.watch(todayPlanProvider);
    return Scaffold(
      body: Meadow(
        haze: true,
        child: SafeArea(
          child: plan.isLoading && !plan.hasValue
              ? const Center(child: CircularProgressIndicator())
              : plan.valueOrNull?.softCapHit != false ||
                    !stories.containsKey(id)
              ? Center(
                  child: StoryButton(
                    Icons.home_rounded,
                    '首页',
                    () => context.go('/today'),
                  ),
                )
              : _Session(
                  key: ValueKey(id),
                  id: id,
                  mic:
                      ref
                          .watch(profileProvider)
                          .valueOrNull
                          ?.readAloudEnabled ==
                      true,
                ),
        ),
      ),
    );
  }
}

class _Session extends ConsumerStatefulWidget {
  const _Session({required super.key, required this.id, required this.mic});
  final String id;
  final bool mic;
  @override
  ConsumerState<_Session> createState() => _SessionState();
}

class _SessionState extends ConsumerState<_Session>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  final voice = VoicePromptPlayer();
  late final clock = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 3),
  )..repeat();
  late final beats = script(widget.id);
  List<Item> get items => stories[widget.id]!;
  int step = 0, epoch = 0;
  Beat get beat => beats[step];
  Act get act => beat.act;
  Item get target => items[beat.target];
  List<int> order = [0, 1, 2];
  bool reviewing = false;
  final retry = <int>{};
  ShadowRecorder? mic;
  Timer? timer;
  bool hint = false,
      locked = false,
      won = false,
      talking = false,
      active = true,
      recording = false,
      denied = false;
  String cue = '';
  bool get question => [Act.reveal, Act.give, Act.find].contains(act);
  bool get speaking => act == Act.repeat || act == Act.phone || step == 0;
  bool live(int token) => mounted && token == epoch && active;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    begin();
  }

  @override
  void dispose() {
    epoch++;
    timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    voice.dispose();
    mic?.dispose();
    clock.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.hidden ||
        state == AppLifecycleState.paused) {
      active = false;
      epoch++;
      timer?.cancel();
      voice.stop();
    } else if (state == AppLifecycleState.resumed && !active) {
      active = true;
      if (won) {
        next();
      } else {
        begin();
      }
    }
  }

  void exit() {
    epoch++;
    timer?.cancel();
    voice.stop();
    mic?.stopPlayback();
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/today');
    }
  }

  Future<void> say(String line) async {
    setState(() {
      cue = line;
      talking = true;
    });
    await voice.playAsset('audio/mia/$line.wav');
  }

  void schedule(int token, int ms, VoidCallback action) {
    timer?.cancel();
    timer = Timer(Duration(milliseconds: ms), () {
      if (live(token)) action();
    });
  }

  Future<void> begin() async {
    final token = ++epoch;
    timer?.cancel();
    setState(() {
      hint = won = locked = recording = talking = false;
      cue = '';
    });
    if (act == Act.dance) return;
    for (final line in beat.lines) {
      await say(line);
      if (!live(token)) return;
      if (speaking && line != beat.lines.last) {
        setState(() => talking = false);
        await Future<void>.delayed(
          Duration(milliseconds: line.endsWith('Ask') ? 2600 : 550),
        );
        if (!live(token)) return;
      }
    }
    setState(() => talking = false);
    if (question) {
      schedule(token, 5000, () => setState(() => hint = true));
    } else {
      schedule(
        token,
        act == Act.reward
            ? 3200
            : speaking
            ? 6500
            : 1150,
        next,
      );
    }
  }

  void next() {
    if (!active || !mounted) return;
    timer?.cancel();
    voice.stop();
    if (act == Act.reward) {
      exit();
      return;
    }
    if (act == Act.find &&
        beats[step + 1].act == Act.phone &&
        retry.isNotEmpty) {
      beats.insertAll(step + 1, [
        for (final i in retry)
          (act: Act.find, target: i, lines: ['${items[i].word}Find']),
      ]);
      reviewing = true;
      retry.clear();
    }
    step++;
    order = [0, 1, 2];
    if (act == Act.find || act == Act.give) order.shuffle();
    if (act == Act.reward) {
      final container = ProviderScope.containerOf(context, listen: false);
      ref.read(activityLogProvider).complete('mia', widget.id).then((_) {
        if (container.exists(finishedStories)) {
          container.invalidate(finishedStories);
        }
      });
    }
    begin();
  }

  Future<void> choose(int i) async {
    if (locked || !active || !question) return;
    final token = ++epoch;
    timer?.cancel();
    final correct = i == beat.target;
    if (act == Act.find) {
      ref
          .read(progressRepositoryProvider)
          .recordChoice(target.word, correct, hint);
      if ((!correct || hint) && !reviewing) retry.add(beat.target);
    }
    setState(() {
      locked = true;
      won = correct;
      hint = !correct;
    });
    if (!correct) {
      await say('again');
      if (!live(token)) return;
      await say(beat.lines.last);
      if (live(token)) {
        setState(() {
          locked = false;
          talking = false;
        });
      }
      return;
    }
    await say(
      act == Act.reveal
          ? '${target.word}Pair'
          : act == Act.give
          ? 'nice'
          : 'yes',
    );
    if (!live(token)) return;
    setState(() => talking = false);
    schedule(token, 850, next);
  }

  Future<void> record() async {
    if (!active || recording || talking || !widget.mic) return;
    timer?.cancel();
    final token = ++epoch;
    setState(() => recording = true);
    try {
      final recorder = mic ??= ShadowRecorder();
      if (await recorder.ensureMicPermission() && live(token)) {
        final take = await recorder.recordTake(
          duration: const Duration(milliseconds: 3800),
        );
        if (!live(token)) return;
        if (take != null) {
          ref
              .read(activityLogProvider)
              .complete('record', 'mia_${widget.id}_$step');
          await say('listen');
          if (!live(token)) return;
          setState(() => talking = false);
          await recorder.playLast();
          if (live(token)) next();
          return;
        }
      }
    } catch (e) {
      debugPrint('Mia recording: $e');
    }
    if (live(token)) {
      setState(() {
        denied = true;
        recording = false;
      });
      schedule(token, 4500, next);
    }
  }

  Widget art(String symbol, double size) {
    const colors = {
      'red': 0xfff63744,
      'blue': 0xff2085ff,
      'yellow': 0xffffcd00,
    };
    final color = colors[symbol];
    return SizedBox.square(
      dimension: size,
      child: color == null
          ? FittedBox(
              child: Text(
                symbol,
                style: const TextStyle(
                  fontSize: 110,
                  height: 1.2,
                  decoration: TextDecoration.none,
                ),
              ),
            )
          : Stack(
              alignment: Alignment.topCenter,
              children: [
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Container(
                    height: size * .33,
                    width: 3,
                    color: const Color(0xff506980),
                  ),
                ),
                Container(
                  width: size * .68,
                  height: size * .80,
                  decoration: BoxDecoration(
                    color: Color(color),
                    borderRadius: BorderRadius.circular(size),
                    border: Border.all(color: Colors.white, width: 3),
                  ),
                ),
                Positioned(
                  top: size * .12,
                  left: size * .29,
                  child: Container(
                    width: size * .1,
                    height: size * .19,
                    decoration: BoxDecoration(
                      color: Colors.white54,
                      borderRadius: BorderRadius.circular(size),
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget bob(Widget child, double size, [int phase = 0]) => AnimatedBuilder(
    animation: clock,
    child: child,
    builder: (_, w) {
      final angle = clock.value * pi * 2 + phase;
      return Transform.translate(
        offset: Offset(0, sin(angle) * size * .04),
        child: Transform.rotate(angle: .038 * cos(angle), child: w),
      );
    },
  );
  Widget teacher(double size) => SizedBox.square(
    dimension: size,
    child: CustomPaint(
      painter: MiaPainter(
        clock,
        talking,
        act == Act.intro || act == Act.phone || won || act == Act.reward,
      ),
    ),
  );
  Widget options(double size) {
    final reveal = act == Act.reveal;
    final give = act == Act.give;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        for (final i in order)
          Builder(
            builder: (_) {
              final item = items[i];
              final match = i == beat.target;
              final open = reveal && (i < beat.target || won && match);
              final symbol = give
                  ? item.gift
                  : reveal && !open
                  ? item.cover
                  : item.art;
              final prop = art(symbol, size * .83);
              final selectable = !reveal || match;
              final showHand = match && (hint || reveal) && !won;
              return GestureDetector(
                key: ValueKey('pick-${item.word}'),
                behavior: HitTestBehavior.opaque,
                onTap: selectable ? () => choose(i) : null,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    AnimatedOpacity(
                      opacity: won && !match || reveal && !selectable ? .42 : 1,
                      duration: const Duration(milliseconds: 300),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 350),
                        width: size,
                        height: size,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: won && match
                              ? const Color(0xffb1f9d1)
                              : Colors.white.withValues(alpha: .77),
                          border: Border.all(
                            width: 4,
                            color: showHand
                                ? const Color(0xffffb535)
                                : Colors.white,
                          ),
                        ),
                        child: Center(
                          child: bob(
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 320),
                              transitionBuilder: (w, a) =>
                                  ScaleTransition(scale: a, child: w),
                              child: give && !won
                                  ? Draggable<int>(
                                      data: i,
                                      feedback: prop,
                                      childWhenDragging: Opacity(
                                        opacity: .25,
                                        child: prop,
                                      ),
                                      child: prop,
                                    )
                                  : KeyedSubtree(
                                      key: ValueKey(symbol),
                                      child: prop,
                                    ),
                            ),
                            size,
                            i,
                          ),
                        ),
                      ),
                    ),
                    if (showHand || won && match)
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: bob(
                          Icon(
                            won
                                ? Icons.check_circle_rounded
                                : Icons.touch_app_rounded,
                            size: size * .34,
                            color: won
                                ? const Color(0xff009a71)
                                : const Color(0xff285a83),
                          ),
                          size,
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
      ],
    );
  }

  Widget scene(BoxConstraints b) {
    final w = b.maxWidth, h = b.maxHeight;
    final size = min(w * .29, h * .42);
    final big = min(w * .48, h * .84);
    final call = act == Act.phone;
    if (act == Act.dance) {
      return ref.read(movementBreakProvider)(() {
        if (mounted && act == Act.dance) next();
      });
    }
    if (question)
      return Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              teacher(size),
              if (act == Act.give) ...[
                SizedBox(width: w * .05),
                DragTarget<int>(
                  key: const ValueKey('recipient'),
                  onAcceptWithDetails: (d) => choose(d.data),
                  builder: (_, data, __) => AnimatedScale(
                    scale: data.isNotEmpty ? 1.12 : 1,
                    duration: const Duration(milliseconds: 180),
                    child: Stack(
                      children: [
                        art(target.receiver, size),
                        if (won)
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: art(target.gift, size * .52),
                          ),
                      ],
                    ),
                  ),
                ),
              ] else if (act == Act.find)
                SizedBox.square(dimension: size * .72, child: const Friend()),
            ],
          ),
          options(size),
        ],
      );
    final single = step == 0 || cue == 'meet' || cue == 'call';
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (call)
          DecoratedBox(
            decoration: BoxDecoration(
              color: const Color(0xffe5fcff),
              borderRadius: BorderRadius.circular(big * .18),
              border: Border.all(color: const Color(0xff285079), width: 6),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                teacher(big * .74),
                Icon(Icons.call_rounded, color: Colors.teal, size: big * .15),
              ],
            ),
          )
        else
          teacher(big * (single ? 1 : .78)),
        if (step == 0)
          SizedBox.square(dimension: big * .56, child: const Friend())
        else if (!single)
          TweenAnimationBuilder<double>(
            key: ValueKey(step),
            tween: Tween(begin: .2, end: 1),
            duration: const Duration(milliseconds: 650),
            curve: Curves.easeOutBack,
            builder: (_, v, child) => Transform.scale(scale: v, child: child),
            child: bob(
              art(
                act == Act.reward
                    ? '🌟'
                    : cue == 'move'
                    ? '💃'
                    : act == Act.intro && widget.id == 'shop'
                    ? '🐻'
                    : target.art,
                big * .86,
              ),
              big,
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, b) {
      final button = min(68.0, min(b.maxWidth * .15, b.maxHeight * .16));
      final line = cue == 'turn' && beat.lines.length > 1
          ? beat.lines[beat.lines.length - 2]
          : cue;
      return Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                StoryButton(Icons.close_rounded, '返回', exit, size: button),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: LinearProgressIndicator(
                      borderRadius: BorderRadius.circular(12),
                      minHeight: 12,
                      value: (step + 1) / beats.length,
                      color: const Color(0xffff9e39),
                      backgroundColor: Colors.white,
                    ),
                  ),
                ),
                if (!locked &&
                    !recording &&
                    act != Act.dance &&
                    act != Act.reward)
                  StoryButton(
                    Icons.volume_up_rounded,
                    '再听一次',
                    begin,
                    size: button,
                  ),
              ],
            ),
          ),
          Expanded(child: LayoutBuilder(builder: (_, space) => scene(space))),
          if (act != Act.dance)
            Container(
              margin: const EdgeInsets.fromLTRB(12, 4, 12, 12),
              padding: const EdgeInsets.all(8),
              height: button + 16,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(48),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          prompts[line] ?? '',
                          style: const TextStyle(
                            fontSize: 38,
                            fontWeight: FontWeight.w900,
                            color: Color(0xff234b70),
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (speaking &&
                      (cue == beat.lines.last || recording) &&
                      !talking &&
                      widget.mic &&
                      !denied &&
                      step != 0) ...[
                    if (recording)
                      Icon(
                        Icons.graphic_eq_rounded,
                        size: button,
                        color: Colors.deepOrange,
                      )
                    else
                      StoryButton(
                        Icons.mic_rounded,
                        '录音跟读',
                        record,
                        size: button,
                        color: const Color(0xfff66367),
                      ),
                    const SizedBox(width: 8),
                  ],
                  if (!question && !recording && act != Act.reward)
                    StoryButton(
                      Icons.arrow_forward_rounded,
                      '继续',
                      next,
                      key: const ValueKey('continue'),
                      size: button,
                    ),
                ],
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: StoryButton(
                Icons.arrow_forward_rounded,
                '继续',
                next,
                key: const ValueKey('continue'),
                size: button,
              ),
            ),
        ],
      );
    },
  );
}
