import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l0learn/app.dart';
import 'package:l0learn/features/lesson/lesson_player_page.dart';
import 'package:l0learn/features/play/quiz.dart';

import 'package:l0learn/core/audio/voice_prompt_player.dart';
import 'package:l0learn/core/sqlite_setup.dart';
import 'package:l0learn/data/db/database.dart';
import 'package:l0learn/data/providers.dart';
import 'package:l0learn/features/garden/garden_page.dart';
import 'package:l0learn/features/lesson/lesson_stage_views.dart';
import 'package:l0learn/widgets/story.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setupSqliteOpeners();
  testWidgets('tap dog, hear dog, retry, advance, and reach the last letter', (
    t,
  ) async {
    VoicePromptPlayer.skipPlaybackForTests = true;
    addTearDown(() => VoicePromptPlayer.skipPlaybackForTests = false);
    final db = AppDatabase(NativeDatabase.memory());
    final c = ProviderContainer(
      overrides: [databaseProvider.overrideWithValue(db)],
    );
    addTearDown(db.close);
    await t.runAsync(() async {
      await db.ensureSeeded();
      await c.read(curriculumProvider.future);
    });
    await t.pumpWidget(
      UncontrolledProviderScope(container: c, child: const XiaoyaApp()),
    );
    Future<void> advance() async {
      for (var i = 0; i < 8; i++) {
        await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 15)),
        );
        await t.pump(const Duration(milliseconds: 120));
      }
    }

    await advance();

    await t.tap(find.byIcon(Icons.menu_book_rounded));
    await advance();
    await t.tap(find.byKey(const ValueKey('word-dog')));
    await advance();
    await t.tap(find.byIcon(Icons.headphones_rounded).last);
    await advance();
    expect(find.byType(QuizPage), findsOneWidget);
    final dog = find.byKey(const ValueKey('answer-dog'));
    expect(dog, findsOneWidget);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    expect(find.byIcon(Icons.touch_app_rounded), findsNothing);
    await t.pump(const Duration(seconds: 7));
    expect(
      find.descendant(of: dog, matching: find.byIcon(Icons.touch_app_rounded)),
      findsOneWidget,
    );
    final wrong = find
        .byWidgetPredicate(
          (w) =>
              w.key.toString().contains('answer-') &&
              w.key != const ValueKey('answer-dog'),
        )
        .first;
    await t.tap(wrong);
    await advance();
    expect(dog, findsOneWidget);
    await t.tap(dog);
    await advance();
    expect(find.byIcon(Icons.star_rounded), findsNWidgets(5));
    expect(find.byIcon(Icons.touch_app_rounded), findsNothing);
    await t.tap(find.byIcon(Icons.close_rounded));
    await advance();
    await t.tap(find.byKey(const ValueKey('topic-u_a1')));
    await advance();
    expect(find.byKey(const ValueKey('word-A')), findsOneWidget);
    await t.scrollUntilVisible(
      find.byKey(const ValueKey('word-Z')),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    await t.tap(find.byKey(const ValueKey('word-Z')));
    await advance();
    expect(c.read(lastWord), 'Z');
    await t.pumpWidget(const SizedBox());
    c.dispose();
    await t.pump(const Duration(seconds: 1));
  });
  for (final auto in [false, true]) {
    testWidgets(
      auto
          ? 'the bear reward advances to the next lesson automatically'
          : 'a child can go from the meadow to an earned bear in the garden',
      (t) async {
        VoicePromptPlayer.skipPlaybackForTests = true;
        addTearDown(() => VoicePromptPlayer.skipPlaybackForTests = false);
        final db = AppDatabase(NativeDatabase.memory());
        final c = ProviderContainer(
          overrides: [databaseProvider.overrideWithValue(db)],
        );
        addTearDown(db.close);
        await t.runAsync(() async {
          await db.ensureSeeded();
          await c.read(curriculumProvider.future);
        });
        await t.pumpWidget(
          UncontrolledProviderScope(container: c, child: const XiaoyaApp()),
        );
        Future<void> advance() async {
          for (var i = 0; i < 8; i++) {
            await t.runAsync(
              () => Future<void>.delayed(const Duration(milliseconds: 15)),
            );
            await t.pump(const Duration(milliseconds: 120));
          }
        }

        await advance();
        await t.tap(find.byKey(const ValueKey('home-plan')));
        await advance();
        Future<void> spot(double x) async {
          await t.tap(find.byKey(ValueKey('spot-$x')));
          await advance();
        }

        await spot(.3075);
        await spot(.5);
        await t.pump(const Duration(seconds: 6));
        final eye = find.byIcon(Icons.touch_app_rounded).evaluate().length == 2;
        await spot(eye ? .3075 : .5);
        await spot(eye ? .5 : .3075);
        await t.pump(const Duration(seconds: 3));
        await advance();
        expect(find.byType(RewardStageView), findsOneWidget);
        if (auto) {
          await advance();
          await advance();
          await advance();
          expect(
            t.widget<LessonPlayerPage>(find.byType(LessonPlayerPage)).lessonId,
            'u_body_l2',
          );
        } else {
          await t.tap(find.byIcon(Icons.local_florist_rounded));
          await advance();
          expect(find.byType(GardenPage), findsOneWidget);
          await t.tap(find.byType(Friend).last);
          await advance();
          expect(find.byKey(const ValueKey('placed-bear')), findsOneWidget);
          expect(find.byKey(const ValueKey('tray-bear')), findsOneWidget);
          final placed = find.byKey(const ValueKey('placed-bear'));
          final previous = t.getCenter(placed);
          await t.drag(placed, const Offset(75, 0));
          await advance();
          expect(t.getCenter(placed).dx, greaterThan(previous.dx + 45));
        }
        expect(c.read(rewardsProvider).requireValue.starsTotal, 1);
        await t.pumpWidget(const SizedBox());
        c.dispose();
        await t.pump(const Duration(seconds: 2));
      },
    );
  }
}
