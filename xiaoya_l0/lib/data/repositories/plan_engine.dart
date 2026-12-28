import 'usage.dart';
import '../../core/constants.dart';
import '../../core/date_keys.dart';
import '../db/database.dart';
import '../models/course_pack.dart';

/// Minimal pace engine: next unfinished lesson in fixed sequence.
class PlanEngine {
  PlanEngine({required this.pack, required this.order, required this.db});

  final CoursePack pack;
  final LessonOrder order;
  final AppDatabase db;

  Future<TodayPlan> buildToday() async {
    final profile = await (db.select(db.profiles)..limit(1)).getSingle();
    final progress = await db.select(db.lessonProgress).get();
    final done = {
      for (final p in progress)
        if (p.status == 'completed') p.lessonId,
    };

    final today = todayKey();
    final log = await (db.select(
      db.dailyLog,
    )..where((t) => t.date.equals(today))).getSingleOrNull();
    final lessonsDoneToday = log?.lessonsDone ?? 0;
    final usage = await Usage(db).read(today);
    final courseSeconds = usage['lesson'] ?? (log?.minutesSpent ?? 0) * 60;
    final seconds =
        usage.values.fold<int>(0, (a, b) => a + b) +
        (usage.containsKey('lesson') ? 0 : courseSeconds);
    final minutesSpent = seconds ~/ 60;

    final targetLessons = lessonTarget(
      profile.paceTier,
      profile.dailyMinuteLimit,
    );
    final remaining = (targetLessons - lessonsDoneToday).clamp(
      0,
      targetLessons,
    );

    LessonOrderItem? next;
    for (final item in order.sequence) {
      if (!done.contains(item.lessonId)) {
        next = item;
        break;
      }
    }

    final softCapHit = minutesSpent >= profile.dailySoftCapMinutes;
    final todayComplete =
        remaining == 0 ||
        next == null ||
        courseSeconds >= profile.dailyMinuteLimit * 60;

    final unitProgress = <UnitProgress>[];
    for (final unit in pack.units) {
      final total = unit.lessons.length;
      final completed = unit.lessons
          .where((l) => done.contains(l.lessonId))
          .length;
      String? playLessonId;
      for (final lesson in unit.lessons) {
        if (!done.contains(lesson.lessonId)) {
          playLessonId = lesson.lessonId;
          break;
        }
      }
      // Replay first lesson when unit fully done.
      playLessonId ??= unit.lessons.isEmpty
          ? null
          : unit.lessons.first.lessonId;
      final isCurrent = next?.unitId == unit.unitId;
      // Theme wall stays fully browsable so kids see (and can tap) every theme;
      // the "今日" CTA still follows the fixed lesson sequence via nextLessonId.
      unitProgress.add(
        UnitProgress(
          unitId: unit.unitId,
          title: unit.title,
          icon: unit.icon,
          totalLessons: total,
          completedLessons: completed,
          unlocked: true,
          isCurrent: isCurrent,
          playLessonId: playLessonId,
        ),
      );
    }

    return TodayPlan(
      paceTier: profile.paceTier,
      dailyMinuteLimit: profile.dailyMinuteLimit,
      targetLessons: targetLessons,
      lessonsDoneToday: lessonsDoneToday,
      minutesSpent: minutesSpent,
      softCapHit: softCapHit,
      softCapMinutes: profile.dailySoftCapMinutes,
      todayComplete: todayComplete,
      nextLessonId: next?.lessonId,
      nextUnitId: next?.unitId,
      childTextLabels: profile.childTextLabels,
      externalVideoEnabled: profile.externalVideoEnabled,
      localVideoEnabled: profile.localVideoEnabled,
      unitProgress: unitProgress,
    );
  }

  static int lessonTarget(String tier, int minuteLimit) {
    final byMinutes = (minuteLimit / 5).floor().clamp(1, 4);
    return switch (tier) {
      PaceTier.easy => 1,
      PaceTier.hard => 2,
      _ => byMinutes.clamp(1, 2),
    };
  }
}

class TodayPlan {
  TodayPlan({
    required this.paceTier,
    required this.dailyMinuteLimit,
    required this.targetLessons,
    required this.lessonsDoneToday,
    required this.minutesSpent,
    required this.softCapHit,
    required this.softCapMinutes,
    required this.todayComplete,
    required this.nextLessonId,
    required this.nextUnitId,
    required this.childTextLabels,
    required this.externalVideoEnabled,
    required this.localVideoEnabled,
    this.unitProgress = const [],
  });

  final String paceTier;
  final int dailyMinuteLimit;
  final int targetLessons;
  final int lessonsDoneToday;
  final int minutesSpent;
  final bool softCapHit;
  final int softCapMinutes;
  final bool todayComplete;
  final String? nextLessonId;
  final String? nextUnitId;
  final bool childTextLabels;
  final bool externalVideoEnabled;
  final bool localVideoEnabled;
  final List<UnitProgress> unitProgress;

  int get progressDotsFilled => lessonsDoneToday.clamp(0, targetLessons);
}

class UnitProgress {
  const UnitProgress({
    required this.unitId,
    required this.title,
    required this.icon,
    required this.totalLessons,
    required this.completedLessons,
    required this.unlocked,
    required this.isCurrent,
    this.playLessonId,
  });

  final String unitId;
  final String title;
  final String icon;
  final int totalLessons;
  final int completedLessons;
  final bool unlocked;
  final bool isCurrent;
  final String? playLessonId;
}
