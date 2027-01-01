import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:l0learn/app.dart';
import 'package:l0learn/core/sqlite_setup.dart';
import 'package:l0learn/data/db/database.dart';
import 'package:l0learn/data/providers.dart';
import 'package:l0learn/features/mia/classroom.dart';
import 'package:l0learn/features/mia/prompts.dart';
import 'package:l0learn/widgets/story.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  setupSqliteOpeners();
  testWidgets('Mia full class with a retry, a drag and a movement break', (
    t,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    final c = ProviderContainer(
      overrides: [databaseProvider.overrideWithValue(db)],
    );
    await db.ensureSeeded();
    await t.pumpWidget(
      UncontrolledProviderScope(container: c, child: const XiaoyaApp()),
    );
    Future<void> wait(Finder f, {int seconds = 18}) async {
      final start = Stopwatch()..start();
      while (f.evaluate().isEmpty) {
        if (start.elapsed.inSeconds > seconds) fail('Not found $f');
        await t.pump(const Duration(milliseconds: 120));
      }
    }

    Finder key(String k) => find.byKey(ValueKey(k));
    Future<void> tap(Finder f) async {
      await wait(f);
      await t.pump(const Duration(milliseconds: 550));
      await t.tap(f);
      await t.pump(const Duration(milliseconds: 450));
    }

    await tap(find.byType(Friend));
    await wait(find.text(prompts['pet']!));
    for (final item in stories['pet']!) {
      await wait(find.text(prompts['${item.word}Look']!));
      await tap(key('pick-${item.word}'));
      await wait(find.text(prompts['${item.word}Say']!));
      await tap(key('continue'));
    }
    Future<String> target(String suffix) async {
      final words = stories['pet']!.map((i) => i.word);
      final labels = {for (final word in words) prompts['$word$suffix']!: word};
      await wait(
        find.byWidgetPredicate((w) => w is Text && labels.containsKey(w.data)),
        seconds: 42,
      );
      return words.firstWhere(
        (word) => find.text(prompts['$word$suffix']!).evaluate().isNotEmpty,
      );
    }

    for (int i = 0; i < 3; i++) {
      final word = await target('Give');
      final pick = key('pick-$word');
      if (i == 0) {
        await t.drag(pick, t.getCenter(key('recipient')) - t.getCenter(pick));
      } else {
        await tap(pick);
      }
      await wait(find.text(prompts['nice']!));
    }
    await wait(find.text('I can wave!'));
    String? missed;
    for (int i = 0; i < 4; i++) {
      final word = await target('Find');
      if (i == 0) {
        missed = word;
        await tap(key(word == 'dog' ? 'pick-cat' : 'pick-dog'));
        await wait(find.text(prompts['again']!));
        await t.pump(const Duration(seconds: 4));
      }
      if (i == 3) expect(word, missed);
      await tap(key('pick-$word'));
      await wait(find.text(prompts['yes']!));
    }
    await wait(find.text(prompts['call']!));
    for (int i = 0; i < 4; i++) {
      await tap(key('continue'));
    }
    await wait(find.text(prompts['bye']!));
    await wait(key('home-plan'));
    expect(await c.read(activityLogProvider).today('mia'), {'pet': 1});
    expect(await c.read(progressRepositoryProvider).starsTotal(), 1);
    await t.pumpWidget(const SizedBox());
    c.dispose();
    await db.close();
  }, timeout: const Timeout(Duration(minutes: 5)));
}
