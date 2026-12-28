import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l0learn/core/sqlite_setup.dart';
import 'package:l0learn/data/db/database.dart';
import 'package:l0learn/data/repositories/progress_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setupSqliteOpeners();

  test(
    'replay grants sticker but does not duplicate stars or new lessons',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      await Future.wait([db.ensureSeeded(), db.ensureSeeded()]);
      final repo = ProgressRepository(db);
      for (var i = 0; i < 2; i++) {
        await repo.completeLesson(
          lessonId: 'u_body_l1',
          unitId: 'u_body',
          stars: 1,
          stickerId: i == 1 ? 'bear' : null,
          minutesSpent: 1,
        );
      }
      expect(await repo.starsTotal(), 1);
      expect((await db.select(db.dailyLog).getSingle()).lessonsDone, 1);
      expect(repo.decodeStickers(await db.select(db.rewards).getSingle()), [
        'bear',
      ]);
      await repo.recordChoice('eye', false, false);
      await repo.recordChoice('eye', true, true);
      await repo.recordChoice('nose', true, false);
      await repo.recordChoice('nose', true, false);
      expect(await repo.listeningToday(), {
        'retry': ['eye ×1'],
        'helped': ['eye ×1'],
        'alone': ['nose ×2'],
      });
    },
  );

  test('garden place + completed lessons for play wall', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await db.ensureSeeded();
    final repo = ProgressRepository(db);

    await repo.completeLesson(
      lessonId: 'u_body_l5',
      unitId: 'u_body',
      stars: 2,
      stickerId: 'stk_body',
    );

    final reward = await (db.select(
      db.rewards,
    )..where((t) => t.id.equals(1))).getSingle();
    expect(repo.decodeStickers(reward), contains('stk_body'));

    await repo.placeStickerInGarden('stk_body');
    final after = await (db.select(
      db.rewards,
    )..where((t) => t.id.equals(1))).getSingle();
    final items = repo.decodeGardenItems(after);
    expect(items, hasLength(1));
    expect(items.first.id, 'stk_body');

    await repo.updateGardenItemPosition(stickerId: 'stk_body', x: 0.4, y: 0.6);
    final moved = repo.decodeGardenItems(
      await (db.select(db.rewards)..where((t) => t.id.equals(1))).getSingle(),
    );
    expect(moved.first.x, closeTo(0.4, 0.001));
    expect(moved.first.y, closeTo(0.6, 0.001));

    await repo.removeStickerFromGarden('stk_body');
    final cleared = repo.decodeGardenItems(
      await (db.select(db.rewards)..where((t) => t.id.equals(1))).getSingle(),
    );
    expect(cleared, isEmpty);

    final done = await repo.completedLessonIds();
    expect(done, contains('u_body_l5'));
  });
}
