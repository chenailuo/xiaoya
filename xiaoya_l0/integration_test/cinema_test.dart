// Run on a simulator with flutter test integration_test/cinema_test.dart -d <id>.
// Exercises actual AVPlayer decoding and navigation. No microphone or user DB.
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:l0learn/app.dart';
import 'package:l0learn/core/sqlite_setup.dart';
import 'package:l0learn/data/db/database.dart';
import 'package:l0learn/data/models/film.dart';
import 'package:l0learn/data/providers.dart';
import 'package:l0learn/features/adventures/adventures.dart';
import 'package:l0learn/features/videos/videos_page.dart';
import 'package:video_player/video_player.dart';

import 'scene_driver.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  setupSqliteOpeners();
  testWidgets('watch and repeat every story on a native player', (t) async {
    final db = AppDatabase(NativeDatabase.memory());
    final container = ProviderContainer(
      overrides: [databaseProvider.overrideWithValue(db)],
    );
    await db.ensureSeeded();
    final films = await container.read(filmsProvider.future);
    await container
        .read(progressRepositoryProvider)
        .updatePreferences(microphone: false);
    await t.pumpWidget(
      UncontrolledProviderScope(container: container, child: const XiaoyaApp()),
    );
    Future<void> waitFor(
      bool Function() condition,
      String description, {
      int seconds = 12,
    }) async {
      final timer = Stopwatch()..start();
      while (!condition()) {
        if (timer.elapsed.inSeconds >= seconds) fail('Timeout: $description');
        await t.pump(const Duration(milliseconds: 150));
      }
    }

    Future<void> reach(Finder f) async {
      await waitFor(() => f.evaluate().isNotEmpty, 'destination page');
      await t.pump(const Duration(milliseconds: 500));
    }

    final shelf = find.byType(VideosPage);
    final player = find.byType(VideoPlayer);
    VideoPlayerController controller() =>
        t.widget<VideoPlayer>(player).controller;
    final cinema = find.byIcon(Icons.smart_display_rounded);
    await reach(cinema);
    await t.tap(cinema);
    await reach(shelf);
    Future<void> choose(String target) async {
      final key = find.byKey(ValueKey(target));
      if (key.evaluate().isEmpty) {
        await t.scrollUntilVisible(
          key,
          275,
          scrollable: find.byType(Scrollable).last,
        );
      }
      await t.ensureVisible(key);
      await t.pump(const Duration(milliseconds: 450));
      await t.tap(key);
      await reach(player);
    }

    const all = bool.fromEnvironment('ALL_FILMS', defaultValue: true);
    const start = int.fromEnvironment('START_FILM', defaultValue: 0);
    final selection = films.skip(start);
    for (final f in all ? selection : selection.take(1)) {
      debugPrint('CINEMA watch ${f.id}');
      await choose('film-${f.id}');
      await waitFor(
        () => controller().value.position > const Duration(seconds: 1),
        'starting ${f.id}',
      );
      expect(
        controller().value.duration.inSeconds,
        closeTo(f.length.inSeconds, 1),
      );
      if (f == films.first) {
        await t.tap(find.byIcon(Icons.pause_rounded));
        await t.pump(const Duration(milliseconds: 420));
        expect(controller().value.isPlaying, isFalse);
        await t.tap(find.byIcon(Icons.replay_rounded));
        await t.pump(const Duration(milliseconds: 630));
        expect(controller().value.isPlaying, isTrue);
        await t.tap(find.byIcon(Icons.closed_caption_off_rounded));
        await t.pump(const Duration(milliseconds: 450));
        expect(find.byIcon(Icons.closed_caption_rounded), findsOneWidget);
      }
      final game = find.byWidgetPredicate(
        (w) => w is Adventures && w.scene == f.game && w.practice,
      );
      await waitFor(
        () => game.evaluate().isNotEmpty,
        'end -> ${f.game}',
        seconds: 47,
      );
      await t.pump(const Duration(milliseconds: 850));
      expect(
        (await container.read(activityLogProvider).seen('film')),
        contains(f.id),
      );
      expect(find.byType(SceneHeader), findsOneWidget);
      expect(t.widget<SceneHeader>(find.byType(SceneHeader)).total, 3);
      if (const bool.fromEnvironment('PLAY_AFTER_MOVIE')) {
        await t.pump(const Duration(milliseconds: 1150));
        await finishScene(t, f.game, practice: true);
        await waitFor(() => shelf.evaluate().isNotEmpty, 'back after game');
        expect(
          await container.read(activityLogProvider).seen('game'),
          contains(f.game),
        );
        debugPrint('CINEMA practiced ${f.game}');
      } else {
        await t.tap(find.byIcon(Icons.close_rounded));
      }
      await reach(shelf);
      debugPrint('CINEMA repeat ${f.id}');
      await choose('talk-${f.id}');
      for (int i = 0; i < f.practice.length; i++) {
        await waitFor(
          () =>
              controller().value.position >= f.pauseAt(i) &&
              !controller().value.isPlaying,
          'pause line ${f.id} $i',
        );
        final nextCue = f.practice[i] + 1;
        final boundary = nextCue < f.cues.length
            ? f.cues[nextCue].at
            : f.length;
        final actual = controller().value.position;
        expect(actual, lessThan(boundary));
        expect(find.byIcon(Icons.mic_rounded), findsNothing);
        await t.pump(const Duration(milliseconds: 1250));
        expect(controller().value.isPlaying, isFalse);
        await t.tap(
          find.byIcon(
            i == 2 ? Icons.check_rounded : Icons.arrow_forward_rounded,
          ),
        );
        await t.pump(const Duration(milliseconds: 400));
      }
      await reach(shelf);
      expect(
        (await container.read(activityLogProvider).seen('talk')),
        contains(f.id),
      );
      debugPrint('CINEMA passed ${f.id}');
    }
    final areas = await db
        .customSelect('SELECT area, seconds FROM daily_time')
        .get();
    debugPrint('CINEMA areas ${areas.map((r) => r.data).toList()}');
    expect(
      areas.map((r) => r.read<String>('area')),
      containsAll(['film', 'talk']),
    );
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(milliseconds: 400));
    container.dispose();
    await db.close();
  }, timeout: const Timeout(Duration(minutes: 38)));
}
