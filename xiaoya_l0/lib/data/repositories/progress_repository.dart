import 'dart:convert';

import 'package:drift/drift.dart';

import '../../core/date_keys.dart';
import '../db/database.dart';
import 'plan_engine.dart';

class ProgressRepository {
  ProgressRepository(this.db);
  final AppDatabase db;

  Future<void> recordChoice(String word, bool correct, bool helped) =>
      db.customStatement(
        '''
 INSERT INTO listening(day,word,outcome,attempts) VALUES(?,?,?,1)
 ON CONFLICT(day,word,outcome) DO UPDATE SET attempts=attempts+1
 ''',
        [
          todayKey(),
          word,
          !correct
              ? 'retry'
              : helped
              ? 'helped'
              : 'alone',
        ],
      );

  /// Include a word again only if the last week contains more assisted
  /// choices than independent correct responses. Do not repeat endlessly.
  Future<List<String>> reviewWords({String? date}) async {
    final end = date ?? todayKey();
    final rows = await db
        .customSelect(
          '''
      SELECT word, SUM(CASE WHEN outcome='alone' THEN -2*attempts ELSE attempts END) AS score, MAX(day) AS recent
      FROM listening WHERE day BETWEEN ? AND ? GROUP BY word
      HAVING score>0 ORDER BY recent DESC,score DESC,word ASC
      ''',
          variables: [Variable(shiftDayKey(end, -6)), Variable(end)],
        )
        .get();
    return rows.map((row) => row.read<String>('word')).toList();
  }

  Future<Map<String, List<String>>> listeningToday() async {
    final rows = await db
        .customSelect(
          'SELECT word,outcome,attempts FROM listening WHERE day=? ORDER BY word',
          variables: [Variable(todayKey())],
        )
        .get();
    final result = <String, List<String>>{};
    for (final row in rows) {
      final group = row.read<String>('outcome');
      (result[group] ??= []).add(
        '${row.read<String>("word")} ×${row.read<int>("attempts")}',
      );
    }
    return result;
  }

  Future<int> starsTotal() async {
    final row = await (db.select(
      db.rewards,
    )..where((t) => t.id.equals(1))).getSingle();
    return row.starsTotal;
  }

  Stream<Reward> watchRewards() {
    return (db.select(db.rewards)..where((t) => t.id.equals(1))).watchSingle();
  }

  Future<Profile> profile() => (db.select(db.profiles)..limit(1)).getSingle();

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

