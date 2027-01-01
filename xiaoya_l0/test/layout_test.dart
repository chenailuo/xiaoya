import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:l0learn/core/audio/voice_prompt_player.dart';
import 'package:l0learn/core/sqlite_setup.dart';
import 'package:l0learn/data/db/database.dart';
import 'package:l0learn/data/providers.dart';
import 'package:l0learn/features/adventures/adventures.dart';
import 'package:l0learn/features/adventures/studio.dart';
import 'package:l0learn/features/lesson/lesson_player_page.dart';
import 'package:l0learn/features/videos/videos_page.dart';
import 'package:l0learn/features/home/today_home_page.dart';
import 'package:l0learn/features/garden/garden_page.dart';
import 'package:l0learn/features/play/play_page.dart';
import 'package:l0learn/features/write/writing.dart';
import 'package:l0learn/features/videos/songs.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setupSqliteOpeners();
  for (final size in [
    const Size(320, 568),
    const Size(568, 320),
    const Size(844, 390),
    const Size(1024, 768),
    const Size(768, 1024),
  ]) {
    testWidgets('small screen and tablet layouts $size', (t) async {
      VoicePromptPlayer.skipPlaybackForTests = true;
      addTearDown(() => VoicePromptPlayer.skipPlaybackForTests = false);
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = size;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      final db = AppDatabase(NativeDatabase.memory());
      final c = ProviderContainer(
        overrides: [databaseProvider.overrideWithValue(db)],
      );
      addTearDown(db.close);
      await t.runAsync(() async {
        await db.ensureSeeded();
        final p = c.read(progressRepositoryProvider);
        await p.updatePreferences(microphone: true);
        await p.setChildTextLabels(true);
        await c.read(curriculumProvider.future);
      });
      final failures = <String>[];
      Future<void> show(Widget page, String label, {bool shell = false}) async {
        await t.pumpWidget(
          UncontrolledProviderScope(
            container: c,
            child: MaterialApp(
              home: Scaffold(
                body: MediaQuery(
                  data: MediaQueryData(
                    size: size,
                    padding: EdgeInsets.only(
                      top: 18,
                      bottom: 10,
                      left: size.width > size.height ? 22 : 0,
                      right: size.width > size.height ? 22 : 0,
                    ),
                  ),
                  child: Column(
                    children: [
                      Expanded(
                        child: KeyedSubtree(key: ValueKey(label), child: page),
                      ),
                      if (shell) const SizedBox(height: 96),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
        for (int i = 0; i < 3; i++) {
          await t.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 17)),
          );
          await t.pump(const Duration(milliseconds: 100));
        }
        final error = t.takeException();
        if (error != null) failures.add('$label $error');
      }

      await show(const TodayHomePage(), 'today', shell: true);
      await show(const VideosPage(), 'videos', shell: true);
      await show(const PlayPage(), 'play', shell: true);
      await show(const GardenPage(), 'garden', shell: true);
      await show(const SongsPage(), 'songs');
      await show(const WritingPage(), 'write');
      await t.tap(find.byKey(const ValueKey('write-A')));
      await t.pump(const Duration(milliseconds: 200));
      expect(find.byKey(const ValueKey('trace-board')), findsOneWidget);
      await show(const Adventures(), 'park');
      for (final scene in [
        ...firstSet.keys,
        'echo',
        'bear',
        'feed',
        'sea',
        'peek',
      ]) {
        await show(Adventures(scene: scene), scene);
        if (firstSet.containsKey(scene)) {
          await t.pump(const Duration(seconds: 7));
          final hint = find.byKey(const ValueKey('help-hand'));
          if (hint.evaluate().isEmpty) {
            failures.add('missing hint $scene');
            continue;
          }
          final target = find.ancestor(
            of: hint,
            matching: find.byWidgetPredicate(
              (w) =>
                  w.key is ValueKey<String> &&
                  RegExp('^(choice-|zone-)')
                      .hasMatch((w.key as ValueKey<String>).value),
            ),
          );
          if (target.hitTestable().evaluate().isEmpty) {
            failures.add('unreachable $scene');
          }
        }
      }
      for (final i in [0, 1, 2, 3]) {
        await show(
          LessonPlayerPage(lessonId: 'school_l4', initialStep: i),
          'lesson $i',
        );
      }
      await t.pumpWidget(const SizedBox());
      c.dispose();
      await t.pump(const Duration(seconds: 3));
      expect(failures, isEmpty);
    });
  }
}
