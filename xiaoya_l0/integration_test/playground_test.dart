// Run on an isolated iPad. Uses native prompts and waits for the same visual
// hints the child gets. The SQLite database is in memory, the mic stays off.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:l0learn/app.dart';
import 'package:l0learn/core/sqlite_setup.dart';
import 'package:l0learn/data/db/database.dart';
import 'package:l0learn/data/providers.dart';
import 'package:l0learn/data/repositories/activity_log.dart';

import 'scene_driver.dart';

import 'package:l0learn/features/adventures/studio.dart';
import 'package:path_provider/path_provider.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  setupSqliteOpeners();
  testWidgets('play every scene and find all rewards in the garden', (t) async {
    final db = AppDatabase(NativeDatabase.memory());
    final container = ProviderContainer(
      overrides: [databaseProvider.overrideWithValue(db)],
    );
    await db.ensureSeeded();
    final repo = container.read(progressRepositoryProvider);
    await repo.updatePreferences(microphone: false);
    final key = GlobalKey();
    await t.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: RepaintBoundary(key: key, child: const XiaoyaApp()),
      ),
    );
    Future<void> snap(String name) async {
      if (!const bool.fromEnvironment('CAPTURE_DEMO')) return;
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final frame = await boundary.toImage(pixelRatio: 1);
      final png = await frame.toByteData(format: ui.ImageByteFormat.png);
      final dir = await getTemporaryDirectory();
      await File('${dir.path}/demo-$name.png')
          .writeAsBytes(png!.buffer.asUint8List());
      frame.dispose();
    }

    Future<void> waitFor(
      Finder finder,
      String label, {
      int seconds = 23,
    }) async {
      final timer = Stopwatch()..start();
      while (finder.evaluate().isEmpty) {
        if (timer.elapsed.inSeconds > seconds) fail('Timed out at $label');
        await t.pump(const Duration(milliseconds: 150));
      }
    }

    Future<void> settle() async {
      await t.pump(const Duration(milliseconds: 700));
    }

    final park = find.byIcon(Icons.auto_awesome_rounded);
    await waitFor(park, 'home');
    await waitFor(
      find.byKey(const ValueKey('home-movie')),
      'loaded home shortcut',
    );
    await settle();
    await snap('home');
    await t.tap(park.last);
    await settle();
    await snap('park');
    for (final scene in [
      'peek',
      ...firstSet.keys,
      'sea',
      'feed',
      'echo',
      'bear',
    ]) {
      debugPrint('SCENE start $scene');
      final item = find.byKey(ValueKey('scene-$scene'));
      await waitFor(item, scene);
      await t.ensureVisible(item);
      await settle();
      await t.tap(item);
      await settle();
      await t.pump(const Duration(milliseconds: 1300));
      await snap(scene);
      await finishScene(t, scene, snap: snap);
      await waitFor(item, 'back from $scene');
      await settle();
      expect(
        await container.read(activityLogProvider).seen('game'),
        contains(scene),
      );
      debugPrint('SCENE passed $scene');
    }
    await snap('park-complete');
    await t.tap(find.byIcon(Icons.home_rounded));
    await settle();
    await t.tap(find.byIcon(Icons.local_florist_rounded));
    await settle();
    final reward = await db.select(db.rewards).getSingle();
    expect(repo.decodeStickers(reward).length, prizes.length);
    expect(reward.starsTotal, prizes.length);
    for (final id in repo.decodeStickers(reward)) {
      await repo.placeStickerInGarden(id);
    }
    await settle();
    await snap('garden');
    await t.tap(find.byIcon(Icons.home_rounded));
    await settle();
    await t.tap(find.byIcon(Icons.settings_rounded));
    await settle();
    final prompt = t.widget<Text>(find.textContaining('请计算')).data!;
    final sum = RegExp(r'\d+')
        .allMatches(prompt)
        .fold(0, (n, m) => n + int.parse(m[0]!));
    await t.enterText(find.byType(TextField), '$sum');
    await t.tap(find.text('进入'));
    await settle();
    await settle();
    await snap('report');
    // Playtime from the native run itself is longer than the shortest limit.
    // Apply the limit, return home, then check that the gate remains available.
    final five = find.text('5 分钟');
    if (five.evaluate().isEmpty) {
      await t.scrollUntilVisible(
        five,
        320,
        scrollable: find.byType(Scrollable).first,
      );
    }
    await t.ensureVisible(five);
    await settle();
    await t.tap(five);
    await settle();
    await t.tap(find.byIcon(Icons.arrow_back));
    await settle();
    await waitFor(find.byIcon(Icons.bedtime_rounded), 'rest after long play');
    expect(find.byIcon(Icons.menu_book_rounded), findsNothing);
    await snap('rest');
    await t.tap(find.byIcon(Icons.settings_rounded));
    await settle();
    await waitFor(find.textContaining('请计算'), 'parent access at rest');
    debugPrint('SCENE passed screen time after long play');
    await t.pumpWidget(const SizedBox());
    await settle();
    container.dispose();
    await db.close();
  }, timeout: const Timeout(Duration(minutes: 26)));
}
