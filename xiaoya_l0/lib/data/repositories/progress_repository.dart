import 'dart:convert';

import 'package:drift/drift.dart';

import '../../core/date_keys.dart';
import '../db/database.dart';

class ProgressRepository {
  ProgressRepository(this.db);
  final AppDatabase db;

  Future<int> starsTotal() async {
    final row = await (db.select(db.rewards)..where((t) => t.id.equals(1)))
        .getSingle();
    return row.starsTotal;
  }

  Stream<Reward> watchRewards() {
    return (db.select(db.rewards)..where((t) => t.id.equals(1))).watchSingle();
  }

  Future<Profile> profile() =>
      (db.select(db.profiles)..limit(1)).getSingle();

  Stream<Profile> watchProfile() =>
      (db.select(db.profiles)..limit(1)).watchSingle();

  Future<void> updatePace({
    required String paceTier,
    required int dailyMinuteLimit,
  }) async {
    final p = await profile();
    await (db.update(db.profiles)..where((t) => t.id.equals(p.id))).write(
      ProfilesCompanion(
        paceTier: Value(paceTier),
        dailyMinuteLimit: Value(dailyMinuteLimit),
      ),
    );
  }

  Future<void> setChildTextLabels(bool enabled) async {
    final p = await profile();
    await (db.update(db.profiles)..where((t) => t.id.equals(p.id))).write(
      ProfilesCompanion(childTextLabels: Value(enabled)),
    );
  }

  Future<void> setExternalVideoEnabled(bool enabled) async {
    final p = await profile();
    await (db.update(db.profiles)..where((t) => t.id.equals(p.id))).write(
      ProfilesCompanion(externalVideoEnabled: Value(enabled)),
    );
  }

  Future<List<Reminder>> reminders() => db.select(db.reminders).get();

  Stream<List<Reminder>> watchReminders() => db.select(db.reminders).watch();

  Future<void> upsertReminder({
    required int weekday,
    required bool enabled,
    required int hour,
    required int minute,
  }) async {
    await db.into(db.reminders).insertOnConflictUpdate(
          RemindersCompanion.insert(
            weekday: Value(weekday),
            enabled: Value(enabled),
            hour: Value(hour),
            minute: Value(minute),
          ),
        );
  }

  Future<void> setAllReminderTimes({
    required int hour,
    required int minute,
  }) async {
    await db.update(db.reminders).write(
          RemindersCompanion(hour: Value(hour), minute: Value(minute)),
        );
  }

  Future<void> completeLesson({
    required String lessonId,
    required String unitId,
    required int stars,
    String? stickerId,
    int minutesSpent = 5,
  }) async {
    final now = DateTime.now();
    await db.into(db.lessonProgress).insertOnConflictUpdate(
          LessonProgressCompanion.insert(
            lessonId: lessonId,
            unitId: unitId,
            status: const Value('completed'),
            starsEarned: Value(stars),
            completedAt: Value(now),
          ),
        );

    final reward = await (db.select(db.rewards)..where((t) => t.id.equals(1)))
        .getSingle();
    final stickers = List<String>.from(
      (jsonDecode(reward.stickersJson) as List).map((e) => '$e'),
    );
    if (stickerId != null && !stickers.contains(stickerId)) {
      stickers.add(stickerId);
    }

    final today = todayKey();
    final yesterday = shiftDayKey(today, -1);
    var streak = reward.streakCurrent;
    if (reward.lastStudyDate != today) {
      streak = reward.lastStudyDate == yesterday ? streak + 1 : 1;
    }
    final best = streak > reward.streakBest ? streak : reward.streakBest;

    await (db.update(db.rewards)..where((t) => t.id.equals(1))).write(
      RewardsCompanion(
        starsTotal: Value(reward.starsTotal + stars),
        stickersJson: Value(jsonEncode(stickers)),
        streakCurrent: Value(streak),
        streakBest: Value(best),
        lastStudyDate: Value(today),
      ),
    );

    final log = await (db.select(db.dailyLog)
          ..where((t) => t.date.equals(today)))
        .getSingleOrNull();
    final profile = await this.profile();
    final lessonsDone = (log?.lessonsDone ?? 0) + 1;
    final minutes = (log?.minutesSpent ?? 0) + minutesSpent;
    final targetMet = minutes >= profile.dailyMinuteLimit ||
        lessonsDone >= (profile.dailyMinuteLimit / 5).floor().clamp(1, 4);

    await db.into(db.dailyLog).insertOnConflictUpdate(
          DailyLogCompanion.insert(
            date: today,
            lessonsDone: Value(lessonsDone),
            minutesSpent: Value(minutes),
            targetMet: Value(targetMet),
          ),
        );
  }
}
