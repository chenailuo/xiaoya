import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/date_keys.dart';
import '../../core/picture_book.dart';
import '../../data/curriculum_loader.dart';
import '../../data/models/course_pack.dart';
import '../../data/models/film.dart';
import '../../data/providers.dart';
import '../../data/repositories/activity_log.dart';
import '../../data/repositories/plan_engine.dart';
import '../write/letters.dart';
import '../videos/songs.dart';

final _records = FutureProvider.autoDispose((ref) async {
  final db = ref.watch(databaseProvider);
  final log = ref.watch(activityLogProvider);
  final dates = await log.lastDates();
  final rows = await db.select(db.lessonProgress).get();
  return (
    dates: dates,
    lessons: {
      for (final row in rows)
        if (row.status == 'completed') row.lessonId: row.completedAt?.toLocal(),
    },
  );
});

/// Days are study sessions, not calendar deadlines. Only today's quota
/// is reduced by lessons already taken and the two time limits.
List<List<String>> studyDays(Iterable<String> remaining, TodayPlan plan) {
  final result = <List<String>>[];
  final pending = remaining.toList();
  var capacity = plan.todayComplete || plan.softCapHit
      ? plan.targetLessons
      : plan.targetLessons - plan.lessonsDoneToday;
  while (pending.isNotEmpty) {
    final group = pending.take(capacity).toList();
    result.add(group);
    pending.removeRange(0, group.length);
    capacity = plan.targetLessons;
  }
  return result;
}

String words(Lesson lesson) {
  final names = lesson.steps
      .whereType<WordStep>()
      .expand((s) => s.displayItems)
      .map((w) => w.en)
      .toSet();
  return names.isEmpty
      ? lesson.titleEn ?? '第 ${lesson.order} 课'
      : names.join(' · ');
}

class LearningMap extends ConsumerWidget {
  const LearningMap({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plan = ref.watch(todayPlanProvider).valueOrNull;
    final bundle = ref.watch(curriculumProvider).valueOrNull;
    final films = ref.watch(filmsProvider);
    final data = ref.watch(_records);
    if (data.hasError || films.hasError)
      return TextButton(
        onPressed: () {
          ref.invalidate(_records);
          ref.invalidate(filmsProvider);
        },
        child: const Text('重新读取学习总览'),
      );
    final record = data.valueOrNull;
    if (plan == null || bundle == null || record == null || !films.hasValue)
      return const LinearProgressIndicator();
    final path = Roadmap(bundle, record.lessons, plan);
    final groups = catalog(films.requireValue);
    final remaining = path.pending.length;
    final total = path.sequence.length;
    final next = path.pending.firstOrNull;
    final last = path.latest;
    final style = Theme.of(context).textTheme.titleMedium
        ?.copyWith(fontWeight: FontWeight.w700);
    final today = !plan.softCapHit && !plan.todayComplete;
    Future<void> show(String title, Widget child) async {
      final id = await showDialog<String>(
        context: context,
        builder: (context) => Dialog(
          insetPadding: const EdgeInsets.all(14),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720, maxHeight: 820),
            child: Column(
              children: [
                ListTile(
                  title: Text(title, style: style),
                  trailing: IconButton(
                    tooltip: '关闭',
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ),
                const Divider(height: 1),
                Expanded(child: child),
              ],
            ),
          ),
        ),
      );
      if (context.mounted && id != null && path.canOpen(id))
        context.go('/lesson/$id?review=1');
    }

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('学习总览', style: style),
            const SizedBox(height: 10),
            Text(
              '主课已完成  ${total - remaining} / $total 节   ·   剩余 $remaining 节',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xff116c63),
              ),
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: total == 0 ? 0 : 1 - remaining / total,
              minHeight: 9,
              borderRadius: BorderRadius.circular(6),
              color: Colors.teal,
              backgroundColor: const Color(0xffdcf3eb),
            ),
            const SizedBox(height: 12),
            if (last != null)
              Text('最近学完   ${path.label(last)}   ${path.date(last)}'),
            if (next != null)
              Text('下一课   ${path.label(next)}', style: style)
            else
              const Text('全部主课已完成，可以从目录选课复习。'),
            if (plan.softCapHit)
              const Text('今天已到休息时间，仍可查看学习记录。')
            else if (plan.todayComplete && next != null)
              const Text('今天的新课安排已结束，下次从这里继续。'),
            const SizedBox(height: 6),
            Text(
              '每天最多 ${plan.targetLessons} 节新课 · 主课 ${plan.dailyMinuteLimit} 分钟以内${remaining == 0 ? "" : " · 预计还需 ${path.days.length} 个学习日"}',
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 6,
              children: [
                if (today && next != null)
                  FilledButton(
                    onPressed: () => context.go('/lesson/$next'),
                    child: Text(last == null ? '开始第一课' : '继续学习'),
                  ),
                OutlinedButton(
                  onPressed: () => show('主课进度', DirectoryView(path)),
                  child: const Text('课程目录'),
                ),
                if (remaining > 0)
                  OutlinedButton(
                    onPressed: () => show('接下来 7 个学习日', Schedule(path)),
                    child: const Text('学习计划'),
                  ),
              ],
            ),
            const Divider(height: 26),
            Text('拓展内容  ·  点开查看明细', style: style),
            const SizedBox(height: 8),
            LayoutBuilder(
              builder: (_, b) {
                final cols = b.maxWidth > 770
                    ? 4
                    : b.maxWidth > 460
                    ? 3
                    : b.maxWidth > 220
                    ? 2
                    : 1;
                return Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final g in groups)
                      SizedBox(
                        width: (b.maxWidth - 8 * (cols - 1)) / cols,
                        child: Material(
                          color: const Color(0xfff2f7fa),
                          borderRadius: BorderRadius.circular(14),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: () => show(
                              g.title,
                              ActivityDetails(g, record.dates[g.kind] ?? {}),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(10),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    g.title,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    '${g.verb} ${g.ids.where((id) => record.dates[g.kind]?.containsKey(id) == true).length} / ${g.ids.length}',
                                    style: const TextStyle(
                                      color: Color(0xff19695f),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
            const SizedBox(height: 8),
            const Text(
              '按本机记录去重。拓展内容单独统计，完成记录不代表已经掌握。',
              style: TextStyle(fontSize: 13, color: Color(0xff526678)),
            ),
          ],
        ),
      ),
    );
  }
}

