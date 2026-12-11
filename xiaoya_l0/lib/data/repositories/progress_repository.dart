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

  Future<Set<String>> completedLessonIds() async {
    final rows = await db.select(db.lessonProgress).get();
    return {
      for (final row in rows)
        if (row.status == 'completed') row.lessonId,
    };
  }

  Stream<Set<String>> watchCompletedLessonIds() {
    return db.select(db.lessonProgress).watch().map((rows) {
      return {
        for (final row in rows)
          if (row.status == 'completed') row.lessonId,
      };
    });
  }

  List<String> decodeStickers(Reward reward) {
    return List<String>.from(
      (jsonDecode(reward.stickersJson) as List).map((e) => '$e'),
    );
  }

  List<GardenItem> decodeGardenItems(Reward reward) {
    final raw = jsonDecode(reward.gardenItemsJson);
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .map((e) => GardenItem.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<void> saveGardenItems(List<GardenItem> items) async {
    await (db.update(db.rewards)..where((t) => t.id.equals(1))).write(
      RewardsCompanion(
        gardenItemsJson: Value(
          jsonEncode(items.map((e) => e.toJson()).toList()),
        ),
      ),
    );
  }

  Future<void> placeStickerInGarden(String stickerId) async {
    final reward = await (db.select(db.rewards)..where((t) => t.id.equals(1)))
        .getSingle();
    final stickers = decodeStickers(reward);
    if (!stickers.contains(stickerId)) return;
    final items = decodeGardenItems(reward);
    if (items.any((e) => e.id == stickerId)) return;
    final n = items.length;
    items.add(
      GardenItem(
        id: stickerId,
        x: 0.2 + (n % 4) * 0.18,
        y: 0.25 + (n ~/ 4) * 0.28,
        scale: 1.0,
      ),
    );
    await saveGardenItems(items);
  }

  Future<void> updateGardenItemPosition({
    required String stickerId,
    required double x,
    required double y,
  }) async {
    final reward = await (db.select(db.rewards)..where((t) => t.id.equals(1)))
        .getSingle();
    final items = decodeGardenItems(reward);
    final index = items.indexWhere((e) => e.id == stickerId);
    if (index < 0) return;
    items[index] = items[index].copyWith(
      x: x.clamp(0.05, 0.9),
      y: y.clamp(0.05, 0.9),
    );
    await saveGardenItems(items);
  }

  /// Pull a placed sticker back into the tray (kid-friendly recycle).
  Future<void> removeStickerFromGarden(String stickerId) async {
    final reward = await (db.select(db.rewards)..where((t) => t.id.equals(1)))
        .getSingle();
    final items = decodeGardenItems(reward);
    final next = items.where((e) => e.id != stickerId).toList();
    if (next.length == items.length) return;
    await saveGardenItems(next);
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
    final stickers = decodeStickers(reward);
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

class GardenItem {
  const GardenItem({
    required this.id,
    required this.x,
    required this.y,
    this.scale = 1.0,
  });

  final String id;
  final double x;
  final double y;
  final double scale;

  GardenItem copyWith({double? x, double? y, double? scale}) {
    return GardenItem(
      id: id,
      x: x ?? this.x,
      y: y ?? this.y,
      scale: scale ?? this.scale,
    );
  }

  factory GardenItem.fromJson(Map<String, dynamic> json) {
    return GardenItem(
      id: '${json['id']}',
      x: (json['x'] as num?)?.toDouble() ?? 0.5,
      y: (json['y'] as num?)?.toDouble() ?? 0.5,
      scale: (json['scale'] as num?)?.toDouble() ?? 1.0,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'x': x,
        'y': y,
        'scale': scale,
      };
}
