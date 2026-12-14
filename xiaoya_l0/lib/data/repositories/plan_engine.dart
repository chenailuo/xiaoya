import '../../core/constants.dart';
import '../../core/date_keys.dart';
import '../db/database.dart';
import '../models/course_pack.dart';

/// Minimal pace engine: next unfinished lesson in fixed sequence.
class PlanEngine {
  PlanEngine({
    required this.pack,
    required this.order,
    required this.db,
  });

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
    final log = await (db.select(db.dailyLog)
          ..where((t) => t.date.equals(today)))
        .getSingleOrNull();
    final lessonsDoneToday = log?.lessonsDone ?? 0;
    final minutesSpent = log?.minutesSpent ?? 0;

    final targetLessons =
        _targetLessons(profile.paceTier, profile.dailyMinuteLimit);
    final remaining =
        (targetLessons - lessonsDoneToday).clamp(0, targetLessons);

    LessonOrderItem? next;
    for (final item in order.sequence) {
      if (!done.contains(item.lessonId)) {
        next = item;
        break;
      }
    }

    final softCapHit = minutesSpent >= profile.dailySoftCapMinutes;
    final todayComplete = remaining == 0 || next == null;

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
      playLessonId ??= unit.lessons.isEmpty ? null : unit.lessons.first.lessonId;
      final isCurrent = next?.unitId == unit.unitId;
      final priorDone = pack.units
          .takeWhile((u) => u.unitId != unit.unitId)
          .every((u) => u.lessons.every((l) => done.contains(l.lessonId)));
      final unlocked = isCurrent || completed > 0 || priorDone;
      unitProgress.add(
        UnitProgress(
          unitId: unit.unitId,
          title: unit.title,
          icon: unit.icon,
          totalLessons: total,
          completedLessons: completed,
          unlocked: unlocked,
          isCurrent: isCurrent,
          playLessonId: unlocked ? playLessonId : null,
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

  int _targetLessons(String tier, int minuteLimit) {
    final byMinutes = (minuteLimit / 5).floor().clamp(1, 4);
    return switch (tier) {
      PaceTier.easy => byMinutes.clamp(1, 2),
      PaceTier.hard => byMinutes.clamp(2, 4),
      _ => byMinutes.clamp(1, 3),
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