class Roadmap {
  Roadmap(this.bundle, this.done, this.plan);
  final CurriculumBundle bundle;
  final Map<String, DateTime?> done;
  final TodayPlan plan;
  late final sequence = [for (final e in bundle.order.sequence) e.lessonId];
  late final pending = sequence.where((id) => !done.containsKey(id)).toList();
  late final days = studyDays(pending, plan);
  String? get latest {
    final list = sequence.where((id) => done[id] != null).toList()
      ..sort((a, b) => done[b]!.compareTo(done[a]!));
    return list.firstOrNull;
  }

  String date(String id) => done[id] == null ? '' : todayKey(done[id]);
  bool canOpen(String id) =>
      !plan.softCapHit && (!plan.todayComplete || done.containsKey(id));
  String label(String id) {
    final unit = bundle.pack.findUnitForLesson(id)!;
    return '${unit.titleZh ?? unit.title}  ·  ${words(bundle.pack.findLesson(id)!)}';
  }
}

class Schedule extends StatelessWidget {
  const Schedule(this.path, {super.key});
  final Roadmap path;
  @override
  Widget build(BuildContext context) {
    final today = !path.plan.todayComplete && !path.plan.softCapHit;
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 20),
      children: [
        const Text('按当前节奏预估，跳过已完成的课。调整节奏或提前选课后自动更新，休息日不补课。'),
        for (final (i, day) in path.days.take(7).indexed)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: CircleAvatar(child: Text('${i + 1}')),
            title: Text(i == 0 ? (today ? '今天剩余' : '下次学习') : '第 ${i + 1} 个学习日'),
            subtitle: Text(day.map(path.label).join('\n')),
          ),
      ],
    );
  }
}

class DirectoryView extends StatefulWidget {
  const DirectoryView(this.path, {super.key});
  final Roadmap path;
  @override
  State<DirectoryView> createState() => _DirectoryState();
}

