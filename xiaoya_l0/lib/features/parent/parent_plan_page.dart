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
          title: const Text('学习节奏'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => context.go('/today'),
          ),
          actions: [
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
                Text(
                  '选择每天大概学多久。改动次日生效到今日计划目标。',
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
                        await ref.read(progressRepositoryProvider).updatePace(
                              paceTier: t.$1,
                              dailyMinuteLimit: t.$2,
                            );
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
                              const Icon(Icons.check_circle,
                                  color: AppColors.teal600),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 12),
                _HintCard(
                  title: '日软上限',
                  body:
                      '约 ${p.dailySoftCapMinutes} 分钟后会温和提示休息，不会扣星或锁功能。',
                ),
                const SizedBox(height: 12),
                _HintCard(
                  title: '默认关闭',
                  body: '外链视频默认关；儿童端文字标签默认关。可在提醒页旁后续设置扩展。',
                ),
                const SizedBox(height: 20),
                SwitchListTile(
                  title: Text(
                    '儿童端显示文字标签',
                    style: AppFonts.parent(fontWeight: FontWeight.w600),
                  ),
                  value: p.childTextLabels,
                  activeThumbColor: AppColors.teal600,
                  onChanged: (v) async {
                    await ref
                        .read(progressRepositoryProvider)
                        .setChildTextLabels(v);
                  },
                ),
                SwitchListTile(
                  title: Text(
                    '外链视频',
                    style: AppFonts.parent(fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text('出厂默认关闭'),
                  value: p.externalVideoEnabled,
                  activeThumbColor: AppColors.teal600,
                  onChanged: (v) async {
                    await ref
                        .read(progressRepositoryProvider)
                        .setExternalVideoEnabled(v);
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
          Text(title,
              style: AppFonts.kid(
                  fontWeight: FontWeight.w800, color: AppColors.ink900)),
          const SizedBox(height: 4),
          Text(body, style: AppFonts.parent(color: AppColors.ink500)),
        ],
      ),
    );
  }
}
