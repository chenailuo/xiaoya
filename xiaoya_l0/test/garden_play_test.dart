import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l0learn/core/sqlite_setup.dart';
import 'package:l0learn/data/db/database.dart';
import 'package:l0learn/data/repositories/progress_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setupSqliteOpeners();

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

    final reward = await (db.select(db.rewards)..where((t) => t.id.equals(1)))
        .getSingle();
    expect(repo.decodeStickers(reward), contains('stk_body'));

    await repo.placeStickerInGarden('stk_body');
    final after = await (db.select(db.rewards)..where((t) => t.id.equals(1)))
        .getSingle();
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
