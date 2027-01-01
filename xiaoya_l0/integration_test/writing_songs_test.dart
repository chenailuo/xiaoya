import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:l0learn/app.dart';
import 'package:l0learn/core/sqlite_setup.dart';
import 'package:l0learn/data/db/database.dart';
import 'package:l0learn/data/providers.dart';
import 'package:l0learn/features/write/letters.dart';
import 'package:l0learn/features/videos/songs.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  setupSqliteOpeners();
  testWidgets(
    'from default home to tracing, a word, captioned chants and film',
    (t) async {
      final db = AppDatabase(NativeDatabase.memory());
      final c = ProviderContainer(
        overrides: [databaseProvider.overrideWithValue(db)],
      );
      await db.ensureSeeded();
      await t.pumpWidget(
        UncontrolledProviderScope(container: c, child: const XiaoyaApp()),
      );
      Future<void> wait(Finder f) async {
        final clock = Stopwatch()..start();
        while (f.evaluate().isEmpty) {
          if (clock.elapsed.inSeconds > 10) fail('missing $f');
          await t.pump(const Duration(milliseconds: 150));
        }
      }

      Future<void> hit(Finder f) async {
        await wait(f);
        await t.tap(f.first);
        await t.pump(const Duration(milliseconds: 660));
      }

      Finder key(String id) => find.byKey(ValueKey(id));
      Finder icon(IconData id) => find.byIcon(id);
      await wait(icon(Icons.edit_rounded));
      await t.pump(const Duration(seconds: 1));
      await hit(icon(Icons.menu_book_rounded));
      expect(find.text('dog'), findsOneWidget);
      await hit(icon(Icons.edit_rounded));
      await hit(key('write-A'));
      final board = key('trace-board');
      Future<void> trace(String glyph) async {
        for (final path in strokes(glyph)) {
          await t.pump(const Duration(milliseconds: 2200));
          final s = t.getSize(board).width / 100;
          Offset at(double length) =>
              t.getTopLeft(board) +
              path.getTangentForOffset(length)!.position * s;
          var touch = await t.startGesture(at(0));
          for (double d = 2; d < path.length; d += 2) {
            await touch.moveTo(at(d));
            await t.pump(const Duration(milliseconds: 16));
            if (d == 22) {
              await touch.up();
              touch = await t.startGesture(at(d));
            }
          }
          await touch.moveTo(at(path.length));
          await touch.up();
          await t.pump(const Duration(milliseconds: 1600));
        }
      }

      await hit(icon(Icons.visibility_rounded));
      await trace('A');
      await t.pump(const Duration(seconds: 3));
      expect(find.text('B'), findsOneWidget);
      debugPrint('TRACE A passed');
      await hit(icon(Icons.grid_view_rounded));
      await hit(find.text('🐱 cat'));
      await hit(key('write-cat'));
      for (final glyph in 'cat'.split('')) {
        await trace(glyph);
      }
      await t.pump(const Duration(seconds: 4));
      final log = c.read(activityLogProvider);
      expect(await log.seen('write'), containsAll(['cat', 'A']));
      debugPrint('TRACE cat passed');
      await hit(icon(Icons.grid_view_rounded));
      await hit(icon(Icons.close_rounded));
      await hit(icon(Icons.music_note_rounded));
      for (final song in songs) {
        await hit(key('song-${song.$1}'));
        await wait(icon(Icons.pause_rounded));
        await t.pump(const Duration(milliseconds: 1450));
        await hit(icon(Icons.pause_rounded));
        expect(icon(Icons.play_arrow_rounded), findsOneWidget);
        await hit(icon(Icons.replay_rounded));
        final clock = Stopwatch()..start();
        while (!(await log.seen('song')).contains(song.$1)) {
          if (clock.elapsed.inSeconds > 30) fail('did not finish ${song.$1}');
          await t.pump(const Duration(milliseconds: 250));
        }
        debugPrint('SONG ${song.$1} passed');
        await hit(icon(Icons.close_rounded));
      }
      await hit(icon(Icons.close_rounded));
      await hit(icon(Icons.smart_display_rounded));
      await hit(key('film-tidy'));
      await wait(icon(Icons.closed_caption_rounded));
      await hit(icon(Icons.closed_caption_rounded));
      expect(icon(Icons.closed_caption_off_rounded), findsOneWidget);
      await hit(icon(Icons.close_rounded));
      await hit(key('talk-tidy'));
      await wait(icon(Icons.closed_caption_rounded));
      await hit(icon(Icons.close_rounded));
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 1));
      c.dispose();
      await db.close();
    },
    timeout: const Timeout(Duration(minutes: 5)),
  );
}
