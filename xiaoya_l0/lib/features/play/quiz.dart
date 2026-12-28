import 'dart:async';
import 'dart:math';

import 'package:go_router/go_router.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/audio/voice_prompt_player.dart';
import '../../core/picture_book.dart';
import '../../data/providers.dart';
import '../../widgets/picture.dart';
import '../../widgets/story.dart';

final selectedTopic = StateProvider<int>((ref) => 0);
final lastWord = StateProvider<String?>((ref) => null);
final bookVoice = Provider((ref) {
  final player = VoicePromptPlayer();
  ref.onDispose(player.dispose);
  return player;
});

class Question {
  const Question(this.answer, this.options);
  final String answer;
  final List<String> options;
}

List<Question> questions(
  Topic topic, {
  String? first,
  Random? rng,
  Iterable<String> review = const [],
}) {
  final pool = topic.words.keys.toList()..shuffle(rng);
  final familiar = review
      .where((w) => w != first && pool.contains(w))
      .toSet()
      .take(2)
      .toList();
  pool.removeWhere(familiar.contains);
  pool.insertAll(0, familiar);
  if (pool.remove(first)) pool.insert(0, first!);
  return [
    for (final target in pool.take(5))
      Question(
        target,
        ([
          target,
          ...((topic.words.keys.where((w) => w != target).toList()
                ..shuffle(rng))
              .take(2)),
        ]..shuffle(rng)),
      ),
  ];
}

void startQuiz(BuildContext context, WidgetRef ref, {int? topicIndex}) {
  ref.read(bookVoice).stop();
  final index = topicIndex ?? ref.read<int>(selectedTopic);
  final word = topicIndex == 0 ? 'bear' : ref.read(lastWord);
  ref.read(lastWord.notifier).state = null;
  context.push(
    Uri(
      path: '/quiz/$index',
      queryParameters: word == null ? null : {'word': word},
    ).toString(),
  );
}

class QuizPage extends ConsumerStatefulWidget {
  const QuizPage({super.key, required this.topic, this.first});
  final Topic topic;
  final String? first;
  @override
  ConsumerState<QuizPage> createState() => _QuizState();
}

class _QuizState extends ConsumerState<QuizPage> {
  final voice = VoicePromptPlayer();
  List<Question> rounds = [];
  bool loading = true;
  Future<void> deal({String? first}) async {
    if (!loading) setState(() => loading = true);
    List<String> review = [];
    try {
      review = await ref.read(progressRepositoryProvider).reviewWords();
    } catch (e) {
      debugPrint('Review unavailable: $e');
    }
    if (!mounted) return;
    setState(() {
      rounds = questions(widget.topic, first: first, review: review);
      index = 0;
      retry = false;
      loading = false;
    });
    repeat();
  }

  int index = 0;
  bool retry = false;
  bool helped = false;
  Timer? _hint;
  void scheduleHint() {
    _hint?.cancel();
    if (helped) return;
    _hint = Timer(const Duration(seconds: 6), () {
      if (!mounted || loading || picked != null || index >= rounds.length) {
        return;
      }
      if (ModalRoute.isCurrentOf(context) != true ||
          WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) {
        scheduleHint();
        return;
      }
      setState(() => helped = true);
      voice.playAsset(bookAudio(question.answer));
    });
  }

  String? picked;
  Question get question => rounds[index];
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) deal(first: widget.first);
    });
  }

  @override
  void dispose() {
    _hint?.cancel();
    voice.dispose();
    super.dispose();
  }

  void repeat() {
    if (!loading && picked == null && index < rounds.length) {
      scheduleHint();
      voice.playAsset(bookAudio(question.answer));
    }
  }

  Future<void> select(String word) async {
    if (picked != null || index >= rounds.length) return;
    _hint?.cancel();
    final yes = word == question.answer;
    setState(() => picked = word);
    ref
        .read(progressRepositoryProvider)
        .recordChoice(question.answer, yes, retry || helped);
    if (yes) {
      await voice.playAsset(
        bookAudio(['Great job', 'Well done', 'Nice work'][index % 3]),
      );
    } else {
      await voice.playAsset('audio/book/miss.wav');
    }
    await Future<void>.delayed(Duration(milliseconds: yes ? 540 : 370));
    if (!mounted) return;
    setState(() {
      if (yes) {
        index++;
        helped = false;
      }
      retry = !yes;
      picked = null;
    });
    if (index == rounds.length) {
      ref.read(activityLogProvider).complete('quiz', widget.topic.id);
    }
    repeat();
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final done = index == rounds.length;
    return Scaffold(
      backgroundColor: const Color(0xffeef8f6),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(10),
              child: Row(
                children: [
                  StoryButton(
                    Icons.close_rounded,
                    '退出小测',
                    () =>
                        context.canPop() ? context.pop() : context.go('/play'),
                    size: 64,
                    color: const Color(0xff6695aa),
                  ),
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        children: [
                          for (int i = 0; i < rounds.length; i++)
                            Icon(
                              Icons.star_rounded,
                              size: 40,
                              color: i < index
                                  ? const Color(0xffffb422)
                                  : const Color(0xffcedfdf),
                            ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox.square(
                    dimension: 64,
                    child: Picture(widget.topic.icon),
                  ),
                ],
              ),
            ),
            Expanded(
              child: done
                  ? Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Flexible(
                          child: AspectRatio(aspectRatio: 1, child: Friend()),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            StoryButton(
                              Icons.check_rounded,
                              '完成',
                              () => context.canPop()
                                  ? context.pop()
                                  : context.go('/play'),
                            ),
                            const SizedBox(width: 24),
                            StoryButton(Icons.replay_rounded, '再玩五题', () {
                              deal();
                            }, color: const Color(0xffff7847)),
                          ],
                        ),
                        const SizedBox(height: 20),
                      ],
                    )
                  : Column(
                      children: [
                        StoryButton(
                          Icons.volume_up_rounded,
                          '再听一遍',
                          repeat,
                          size: MediaQuery.sizeOf(context).shortestSide < 500
                              ? 66
                              : 96,
                          color: const Color(0xffff794d),
                        ),
                        Expanded(
                          child: LayoutBuilder(
                            builder: (context, b) {
                              final cols = b.maxWidth < b.maxHeight ? 2 : 3;
                              final side = min(
                                340.0,
                                min(
                                  b.maxWidth / cols,
                                  b.maxHeight / (cols == 2 ? 2 : 1),
                                ),
                              );
                              return Center(
                                child: SizedBox(
                                  width: side * cols,
                                  child: Wrap(
                                    alignment: WrapAlignment.center,
                                    children: [
                                      for (final w in question.options)
                                        SizedBox.square(
                                          dimension: side,
                                          child: Padding(
                                            padding: EdgeInsets.all(side * .04),
                                            child: PictureCard(
                                              key: ValueKey('answer-$w'),
                                              label: w,
                                              tap: () => select(w),
                                              active: picked == w,
                                              color: w == question.answer
                                                  ? const Color(0xff13aa83)
                                                  : const Color(0xffe69836),
                                              badge:
                                                  picked == null &&
                                                      helped &&
                                                      w == question.answer
                                                  ? Icons.touch_app_rounded
                                                  : picked != w
                                                  ? null
                                                  : w == question.answer
                                                  ? Icons.check_rounded
                                                  : Icons.refresh_rounded,
                                              child: Picture(
                                                w,
                                                symbol: widget.topic.colors
                                                    ? null
                                                    : widget.topic.words[w],
                                              ),
                                            ),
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
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
