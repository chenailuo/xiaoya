import 'package:drift/drift.dart';

class Profiles extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get displayName => text().nullable()();
  TextColumn get paceTier => text().withDefault(const Constant('normal'))();
  IntColumn get dailyMinuteLimit => integer().withDefault(const Constant(15))();
  IntColumn get dailySoftCapMinutes =>
      integer().withDefault(const Constant(120))();
  BoolColumn get readAloudEnabled =>
      boolean().withDefault(const Constant(true))();
  TextColumn get readAloudSensitivity =>
      text().withDefault(const Constant('normal'))();
  BoolColumn get localVideoEnabled =>
      boolean().withDefault(const Constant(true))();
  BoolColumn get externalVideoEnabled =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get childTextLabels =>
      boolean().withDefault(const Constant(false))();
}

class LessonProgress extends Table {
  TextColumn get lessonId => text()();
  TextColumn get unitId => text()();
  TextColumn get status =>
      text().withDefault(const Constant('not_started'))();
  IntColumn get starsEarned => integer().withDefault(const Constant(0))();
  DateTimeColumn get completedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {lessonId};
}

class DailyLog extends Table {
  TextColumn get date => text()(); // YYYY-MM-DD
  IntColumn get lessonsDone => integer().withDefault(const Constant(0))();
  IntColumn get minutesSpent => integer().withDefault(const Constant(0))();
  BoolColumn get targetMet => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {date};
}

class Rewards extends Table {
  IntColumn get id => integer()();
  IntColumn get starsTotal => integer().withDefault(const Constant(0))();
  TextColumn get stickersJson =>
      text().withDefault(const Constant('[]'))();
  TextColumn get gardenItemsJson =>
      text().withDefault(const Constant('[]'))();
  IntColumn get streakCurrent => integer().withDefault(const Constant(0))();
  IntColumn get streakBest => integer().withDefault(const Constant(0))();
  TextColumn get lastStudyDate => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class Reminders extends Table {
  IntColumn get weekday => integer()(); // 1-7 Mon-Sun
  BoolColumn get enabled => boolean().withDefault(const Constant(false))();
  IntColumn get hour => integer().withDefault(const Constant(19))();
  IntColumn get minute => integer().withDefault(const Constant(30))();

  @override
  Set<Column> get primaryKey => {weekday};
}

class ConfigMeta extends Table {
  IntColumn get id => integer()();
  TextColumn get curriculumPackId =>
      text().withDefault(const Constant('l0_base'))();
  IntColumn get packVersion => integer().withDefault(const Constant(1))();
  BoolColumn get parentGateEnabled =>
      boolean().withDefault(const Constant(true))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}
