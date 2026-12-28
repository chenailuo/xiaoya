import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:l0learn/app.dart';
import 'package:l0learn/core/audio/voice_prompt_player.dart';
import 'package:l0learn/core/date_keys.dart';
import 'package:l0learn/core/picture_book.dart';
import 'package:l0learn/core/sqlite_setup.dart';
import 'package:l0learn/data/db/database.dart';
import 'package:l0learn/data/providers.dart';
import 'package:l0learn/data/repositories/activity_log.dart';
import 'package:l0learn/data/repositories/progress_repository.dart';
import 'package:l0learn/data/repositories/usage.dart';
import 'package:l0learn/features/parent/day_report.dart';
import 'package:l0learn/features/play/quiz.dart';
import 'package:l0learn/widgets/sticker.dart';

import 'dart:io';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setupSqliteOpeners();
  test('foreground counting excludes time in settings and background', () {
    final now = DateTime(2026, 12, 27, 1);
    final clock = ActivityClock();
    const ms = Duration(milliseconds: 1);
    expect(clock.switchTo('film', Duration.zero, now), isNull);
    expect(clock.switchTo(null, ms * 1300, now)?.seconds, 1);
    expect(clock.switchTo('film', ms * 100000, now), isNull);
    expect(clock.switchTo('game', ms * 100750, now)?.seconds, 1);
    expect(clock.switchTo('lesson', ms * 110750, now)?.seconds, 10);
    expect(activityArea('/parent/gate'), isNull);
    expect(activityArea('/watch/sea'), 'film');
    expect(activityArea('/adventures/sea?movie=1'), 'game');
  });
  test('seven-day review prioritises the tapped word and fades after independent choices', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = ProgressRepository(db);
    await db.ensureSeeded();
    await repo.recordChoice('dog', false, false);
    await repo.recordChoice('dog', true, true);
    await repo.recordChoice('bear', false, false);
    expect(await repo.reviewWords(), ['dog', 'bear']);
    final q = questions(
      topics.first,
      first: 'cat',
      review: await repo.reviewWords(),
    );
    expect(q.map((e) => e.answer).take(3), ['cat', 'dog', 'bear']);
    await repo.recordChoice('dog', true, false);
    expect(await repo.reviewWords(), ['bear']);
    expect(await repo.reviewWords(date: shiftDayKey(todayKey(), 7)), isEmpty);
  });
  test(
    'all garden rewards speak, stay in bounds and place without overlap',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final log = ActivityLog(db);
      final repo = ProgressRepository(db);
      final keys = <String>[];
      for (final id in prizes.keys) {
        await log.complete('game', id);
        keys.add('play_$id');
        expect(File('assets/${together[id]!.$3}').existsSync(), isTrue);
      }
      for (final id in [...lessonStickers.keys, 'bear']) {
        await repo.completeLesson(
          lessonId: id,
          unitId: 'u',
          stars: 1,
          stickerId: id,
        );
        keys.add(id);
      }
      await Future.wait(keys.map((id) => repo.placeStickerInGarden(id)));
      for (final id in keys) {
        expect(
          File('assets/${stickerSound(id)}').existsSync(),
          isTrue,
          reason: id,
        );
      }
      final items = repo.decodeGardenItems(
        await db.select(db.rewards).getSingle(),
      );
      expect(items, hasLength(keys.length));
      expect(items.map((i) => (i.x, i.y)).toSet(), hasLength(keys.length));
      expect(
        items.every((i) => i.x >= 0 && i.x <= 1 && i.y >= 0 && i.y <= 1),
        isTrue,
      );
    },
  );
  testWidgets(
    'screen time redirects to rest, keeps parent settings available and restores navigation',
    (t) async {
      VoicePromptPlayer.skipPlaybackForTests = true;
      addTearDown(() => VoicePromptPlayer.skipPlaybackForTests = false);
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final c = ProviderContainer(
        overrides: [databaseProvider.overrideWithValue(db)],
      );
      final repo = c.read(progressRepositoryProvider);
      await t.runAsync(() async {
        await db.ensureSeeded();
        await c.read(curriculumProvider.future);
        await repo.updatePreferences(dailyLimit: 5);
        await c.read(activityLogProvider).complete('word', 'dog');
      });
      await t.pumpWidget(
        UncontrolledProviderScope(container: c, child: const XiaoyaApp()),
      );
      Future<void> advance() async {
        for (int i = 0; i < 10; i++) {
          await t.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 20)),
          );
          await t.pump(const Duration(milliseconds: 105));
        }
      }

      await advance();
      await t.tap(find.byIcon(Icons.auto_awesome_rounded).last);
      await advance();
      await t.tap(find.byKey(const ValueKey('scene-train')));
      await advance();
      await t.runAsync(() => Usage(db).add(todayKey(), 'film', 301));
      c.invalidate(todayPlanProvider);
      await advance();
      await advance();
      expect(find.byIcon(Icons.bedtime_rounded), findsOneWidget);
      expect(find.byIcon(Icons.menu_book_rounded), findsNothing);
      await t.tap(find.byIcon(Icons.settings_rounded));
      await advance();
      final challenge = t.widget<Text>(find.textContaining('请计算')).data!;
      final numbers = RegExp(r'\d+')
          .allMatches(challenge)
          .map((s) => int.parse(s[0]!));
      await t.enterText(
        find.byType(TextField),
        numbers.reduce((a, b) => a + b).toString(),
      );
      await t.tap(find.text('进入'));
      await advance();
      expect(find.byType(DayReport), findsOneWidget);
      final words = find.text('听过哪些词');
      await t.ensureVisible(words);
      await advance();
      await t.tap(words);
      await advance();
      expect(find.text('dog'), findsOneWidget);
      await t.runAsync(
        () => repo.updatePreferences(
          dailyLimit: 15,
          video: false,
          microphone: false,
        ),
      );
      c.invalidate(todayPlanProvider);
      await advance();
      await t.tap(find.byIcon(Icons.arrow_back));
      await advance();
      expect(find.byIcon(Icons.menu_book_rounded), findsOneWidget);
      expect(find.byIcon(Icons.smart_display_rounded), findsNothing);
      await t.pumpWidget(const SizedBox());
      c.dispose();
      await t.pump(const Duration(seconds: 1));
    },
  );
}
