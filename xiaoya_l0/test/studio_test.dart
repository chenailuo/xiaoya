import 'dart:io';
import 'dart:math';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:l0learn/core/audio/voice_prompt_player.dart';
import 'package:l0learn/core/picture_book.dart';
import 'package:l0learn/core/sqlite_setup.dart';
import 'package:l0learn/data/db/database.dart';
import 'package:l0learn/data/models/film.dart';
import 'package:l0learn/data/providers.dart';
import 'package:l0learn/data/repositories/activity_log.dart';
import 'package:l0learn/features/adventures/adventures.dart';
import 'package:l0learn/features/adventures/studio.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setupSqliteOpeners();
  test(
    'every film has media, ordered captions and a matching practice round',
    () async {
      final films = await Film.load();
      expect(films.map((e) => e.id).toSet(), hasLength(films.length));
      expect(films.length, greaterThanOrEqualTo(16));
      expect(films.map((f) => f.game).toSet(), hasLength(films.length));
      expect(films.expand((f) => f.practice), hasLength(3 * films.length));
      expect(activityNames.keys, unorderedEquals(prizes.keys));
      for (final f in films) {
        expect(File(f.video).lengthSync(), greaterThan(500000));
        expect(File(f.poster).lengthSync(), greaterThan(10000));
        expect(activityNames, contains(f.game));
        expect(f.captionAt(Duration.zero), isNull);
        var last = Duration.zero;
        for (final cue in f.cues) {
          expect(cue.at, greaterThan(last));
          expect(cue.at, lessThan(f.length));
          expect(f.captionAt(cue.at), cue.text);
          last = cue.at;
        }
        if (firstSet.containsKey(f.game)) {
          expect(firstSet[f.game], unorderedEquals(f.words));
          final turns = makeTurns(f.game);
          for (final t in turns) {
            expect(t.choices, unorderedEquals(f.words));
          }
        }
      }
    },
  );
  test(
    'every question has three distinct choices and a playable offline prompt',
    () async {
      final paths = <String>{};
      final rng = Random(1024);
      for (final scene in firstSet.keys) {
        paths.add(studioLine(scene));
        for (int i = 0; i < 120; i++) {
          final turns = makeTurns(scene, familiar: i.isOdd, rng: rng);
          expect(turns.map((e) => e.target).toSet(), hasLength(turns.length));
          for (final turn in turns) {
            expect(turn.choices.toSet(), hasLength(3));
            expect(turn.choices, contains(turn.target));
            final word = turn.target;
            paths.add(
              studioLine(
                scene == 'where'
                    ? word
                    : '${scene}_${word.replaceAll(" ", "_")}',
              ),
            );
            paths.add(switch (scene) {
              'where' => studioLine('word_$word'),
              'grow' when word == 'seed' => studioLine('seed'),
              'shapes' || 'count' => studioLine(word),
              _ => bookAudio(word),
            });
            if (['train', 'tidy', 'dress'].contains(scene)) {
              for (final w in turn.choices) {
                expect(
                  paintedPieces.contains(w) || pictures.containsKey(w),
                  isTrue,
                  reason: w,
                );
              }
            }
          }
        }
      }
      for (final p in paths) {
        expect(
          (await rootBundle.load('assets/$p')).lengthInBytes,
          greaterThan(1000),
          reason: p,
        );
      }
      for (final art in paintedPieces) {
        expect(
          File('assets/images/pieces/$art.png').existsSync(),
          isTrue,
          reason: art,
        );
      }
    },
  );

  test('game rewards are unique even with simultaneous finishes', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final log = ActivityLog(db);
    await Future.wait([
      log.complete('game', 'train'),
      log.complete('game', 'train'),
      log.complete('film', 'train'),
    ]);
    expect(await log.today('game'), {'train': 2});
    expect(await log.seen('film'), {'train'});
    expect((await db.select(db.rewards).getSingle()).starsTotal, 1);
  });

  for (final scene in firstSet.keys) {
    testWidgets('complete $scene via wrong answer, hint, drag or tap', (
      t,
    ) async {
      VoicePromptPlayer.skipPlaybackForTests = true;
      addTearDown(() => VoicePromptPlayer.skipPlaybackForTests = false);
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final c = ProviderContainer(
        overrides: [databaseProvider.overrideWithValue(db)],
      );
      addTearDown(c.dispose);
      await t.runAsync(db.ensureSeeded);
      bool done = false;
      await t.pumpWidget(
        UncontrolledProviderScope(
          container: c,
          child: MaterialApp(
            home: Scaffold(
              body: Studio(
                scene: scene,
                exit: () {},
                finish: () => done = true,
              ),
            ),
          ),
        ),
      );
      await t.pump();
      for (int i = 0; i < 3; i++) {
        await t.pump(const Duration(seconds: 6));
        final hint = find.byKey(const ValueKey('help-hand'));
        expect(hint, findsOneWidget);
        final prefix = scene == 'where' ? 'zone-' : 'choice-';
        final ancestor = find.ancestor(
          of: hint,
          matching: find.byWidgetPredicate(
            (w) =>
                w.key is ValueKey<String> &&
                (w.key as ValueKey<String>).value.startsWith(prefix),
          ),
        );
        expect(ancestor, findsOneWidget);
        final key = t.widget(ancestor).key as ValueKey<String>;
        final right = find.byKey(key);
        if (i == 0) {
          final other = find
              .byWidgetPredicate(
                (w) =>
                    w.key is ValueKey<String> &&
                    (w.key as ValueKey<String>).value.startsWith(prefix) &&
                    w.key != key,
              )
              .first;
          await t.tap(other);
          await t.pump();
          await t.pump(const Duration(milliseconds: 650));
          await t.pump();
          expect(t.widget<SceneHeader>(find.byType(SceneHeader)).done, 0);
          expect(hint, findsOneWidget);
        }
        if (scene == 'where' && i != 1) {
          final ball = find.byKey(const ValueKey('choice-ball'));
          await t.drag(ball, t.getCenter(right) - t.getCenter(ball));
        } else if (([
                  'train',
                  'shapes',
                  'dress',
                  'tidy',
                  'lunch',
                ].contains(scene) ||
                scene == 'grow' && i == 0) &&
            i != 1) {
          final target = find.byKey(const ValueKey('drop-zone'));
          await t.drag(right, t.getCenter(target) - t.getCenter(right));
        } else {
          await t.tap(right);
        }
        await t.pump();
        await t.pump(const Duration(milliseconds: 420));
        await t.pump(const Duration(milliseconds: 750));
        await t.pump();
        expect(t.widget<SceneHeader>(find.byType(SceneHeader)).done, i + 1);
      }
      if (scene == 'train') {
        await t.pump(const Duration(milliseconds: 1750));
        await t.pump();
      }
      expect(done, isTrue);
      await t.pumpWidget(const SizedBox());
      await t.runAsync(() async {
        final report = await c
            .read(progressRepositoryProvider)
            .listeningToday();
        expect(report['retry'], hasLength(1));
        expect(report['helped'], hasLength(3));
      });
    });
  }
}
