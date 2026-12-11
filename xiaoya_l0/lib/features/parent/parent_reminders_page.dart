import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_fonts.dart';
import '../../core/theme/app_theme.dart';
import '../../data/providers.dart';

const _weekdayLabels = ['一', '二', '三', '四', '五', '六', '日'];

class ParentRemindersPage extends ConsumerWidget {
  const ParentRemindersPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reminders = ref.watch(remindersProvider);
    return Theme(
      data: buildParentTheme(),
      child: Scaffold(
        backgroundColor: AppColors.surfaceSoft,
        appBar: AppBar(
          title: const Text('按星期提醒'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => context.go('/parent/plan'),
          ),
        ),
        body: reminders.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('$e')),
          data: (list) {
            if (list.isEmpty) {
              return const Center(child: Text('暂无提醒配置'));
            }
            final hour = list.first.hour;
            final minute = list.first.minute;
            return ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  '勾选要提醒的星期，并设置同一时刻。',
                  style: AppFonts.parent(color: AppColors.ink500),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: list.map((r) {
                    return FilterChip(
                      selected: r.enabled,
                      label: Text('周${_weekdayLabels[r.weekday - 1]}'),
                      selectedColor: AppColors.coral400.withValues(alpha: 0.35),
                      checkmarkColor: AppColors.coral600,
                      onSelected: (v) async {
                        final scheduler =
                            ref.read(reminderSchedulerProvider);
                        if (v) {
                          await scheduler.requestOsPermission();
                        }
                        final repo = ref.read(progressRepositoryProvider);
                        await repo.upsertReminder(
                          weekday: r.weekday,
                          enabled: v,
                          hour: r.hour,
                          minute: r.minute,
                        );
                        final updated = await repo.reminders();
                        await scheduler.syncFromDb(updated);
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 24),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    '提醒时刻',
                    style: AppFonts.kid(fontWeight: FontWeight.w800),
                  ),
                  subtitle: Text(
                    '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}',
                    style: AppFonts.kid(fontSize: 28),
                  ),
                  trailing: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.teal600,
                    ),
                    onPressed: () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: TimeOfDay(hour: hour, minute: minute),
                      );
                      if (picked == null) return;
                      final repo = ref.read(progressRepositoryProvider);
                      await repo.setAllReminderTimes(
                        hour: picked.hour,
                        minute: picked.minute,
                      );
                      final updated = await repo.reminders();
                      await ref
                          .read(reminderSchedulerProvider)
                          .syncFromDb(updated);
                    },
                    child: const Text('更改'),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  '本地通知按「星期 + 时刻」重复；无网络也可工作。',
                  style: AppFonts.parent(
                    color: AppColors.ink500,
                    fontSize: 13,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
