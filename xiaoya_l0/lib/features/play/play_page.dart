import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/picture_book.dart';
import '../../data/providers.dart';
import '../../widgets/story.dart';
import '../../widgets/picture.dart';
import 'quiz.dart';

class PlayPage extends ConsumerStatefulWidget {
  const PlayPage({super.key});
  @override
  ConsumerState<PlayPage> createState() => _PlayState();
}

class _PlayState extends ConsumerState<PlayPage> {
  int request = 0;
  final strip = ScrollController();
  @override
  void dispose() {
    strip.dispose();
    super.dispose();
  }

  Future<void> listen(String w) async {
    final ticket = ++request;
    ref.read(lastWord.notifier).state = w;
    final voice = ref.read(bookVoice);
    await voice.playAsset(bookAudio(w));
    if (!mounted ||
        ticket != request ||
        ref.read(lastWord) != w ||
        !TickerMode.valuesOf(context).enabled ||
        ModalRoute.of(context)?.isCurrent != true) {
      return;
    }
    ref.read(activityLogProvider).complete('word', w);
    final example = examples[w];
    if (example != null) await voice.playAsset(bookAudio(example));
  }

  void choose(int i) {
    request++;
    ref.read(bookVoice).stop();
    ref.read(lastWord.notifier).state = null;
    ref.read(selectedTopic.notifier).state = i;
    if (strip.hasClients) {
      strip.animateTo(
        (i * 88.0 - strip.position.viewportDimension / 2 + 44).clamp(
          0,
          strip.position.maxScrollExtent,
        ),
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    }
  }

  Future<void> menu() async {
    final i = await showDialog<int>(
      context: context,
      builder: (ctx) => Dialog(
        insetPadding: const EdgeInsets.all(12),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680, maxHeight: 680),
          child: GridView.count(
            padding: const EdgeInsets.all(10),
            shrinkWrap: true,
            crossAxisCount: 4,
            children: [
              for (var j = 0; j < topics.length; j++)
                Padding(
                  padding: const EdgeInsets.all(3),
                  child: PictureCard(
                    label: topics[j].name,
                    tap: () => Navigator.pop(ctx, j),
                    child: Picture(topics[j].icon),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    if (mounted && i != null) choose(i);
  }

  @override
  Widget build(BuildContext context) {
    final index = ref.watch(selectedTopic);
    final topic = topics[index];
    final active = ref.watch(lastWord);
    final done = ref.watch(completedLessonIdsProvider).valueOrNull ?? {};
    final pack = ref.watch(coursePackProvider).valueOrNull;
    final games = pack?.units
        .where(
          (u) =>
              u.unitId == topic.id || (topic.letters && u.type == 'alphabet'),
        )
        .expand((u) => u.lessons)
        .where((l) => done.contains(l.lessonId));
    return ColoredBox(
      color: const Color(0xffedf8f6),
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            SizedBox(
              height: 102,
              child: Row(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: StoryButton(
                      Icons.grid_view_rounded,
                      '全部主题',
                      menu,
                      size: 64,
                    ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      controller: strip,
                      scrollDirection: Axis.horizontal,
                      itemCount: topics.length,
                      itemExtent: 88,
                      itemBuilder: (_, i) => Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 10,
                          horizontal: 4,
                        ),
                        child: PictureCard(
                          key: ValueKey('topic-${topics[i].id}'),
                          label: topics[i].name,
                          active: i == index,
                          tap: () => choose(i),
                          child: Picture(topics[i].icon),
                        ),
                      ),
                    ),
                  ),
                  StoryButton(
                    Icons.cloud_rounded,
                    '擦云猜图',
                    () {
                      request++;
                      ref.read(bookVoice).stop();
                      context.push('/adventures/peek');
                    },
                    color: const Color(0xff518bc9),
                    size: 62,
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: StoryButton(
                      Icons.headphones_rounded,
                      '听音选图',
                      () => startQuiz(context, ref),
                      color: const Color(0xffff7646),
                      size: 64,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: GridView.extent(
                key: ValueKey(topic.id),
                maxCrossAxisExtent: 196,
                padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                children: [
                  for (final word in topic.words.keys)
                    PictureCard(
                      key: ValueKey('word-$word'),
                      label: word,
                      tap: () => listen(word),
                      active: active == word,
                      child: Column(
                        children: [
                          Expanded(
                            child: Picture(
                              word,
                              symbol: topic.colors ? null : topic.words[word],
                              example: true,
                            ),
                          ),
                          SizedBox(
                            height: 26,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                topic.letters
                                    ? '$word${word.toLowerCase()} · ${examples[word]}'
                                    : word,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 21,
                                  color: Color(0xff20506a),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (games != null)
                    for (final l in games)
                      PictureCard(
                        label: '复习 ${l.titleEn}',
                        tap: () {
                          request++;
                          ref.read(bookVoice).stop();
                          context.push(
                            '/lesson/${l.lessonId}?focus=${l.lessonId == 'u_body_l1' ? 'bear' : 'game'}&review=1',
                          );
                        },
                        badge: Icons.sports_esports_rounded,
                        child: l.lessonId == 'u_body_l1'
                            ? const Friend(bear: true)
                            : Picture(topic.icon),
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
