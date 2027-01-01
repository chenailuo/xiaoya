import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l0learn/core/date_keys.dart';
import 'package:l0learn/core/sqlite_setup.dart';
import 'package:l0learn/data/db/database.dart';
import 'package:l0learn/data/providers.dart';
import 'package:l0learn/features/parent/learning_map.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setupSqliteOpeners();
  late ProviderContainer c;
  late AppDatabase db;
  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    c = ProviderContainer(overrides: [databaseProvider.overrideWithValue(db)]);
  });
  tearDown(() async {
    c.dispose();
    await db.close();
  });
  Future<void> seed() async {
    await db.ensureSeeded();
    final bundle = await c.read(curriculumProvider.future);
    final item = bundle.order.sequence[2];
    for (int i = 0; i < 2; i++) {
      await c
          .read(progressRepositoryProvider)
          .completeLesson(
            lessonId: item.lessonId,
            unitId: item.unitId,
            stars: 1,
          );
    }
    await db.customStatement(
      'INSERT INTO activities(day,kind,item,completed) VALUES(?,?,?,?)',
      ['2025-01-01', 'word', 'dog', 2],
    );
    await c.read(activityLogProvider).complete('word', 'dog');
    await c.read(activityLogProvider).complete('write', 'A');
    await c.read(activityLogProvider).complete('mia', 'pet');
  }

  test('schedule uses remaining quota, skips out-of-order completions, respects rest', () async {
    await seed();
    final bundle = await c.read(curriculumProvider.future);
    final ids = bundle.order.sequence.map((s) => s.lessonId).toList();
    final done = {ids[2]: DateTime.now()};
    final plan = await c.read(todayPlanProvider.future);
    final path = Roadmap(bundle, done, plan);
    expect(path.days.first, [ids[0]]);
    expect(path.days[1], [ids[1], ids[3]]);
    expect(path.days.expand((e) => e), isNot(contains(ids[2])));
    expect(path.latest, ids[2]);
    expect(path.days.expand((e) => e).length, ids.length - 1);
    expect(
      Roadmap(bundle, {for (final id in ids) id: null}, plan).days,
      isEmpty,
    );
    await c.read(progressRepositoryProvider).updatePreferences(dailyLimit: 5);
    c.invalidate(todayPlanProvider);
    final rest = Roadmap(bundle, done, await c.read(todayPlanProvider.future));
    expect(rest.plan.softCapHit, isTrue);
    expect(rest.canOpen(ids[2]), isFalse);
    expect(rest.days.first, [ids[0], ids[1]]);
    expect((await c.read(activityLogProvider).lastDates())['word'], {
      'dog': todayKey(),
    });
  });
  testWidgets(
    'family can inspect dates, filter lessons, and see the next steps',
    (t) async {
      await t.runAsync(seed);
      await t.pumpWidget(
        UncontrolledProviderScope(
          container: c,
          child: const MaterialApp(
            home: Scaffold(body: SingleChildScrollView(child: LearningMap())),
          ),
        ),
      );
      for (int i = 0; i < 12; i++) {
        await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await t.pump(const Duration(milliseconds: 100));
      }
      Future<void> tap(String title) async {
        await t.ensureVisible(find.text(title));
        await t.tap(find.text(title));
        await t.pumpAndSettle();
      }

      expect(find.textContaining('主课已完成  1 / 100'), findsOneWidget);
      expect(find.textContaining('听过 1 /'), findsOneWidget);
      await tap('课程目录');
      await tap('已完成');
      await t.tap(find.byKey(const ValueKey('unit-u_body')));
      await t.pumpAndSettle();
      expect(find.byKey(const ValueKey('open-u_body_l3')), findsOneWidget);
      expect(find.byKey(const ValueKey('open-u_body_l1')), findsNothing);
      await tap('未完成');
      expect(find.text('下一课在这里'), findsOneWidget);
      await t.tap(find.byTooltip('关闭'));
      await t.pumpAndSettle();
      await tap('学习计划');
      expect(find.text('今天剩余'), findsOneWidget);
      await t.tap(find.byTooltip('关闭'));
      await t.pumpAndSettle();
      await tap('Mia 故事课');
      expect(find.text('完成  ·  最近 ${todayKey()}'), findsOneWidget);
      expect(find.text('暂无记录'), findsNWidgets(2));
      await t.pumpWidget(const SizedBox());
      c.dispose();
      await t.pump(const Duration(seconds: 1));
    },
  );
}
