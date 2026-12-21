import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import 'auto_shot.dart';

/// Simulator / CI walkthrough of the kid critical path.
///
/// Enable with `--dart-define=AUTO_WALK=true`. Captures labeled PNGs via
/// [AutoShot] (also works when `AUTO_SHOT` is unset — walk forces capture).
class AutoWalk {
  static const enabled = bool.fromEnvironment('AUTO_WALK');

  static Future<void> maybeRun({
    required GoRouter router,
    required GlobalKey repaintKey,
    required Future<void> Function({
      required String lessonId,
      required String unitId,
      required int stars,
      String? stickerId,
    }) completeLesson,
  }) async {
    if (!enabled) return;
    Future<void> pause([int ms = 1600]) =>
        Future<void>.delayed(Duration(milliseconds: ms));
    Future<void> shot(String label) async {
      debugPrint('AutoWalk shot $label');
      await AutoShot.capture(repaintKey, label: label);
    }

    await pause(2200);
    await shot('sim-today');
    await shot('ipad-new-themes-home');

    for (final unitId in ['u_food', 'u_clothes', 'u_transport']) {
      router.go('/today?unit=$unitId');
      await pause(1800);
      await shot('ipad-theme-$unitId');
    }

    // Intro → word → speak (跟读) at least; then game + reward.
    const lessonId = 'u_body_l1';
    const unitId = 'u_body';
    for (final step in [0, 1, 2]) {
      final label = switch (step) {
        0 => 'sim-lesson-intro',
        1 => 'sim-lesson-learn',
        _ => 'sim-lesson-speak',
      };
      router.go('/lesson/$lessonId?step=$step');
      await pause(1800);
      await shot(label);
    }

    router.go('/lesson/$lessonId?step=3');
    await pause(1600);
    await shot('sim-lesson-game');

    router.go('/lesson/$lessonId?step=4&claim=1');
    await pause(900);
    try {
      await completeLesson(
        lessonId: lessonId,
        unitId: unitId,
        stars: 3,
        stickerId: 'stk_body',
      );
    } catch (e) {
      debugPrint('AutoWalk claim: $e');
    }
    await pause(1600);
    await shot('sim-lesson-reward');

    router.go('/garden');
    await pause(1600);
    await shot('sim-garden');

    router.go('/play');
    await pause(1600);
    await shot('sim-play');

    router.go('/parent/gate');
    await pause(1600);
    await shot('sim-parent-gate');

    router.go('/parent/plan');
    await pause(1600);
    await shot('sim-parent-plan');

    router.go('/parent/reminders');
    await pause(1600);
    await shot('sim-parent-reminders');

    debugPrint('AutoWalk done');
  }
}
