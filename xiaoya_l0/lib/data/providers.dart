import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/notifications/reminder_scheduler.dart';
import 'curriculum_loader.dart';
import 'db/database.dart';
import 'models/course_pack.dart';
import 'repositories/plan_engine.dart';
import 'repositories/activity_log.dart';
import 'repositories/progress_repository.dart';

final listeningTodayProvider = FutureProvider.autoDispose(
  (ref) => ref.watch(progressRepositoryProvider).listeningToday(),
);

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final curriculumProvider = FutureProvider<CurriculumBundle>((ref) async {
  return CurriculumLoader().load();
});

final progressRepositoryProvider = Provider<ProgressRepository>((ref) {
  return ProgressRepository(ref.watch(databaseProvider));
});

final reminderSchedulerProvider = Provider<ReminderScheduler>((ref) {
  return ReminderScheduler();
});

final todayPlanProvider = FutureProvider.autoDispose<TodayPlan>((ref) async {
  final db = ref.watch(databaseProvider);
  final now = DateTime.now();
  final midnight = DateTime(now.year, now.month, now.day + 1);
  final refresh = Timer(midnight.difference(now), ref.invalidateSelf);
  ref.onDispose(refresh.cancel);
  await db.ensureSeeded();
  final bundle = await ref.watch(curriculumProvider.future);
  final engine = PlanEngine(pack: bundle.pack, order: bundle.order, db: db);
  return engine.buildToday();
});

final rewardsProvider = StreamProvider.autoDispose<Reward>((ref) async* {
  final repo = ref.watch(progressRepositoryProvider);
  await repo.db.ensureSeeded();
  yield* repo.watchRewards();
});

final profileProvider = StreamProvider.autoDispose<Profile>((ref) async* {
  final repo = ref.watch(progressRepositoryProvider);
  await repo.db.ensureSeeded();
  yield* repo.watchProfile();
});

final remindersProvider = StreamProvider.autoDispose<List<Reminder>>((ref) {
  return ref.watch(progressRepositoryProvider).watchReminders();
});

final coursePackProvider = Provider<AsyncValue<CoursePack>>((ref) {
  return ref.watch(curriculumProvider).whenData((b) => b.pack);
});

final completedLessonIdsProvider = StreamProvider.autoDispose<Set<String>>((
  ref,
) async* {
  final db = ref.watch(databaseProvider);
  await db.ensureSeeded();
  yield* ref.watch(progressRepositoryProvider).watchCompletedLessonIds();
});

final activityLogProvider = Provider(
  (ref) => ActivityLog(ref.watch(databaseProvider)),
);
final watchedFilmsProvider = FutureProvider.autoDispose(
  (ref) => ref.watch(activityLogProvider).seen('film'),
);
final playedScenesProvider = FutureProvider.autoDispose(
  (ref) => ref.watch(activityLogProvider).seen('game'),
);

final finishedStories = FutureProvider.autoDispose(
  (ref) => ref.watch(activityLogProvider).seen('mia'),
);
