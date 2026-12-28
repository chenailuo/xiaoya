import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/audio/voice_prompt_player.dart';
import '../../core/picture_book.dart';
import '../../data/providers.dart';
import 'adventures.dart';
import 'workshop.dart';
import 'places.dart';
import 'everyday.dart';
import 'outdoors.dart';

String studioLine(String id) => 'audio/studio/$id.wav';
const numerals = [
  'one',
  'two',
  'three',
  'four',
  'five',
  'six',
  'seven',
  'eight',
  'nine',
  'ten',
];

const paintedPieces = {
  'happy',
  'sad',
  'sleepy',
  'dog',
  'cat',
  'bunny',
  'bread',
  'cheese',
  'tomato',
  'sun',
  'moon',
  'cloud',
  'flower',
  'pot',
  'seed',
  'can',
  'lamp_on',
  'lamp_off',
  'storybook',
  'apple',
  'ball',
  'banana',
  'bear',
  'boots',
  'box_back',
  'box_front',
  'car',
  'chick',
  'circle',
  'crab',
  'dressed',
  'engine',
  'fish',
  'happy_bear',
  'hat',
  'panda',
  'rabbit',
  'robot',
  'scarf',
  'snow_bear',
  'square',
  'strawberry',
  'triangle',
  'turtle',
  'wagon_0',
  'wagon_1',
  'wagon_2',
};
const backdrops = {
  'weather': 'meadow',
  'grow': 'meadow',
  'feel': 'room',
  'pets': 'meadow',
  'night': 'room',
  'lunch': 'room',
  'tidy': 'room',
  'train': 'station',
  'dress': 'snow',
  'shapes': 'room',
  'where': 'room',
  'count': 'meadow',
  'balloons': 'meadow',
};

const firstSet = <String, List<String>>{
  'weather': ['sun', 'rain', 'snow'],
  'grow': ['seed', 'water', 'flower'],
  'feel': ['happy', 'sad', 'sleepy'],
  'lunch': ['bread', 'cheese', 'tomato'],
  'pets': ['dog', 'cat', 'rabbit'],
  'night': ['book', 'lamp', 'moon'],
  'tidy': ['ball', 'car', 'robot'],
  'train': ['rabbit', 'panda', 'bear'],
  'dress': ['hat', 'scarf', 'boots'],
  'shapes': ['square', 'triangle', 'circle'],
  'where': ['on', 'under', 'in'],
  'count': ['one', 'two', 'three'],
  'balloons': ['red', 'yellow', 'blue'],
};
const extras = <String, List<String>>{
  'tidy': [
    'drum',
    'kite',
    'plane',
    'boat',
    'puzzle',
    'book',
    'teddy bear',
    'train',
  ],
  'train': [
    'cat',
    'duck',
    'dog',
    'lion',
    'pig',
    'frog',
    'tiger',
    'horse',
    'cow',
    'monkey',
    'mouse',
    'elephant',
    'fox',
  ],
  'dress': ['gloves', 'coat', 'socks', 'glasses'],
  'shapes': ['star', 'heart', 'diamond', 'rectangle'],
  'balloons': ['green', 'purple', 'pink', 'orange', 'black', 'white', 'brown'],
};

class Turn {
  const Turn(this.target, this.choices);
  final String target;
  final List<String> choices;
}

List<Turn> makeTurns(String scene, {bool familiar = false, Random? rng}) {
  final core = firstSet[scene]!;
  final other = extras[scene] ?? const <String>[];
  final bag = [...core, if (familiar) ...other]..shuffle(rng);
  final targets = switch (scene) {
    'shapes' || 'dress' || 'lunch' || 'grow' || 'night' => core,
    'where' || 'weather' || 'feel' || 'pets' => core.toList()..shuffle(rng),
    'count' =>
      familiar ? (numerals.toList()..shuffle(rng)).take(5).toList() : core,
    'train' || 'tidy' || 'balloons' =>
      familiar
          ? bag.take(scene == 'balloons' ? 5 : core.length).toList()
          : (core.toList()..shuffle(rng)),
    _ => throw ArgumentError.value(scene),
  };
  return [
    for (final target in targets)
      Turn(
        target,
        ['feel', 'pets'].contains(scene)
            ? bag
            : scene == 'where' || scene == 'night'
            ? core
            : ([
                target,
                ...((scene == 'count'
                            ? numerals.take(familiar ? 10 : core.length)
                            : bag)
                        .where((x) => x != target)
                        .toList()
                      ..shuffle(rng))
                    .take(2),
              ]..shuffle(rng)),
      ),
  ];
}

