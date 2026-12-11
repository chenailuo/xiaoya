import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l0learn/core/sqlite_setup.dart';
import 'package:l0learn/data/curriculum_loader.dart';
import 'package:l0learn/data/db/database.dart';
import 'package:l0learn/data/providers.dart';
import 'package:l0learn/data/repositories/plan_engine.dart';
import 'package:l0learn/features/home/today_home_page.dart';
import 'package:l0learn/features/lesson/lesson_player_page.dart';
import 'package:l0learn/features/parent/parent_plan_page.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setupSqliteOpeners();

  testWidgets('core screens mount', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    await db.ensureSeeded();
    final bundle = await CurriculumLoader().load();
    final container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        curriculumProvider.overrideWith((ref) async => bundle),
        todayPlanProvider.overrideWith((ref) async {
          return PlanEngine(pack: bundle.pack, order: bundle.order, db: db)
              .buildToday();
        }),
      ],
    );
    addTearDown(() async {
      container.dispose();
      await db.close();
    });

    Future<void> mount(Widget child) async {
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(home: child),
        ),
      );
      await tester.pump(); // one frame — avoid pumpAndSettle (infinite anim)
    }

    await mount(const TodayHomePage());
    expect(find.byType(TodayHomePage), findsOneWidget);
    expect(find.text('🐥'), findsWidgets);

    await mount(const LessonPlayerPage(lessonId: 'u_body_l1'));
    expect(find.byType(LessonPlayerPage), findsOneWidget);

    await mount(const ParentPlanPage());
    expect(find.textContaining('学习节奏'), findsOneWidget);

    // Dispose animated widgets so pending Ticker/Timer invariants pass.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 2));
  });
}
