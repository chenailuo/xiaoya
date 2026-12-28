import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l0learn/core/sqlite_setup.dart';
import 'package:l0learn/data/db/database.dart';
import 'package:l0learn/data/repositories/activity_log.dart';
import 'package:l0learn/data/repositories/progress_repository.dart';
import 'package:l0learn/data/repositories/usage.dart';

// The original six Drift tables are unchanged. v2 also had listening counts.
class _EarlierVersion extends AppDatabase {
  _EarlierVersion(File path, this.version) : super(NativeDatabase(path));
  final int version;
  @override
  int get schemaVersion => version;
  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      if (version == 2) {
        await customStatement('''
        CREATE TABLE listening (
          day TEXT NOT NULL, word TEXT NOT NULL, outcome TEXT NOT NULL,
          attempts INTEGER NOT NULL, PRIMARY KEY(day,word,outcome)
        )
      ''');
      }
    },
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setupSqliteOpeners();
  for (final v in [1, 2]) {
    test(
      'upgrade schema $v, replay, and reopen without erasing or double-counting',
      () async {
        final dir = await Directory.systemTemp.createTemp('xiaoya_migration_');
        addTearDown(() => dir.delete(recursive: true));
        final file = File('${dir.path}/test.sqlite');
        final before = _EarlierVersion(file, v);
        await before.ensureSeeded();
        final old = ProgressRepository(before);
        await old.updatePreferences(dailyLimit: 30, microphone: false);
        await old.completeLesson(
          lessonId: 'u_body_l1',
          unitId: 'u_body',
          stickerId: 'bear',
          stars: 3,
          minutesSpent: 5,
        );
        await old.placeStickerInGarden('bear', x: .37, y: .62);
        if (v == 2) await old.recordChoice('nose', false, false);
        await before.close();

        final current = AppDatabase(NativeDatabase(file));
        await current.ensureSeeded();
        final repo = ProgressRepository(current);
        expect(await repo.completedLessonIds(), {'u_body_l1'});
        expect((await repo.profile()).dailySoftCapMinutes, 30);
        expect((await repo.profile()).readAloudEnabled, isFalse);
        expect(await Usage(current).read(), {'lesson': 300});
        expect(await repo.reviewWords(), v == 1 ? <String>[] : ['nose']);
        await repo.recordChoice('dog', false, false);
        await repo.completeLesson(
          lessonId: 'u_body_l1',
          unitId: 'u_body',
          stickerId: 'bear',
          stars: 3,
          minutesSpent: 0,
        );
        await ActivityLog(current).complete('game', 'peek');
        await current.close();

        final reopened = AppDatabase(NativeDatabase(file));
        await reopened.ensureSeeded();
        final finalRepo = ProgressRepository(reopened);
        final reward = await reopened.select(reopened.rewards).getSingle();
        expect(reward.starsTotal, 4);
        expect(
          finalRepo.decodeStickers(reward),
          unorderedEquals(['bear', 'play_peek']),
        );
        expect(finalRepo.decodeGardenItems(reward).single.id, 'bear');
        expect(
          finalRepo.decodeGardenItems(reward).single.x,
          closeTo(.37, .001),
        );
        expect(
          (await reopened.select(reopened.dailyLog).getSingle()).lessonsDone,
          1,
        );
        expect(await Usage(reopened).read(), {'lesson': 300});
        expect(await finalRepo.reviewWords(), contains('dog'));
        expect(await ActivityLog(reopened).seen('game'), {'peek'});
        await reopened.close();
      },
    );
  }
}
