// First session on a native device. Never tap the microphone or use stored profiles.
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:l0learn/app.dart';
import 'package:l0learn/core/sqlite_setup.dart';
import 'package:l0learn/data/db/database.dart';
import 'package:l0learn/data/providers.dart';
import 'package:l0learn/features/lesson/lesson_stage_views.dart';
import 'package:l0learn/features/lesson/listening_game.dart';
import 'package:l0learn/features/play/play_page.dart';
import 'package:l0learn/features/lesson/bear_lesson.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  setupSqliteOpeners();
  testWidgets('from chick through two lessons, review and guided listening', (
    t,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    final container = ProviderContainer(
      overrides: [databaseProvider.overrideWithValue(db)],
    );
    await db.ensureSeeded();
    await container
        .read(progressRepositoryProvider)
        .updatePreferences(microphone: true);
    await t.pumpWidget(
      UncontrolledProviderScope(container: container, child: const XiaoyaApp()),
    );
    Future<void> waitFor(
      Finder widget,
      String label, {
      int seconds = 18,
    }) async {
      final timer = Stopwatch()..start();
      while (widget.evaluate().isEmpty) {
        if (timer.elapsed.inSeconds > seconds) fail('Timeout at $label');
        await t.pump(const Duration(milliseconds: 120));
      }
    }

    Future<void> settle() => t.pump(const Duration(milliseconds: 790));
    Future<void> tap(Finder widget, String label) async {
      await waitFor(widget, label);
      await t.ensureVisible(widget.first);
      await t.pump(const Duration(milliseconds: 300));
      await t.tap(widget.first);
      await settle();
    }

    Future<void> family() async {
      await tap(find.byIcon(Icons.settings_rounded), 'settings');
      final prompt = t.widget<Text>(find.textContaining('请计算')).data!;
      final sum = RegExp(r'\d+')
          .allMatches(prompt)
          .fold(0, (n, m) => n + int.parse(m[0]!));
      await t.enterText(find.byType(TextField), '$sum');
      await tap(find.text('进入'), 'gate');
      await waitFor(find.textContaining('课程目录'), 'family report');
    }

    await waitFor(find.byKey(const ValueKey('home-movie')), 'movie shortcut');
    await tap(find.byKey(const ValueKey('home-plan')), 'today');
    final hand = find.byIcon(Icons.touch_app_rounded);
    for (int n = 0; n < 4; n++) {
      await tap(hand, 'bear round $n');
    }
    await waitFor(find.byType(WordStageView), 'reward to second lesson');
    debugPrint('LESSON passed bear and entered next');
    await waitFor(find.byType(ReadStageView), 'listen and repeat', seconds: 40);
    await waitFor(find.byType(GameStageView), 'hands-free skip', seconds: 65);
    debugPrint('LESSON passed hands-free skip');
    for (int i = 0; i < 4; i++) {
      await tap(hand, 'flip $i');
    }
    await waitFor(find.byType(PlayPage), 'earned reward');
    await settle();
    final repo = container.read(progressRepositoryProvider);
    expect(await repo.completedLessonIds(), {'u_body_l1', 'u_body_l2'});
    debugPrint('LESSON passed flip pairs, two credits');
    await tap(find.byIcon(Icons.home_rounded), 'home');
    await family();
    await tap(find.textContaining('课程目录'), 'course list');
    await tap(find.byKey(const ValueKey('unit-u_body')), 'body');
    await tap(find.byKey(const ValueKey('open-u_body_l1')), 'replay');
    expect(find.byType(BearLesson), findsOneWidget);
    await tap(find.byIcon(Icons.close_rounded), 'exit replay');
    await family();
    await tap(find.text('怎么玩'), 'guide');
    await tap(find.textContaining('先找小狗'), 'guided quiz');
    expect(find.byKey(const ValueKey('answer-dog')), findsOneWidget);
    for (int i = 0; i < 5; i++) {
      await tap(hand, 'quiz $i');
    }
    await waitFor(find.byIcon(Icons.replay_rounded), 'five done');
    await tap(find.byIcon(Icons.check_rounded), 'finish');
    await waitFor(find.byType(PlayPage), 'back to book');
    expect(
      await container.read(activityLogProvider).seen('quiz'),
      hasLength(1),
    );
    expect(await container.read(activityLogProvider).seen('record'), isEmpty);
    debugPrint('LESSON passed course directory, parent guide, quiz');
    await t.pumpWidget(const SizedBox());
    await settle();
    container.dispose();
    await db.close();
  }, timeout: const Timeout(Duration(minutes: 6)));
}
