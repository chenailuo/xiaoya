import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../core/constants.dart';
import 'tables.dart';

part 'database.g.dart';

@DriftDatabase(
  tables: [Profiles, LessonProgress, DailyLog, Rewards, Reminders, ConfigMeta],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 3;

  // Separate daily counts keep existing lesson and reward records intact.
  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await _createListening();
      await _createActivity();
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) await _createListening();
      if (from < 3) {
        await _createActivity();
        await customStatement(
          "INSERT OR IGNORE INTO daily_time(day,area,seconds) SELECT date,'lesson',minutes_spent*60 FROM daily_log WHERE minutes_spent>0",
        );
      }
    },
  );
  Future<void> _createListening() => customStatement('''
 CREATE TABLE IF NOT EXISTS listening (
 day TEXT NOT NULL, word TEXT NOT NULL, outcome TEXT NOT NULL,
 attempts INTEGER NOT NULL, PRIMARY KEY(day,word,outcome))
 ''');

  Future<void> _createActivity() async {
    await customStatement('''
 CREATE TABLE IF NOT EXISTS activities(
 day TEXT NOT NULL,kind TEXT NOT NULL,item TEXT NOT NULL,completed INTEGER NOT NULL,
 PRIMARY KEY(day,kind,item))
 ''');
    await customStatement('''
 CREATE TABLE IF NOT EXISTS daily_time(
 day TEXT NOT NULL,area TEXT NOT NULL,seconds INTEGER NOT NULL,
 PRIMARY KEY(day,area))
 ''');
  }

  static QueryExecutor _openConnection() {
    return LazyDatabase(() async {
      final dir = await getApplicationDocumentsDirectory();
      final file = File(p.join(dir.path, AppConstants.dbFileName));
      return NativeDatabase.createInBackground(file);
    });
  }

  Future<void> ensureSeeded() => transaction(() async {
    final profiles = await select(this.profiles).get();
    if (profiles.isEmpty) {
      await into(this.profiles).insert(
        ProfilesCompanion.insert(
          readAloudEnabled: const Value(false),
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
      await into(this.rewards)
          .insert(RewardsCompanion.insert(id: const Value(1)));
    }

    final meta = await select(configMeta).get();
    if (meta.isEmpty) {
      await into(configMeta)
          .insert(ConfigMetaCompanion.insert(id: const Value(1)));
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
  });
}
