// Use the same visible hints as a child, without reaching into game state.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l0learn/features/adventures/echo.dart';
import 'package:l0learn/features/adventures/studio.dart';
import 'package:l0learn/widgets/story.dart';

Future<void> finishScene(
  WidgetTester t,
  String scene, {
  bool practice = false,
  Future<void> Function(String)? snap,
}) async {
  Future<void> settle() => t.pump(const Duration(milliseconds: 700));
  if (scene == 'peek') {
    final window = find.byKey(const ValueKey('cloud-window'));
    for (int n = 0; n < 3; n++) {
      final start = Stopwatch()..start();
      while (find.byIcon(Icons.touch_app_rounded).evaluate().isEmpty) {
        if (start.elapsed.inSeconds > 12) fail('Missing cloud hint $n');
        await t.pump(const Duration(milliseconds: 180));
      }
      final width = t.getSize(window).width;
      if (n == 1) {
        for (int i = 0; i < 3; i++) {
          await t.tap(window);
          await t.pump(const Duration(milliseconds: 350));
        }
      } else {
        final finger = await t.startGesture(
          t.getCenter(window) - Offset(width * .32, 0),
        );
        for (int j = 1; j <= 10; j++) {
          await finger.moveBy(Offset(width * .064, 0));
          await t.pump(const Duration(milliseconds: 60));
          if (n == 0 && j == 5) await snap?.call('peek-swipe');
        }
        await finger.up();
      }
      await settle();
    }
    return;
  }
  if (scene == 'echo') {
    for (final action in practice ? const ['jump', 'wave', 'dance'] : actions) {
      expect(t.widget<Friend>(find.byType(Friend)).react, action);
      await t.pump(const Duration(seconds: 3));
      await t.tap(find.byIcon(Icons.arrow_forward_rounded));
      await settle();
    }
  } else {
    final helper = firstSet.containsKey(scene)
        ? find.byKey(const ValueKey('help-hand'))
        : find.byIcon(Icons.touch_app_rounded);
    final rounds = practice
        ? 3
        : scene == 'bear'
        ? 4
        : scene == 'sea' || scene == 'feed'
        ? 5
        : 3;
    for (int i = 0; i < rounds; i++) {
      final timer = Stopwatch()..start();
      while (helper.evaluate().isEmpty) {
        if (timer.elapsed.inSeconds > 23) fail('Timed out at $scene round $i');
        await t.pump(const Duration(milliseconds: 150));
      }
      final source = find.ancestor(
        of: helper.first,
        matching: find.byWidgetPredicate(
          (w) =>
              w.key is ValueKey<String> &&
              RegExp('^(choice-|zone-|choose-|spot-)')
                  .hasMatch((w.key as ValueKey<String>).value),
        ),
      );
      expect(source, findsOneWidget, reason: scene);
      if (scene == 'where') {
        final ball = find.byKey(const ValueKey('choice-ball'));
        await t.drag(ball, t.getCenter(source) - t.getCenter(ball));
      } else if (scene == 'feed') {
        await t.drag(
          source,
          t.getCenter(find.byType(Friend)) - t.getCenter(source),
        );
      } else if (([
                'tidy',
                'train',
                'lunch',
                'dress',
                'shapes',
              ].contains(scene) ||
              scene == 'grow' && i < 2) &&
          i != 1) {
        final zone = find.byKey(const ValueKey('drop-zone'));
        await t.drag(source, t.getCenter(zone) - t.getCenter(source));
      } else {
        await t.tap(source);
      }
      await t.pump(const Duration(milliseconds: 250));
      if (i + 1 == rounds && firstSet.containsKey(scene)) {
        await t.pump(const Duration(milliseconds: 825));
        await snap?.call('$scene-end');
      }
      await settle();
    }
  }
}
