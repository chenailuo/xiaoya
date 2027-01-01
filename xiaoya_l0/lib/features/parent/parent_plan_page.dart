import 'package:permission_handler/permission_handler.dart';

import 'privacy.dart';
import 'day_report.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_fonts.dart';
import '../../core/theme/app_theme.dart';
import '../../data/providers.dart';

class ParentPlanPage extends ConsumerWidget {
  const ParentPlanPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    return Theme(
      data: buildParentTheme(),
      child: Scaffold(
        backgroundColor: AppColors.surfaceSoft,
        appBar: AppBar(
          title: const Text('成长记录与设置'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => context.go('/today'),
          ),
          actions: [
            TextButton(
              onPressed: () async {
                final path = await showDialog<String>(
                  context: context,
                  builder: (_) => const _FamilyGuide(),
                );
                if (path != null && context.mounted) context.go(path);
              },
              child: const Text('怎么玩'),
            ),
            TextButton(
              onPressed: () => context.push('/parent/reminders'),
              child: const Text('提醒'),
            ),
          ],
        ),
        body: profile.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('$e')),
          data: (p) {
            return ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const PrivacyButton(),
                const DayReport(),
                ref
                    .watch(listeningTodayProvider)
                    .when(
                      loading: () => const LinearProgressIndicator(),
                      error: (_, _) => const Text('暂时无法读取听音记录'),
                      data: (report) => _HintCard(
                        title: '今天的听音练习',
                        body: report.isEmpty
                            ? '完成小熊听指令、找图或听音配对后，可以在这里看到孩子的选择。'
                            : [
                                if (report['alone'] != null)
                                  '独立选对  ${report['alone']!.join('、')}',
                                if (report['helped'] != null)
                                  '提示或重试后选对  ${report['helped']!.join('、')}',
                                if (report['retry'] != null)
                                  '选错后重试  ${report['retry']!.join('、')}',
                                '只记录点击次数，不评定发音或掌握程度。',
                                if (report.values
                                    .expand((e) => e)
                                    .any((s) => s.startsWith('nose ')))
                                  '亲子小游戏 · 说 Touch your nose! 和孩子一起摸摸自己的鼻子。',
                              ].join('\n'),
                      ),
                    ),
                const SizedBox(height: 18),
                Text(
                  '选择每天的学习节奏。轻松档安排 1 节新课，其他档最多 2 节。',
                  style: AppFonts.parent(color: AppColors.ink500),
                ),
                const SizedBox(height: 16),
                ...[
                  (PaceTier.easy, 10, '轻松', '短一点，玩得开心'),
                  (PaceTier.normal, 15, '适中', '推荐默认'),
                  (PaceTier.hard, 20, '勤奋', '多练一会儿'),
                ].map((t) {
                  final selected = p.paceTier == t.$1;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(AppRadii.lg),
                      onTap: () async {
                        await ref
                            .read(progressRepositoryProvider)
                            .updatePace(paceTier: t.$1, dailyMinuteLimit: t.$2);
                        ref.invalidate(todayPlanProvider);
                      },
                      child: Ink(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: selected
                              ? AppColors.teal400.withValues(alpha: 0.18)
                              : AppColors.surface,
                          borderRadius: BorderRadius.circular(AppRadii.lg),
                          border: Border.all(
                            color: selected
                                ? AppColors.teal600
                                : AppColors.sky100,
                            width: 2,
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${t.$3} · ${t.$2} 分钟',
                                    style: AppFonts.kid(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.ink900,
                                    ),
                                  ),
                                  Text(
                                    t.$4,
                                    style: AppFonts.parent(
                                      color: AppColors.ink500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (selected)
                              const Icon(
                                Icons.check_circle,
                                color: AppColors.teal600,
                              ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 12),
                Text(
                  '每天使用多久后提醒休息',
                  style: AppFonts.kid(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  '统计儿童页面在前台的时间，包括点读、游戏、放映厅和花园。到时回到首页休息，第二天自动恢复。家长可在这里调整。',
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 10,
                  children: [
                    for (final n in [5, 10, 15, 20, 30, 45, 60, 90, 120])
                      ChoiceChip(
                        label: Text('$n 分钟'),
                        selected: p.dailySoftCapMinutes == n,
                        onSelected: (_) async {
                          await ref
                              .read(progressRepositoryProvider)
                              .updatePreferences(dailyLimit: n);
                          if (context.mounted) {
                            ref.invalidate(todayPlanProvider);
                          }
                        },
                      ),
                  ],
                ),
                const Divider(height: 32),
                SwitchListTile(
                  title: const Text('离线放映厅'),
                  subtitle: const Text('显示短片入口。每次播放一集，片尾进入同主题小游戏。'),
                  value: p.localVideoEnabled,
                  onChanged: (v) async {
                    await ref
                        .read(progressRepositoryProvider)
                        .updatePreferences(video: v);
                    if (context.mounted) ref.invalidate(todayPlanProvider);
                  },
                ),
                SwitchListTile(
                  title: const Text('跟读录音和回听'),
                  subtitle: const Text(
                    '请家长在这里开启并授权。孩子点麦克风才录音，仅在本机临时回放。若系统权限已关闭，请在系统设置中授权。',
                  ),
                  value: p.readAloudEnabled,
                  onChanged: (v) async {
                    if (v) {
                      final granted = await Permission.microphone.request();
                      if (!context.mounted) return;
                      if (!granted.isGranted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('未获得麦克风权限，可在系统设置中允许小芽使用麦克风。'),
                          ),
                        );
                        return;
                      }
                    }
                    await ref
                        .read(progressRepositoryProvider)
                        .updatePreferences(microphone: v);
                  },
                ),
                SwitchListTile(
                  title: Text(
                    '显示导航和游戏标签（点读单词和视频字幕默认显示）',
                    style: AppFonts.parent(fontWeight: FontWeight.w600),
                  ),
                  value: p.childTextLabels,
                  activeThumbColor: AppColors.teal600,
                  onChanged: (v) async {
                    await ref
                        .read(progressRepositoryProvider)
                        .setChildTextLabels(v);
                    if (context.mounted) ref.invalidate(todayPlanProvider);
                  },
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _HintCard extends StatelessWidget {
  const _HintCard({required this.title, required this.body});
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.sky50,
        borderRadius: BorderRadius.circular(AppRadii.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppFonts.kid(
              fontWeight: FontWeight.w800,
              color: AppColors.ink900,
            ),
          ),
          const SizedBox(height: 4),
          Text(body, style: AppFonts.parent(color: AppColors.ink500)),
        ],
      ),
    );
  }
}

class _FamilyGuide extends ConsumerWidget {
  const _FamilyGuide();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plan = ref.watch(todayPlanProvider).valueOrNull;
    final resting = plan?.softCapHit == true;
    final video = plan?.localVideoEnabled == true;
    Widget row(
      IconData icon,
      int color,
      String title,
      String note,
      String? route,
    ) {
      final enabled = plan != null && !resting && route != null;
      return ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        leading: CircleAvatar(
          backgroundColor: Color(color),
          child: Icon(icon, color: Colors.white),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(note),
        trailing: enabled ? const Icon(Icons.chevron_right) : null,
        onTap: enabled ? () => Navigator.pop(context, route) : null,
      );
    }

    return AlertDialog(
      title: const Text('第一次陪孩子玩'),
      contentPadding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
      content: SizedBox(
        width: 520,
        child: ListView(
          shrinkWrap: true,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                resting ? '今天已经到休息时间了，明天再来吧。' : '图标和底栏相同。点一行直接进入儿童页，再回家长页需要验证。',
              ),
            ),
            row(
              Icons.home_rounded,
              0xff509ace,
              '今天 · 点大黄鸡',
              '按顺序上课。想挑一节课，可以回到成长记录，展开课程目录。',
              '/today',
            ),
            row(
              Icons.menu_book_rounded,
              0xff16ab9c,
              '点读 · 听听它叫什么',
              '点左上角四格选主题。点图后，点云朵擦开藏图，或点耳机用这个词开始小测。',
              '/play',
            ),
            row(
              Icons.auto_awesome_rounded,
              0xff8662d7,
              '互动乐园 · 试试拖动',
              '选小火车，把听到的动物送上车。拖不准也能直接点，等一会儿会有小手提示。',
              '/adventures',
            ),
            row(
              Icons.smart_display_rounded,
              0xfff05974,
              '放映厅 · 看一集再玩',
              video
                  ? '点海报播放，片尾自动进入同主题游戏。点海报右下角的紫色按钮，听一句、跟一句。'
                  : '先在家长设置中打开「离线放映厅」。',
              video ? '/videos' : null,
            ),
            row(
              Icons.edit_rounded,
              0xffe79a23,
              '学写字 · 先看再描',
              '选大写、小写或图画单词。跟着橙色圆点走，松手可以接着描。点眼睛再看示范，回转箭头重写当前字母。',
              '/write',
            ),
            row(
              Icons.music_note_rounded,
              0xffce52a2,
              '儿歌 · 听一听，动一动',
              '点海报听一首英语节奏童谣，跟着字幕和图案做动作。',
              '/songs',
            ),
            row(
              Icons.auto_stories_rounded,
              0xff15958b,
              'Mia 故事课 · 寻找丢失的小狗',
              '首页点小鸡优先上未完成的故事课，也能点顶部的图标选课。听提示找一找、拖一拖，再和 Mia 模拟通话。不开麦也能上完。',
              '/mia/pet',
            ),
            row(
              Icons.record_voice_over_rounded,
              0xff8461d5,
              '一起说 · 跟着小鸡动一动',
              '从互动乐园点小鸡也能进入。听完做动作，点箭头继续。不开麦也可以跟读。',
              '/adventures/echo',
            ),
            row(
              Icons.headphones_rounded,
              0xffff7747,
              '听音选图 · 先找小狗',
              '三张图里选一张。答错了再试，答对了自动换题，一轮五题。',
              '/quiz/0?word=dog',
            ),
            row(
              Icons.local_florist_rounded,
              0xffe97394,
              '花园 · 找到新贴纸',
              '完成小游戏收集贴纸。把贴纸放进花园，再点一下听声音。',
              '/garden',
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('返回设置'),
        ),
      ],
    );
  }
}
