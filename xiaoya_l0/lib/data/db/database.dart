import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../core/constants.dart';
import 'tables.dart';

part 'database.g.dart';

@DriftDatabase(
  tables: [
    Profiles,
    LessonProgress,
    DailyLog,
    Rewards,
    Reminders,
    ConfigMeta,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
      : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 1;

  static QueryExecutor _openConnection() {
    return LazyDatabase(() async {
      final dir = await getApplicationDocumentsDirectory();
      final file = File(p.join(dir.path, AppConstants.dbFileName));
      return NativeDatabase.createInBackground(file);
    });
  }

  Future<void> ensureSeeded() async {
    final profiles = await select(this.profiles).get();
    if (profiles.isEmpty) {
      await into(this.profiles).insert(
        ProfilesCompanion.insert(
          paceTier: const Value(AppConstants.defaultPaceTier),
          dailyMinuteLimit: Value(
            PaceTier.minutes(AppConstants.defaultPaceTier),
          ),
          dailySoftCapMinutes: const Value(AppConstants.dailySoftCapMinutes),
        ),
      );
    }

    final rewards = await select(this.rewards).get();
    if (rewards.isEmpty) {
      await into(this.rewards).insert(
        RewardsCompanion.insert(id: const Value(1)),
      );
    }

    final meta = await select(configMeta).get();
    if (meta.isEmpty) {
      await into(configMeta).insert(
        ConfigMetaCompanion.insert(id: const Value(1)),
      );
    }

    final reminders = await select(this.reminders).get();
    if (reminders.isEmpty) {
      for (var d = 1; d <= 7; d++) {
        await into(this.reminders).insert(
          RemindersCompanion.insert(
            weekday: Value(d),
            enabled: Value(d <= 5),
            hour: const Value(19),
            minute: const Value(30),
          ),
        );
      }
    }
  }
}
