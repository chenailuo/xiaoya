import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/audio/voice_prompt_player.dart';
import '../../core/date_keys.dart';
import '../../core/picture_book.dart';
import '../../data/models/course_pack.dart';
import '../../data/models/film.dart';
import '../../data/providers.dart';
import '../../data/repositories/activity_log.dart';
import '../../data/repositories/usage.dart';

final _history = FutureProvider.autoDispose((ref) async {
  final db = ref.watch(databaseProvider);
  final log = ref.watch(activityLogProvider);
  final repo = ref.watch(progressRepositoryProvider);
  final films = await ref.watch(filmsProvider.future);
  final usage = Usage(db);
  final times = await usage.read();
  final week = <int>[];
  for (int i = -6; i <= 0; i++) {
    final row = i == 0 ? times : await usage.read(shiftDayKey(todayKey(), i));
    week.add(row.values.fold<int>(0, (a, b) => a + b));
  }
  final counts = await Future.wait(
    [
      'game',
      'film',
      'word',
      'quiz',
      'record',
      'talk',
    ].map((kind) => log.today(kind)),
  );
  final names = {...activityNames, for (final t in topics) t.id: t.name};
  final titles = {for (final f in films) f.id: f.title};
  final review = await repo.reviewWords();
  return (
    week: week,
    times: times,
    games: counts[0],
    films: counts[1],
    words: counts[2],
    quizzes: counts[3],
    record: counts[4],
    talk: counts[5],
    names: names,
    titles: titles,
    review: review,
  );
});

String durationLabel(int seconds) =>
    seconds < 60 ? '$seconds 秒' : '${seconds ~/ 60} 分 ${seconds % 60} 秒';