class _DirectoryState extends State<DirectoryView> {
  int filter = 0;
  @override
  Widget build(BuildContext context) {
    final path = widget.path;
    final next = path.pending.firstOrNull;
    return Column(
      children: [
        Wrap(
          spacing: 8,
          children: [
            for (final (i, label) in ['全部', '已完成', '未完成'].indexed)
              ChoiceChip(
                label: Text(label),
                selected: filter == i,
                onSelected: (_) => setState(() => filter = i),
              ),
          ],
        ),
        Expanded(
          child: ListView(
            key: ValueKey(filter),
            children: [
              for (final u in path.bundle.pack.units)
                Builder(
                  builder: (context) {
                    final all = u.lessons;
                    final n = all
                        .where((l) => path.done.containsKey(l.lessonId))
                        .length;
                    final visible = all.where(
                      (l) =>
                          filter == 0 ||
                          path.done.containsKey(l.lessonId) == (filter == 1),
                    );
                    if (visible.isEmpty) return const SizedBox.shrink();
                    return ExpansionTile(
                      key: ValueKey('unit-${u.unitId}'),
                      title: Text(
                        '${u.titleZh ?? u.title}    $n / ${all.length}',
                      ),
                      subtitle: visible.any((l) => l.lessonId == next)
                          ? const Text('下一课在这里')
                          : null,
                      children: [
                        for (final lesson in visible)
                          ListTile(
                            key: ValueKey('open-${lesson.lessonId}'),
                            leading: Icon(
                              path.done.containsKey(lesson.lessonId)
                                  ? Icons.check_circle
                                  : lesson.lessonId == next
                                  ? Icons.play_circle
                                  : Icons.radio_button_unchecked,
                              color: Colors.teal,
                            ),
                            title: Text(words(lesson)),
                            subtitle: Text(
                              path.done.containsKey(lesson.lessonId)
                                  ? '已完成  ${path.date(lesson.lessonId)}'
                                  : lesson.lessonId == next
                                  ? '下一课'
                                  : '未完成',
                            ),
                            onTap: path.canOpen(lesson.lessonId)
                                ? () => Navigator.pop(context, lesson.lessonId)
                                : null,
                            trailing: path.canOpen(lesson.lessonId)
                                ? const Icon(Icons.chevron_right)
                                : null,
                          ),
                      ],
                    );
                  },
                ),
              if (filter == 1 && path.pending.length == path.sequence.length)
                const Center(child: Text('还没有完成的主课')),
              if (filter == 2 && next == null)
                const Center(child: Text('主课已全部完成')),
            ],
          ),
        ),
      ],
    );
  }
}

class Group {
  Group(this.kind, this.title, this.verb, Map<String, String> items)
    : sections = {'': items};
  Group.sections(this.kind, this.title, this.verb, this.sections);
  final String kind, title, verb;
  final Map<String, Map<String, String>> sections;
  late final ids = sections.values.expand((m) => m.keys).toSet();
}

List<Group> catalog(List<Film> films) {
  final titles = {for (final f in films) f.id: f.title};
  return [
    Group('mia', 'Mia 故事课', '完成', storyNames),
    Group.sections('word', '看图点读', '听过', {
      for (final t in topics) t.name: {for (final w in t.words.keys) w: w},
    }),
    Group('quiz', '听音小测', '做过', {for (final t in topics) t.id: t.name}),
    Group('game', '互动乐园', '完成', activityNames),
    Group('film', '动画短片', '看完', titles),
    Group('talk', '句子跟读', '走完流程', titles),
    Group.sections('write', '描写练习', '写完', {
      '大写字母': {for (final w in models.keys.take(26)) w: w},
      '小写字母': {for (final w in models.keys.skip(26)) w: w},
      '简单单词': {for (final w in practiceWords) w: w},
    }),
    Group('song', '儿歌', '听完', {for (final s in songs) s.$1: s.$2}),
  ];
}

class ActivityDetails extends StatelessWidget {
  const ActivityDetails(this.group, this.dates, {super.key});
  final Group group;
  final Map<String, String> dates;
  @override
  Widget build(BuildContext context) {
    List<Widget> entries(Map<String, String> items) => [
      for (final entry in items.entries)
        ListTile(
          leading: Icon(
            dates.containsKey(entry.key)
                ? Icons.check_circle
                : Icons.radio_button_unchecked,
            color: dates.containsKey(entry.key) ? Colors.teal : Colors.blueGrey,
          ),
          title: Text(entry.value),
          subtitle: Text(
            dates.containsKey(entry.key)
                ? '${group.verb}  ·  最近 ${dates[entry.key]}'
                : '暂无记录',
          ),
        ),
    ];
    return ListView(
      children: [
        if (group.kind == 'talk')
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('走完跟读流程即可记录，包括跳过录音的情况。'),
          ),
        if (group.kind == 'word')
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('按英文词去重，同一个词在不同主题中共享点读记录。'),
          ),
        for (final section in group.sections.entries)
          if (section.key.isEmpty)
            ...entries(section.value)
          else
            ExpansionTile(
              title: Text(
                '${section.key}   ${section.value.keys.where(dates.containsKey).length} / ${section.value.length}',
              ),
              children: entries(section.value),
            ),
      ],
    );
  }
}
