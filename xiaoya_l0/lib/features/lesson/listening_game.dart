import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/audio/voice_prompt_player.dart';
import '../../data/models/course_pack.dart';
import '../../widgets/safe_asset_image.dart';
import '../../widgets/story.dart';

class GameDeck {
  GameDeck(GameStep step, {Random? random})
    : flip = step.gameType == 'flip_cards' {
    final c = step.config;
    List<Map<String, dynamic>> rows(String key) =>
        (c[key] as List? ?? []).cast<Map<String, dynamic>>();
    final pairs = rows('pairs');
    final sounds = {for (final r in rows('right')) r['id']: r['audio']};
    final source = flip
        ? pairs
        : (step.gameType == 'match_pairs' || step.gameType == 'drag_match')
        ? rows('left')
        : rows('choices');
    for (final r in source) {
      final item = WordItem.fromJson({
        ...r,
        if (sounds.containsKey(r['id'])) 'audio': sounds[r['id']],
      });
      cards.add(item);
      if (flip) cards.add(item);
    }
    cards.shuffle(random);
    if (step.gameType == 'find_object') {
      for (final r in rows('targets')) {
        targets.add(cards.firstWhere((e) => e.id == r['answer']));
      }
    } else if (!flip) {
      targets.addAll(cards);
      targets.shuffle(random);
    }
  }
  final bool flip;
  final cards = <WordItem>[];
  final targets = <WordItem>[];
}

class GameStageView extends StatefulWidget {
  const GameStageView({
    super.key,
    required this.step,
    required this.onDone,
    this.onChoice,
  });
  final GameStep step;
  final VoidCallback onDone;
  final void Function(String, bool, bool)? onChoice;
  @override
  State<GameStageView> createState() => _GameState();
}

