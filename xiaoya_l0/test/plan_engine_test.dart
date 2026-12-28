import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l0learn/core/sqlite_setup.dart';
import 'package:l0learn/core/constants.dart';
import 'package:l0learn/data/curriculum_loader.dart';
import 'package:l0learn/data/db/database.dart';
import 'package:l0learn/data/models/course_pack.dart';
import 'package:l0learn/data/repositories/plan_engine.dart';
import 'package:l0learn/data/repositories/progress_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setupSqliteOpeners();

  late AppDatabase db;
  late CoursePack pack;
  late LessonOrder order;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    await db.ensureSeeded();
    final bundle = await CurriculumLoader().load();
    pack = bundle.pack;
    order = bundle.order;
  });

  tearDown(() async {
    await db.close();
  });

  test('default pace is normal and first lesson is u_body_l1', () async {
    final engine = PlanEngine(pack: pack, order: order, db: db);
    final plan = await engine.buildToday();
    expect(plan.paceTier, AppConstants.defaultPaceTier);
    expect(plan.nextLessonId, 'u_body_l1');
    expect(plan.todayComplete, isFalse);
    expect(plan.targetLessons, greaterThanOrEqualTo(1));
    expect(plan.unitProgress, hasLength(24));
    expect(plan.unitProgress.first.unitId, 'u_body');
    expect(plan.unitProgress.first.unlocked, isTrue);
    expect(plan.unitProgress.first.isCurrent, isTrue);
    expect(
      plan.unitProgress.where((u) => u.unitId == 'u_fruits').single.unlocked,
      isTrue,
    );
    expect(
      plan.unitProgress.where((u) => u.unitId == 'u_food').single.unlocked,
      isTrue,
    );
    expect(
      plan.unitProgress.where((u) => u.unitId == 'u_transport').single.unlocked,
      isTrue,
    );
  });

  test('completing lesson advances plan and stores progress/rewards', () async {
    final repo = ProgressRepository(db);
    await repo.completeLesson(
      lessonId: 'u_body_l1',
      unitId: 'u_body',
      stars: 2,
      stickerId: null,
      minutesSpent: 5,
    );

    final progress = await db.select(db.lessonProgress).get();
    expect(progress.single.lessonId, 'u_body_l1');
    expect(progress.single.status, 'completed');
    expect(progress.single.starsEarned, 2);

    final stars = await repo.starsTotal();
    expect(stars, 2);

    final engine = PlanEngine(pack: pack, order: order, db: db);
    final plan = await engine.buildToday();
    expect(plan.nextLessonId, 'u_body_l2');
    expect(plan.lessonsDoneToday, 1);
  });
}
