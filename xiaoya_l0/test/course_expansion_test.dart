import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l0learn/core/audio/voice_prompt_player.dart';
import 'package:l0learn/core/picture_book.dart';
import 'package:l0learn/data/curriculum_loader.dart';
import 'package:l0learn/data/models/course_pack.dart';
import 'package:l0learn/features/lesson/listening_game.dart';
import 'package:l0learn/features/lesson/lesson_stage_views.dart';
import 'package:l0learn/widgets/picture.dart';
import 'package:l0learn/widgets/sticker.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'all 100 lessons have usable audio, pictures, targets and distinct IDs',
    () async {
      final bundle = await CurriculumLoader().load();
      final all = bundle.pack.units.expand((u) => u.lessons).toList();
      expect(all, hasLength(100));
      expect(all.map((e) => e.lessonId).toSet(), hasLength(all.length));
      expect(
        bundle.order.sequence.map((e) => e.lessonId),
        all.map((e) => e.lessonId),
      );
      final letters = <String>[];
      void audio(String? path) {
        expect(
          VoicePromptPlayer.resolveCandidates(path)
              .any((p) => File(p).existsSync() && File(p).lengthSync() > 1200),
          isTrue,
          reason: path,
        );
      }

      for (final l in all) {
        final [intro, word, read, game, reward] = l.steps;
        audio((intro as IntroStep).audio);
        final words = (word as WordStep).displayItems;
        expect(words, isNotEmpty, reason: l.lessonId);
        for (final w in words) {
          audio(w.audio);
          expect(w.image, isNotNull);
          if (w.image!.startsWith('picture:')) {
            expect(
              pictures.containsKey(w.en) || examples.containsKey(w.en),
              isTrue,
              reason: w.en,
            );
          }
          if (w.example != null) {
            letters.add(w.en);
            audio(w.example!.audio);
            expect(pictures, contains(w.example!.en));
          }
        }
        for (final t in (read as ReadAloudStep).targets) {
          audio(t.audio);
        }
        for (final c in GameDeck(game as GameStep).cards) {
          audio(c.audio);
        }
        final r = reward as RewardStep;
        audio(r.encourageAudio);
        if (r.sticker != null && r.sticker != 'bear') {
          expect(lessonStickers, contains(r.sticker));
        }
      }
      expect(letters.join(), 'ABCDEFGHIJKLMNOPQRSTUVWXYZ');
    },
  );
  testWidgets(
    'alphabet uses the actual example in this lesson and can be replayed',
    (t) async {
      final unit = await t.runAsync(() => CurriculumLoader().load());
      final step = unit!.pack.findLesson('u_a1_l2')!.steps[1] as WordStep;
      final heard = <String?>[];
      int advanced = 0;
      await t.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: WordStageView(
              step: step,
              index: 1,
              playsPerWord: 1,
              onSpeak: (w) async => heard.add(w),
              onNextWord: () => advanced++,
            ),
          ),
        ),
      );
      await t.pump();
      expect(t.widget<Picture>(find.byType(Picture)).exampleWord, 'egg');
      await t.tap(find.byType(Picture));
      await t.pump();
      await t.pump(const Duration(milliseconds: 300));
      await t.pump(const Duration(milliseconds: 500));
      expect(heard.last, step.displayItems[1].example!.audio);
      expect(advanced, 1);
    },
  );
  testWidgets('drag the spoken picture to the chick to complete a lesson', (
    t,
  ) async {
    VoicePromptPlayer.skipPlaybackForTests = true;
    addTearDown(() => VoicePromptPlayer.skipPlaybackForTests = false);
    final unit = await t.runAsync(() => CurriculumLoader().load());
    final step = unit!.pack.findLesson('sports_l4')!.steps[3] as GameStep;
    bool done = false;
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: GameStageView(step: step, onDone: () => done = true),
        ),
      ),
    );
    await t.pump();
    for (int i = 0; i < 3; i++) {
      await t.pump(const Duration(seconds: 7));
      final target = find.byKey(const ValueKey('delivery-target'));
      final example = find.descendant(
        of: target,
        matching: find.byType(Picture),
      );
      final word = t.widget<Picture>(example).word;
      final pick = find
          .byWidgetPredicate((w) => w is Picture && w.word == word)
          .last;
      await t.drag(pick, t.getCenter(target) - t.getCenter(pick));
      await t.pump();
      await t.pump(const Duration(milliseconds: 940));
      await t.pump();
    }
    expect(done, isTrue);
    await t.pumpWidget(const SizedBox());
  });
  testWidgets(
    'children can repeat a sentence without granting mic permission',
    (t) async {
      VoicePromptPlayer.skipPlaybackForTests = true;
      addTearDown(() => VoicePromptPlayer.skipPlaybackForTests = false);
      final unit = await t.runAsync(() => CurriculumLoader().load());
      final step = unit!.pack.findLesson('u_a2_l1')!.steps[2] as ReadAloudStep;
      int advanced = 0;
      await t.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ReadStageView(
              step: step,
              index: 0,
              onSpeak: (w) async {},
              onAdvance: () => advanced++,
            ),
          ),
        ),
      );
      await t.pump();
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await t.pump(const Duration(seconds: 6));
      expect(advanced, 0);
      await t.tap(find.byIcon(Icons.volume_up_rounded));
      await t.pump();
      await t.pump(const Duration(seconds: 5));
      expect(advanced, 0);
      await t.pump(const Duration(seconds: 4));
      expect(advanced, 1);
      await t.pumpWidget(const SizedBox());
    },
  );
}
