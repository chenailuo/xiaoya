// Exercise rapid changes between local speech, AVPlayer and interaction.
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:l0learn/app.dart';
import 'package:l0learn/core/sqlite_setup.dart';
import 'package:l0learn/data/db/database.dart';
import 'package:l0learn/data/providers.dart';
import 'package:l0learn/features/adventures/adventures.dart';
import 'package:l0learn/features/adventures/peek.dart';
import 'package:l0learn/features/play/quiz.dart';
import 'package:l0learn/widgets/picture.dart';
import 'package:video_player/video_player.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  setupSqliteOpeners();
  testWidgets('repeated shortcuts, background interruption and book handoff', (
    t,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    final container = ProviderContainer(
      overrides: [databaseProvider.overrideWithValue(db)],
    );
    await db.ensureSeeded();
    await container
        .read(progressRepositoryProvider)
        .updatePreferences(microphone: false);
    await t.pumpWidget(
      UncontrolledProviderScope(container: container, child: const XiaoyaApp()),
    );
    Finder key(String id) => find.byKey(ValueKey(id));
    Future<void> waitFor(Finder finder) async {
      final clock = Stopwatch()..start();
      while (finder.evaluate().isEmpty) {
        if (clock.elapsed.inSeconds > 10) fail('Missing $finder');
        await t.pump(const Duration(milliseconds: 125));
      }
    }

    Future<void> hit(Finder target, {int ms = 580}) async {
      await waitFor(target);
      await t.tap(target.first);
      await t.pump(Duration(milliseconds: ms));
    }

    final movie = key('home-movie');
    final player = find.byType(VideoPlayer);
    final close = find.byIcon(Icons.close_rounded);
    await waitFor(movie);
    await t.pump(const Duration(seconds: 1));
    for (int i = 0; i < 3; i++) {
      await hit(movie);
      await waitFor(player);
      final controller = t.widget<VideoPlayer>(player).controller;
      if (i == 0) {
        await t.pump(const Duration(seconds: 2));
        expect(controller.value.isPlaying, isTrue);
        t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
        t.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
        t.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
        await Future<void>.delayed(const Duration(milliseconds: 600));
        final stopped = !controller.value.isPlaying;
        t.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
        t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
        t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
        await t.pump(const Duration(milliseconds: 600));
        expect(stopped, isTrue);
        if (!controller.value.isPlaying) {
          await hit(find.byIcon(Icons.play_arrow_rounded));
        }
        expect(controller.value.isPlaying, isTrue);
        debugPrint('SHORTCUT background and return passed');
      }
      if (i == 1) {
        await hit(find.byIcon(Icons.sports_esports_rounded));
        expect(find.byType(SceneHeader), findsOneWidget);
      }
      await hit(close);
      await waitFor(movie);
      await hit(key('home-game'));
      await waitFor(find.byType(SceneHeader));
      await hit(close);
      await waitFor(movie);
      debugPrint('SHORTCUT round $i');
    }
    await hit(find.byIcon(Icons.menu_book_rounded));
    for (final name in ['dog', 'cat', 'rabbit', 'cat', 'dog']) {
      await hit(key('word-$name'), ms: 90);
    }
    expect(container.read(lastWord), 'dog');
    await hit(find.byIcon(Icons.cloud_rounded));
    final window = key('cloud-window');
    await waitFor(window);
    expect(find.byType(PeekScene), findsOneWidget);
    final pic = t.widget<Picture>(
      find.descendant(of: window, matching: find.byType(Picture)),
    );
    expect(pic.word, 'dog');
    for (int i = 0; i < 3; i++) {
      await hit(window, ms: 220);
    }
    await t.pump(const Duration(milliseconds: 1500));
    await hit(close);
    await hit(find.byIcon(Icons.headphones_rounded).last);
    await waitFor(key('answer-dog'));
    await hit(close);
    expect(await container.read(activityLogProvider).seen('film'), isEmpty);
    expect(await container.read(activityLogProvider).seen('game'), isEmpty);
    expect(await container.read(activityLogProvider).seen('record'), isEmpty);
    debugPrint('SHORTCUT handoff and early exit passed');
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(milliseconds: 350));
    container.dispose();
    await db.close();
  }, timeout: const Timeout(Duration(minutes: 3)));
}
