import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l0learn/app.dart';
import 'package:l0learn/core/audio/voice_prompt_player.dart';
import 'package:l0learn/core/sqlite_setup.dart';
import 'package:l0learn/data/db/database.dart';
import 'package:l0learn/data/providers.dart';
import 'package:l0learn/features/adventures/echo.dart';
import 'package:l0learn/features/adventures/hunt.dart';
import 'package:l0learn/features/adventures/adventures.dart';
import 'package:l0learn/widgets/story.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setupSqliteOpeners();
  test('spoken lines are included offline', () async {
    for (final id in [
      ...actions,
      for (final w in snacks) 'feed_$w',
      for (final w in swimmers) 'find_$w',
      'welcome',
      'pop',
      'hungry',
      'yummy',
      'turn',
      'done',
      'echo',
      'found',
      'listen',
    ]) {
      expect(
        (await rootBundle.load('assets/${line(id)}')).lengthInBytes,
        greaterThan(5000),
      );
    }
  });
  testWidgets(
    'open all four activities, use hints, drag food, finish bubbles and skip recording',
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

      await t.tap(find.byIcon(Icons.auto_awesome_rounded).last);
      await advance();
      Future<void> enter(String name) async {
        await t.tap(find.byKey(ValueKey('scene-$name')));
        await advance();
      }

      await enter('echo');
      for (final action in actions) {
        expect(t.widget<Friend>(find.byType(Friend)).react, action);
        await t.tap(find.byIcon(Icons.arrow_forward_rounded));
        await advance();
      }
      await enter('bear');
      await t.tap(find.byIcon(Icons.close_rounded));
      await advance();
      await enter('feed');
      await t.pump(const Duration(seconds: 7));
      final hinted = find.byIcon(Icons.touch_app_rounded);
      expect(hinted, findsOneWidget);
      final source = find.ancestor(
        of: hinted,
        matching: find.byType(Draggable<String>),
      );
      await t.dragFrom(
        t.getCenter(source),
        t.getCenter(find.byType(Friend)) - t.getCenter(source),
      );
      await advance();
      await advance();
      expect(t.widget<SceneHeader>(find.byType(SceneHeader)).done, 1);
      await t.tap(find.byIcon(Icons.close_rounded));
      await advance();
      await enter('sea');
      for (int i = 0; i < 5; i++) {
        await t.pump(const Duration(seconds: 7));
        expect(hinted, findsOneWidget);
        await t.tap(hinted);
        await advance();
        await advance();
      }
      expect(find.byKey(const ValueKey('scene-sea')), findsOneWidget);
      await t.tap(find.byIcon(Icons.home_rounded));
      await advance();
      expect(find.byIcon(Icons.auto_awesome_rounded), findsWidgets);
      await t.pumpWidget(const SizedBox());
      c.dispose();
      await t.pump(const Duration(seconds: 2));
    },
  );
}
