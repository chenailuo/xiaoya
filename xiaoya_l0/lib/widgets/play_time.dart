import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/date_keys.dart';
import '../data/providers.dart';
import '../data/repositories/usage.dart';
import '../features/play/quiz.dart';

/// Foreground measurement is shared by all child pages, including routes
/// pushed above the tab bar. Only daily totals leave this widget.
class PlayTime extends ConsumerStatefulWidget {
  const PlayTime({super.key, required this.router, required this.child});
  final GoRouter router;
  final Widget child;
  @override
  ConsumerState<PlayTime> createState() => _PlayTimeState();
}

class _PlayTimeState extends ConsumerState<PlayTime>
    with WidgetsBindingObserver {
  final elapsed = Stopwatch()..start();
  final clock = ActivityClock();
  late final Usage store;
  late final Timer timer;
  bool resting = false, foreground = true;
  String day = todayKey();

  @override
  void initState() {
    super.initState();
    store = Usage(ref.read(databaseProvider));
    WidgetsBinding.instance.addObserver(this);
    foreground =
        WidgetsBinding.instance.lifecycleState == null ||
        WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;
    widget.router.routerDelegate.addListener(tick);
    timer = Timer.periodic(const Duration(seconds: 5), (_) => tick());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) tick();
    });
  }

  String get path {
    final d = widget.router.routerDelegate;
    return d.currentConfiguration.isEmpty ? '' : d.state.uri.path;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    foreground = state == AppLifecycleState.resumed;
    tick();
  }

  void tick() {
    if (!mounted) return;
    final now = DateTime.now();
    if (todayKey(now) != day) {
      day = todayKey(now);
      resting = false;
      ref.invalidate(todayPlanProvider);
      ref.invalidate(listeningTodayProvider);
    }
    final route = path;
    final area = activityArea(route);
    save(
      clock.switchTo(
        foreground && !resting ? area : null,
        elapsed.elapsed,
        now,
      ),
    );
    if (resting && foreground && area != null && route != '/today') {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted ||
            !resting ||
            path == '/today' ||
            activityArea(path) == null) {
          return;
        }
        ref.read(bookVoice).stop();
        widget.router.go('/today');
      });
      WidgetsBinding.instance.ensureVisualUpdate();
    }
  }

  Future<void> save(({String day, String area, int seconds})? item) async {
    if (item == null) return;
    try {
      await store.add(item.day, item.area, item.seconds);
      if (!mounted || resting) return;
      final plan = ref.read(todayPlanProvider).valueOrNull;
      if (plan == null) return;
      final times = await store.read();
      if (!mounted) return;
      final seconds = times.values.fold(0, (n, s) => n + s);
      if (seconds >= plan.softCapMinutes * 60 ||
          (!plan.todayComplete &&
              (times['lesson'] ?? 0) >= plan.dailyMinuteLimit * 60)) {
        ref.invalidate(todayPlanProvider);
      }
    } catch (e) {
      debugPrint('Playtime unavailable: $e');
    }
  }

  @override
  void dispose() {
    timer.cancel();
    widget.router.routerDelegate.removeListener(tick);
    WidgetsBinding.instance.removeObserver(this);
    final item = clock.switchTo(null, elapsed.elapsed, DateTime.now());
    if (item != null) save(item);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(todayPlanProvider, (_, next) {
      final plan = next.valueOrNull;
      if (plan != null && plan.softCapHit != resting) {
        resting = plan.softCapHit;
        if (resting) ref.read(bookVoice).stop();
        tick();
      }
    });
    return widget.child;
  }
}
