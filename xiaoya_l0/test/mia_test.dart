import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l0learn/app.dart';
import 'package:l0learn/core/audio/voice_prompt_player.dart';
import 'package:l0learn/core/sqlite_setup.dart';
import 'package:l0learn/data/db/database.dart';
import 'package:l0learn/data/providers.dart';
import 'package:l0learn/data/repositories/activity_log.dart';
import 'package:l0learn/features/mia/classroom.dart';
import 'package:l0learn/features/mia/prompts.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setupSqliteOpeners();
  test('each lesson has complete offline prompts and covers all words', () {
    expect(stories.keys, storyNames.keys);
    for (final id in stories.keys) {
      final beats = script(id);
      for (final act in [Act.reveal, Act.repeat, Act.give, Act.find]) {
        expect(
          beats.where((b) => b.act == act).map((b) => b.target),
          unorderedEquals([0, 1, 2]),
        );
      }
      for (final line in beats.expand((b) => b.lines)) {
        expect(prompts.containsKey(line), isTrue, reason: line);
      }
    }
    for (final line in prompts.keys) {
      expect(
        File('assets/audio/mia/$line.wav').lengthSync(),
        greaterThan(4000),
      );
    }
  });
  for (final id in stories.keys) {
    testWidgets(
      'open $id, discover pictures, give gifts, get a hint and finish',
      (t) async {
        VoicePromptPlayer.skipPlaybackForTests = true;
        addTearDown(() => VoicePromptPlayer.skipPlaybackForTests = false);
        final db = AppDatabase(NativeDatabase.memory());
        final c = ProviderContainer(
          overrides: [
            databaseProvider.overrideWithValue(db),
            movementBreakProvider.overrideWithValue((_) => const SizedBox()),
          ],
        );
        addTearDown(db.close);
        await t.runAsync(() async {
          await db.ensureSeeded();
          await c.read(curriculumProvider.future);
        });
        await t.pumpWidget(
          UncontrolledProviderScope(container: c, child: const XiaoyaApp()),
        );
        Future<void> settle() async {
          for (int i = 0; i < 8; i++) {
            await t.runAsync(
              () => Future<void>.delayed(const Duration(milliseconds: 16)),
            );
            await t.pump(const Duration(milliseconds: 110));
          }
        }

        Finder key(String k) => find.byKey(ValueKey(k));
        Future<void> tap(String k) async {
          await t.tap(key(k));
          await t.pump();
          await t.pump(const Duration(milliseconds: 950));
          await t.pump();
        }

        await settle();
        await tap('story-$id');
        await settle();
        await tap('continue');
        await tap('continue');
        for (final item in stories[id]!) {
          await tap('pick-${item.word}');
          await tap('continue');
        }
        String target(String suffix) => stories[id]!
            .firstWhere(
              (item) => find
                  .text(prompts['${item.word}$suffix']!)
                  .evaluate()
                  .isNotEmpty,
            )
            .word;
        for (int i = 0; i < 3; i++) {
          await tap('pick-${target('Give')}');
        }
        await tap('continue');
        await tap('continue');
        final helped = target('Find');
        await t.pump(const Duration(seconds: 6));
        expect(find.byIcon(Icons.touch_app_rounded), findsOneWidget);
        for (int i = 0; i < 4; i++) {
          final word = target('Find');
          if (i == 3) expect(word, helped);
          await tap('pick-$word');
        }
        for (int i = 0; i < 4; i++) {
          await tap('continue');
        }
        await settle();
        expect(find.text(prompts['bye']!), findsOneWidget);
        await t.pump(const Duration(seconds: 4));
        await settle();
        expect(key('home-plan'), findsOneWidget);
        expect(
          await t.runAsync(
            () => c.read(progressRepositoryProvider).starsTotal(),
          ),
          1,
        );
        await t.pumpWidget(const SizedBox());
        c.dispose();
        await t.pump(const Duration(seconds: 2));
      },
    );
  }
}