class DayReport extends ConsumerWidget {
  const DayReport({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(_history);
    final plan = ref.watch(todayPlanProvider).valueOrNull;
    final pack = ref.watch(coursePackProvider).valueOrNull;
    final completed =
        ref.watch(completedLessonIdsProvider).valueOrNull ?? <String>{};
    bool canOpen(String id) =>
        plan != null &&
        !plan.softCapHit &&
        (!plan.todayComplete || completed.contains(id));
    final title = Theme.of(context).textTheme.titleMedium
        ?.copyWith(fontWeight: FontWeight.w700);
    return data.when(
      loading: () => const LinearProgressIndicator(),
      error: (_, _) => TextButton(
        onPressed: () => ref.invalidate(_history),
        child: const Text('重新读取今日记录'),
      ),
      data: (d) {
        final peak = d.week.reduce((a, b) => a > b ? a : b).clamp(60, 1 << 32);
        String detail(
          Map<String, int> counts,
          Map<String, String> names,
        ) => counts.entries
            .map(
              (e) =>
                  '${names[e.key] ?? e.key}${e.value == 1 ? "" : " ×${e.value}"}',
            )
            .join('、');
        final review = d.review
            .where((w) => topics.any((t) => t.words.containsKey(w)))
            .take(5)
            .toList();
        final hint = d.games.keys.lastOrNull ?? 'bear';
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                color: const Color(0xffe8f8f4),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('今天  ${durationLabel(d.week.last)}', style: title),
                  Text(
                    '新课 ${plan?.lessonsDoneToday ?? 0} 节  ·  点读 ${d.words.length} 个词  ·  互动 ${d.games.length} 种  ·  看完 ${d.films.length} 集',
                  ),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      for (final (i, n) in d.week.indexed)
                        Expanded(
                          child: Column(
                            children: [
                              FittedBox(
                                child: Text(
                                  n == 0
                                      ? '—'
                                      : n < 60
                                      ? '<1 分'
                                      : '${n ~/ 60} 分',
                                  style: const TextStyle(fontSize: 12),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Container(
                                width: 24,
                                height: 4 + 50 * n / peak,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(9),
                                  color: i == 6
                                      ? const Color(0xff198e7e)
                                      : const Color(0xff81ccbc),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                i == 6
                                    ? '今天'
                                    : shiftDayKey(
                                        todayKey(),
                                        i - 6,
                                      ).substring(5),
                                style: const TextStyle(fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                  if (d.times.isNotEmpty) ...[
                    const Divider(height: 24),
                    Text(
                      d.times.entries
                          .map(
                            (e) =>
                                '${areaNames[e.key] ?? e.key} ${durationLabel(e.value)}',
                          )
                          .join('    '),
                    ),
                  ],
                  if (d.games.isNotEmpty)
                    Text('完成游戏  ${detail(d.games, d.names)}'),
                  if (d.films.isNotEmpty)
                    Text('看完短片  ${detail(d.films, d.titles)}'),
                  if (d.quizzes.isNotEmpty)
                    Text('听音小测  ${detail(d.quizzes, d.names)}'),
                  if (d.record.isNotEmpty)
                    Text(
                      '录音练习  ${d.record.values.fold<int>(0, (a, b) => a + b)} 次',
                    ),
                  if (d.talk.isNotEmpty) Text('句子跟读  ${d.talk.length} 个场景'),
                  if (d.words.isNotEmpty)
                    Material(
                      type: MaterialType.transparency,
                      child: ExpansionTile(
                        tilePadding: EdgeInsets.zero,
                        title: const Text('听过哪些词'),
                        children: [Text(detail(d.words, const {}))],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _Together(key: ValueKey(hint), game: hint, words: review),
            if (pack != null)
              ExpansionTile(
                tilePadding: EdgeInsets.zero,
                title: Text(
                  '课程目录  ·  已完成 ${completed.length} / ${pack.units.fold<int>(0, (a, b) => a + b.lessons.length)}',
                  style: title,
                ),
                subtitle: Text(
                  plan?.softCapHit == true
                      ? '已到休息时间，明天再来选课。'
                      : plan?.todayComplete == true
                      ? '今天的新课已经完成，可以点已学课程复习。'
                      : '展开主题，点选任意一课。学完回到点读，首页仍按顺序继续。',
                ),
                children: [
                  for (final u in pack.units)
                    ExpansionTile(
                      key: ValueKey('unit-${u.unitId}'),
                      title: Text(
                        '${u.titleZh ?? u.title}   ${u.lessons.where((l) => completed.contains(l.lessonId)).length} / ${u.lessons.length}',
                      ),
                      children: [
                        for (final lesson in u.lessons)
                          ListTile(
                            key: ValueKey('open-${lesson.lessonId}'),
                            onTap: canOpen(lesson.lessonId)
                                ? () => context.go(
                                    '/lesson/${lesson.lessonId}?review=1',
                                  )
                                : null,
                            trailing: canOpen(lesson.lessonId)
                                ? const Icon(Icons.chevron_right)
                                : null,
                            leading: Icon(
                              completed.contains(lesson.lessonId)
                                  ? Icons.check_circle
                                  : plan?.nextLessonId == lesson.lessonId
                                  ? Icons.play_circle
                                  : Icons.radio_button_unchecked,
                              color: Colors.teal,
                            ),
                            title: Text(
                              lesson.steps
                                  .whereType<WordStep>()
                                  .expand((s) => s.displayItems)
                                  .map((w) => w.en)
                                  .join('   '),
                            ),
                            subtitle: lesson.lessonId == plan?.nextLessonId
                                ? const Text('下一课')
                                : null,
                          ),
                      ],
                    ),
                ],
              ),
            const SizedBox(height: 12),
          ],
        );
      },
    );
  }
}

const together = {
  'peek': (
    "Wipe away the clouds! What's hiding?",
    '用一块手帕盖住玩偶，慢慢揭开一角，请孩子猜一猜。',
    'audio/studio/peek.wav',
  ),
  'lunch': (
    'Cheese, please.',
    '吃早餐时，轮流扮演点餐的客人和小店员。',
    'audio/studio/lunch_cheese.wav',
  ),
  'pets': (
    'Can you find the dog?',
    '把小狗玩偶藏在靠垫后，请孩子找找。',
    'audio/studio/pets_dog.wav',
  ),
  'weather': ("It's sunny!", '看看窗外的天气。天晴时用英语说一说。', 'audio/studio/sunny.wav'),
  'feel': ("I'm happy.", '和孩子一起照镜子，轮流做一个开心的表情。', 'audio/studio/happy_face.wav'),
  'grow': ('Water the seed.', '和孩子一起给花盆里的种子浇水。', 'audio/studio/grow_water.wav'),
  'night': ('Turn off the lamp.', '睡前请孩子帮忙关台灯。', 'audio/studio/night_lamp.wav'),
  'bear': (
    'Now, touch your nose!',
    '和孩子一起摸摸自己的鼻子。',
    'audio/prompts/your_nose.wav',
  ),
  'feed': (
    'Can I have an apple, please?',
    '拿两种水果，请孩子把苹果递给你。',
    'audio/adventures/feed_apple.wav',
  ),
  'train': (
    'Help the rabbit get on the train.',
    '排好几把小椅子，让小兔玩偶坐上小火车。',
    'audio/studio/train_rabbit.wav',
  ),
  'tidy': (
    'Put the ball in the box.',
    '一起把球放进收纳箱。',
    'audio/studio/tidy_ball.wav',
  ),
  'dress': ('Put on your hat.', '出门时请孩子戴上帽子。', 'audio/studio/dress_hat.wav'),
  'where': (
    'Put the ball under the table.',
    '把球藏在桌下，请孩子找一找。',
    'audio/studio/under.wav',
  ),
  'sea': (
    'Where is the fish?',
    '翻开绘本，一起找小鱼。',
    'audio/adventures/find_fish.wav',
  ),
  'count': ('Three!', '一起举起三根手指。', 'audio/studio/three.wav'),
  'shapes': ('Circle.', '在家里找圆形的东西。', 'audio/studio/circle.wav'),
  'echo': ('I can wave!', '挥挥手，说给孩子听，再交换角色。', 'audio/adventures/wave.wav'),
  'balloons': ('Red!', '轮流指出身边红色的东西。', 'audio/book/red.wav'),
};

class _Together extends StatefulWidget {
  const _Together({super.key, required this.game, required this.words});
  final String game;
  final List<String> words;
  @override
  State<_Together> createState() => _TogetherState();
}

class _TogetherState extends State<_Together> {
  final voice = VoicePromptPlayer();
  @override
  void dispose() {
    voice.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final (phrase, hint, clip) = together[widget.game] ?? together['bear']!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text('亲子练一句  ·  $phrase'),
          subtitle: Text(hint),
          trailing: IconButton(
            tooltip: '听示范',
            onPressed: () => voice.playAsset(clip),
            icon: const Icon(Icons.volume_up_rounded, color: Colors.teal),
          ),
        ),
        if (widget.words.isNotEmpty) ...[
          const Text('近七天可以再听听'),
          Wrap(
            spacing: 8,
            children: [
              for (final w in widget.words)
                ActionChip(
                  avatar: const Icon(Icons.volume_up_rounded, size: 17),
                  label: Text(w),
                  onPressed: () => voice.playAsset(bookAudio(w)),
                ),
            ],
          ),
        ],
      ],
    );
  }
}
