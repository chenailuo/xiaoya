import 'dart:io';

import 'package:l0learn/core/picture_book.dart';
import 'package:l0learn/features/play/quiz.dart';

import 'package:flutter/services.dart';

import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l0learn/core/audio/voice_prompt_player.dart';
import 'package:l0learn/data/curriculum_loader.dart';
import 'package:l0learn/data/models/course_pack.dart';
import 'package:l0learn/data/providers.dart';
import 'package:l0learn/data/repositories/plan_engine.dart';
import 'package:l0learn/features/home/today_home_page.dart';
import 'package:l0learn/features/lesson/bear_lesson.dart';
import 'package:l0learn/features/lesson/listening_game.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => VoicePromptPlayer.skipPlaybackForTests = true);
  tearDown(() => VoicePromptPlayer.skipPlaybackForTests = false);
  test(
    'every topic supports five rounds and every picture and example has audio',
    () async {
      expect(topics.length, 22);
      expect(examples.length, 26);
      for (final topic in topics) {
        for (final word in topic.words.keys) {
          final rounds = questions(topic, first: word, rng: Random(9));
          expect(rounds.first.answer, word);
          expect(rounds.map((q) => q.answer).toSet().length, 5);
          for (final q in rounds) {
            expect(q.options.toSet().length, 3);
            expect(q.options, contains(q.answer));
          }
          for (final name in [
            word,
            if (examples.containsKey(word)) examples[word]!,
          ]) {
            expect(
              (await rootBundle.load('assets/${bookAudio(name)}'))
                  .lengthInBytes,
              greaterThan(4000),
              reason: name,
            );
          }
          if (topic.letters) expect(pictures[examples[word]], isNotNull);
        }
      }
      final bundle = await CurriculumLoader().load();
      final letters = bundle.pack
          .findLesson('u_a1_l1')!
          .steps
          .whereType<WordStep>()
          .first
          .displayItems;
      expect(letters.first.en, 'A');
      expect(letters.first.audio, 'audio/words/letter_a.mp3');
    },
  );
  test(
    'each curriculum game has meaningful choices and all targets are reachable',
    () async {
      final bundle = await CurriculumLoader().load();
      for (final entry in bundle.order.sequence) {
        final step = bundle.pack
            .findLesson(entry.lessonId)!
            .steps
            .whereType<GameStep>()
            .single;
        final deck = GameDeck(step, random: Random(2));
        final ids = deck.cards.map((c) => c.id).toSet();
        expect(ids.length, greaterThan(1), reason: entry.lessonId);
        for (final card in deck.cards) {
          expect(card.audio, isNotNull);
          expect(card.image, isNotNull);
        }
        if (deck.flip) {
          for (final id in ids) {
            expect(deck.cards.where((e) => e.id == id).length, 2);
          }
        } else {
          expect(deck.targets, isNotEmpty);
          for (final target in deck.targets) {
            expect(ids, contains(target.id));
          }
          expect(
            List.generate(
              20,
              (i) => GameDeck(step, random: Random(i)),
            ).any((d) => d.cards.first.id != d.targets.first.id),
            isTrue,
          );
        }
      }
    },
  );
  testWidgets('flip cards require every pair and a mismatch turns back over', (
    tester,
  ) async {
    final bundle = await tester.runAsync(() => CurriculumLoader().load());
    final game = bundle!.pack
        .findLesson('u_body_l2')!
        .steps
        .whereType<GameStep>()
        .single;
    int wins = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: GameStageView(step: game, onDone: () => wins++),
        ),
      ),
    );
    Future<void> tap(int i) async {
      await tester.tap(find.byKey(ValueKey('tile-$i')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));
      await tester.pump(const Duration(milliseconds: 300));
    }

    expect(find.byIcon(Icons.pets_rounded), findsNWidgets(4));
    for (var j = 1; j < 4; j++) {
      await tap(0);
      await tap(j);
      if (find.byIcon(Icons.check_circle).evaluate().isEmpty) {
        expect(find.byIcon(Icons.pets_rounded), findsNWidgets(4));
        continue;
      }
      expect(wins, 0);
      for (var k = 1; k < 4; k++) {
        if (k != j) await tap(k);
      }
      break;
    }
    expect(wins, 1);
  });
  testWidgets(
    'home and bear lesson allow retry, both eyes and independent answers',
    (tester) async {
      if (const bool.fromEnvironment('STORY_SHOTS')) {
        await tester.runAsync(() async {
          final icons = FontLoader('MaterialIcons')
            ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
          await icons.load();
          final file = File(
            '/System/Library/Fonts/Supplemental/Arial Rounded Bold.ttf',
          );
          if (file.existsSync()) {
            final font = FontLoader('Nunito')
              ..addFont(
                Future.value(ByteData.sublistView(file.readAsBytesSync())),
              );
            await font.load();
          }
        });
      }
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1024, 768);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final key = GlobalKey();
      Future<void> show(Widget child) async {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              todayPlanProvider.overrideWith(
                (ref) async => TodayPlan(
                  paceTier: 'normal',
                  dailyMinuteLimit: 15,
                  targetLessons: 2,
                  lessonsDoneToday: 0,
                  minutesSpent: 0,
                  softCapHit: false,
                  softCapMinutes: 120,
                  todayComplete: false,
                  nextLessonId: 'u_body_l1',
                  nextUnitId: 'u_body',
                  childTextLabels: false,
                  externalVideoEnabled: false,
                  localVideoEnabled: false,
                ),
              ),
              playedScenesProvider.overrideWith((ref) async => <String>{}),
              finishedStories.overrideWith((ref) async => <String>{}),
              rewardsProvider.overrideWith((ref) => const Stream.empty()),
            ],
            child: MaterialApp(
              home: Scaffold(
                body: RepaintBoundary(key: key, child: child),
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.runAsync(() async {
          await precacheImage(
            const AssetImage('assets/images/scenes/meadow.png'),
            key.currentContext!,
          );
        });
        await tester.pump(const Duration(milliseconds: 900));
      }

      Future<void> capture(String name) async {
        if (!const bool.fromEnvironment('STORY_SHOTS')) return;
        await tester.runAsync(() async {
          final image =
              await (key.currentContext!.findRenderObject()
                      as RenderRepaintBoundary)
                  .toImage();
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          await File('../design/shots/v2-$name.png')
              .writeAsBytes(bytes!.buffer.asUint8List());
          image.dispose();
        });
      }

      await show(const TodayHomePage());
      await capture('home');
      var count = 0;
      await show(BearLesson(onDone: () => count++, onExit: () {}));
      await capture('bear');
      Future<void> tap(double x) async {
        await tester.tap(find.byKey(ValueKey('spot-$x')));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 600));
      }

      await tap(.5);
      expect(find.byIcon(Icons.touch_app_rounded), findsNWidgets(2));
      await tap(.6925);
      await tap(.5);
      expect(find.byIcon(Icons.touch_app_rounded), findsNothing);
      await tester.pump(const Duration(seconds: 6));
      final eye = find.byIcon(Icons.touch_app_rounded).evaluate().length == 2;
      await tap(eye ? .3075 : .5);
      await tap(eye ? .5 : .3075);
      await tester.pump(const Duration(seconds: 3));
      expect(count, 1);
      tester.view.physicalSize = const Size(390, 844);
      await tester.pump();
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    },
  );
}