class Piece extends StatelessWidget {
  const Piece(this.word, {super.key, this.size});
  final String word;
  final double? size;
  @override
  Widget build(BuildContext context) {
    final art = paintedPieces.contains(word)
        ? Image.asset(
            'assets/images/pieces/$word.png',
            fit: BoxFit.contain,
            gaplessPlayback: true,
          )
        : switch (word) {
            'star' => const FittedBox(
              child: Icon(
                Icons.star_rounded,
                size: 100,
                color: Color(0xffe6a112),
              ),
            ),
            'heart' => const FittedBox(
              child: Icon(
                Icons.favorite_rounded,
                size: 100,
                color: Color(0xfff65b86),
              ),
            ),
            'diamond' => FractionallySizedBox(
              widthFactor: .57,
              heightFactor: .57,
              child: Transform.rotate(
                angle: pi / 4,
                child: const ColoredBox(color: Color(0xff6e68d9)),
              ),
            ),
            'rectangle' => const FractionallySizedBox(
              widthFactor: .91,
              heightFactor: .52,
              child: ColoredBox(color: Color(0xff29b58f)),
            ),
            _ => FittedBox(
              child: Text(
                pictures[word] ?? '⭐',
                style: const TextStyle(
                  fontSize: 94,
                  height: 1.1,
                  decoration: TextDecoration.none,
                ),
              ),
            ),
          };
    return size == null ? art : SizedBox.square(dimension: size, child: art);
  }
}

class Studio extends ConsumerStatefulWidget {
  const Studio({
    super.key,
    required this.scene,
    required this.exit,
    required this.finish,
    this.familiar = false,
  });
  final String scene;
  final VoidCallback exit, finish;
  final bool familiar;
  @override
  ConsumerState<Studio> createState() => _StudioState();
}

typedef Pick = void Function(String word, {Offset? drop});

/// One immutable snapshot shared by background, drop targets and moving pieces.
class StageFrame {
  StageFrame({
    required this.scene,
    required this.round,
    required this.steps,
    required this.selection,
    required this.assist,
    required this.drop,
    required this.phase,
    this.finale = 0,
    required this.time,
    required this.pick,
  });
  final String scene;
  final List<Turn> steps;
  final int round;
  final bool assist;
  final Offset? drop;
  final String? selection;
  final double phase, time, finale;
  final Pick pick;

  Turn get current => steps[round];
  String get target => current.target;
  bool get busy => selection != null;
  bool get correct => selection == target;
  bool get last => round == steps.length - 1;
  bool get placed => correct && phase >= .73;
  double get travel =>
      Curves.easeInOutCubic.transform((phase / .73).clamp(0, 1));
  double get shake =>
      busy && !correct ? sin(phase * 6 * pi) * 10 * (1 - phase) : 0;

  Widget hint(String id, {double size = 54}) {
    if (!assist || target != id || busy) return const SizedBox.shrink();
    return IgnorePointer(
      child: Transform.translate(
        offset: Offset(0, 6 * sin(time * 3)),
        child: Icon(
          Icons.touch_app_rounded,
          key: const ValueKey('help-hand'),
          size: size,
          color: const Color(0xffffe07b),
          shadows: const [
            Shadow(
              color: Color(0xaa512f1c),
              blurRadius: 7,
              offset: Offset(0, 3),
            ),
          ],
        ),
      ),
    );
  }
}