  Future<void> updatePreferences({
    bool? video,
    bool? microphone,
    int? dailyLimit,
  }) async {
    final p = await profile();
    await (db.update(db.profiles)..where((t) => t.id.equals(p.id))).write(
      ProfilesCompanion(
        localVideoEnabled: video == null ? const Value.absent() : Value(video),
        readAloudEnabled: microphone == null
            ? const Value.absent()
            : Value(microphone),
        dailySoftCapMinutes: dailyLimit == null
            ? const Value.absent()
            : Value(dailyLimit.clamp(5, 120)),
      ),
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
    await db
        .into(db.reminders)
        .insertOnConflictUpdate(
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
    await db
        .update(db.reminders)
        .write(RemindersCompanion(hour: Value(hour), minute: Value(minute)));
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

  Future<void> placeStickerInGarden(
    String stickerId, {
    double? x,
    double? y,
  }) => db.transaction(() async {
    final reward = await (db.select(
      db.rewards,
    )..where((t) => t.id.equals(1))).getSingle();
    final stickers = decodeStickers(reward);
    if (!stickers.contains(stickerId)) return;
    final items = decodeGardenItems(reward);
    if (items.any((e) => e.id == stickerId)) return;
    // Fill gaps left by returned stickers. Prefer an empty space close to
    // the centre on the first placement, then keep a distance from neighbours.
    final cells = [
      for (int y = 0; y < 7; y++)
        for (int x = 0; x < 7; x++) (.05 + .15 * x, .05 + .15 * y),
    ];
    double score((double, double) cell) {
      if (items.isEmpty) return -(cell.$1 - .5).abs() - (cell.$2 - .5).abs();
      return items
          .map((item) {
            final dx = item.x - cell.$1, dy = item.y - cell.$2;
            return dx * dx + dy * dy;
          })
          .reduce((a, b) => a < b ? a : b);
    }

    final spot = cells.reduce((a, b) => score(a) >= score(b) ? a : b);
    items.add(
      GardenItem(
        id: stickerId,
        x: x?.clamp(0, 1) ?? spot.$1,
        y: y?.clamp(0, 1) ?? spot.$2,
        scale: 1.0,
      ),
    );
    await saveGardenItems(items);
  });

  Future<void> updateGardenItemPosition({
    required String stickerId,
    required double x,
    required double y,
  }) => db.transaction(() async {
    final reward = await (db.select(
      db.rewards,
    )..where((t) => t.id.equals(1))).getSingle();
    final items = decodeGardenItems(reward);
    final index = items.indexWhere((e) => e.id == stickerId);
    if (index < 0) return;
    items[index] = items[index].copyWith(x: x.clamp(0, 1), y: y.clamp(0, 1));
    await saveGardenItems(items);
  });

  /// Pull a placed sticker back into the tray (kid-friendly recycle).
  Future<void> removeStickerFromGarden(String stickerId) =>
      db.transaction(() async {
        final reward = await (db.select(
          db.rewards,
        )..where((t) => t.id.equals(1))).getSingle();
        final items = decodeGardenItems(reward);
        final next = items.where((e) => e.id != stickerId).toList();
        if (next.length == items.length) return;
        await saveGardenItems(next);
      });

  Future<void> completeLesson({
    required String lessonId,
    required String unitId,
    required int stars,
    String? stickerId,
    int minutesSpent = 5,
  }) => db.transaction(() async {
    final previous = await (db.select(
      db.lessonProgress,
    )..where((t) => t.lessonId.equals(lessonId))).getSingleOrNull();
    final replay = previous?.status == 'completed';
    final now = DateTime.now();
    if (!replay) {
      await db
          .into(db.lessonProgress)
          .insertOnConflictUpdate(
            LessonProgressCompanion.insert(
              lessonId: lessonId,
              unitId: unitId,
              status: const Value('completed'),
              starsEarned: Value(stars),
              completedAt: Value(now),
            ),
          );
    }

    final reward = await (db.select(
      db.rewards,
    )..where((t) => t.id.equals(1))).getSingle();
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
        starsTotal: Value(reward.starsTotal + (replay ? 0 : stars)),
        stickersJson: Value(jsonEncode(stickers)),
        streakCurrent: Value(streak),
        streakBest: Value(best),
        lastStudyDate: Value(today),
      ),
    );

    final log = await (db.select(
      db.dailyLog,
    )..where((t) => t.date.equals(today))).getSingleOrNull();
    final profile = await this.profile();
    final lessonsDone = (log?.lessonsDone ?? 0) + (replay ? 0 : 1);
    final minutes = (log?.minutesSpent ?? 0) + minutesSpent;
    final targetMet =
        minutes >= profile.dailyMinuteLimit ||
        lessonsDone >=
            PlanEngine.lessonTarget(profile.paceTier, profile.dailyMinuteLimit);

    await db
        .into(db.dailyLog)
        .insertOnConflictUpdate(
          DailyLogCompanion.insert(
            date: today,
            lessonsDone: Value(lessonsDone),
            minutesSpent: Value(minutes),
            targetMet: Value(targetMet),
          ),
        );
  });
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
      x: (json['x'] as num?)?.toDouble().clamp(0, 1) ?? 0.5,
      y: (json['y'] as num?)?.toDouble().clamp(0, 1) ?? 0.5,
      scale: (json['scale'] as num?)?.toDouble() ?? 1.0,
    );
  }

  Map<String, dynamic> toJson() => {'id': id, 'x': x, 'y': y, 'scale': scale};
}
