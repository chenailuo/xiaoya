import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l0learn/core/audio/voice_prompt_player.dart';
import 'package:l0learn/core/sqlite_setup.dart';
import 'package:l0learn/data/db/database.dart';
import 'package:l0learn/data/providers.dart';
import 'package:l0learn/features/lesson/lesson_player_page.dart';
import 'package:l0learn/features/lesson/lesson_stage_views.dart';
import 'package:l0learn/features/lesson/listening_game.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setupSqliteOpeners();
  testWidgets(
    'walk every lesson using only the visible hints until its reward',
    (t) async {
      VoicePromptPlayer.skipPlaybackForTests = true;
      addTearDown(() => VoicePromptPlayer.skipPlaybackForTests = false);
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      final db = AppDatabase(NativeDatabase.memory());
      final container = ProviderContainer(
        overrides: [databaseProvider.overrideWithValue(db)],
      );
      final repo = container.read(progressRepositoryProvider);
      final pack = await t.runAsync(() async {
        await db.ensureSeeded();
        return (await container.read(curriculumProvider.future)).pack;
      });
      final lessons = pack!.units.expand((u) => u.lessons).toList();
      for (final lesson in lessons) {
        final id = lesson.lessonId;
        await t.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              home: Scaffold(
                body: LessonPlayerPage(
                  key: ValueKey(id),
                  lessonId: id,
                  review: true,
                ),
              ),
            ),
          ),
        );
        if (lesson == lessons.first) {
          await t.runAsync(() => container.read(profileProvider.future));
        }
        bool stage(Type type) => find.byType(type).evaluate().isNotEmpty;
        for (int i = 0; i < 50 && !stage(RewardStageView); i++) {
          await t.pump();
          final hand = find.byIcon(Icons.touch_app_rounded);
          if (hand.evaluate().isNotEmpty) {
            final tile = find.ancestor(
              of: hand.first,
              matching: find.byWidgetPredicate(
                (w) =>
                    w.key is ValueKey<String> &&
                    RegExp('^(tile-|spot-)')
                        .hasMatch((w.key as ValueKey<String>).value),
              ),
            );
            expect(tile, findsOneWidget, reason: id);
            final goal = find.byKey(const ValueKey('delivery-target'));
            if (goal.evaluate().isEmpty) {
              await t.tap(tile);
            } else {
              await t.drag(tile, t.getCenter(goal) - t.getCenter(tile));
            }
          }
          if (stage(RewardStageView)) break;
          await t.pump(const Duration(seconds: 9));
        }
        expect(
          find.byType(RewardStageView),
          findsOneWidget,
          reason: '$id game: ${stage(GameStageView)}',
        );
        await t.runAsync(() async {
          // Wait for the transaction before unmounting the reward.
          for (int i = 0; i < 40; i++) {
            if ((await repo.completedLessonIds()).contains(id)) return;
            await Future<void>.delayed(const Duration(milliseconds: 5));
          }
          fail('Lesson $id was not recorded');
        });
      }
      final completed = await t.runAsync(repo.completedLessonIds);
      expect(completed, hasLength(100));
      await t.pumpWidget(const SizedBox());
      container.dispose();
      await t.pump(const Duration(seconds: 1));
      await t.runAsync(db.close);
    },
    timeout: const Timeout(Duration(minutes: 2)),
  );
}