class _StudioState extends ConsumerState<Studio> with TickerProviderStateMixin {
  final voice = VoicePromptPlayer();
  final effect = VoicePromptPlayer();
  final field = GlobalKey();
  late final steps = makeTurns(widget.scene, familiar: widget.familiar);
  late final drift = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 7),
  )..repeat();
  late final finale = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );
  late final move = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 980),
  );
  int round = 0;
  int ticket = 0;
  Timer? timer;
  String? selection;
  Offset? drop;
  bool assist = false;
  String get scene => widget.scene;
  String get target => steps[round].target;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final request = ++ticket;
      await voice.playAsset(studioLine(scene));
      if (mounted && request == ticket) prompt();
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    finale.dispose();
    move.dispose();
    drift.dispose();
    voice.dispose();
    effect.dispose();
    super.dispose();
  }

  Future<void> prompt() async {
    if (selection != null) return;
    timer?.cancel();
    final request = ++ticket;
    final name = scene == 'where'
        ? target
        : '${scene}_${target.replaceAll(' ', '_')}';
    await voice.playAsset(studioLine(name));
    if (!mounted || request != ticket) return;
    timer = Timer(const Duration(seconds: 5), () {
      if (!mounted || selection != null) return;
      setState(() => assist = true);
      voice.playAsset(answerSound());
    });
  }

  String answerSound() => switch (scene) {
    'feel' => studioLine('${target}_face'),
    'weather' => studioLine(
      const {'sun': 'sunny', 'rain': 'rainy', 'snow': 'snowy'}[target]!,
    ),
    'grow' when target == 'seed' => studioLine(target),
    'count' || 'shapes' => studioLine(target),
    'where' => studioLine('word_$target'),
    _ => bookAudio(target),
  };
  Future<void> pick(String word, {Offset? drop}) async {
    if (selection != null) return;
    timer?.cancel();
    ticket++;
    final yes = word == target;
    ref.read(progressRepositoryProvider).recordChoice(target, yes, assist);
    final box = field.currentContext?.findRenderObject() as RenderBox?;
    setState(() {
      selection = word;
      this.drop = drop == null ? null : box?.globalToLocal(drop);
    });
    move.duration = Duration(milliseconds: yes ? 1040 : 540);
    final heard = voice.playAsset(yes ? answerSound() : 'audio/book/miss.wav');
    if (yes) {
      final sound = switch (scene) {
        'balloons' || 'count' => 'pop',
        'train' => 'steam',
        'tidy' => 'thump',
        'shapes' => 'tap',
        _ => 'slide',
      };
      effect.playAsset(studioLine(sound));
    }
    await move.forward(from: 0);
    if (!mounted) return;
    await heard;
    if (!mounted) return;
    if (yes) {
      if (round == steps.length - 1) {
        final done = switch (scene) {
          'grow' => 'plant_done',
          'night' => 'goodnight',
          'lunch' => 'eat',
          'tidy' => 'tidied',
          'train' => 'go',
          'shapes' => 'shape_done',
          'dress' => 'warm',
          _ => 'all_done',
        };
        final message = voice.playAsset(studioLine(done));
        if (scene == 'train') {
          effect.playAsset(studioLine('steam'));
          await finale.forward(from: 0);
        }
        await message;
        if (mounted) widget.finish();
        return;
      }
      await voice.playAsset(
        bookAudio(['Great job', 'Well done', 'Nice work'][round % 3]),
      );
      if (!mounted) return;
    }
    setState(() {
      if (yes) round++;
      selection = null;
      this.drop = null;
      assist = !yes;
    });
    prompt();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        if (scene == 'train')
          LayoutBuilder(
            builder: (_, b) => ClipRect(
              child: OverflowBox(
                alignment: Alignment.topCenter,
                minHeight: b.maxHeight * 1.36,
                maxHeight: b.maxHeight * 1.36,
                child: Image.asset(
                  'assets/images/scenes/station.png',
                  alignment: Alignment.topCenter,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          )
        else
          Image.asset(
            'assets/images/scenes/${backdrops[scene]}.png',
            fit: BoxFit.cover,
          ),
        ColoredBox(
          color: Colors.white.withValues(alpha: scene == 'where' ? .29 : .11),
        ),
        if (scene == 'night')
          ColoredBox(color: Color(round < 2 ? 0x9e141947 : 0xdf10113a)),
        SafeArea(
          child: Column(
            children: [
              SceneHeader(
                exit: widget.exit,
                listen: prompt,
                total: steps.length,
                done: round + (selection == target ? 1 : 0),
              ),
              Expanded(
                child: RepaintBoundary(
                  key: field,
                  child: AnimatedBuilder(
                    animation: Listenable.merge([move, drift, finale]),
                    builder: (_, child) {
                      final frame = StageFrame(
                        scene: scene,
                        round: round,
                        steps: steps,
                        selection: selection,
                        assist: assist,
                        drop: drop,
                        phase: move.value,
                        finale: finale.value,
                        time: drift.value * 2 * pi,
                        pick: pick,
                      );
                      return switch (scene) {
                        'grow' ||
                        'pets' ||
                        'feel' ||
                        'weather' ||
                        'night' => Everyday(frame),
                        'where' => Places(frame),
                        'count' || 'balloons' => Outdoors(frame),
                        _ => Workshop(frame),
                      };
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
