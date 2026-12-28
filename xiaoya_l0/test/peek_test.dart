import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:l0learn/core/audio/voice_prompt_player.dart';
import 'package:l0learn/core/picture_book.dart';
import 'package:l0learn/core/sqlite_setup.dart';
import 'package:l0learn/data/db/database.dart';
import 'package:l0learn/data/providers.dart';
import 'package:l0learn/features/adventures/peek.dart';
import 'package:l0learn/features/play/quiz.dart';
import 'package:l0learn/widgets/picture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setupSqliteOpeners();
  testWidgets(
    'clouds reveal the selected picture, then two more, for every topic',
    (t) async {
      VoicePromptPlayer.skipPlaybackForTests = true;
      addTearDown(() => VoicePromptPlayer.skipPlaybackForTests = false);
      final db = AppDatabase(NativeDatabase.memory());
      final c = ProviderContainer(
        overrides: [databaseProvider.overrideWithValue(db)],
      );
      await t.runAsync(db.ensureSeeded);
      for (final name in ['peek', 'peek_again', 'slide', 'pop']) {
        expect(
          File('assets/audio/studio/$name.wav').lengthSync(),
          greaterThan(2000),
        );
      }
      expect(topics.fold<int>(0, (n, topic) => n + topic.words.length), 342);
      int finished = 0;
      for (final (i, topic) in topics.indexed) {
        final first = topic.words.keys.last;
        c.read(selectedTopic.notifier).state = i;
        c.read(lastWord.notifier).state = first;
        await t.pumpWidget(
          UncontrolledProviderScope(
            container: c,
            child: MaterialApp(
              home: Scaffold(
                body: PeekScene(
                  key: ValueKey(i),
                  exit: () {},
                  finish: () => finished++,
                ),
              ),
            ),
          ),
        );
        final window = find.byKey(const ValueKey('cloud-window'));
        final shown = <String>{};
        for (int n = 0; n < 3; n++) {
          await t.pump(const Duration(milliseconds: 900));
          expect(
            find.byIcon(Icons.touch_app_rounded),
            findsOneWidget,
            reason: topic.name,
          );
          final pic = t.widget<Picture>(find.byType(Picture));
          if (n == 0) expect(pic.word, first);
          expect(topic.words, contains(pic.word));
          if (topic.colors) expect(pic.symbol, isNull);
          shown.add(pic.word);
          if (n == 1) {
            for (int j = 0; j < 3; j++) {
              await t.tap(window);
              await t.pump();
            }
          } else {
            final d = t.getSize(window).width * .36;
            await t.dragFrom(
              t.getCenter(window) - Offset(d, 0),
              Offset(d * 2, 0),
            );
          }
          await t.pump();
          expect(
            find.byIcon(Icons.stars_rounded),
            findsOneWidget,
            reason: topic.name,
          );
          await t.pump(const Duration(milliseconds: 500));
          await t.pump(const Duration(milliseconds: 1700));
        }
        expect(shown, hasLength(3));
        expect(finished, i + 1);
      }
      await t.pumpWidget(const SizedBox());
      await t.runAsync(() async {
        await db.customSelect('SELECT COUNT(*) FROM activities').get();
        c.dispose();
        await db.close();
      });
    },
  );
}