class _GameState extends State<GameStageView> {
  late final deck = GameDeck(widget.step);
  final voice = VoicePromptPlayer();
  final found = <int>{};
  int round = 0;
  int? first, second;
  bool busy = false;
  bool retry = false;
  bool hint = false;
  Timer? reminder;
  int request = 0;
  bool get delivery => widget.step.gameType == 'drag_match';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) prompt();
    });
  }

  @override
  void dispose() {
    reminder?.cancel();
    voice.dispose();
    super.dispose();
  }

  int? flipHint;
  void guideFlip(int ticket) {
    reminder?.cancel();
    reminder = Timer(const Duration(seconds: 5), () {
      if (!mounted || ticket != request || busy) return;
      if (ModalRoute.isCurrentOf(context) != true ||
          WidgetsBinding.instance.lifecycleState == AppLifecycleState.paused) {
        guideFlip(ticket);
        return;
      }
      // The two copies are intentionally the same WordItem instance.
      final i = Iterable<int>.generate(deck.cards.length)
          .where(
            (n) =>
                !found.contains(n) &&
                n != first &&
                (first == null || deck.cards[n].id == deck.cards[first!].id),
          )
          .firstOrNull;
      if (i == null) return;
      setState(() => flipHint = i);
      voice.playAsset(deck.cards[i].audio);
    });
  }

  Future<void> prompt() async {
    final ticket = ++request;
    reminder?.cancel();
    if (deck.flip) {
      await voice.playAsset('audio/prompts/flip_match.wav');
      if (mounted && ticket == request) guideFlip(ticket);
      return;
    }
    final word = deck.targets[round];
    if (delivery && round == 0 && !retry && !hint) {
      await voice.playAsset('audio/studio/drag.wav');
      if (!mounted || ticket != request) return;
    }
    if (widget.step.gameType == 'find_object') {
      await voice.playAsset(
        widget.step.config['promptAudio'] as String?,
        fallback: word.audio,
      );
    } else {
      await voice.playAsset(word.audio);
    }
    if (!mounted || ticket != request || busy) return;
    reminder = Timer(const Duration(seconds: 6), () {
      if (!mounted || ticket != request || busy) return;
      setState(() => hint = true);
      voice.playAsset(word.audio);
    });
  }

  Future<void> pick(int i) async {
    if (busy || found.contains(i) || first == i) return;
    request++;
    reminder?.cancel();
    flipHint = null;
    final word = deck.cards[i];
    if (deck.flip && first == null) {
      setState(() => first = i);
      guideFlip(request);
      voice.playAsset(word.audio);
      return;
    }
    final match = deck.flip
        ? deck.cards[first!].id == word.id
        : deck.targets[round].id == word.id;
    if (!deck.flip) {
      widget.onChoice?.call(deck.targets[round].id, match, retry || hint);
      retry = !match;
    }
    setState(() {
      busy = true;
      second = i;
      if (match) {
        found.add(i);
        if (first != null) found.add(first!);
      }
    });
    await voice.playAsset(
      !deck.flip && !match ? 'audio/book/miss.wav' : word.audio,
    );
    await Future<void>.delayed(Duration(milliseconds: delivery ? 850 : 530));
    if (!mounted) return;
    if (match &&
        (deck.flip
            ? found.length == deck.cards.length
            : round + 1 == deck.targets.length)) {
      await voice.playAsset('audio/rewards/great_job.wav');
      if (mounted) widget.onDone();
      return;
    }
    setState(() {
      if (match && !deck.flip) round++;
      first = null;
      second = null;
      busy = false;
      hint = !deck.flip && !match;
    });
    if (deck.flip) {
      guideFlip(request);
    } else {
      prompt();
    }
  }

  @override
  Widget build(BuildContext context) => delivery
      ? deliveryGame()
      : Column(
          children: [
            if (!deck.flip)
              StoryButton(Icons.volume_up_rounded, '再听一次', () {
                if (!busy) prompt();
              }, size: 64),
            Expanded(
              child: LayoutBuilder(
                builder: (context, b) {
                  final n = deck.cards.length;
                  final cols = n == 6
                      ? 3
                      : n == 3 && b.maxWidth > b.maxHeight
                      ? 3
                      : 2;
                  final size = min(
                    274.0,
                    min(b.maxWidth / cols, b.maxHeight / (n / cols).ceil()),
                  );
                  return Center(
                    child: SizedBox(
                      width: cols * size,
                      child: Wrap(
                        alignment: WrapAlignment.center,
                        children: [
                          for (var i = 0; i < n; i++)
                            SizedBox.square(
                              dimension: size,
                              child: Padding(
                                padding: EdgeInsets.all(size * .04),
                                child: tile(i),
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
  Widget deliveryGame() => Meadow(
    haze: true,
    child: LayoutBuilder(
      builder: (context, b) {
        final w = b.maxWidth, h = b.maxHeight;
        final side = min(182.0, min(h * .32, w * .29));
        final top = h - side * 1.16;
        final hero = min(top * .97, w * .55);
        final goal = Offset(w * .5 + hero * .39, top * .415);
        final n = deck.cards.length;
        final target = deck.targets[round];
        final flying = second != null && found.contains(second);
        Offset start(int i) => Offset(
          w * .5 + (i - (n - 1) * .5) * min(w / (n + .09), side * 1.42),
          h - side * .585,
        );
        Widget piece(int i, double d) => SizedBox.square(
          dimension: d,
          child: SafeAssetImage(path: deck.cards[i].image, fit: BoxFit.contain),
        );
        return Stack(
          fit: StackFit.expand,
          children: [
            Positioned.fromRect(
              rect: Rect.fromCenter(
                center: Offset(w * .5 - hero * .21, top * .5),
                width: hero,
                height: hero,
              ),
              child: Friend(react: flying ? 'wave' : null),
            ),
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: top,
              child: DragTarget<int>(
                key: const ValueKey('delivery-target'),
                onAcceptWithDetails: (d) => pick(d.data),
                builder: (_, hover, _) => Stack(
                  children: [
                    Positioned.fromRect(
                      rect: Rect.fromCenter(
                        center: goal,
                        width: hero * .48,
                        height: hero * .48,
                      ),
                      child: AnimatedScale(
                        scale: hover.isNotEmpty ? 1.1 : 1,
                        duration: const Duration(milliseconds: 180),
                        child: GestureDetector(
                          onTap: () => busy ? null : prompt(),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: hover.isEmpty
                                    ? const Color(0xff86d9eb)
                                    : const Color(0xffffca24),
                                width: 6,
                              ),
                            ),
                            child: flying
                                ? const SizedBox.shrink()
                                : hint
                                ? Padding(
                                    padding: EdgeInsets.all(hero * .06),
                                    child: SafeAssetImage(path: target.image),
                                  )
                                : Icon(
                                    Icons.volume_up_rounded,
                                    color: const Color(0xff16989c),
                                    size: hero * .24,
                                  ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            for (int i = 0; i < n; i++)
              Positioned.fromRect(
                rect: Rect.fromCenter(
                  center: start(i),
                  width: side,
                  height: side,
                ),
                child: Opacity(
                  opacity: found.contains(i) ? .16 : 1,
                  child: Draggable<int>(
                    data: i,
                    maxSimultaneousDrags: busy || found.contains(i) ? 0 : 1,
                    feedback: piece(i, side),
                    childWhenDragging: const SizedBox.shrink(),
                    child: GestureDetector(
                      key: ValueKey('tile-$i'),
                      onTap: () => pick(i),
                      child: Container(
                        padding: EdgeInsets.all(side * .115),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(
                            width: 5,
                            color: hint && target.id == deck.cards[i].id
                                ? Colors.amber
                                : Colors.white,
                          ),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x30226655),
                              blurRadius: 12,
                              offset: Offset(0, 5),
                            ),
                          ],
                        ),
                        child: Stack(
                          fit: StackFit.expand,
                          clipBehavior: Clip.none,
                          children: [
                            piece(i, side),
                            if (hint && !busy && target.id == deck.cards[i].id)
                              Positioned(
                                right: -side * .08,
                                bottom: -side * .08,
                                child: CircleAvatar(
                                  radius: min(20, side * .17),
                                  backgroundColor: const Color(0xffe58c21),
                                  child: Icon(
                                    Icons.touch_app_rounded,
                                    size: min(24, side * .22),
                                    color: Colors.white,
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
            if (flying)
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: const Duration(milliseconds: 620),
                curve: Curves.easeInOutCubic,
                builder: (_, v, _) {
                  final d = side * .77 * (1 - v) + hero * .34 * v;
                  final center =
                      Offset.lerp(start(second!), goal, v)! -
                      Offset(0, sin(v * pi) * side * .4);
                  return IgnorePointer(
                    child: Stack(
                      children: [
                        Positioned.fromRect(
                          rect: Rect.fromCenter(
                            center: center,
                            width: d,
                            height: d,
                          ),
                          child: piece(second!, d),
                        ),
                      ],
                    ),
                  );
                },
              ),
          ],
        );
      },
    ),
  );

  Widget tile(int i) {
    final done = found.contains(i);
    final hidden = deck.flip && !done && first != i && second != i;
    return Semantics(
      button: true,
      label: hidden ? '翻牌' : deck.cards[i].id,
      child: GestureDetector(
        key: ValueKey('tile-$i'),
        onTap: () => pick(i),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color:
                hint &&
                    !busy &&
                    !deck.flip &&
                    deck.cards[i].id == deck.targets[round].id
                ? Colors.amber
                : done
                ? const Color(0xff42c792)
                : second == i
                ? const Color(0xffffce75)
                : Colors.white,
            borderRadius: BorderRadius.circular(28),
            boxShadow: const [
              BoxShadow(
                color: Color(0x27104052),
                blurRadius: 12,
                offset: Offset(0, 5),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: hidden
                  ? ColoredBox(
                      color: flipHint == i
                          ? const Color(0xffe58c21)
                          : const Color(0xff2bbeb6),
                      child: Center(
                        child: Icon(
                          flipHint == i
                              ? Icons.touch_app_rounded
                              : Icons.pets_rounded,
                          color: Colors.white,
                          size: 52,
                        ),
                      ),
                    )
                  : Stack(
                      fit: StackFit.expand,
                      children: [
                        SafeAssetImage(
                          path: deck.cards[i].image,
                          fit: BoxFit.contain,
                        ),
                        if (hint &&
                            !busy &&
                            !deck.flip &&
                            deck.cards[i].id == deck.targets[round].id)
                          const Align(
                            alignment: Alignment.topRight,
                            child: CircleAvatar(
                              backgroundColor: Color(0xffe58c21),
                              child: Icon(
                                Icons.touch_app_rounded,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        if (done)
                          const Align(
                            alignment: Alignment.topRight,
                            child: Icon(
                              Icons.check_circle,
                              color: Color(0xff119963),
                              size: 40,
                            ),
                          ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
