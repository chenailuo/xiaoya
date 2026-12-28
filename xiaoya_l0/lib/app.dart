import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/auto_shot.dart';
import 'core/auto_walk.dart';
import 'core/constants.dart';
import 'core/theme/app_theme.dart';
import 'data/providers.dart';
import 'router/app_router.dart';
import 'widgets/play_time.dart';

class XiaoyaApp extends ConsumerStatefulWidget {
  const XiaoyaApp({super.key});

  @override
  ConsumerState<XiaoyaApp> createState() => _XiaoyaAppState();
}

class _XiaoyaAppState extends ConsumerState<XiaoyaApp> {
  late final _router = createAppRouter();
  final _shotKey = GlobalKey();
  var _shotArmed = false;

  static const _shotW = int.fromEnvironment('SHOT_W', defaultValue: 0);
  static const _shotH = int.fromEnvironment('SHOT_H', defaultValue: 0);

  @override
  void initState() {
    super.initState();
    if (AutoShot.enabled || AutoWalk.enabled) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_shotArmed) return;
        _shotArmed = true;
        if (AutoWalk.enabled) {
          AutoWalk.maybeRun(
            router: _router,
            repaintKey: _shotKey,
            completeLesson:
                ({
                  required lessonId,
                  required unitId,
                  required stars,
                  stickerId,
                }) {
                  return ref
                      .read(progressRepositoryProvider)
                      .completeLesson(
                        lessonId: lessonId,
                        unitId: unitId,
                        stars: stars,
                        stickerId: stickerId,
                      );
                },
          );
        } else {
          AutoShot.maybeCapture(_shotKey);
        }
      });
    }
  }

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: AppConstants.appDisplayName,
      debugShowCheckedModeBanner: false,
      theme: buildKidTheme(),
      routerConfig: _router,
      builder: (context, child) {
        Widget body = child ?? const SizedBox.shrink();
        if (_shotW > 0 && _shotH > 0) {
          body = ColoredBox(
            color: const Color(0xFF111111),
            child: Center(
              child: SizedBox(
                width: _shotW.toDouble(),
                height: _shotH.toDouble(),
                child: MediaQuery(
                  data: MediaQueryData(
                    size: Size(_shotW.toDouble(), _shotH.toDouble()),
                    devicePixelRatio: 2,
                    padding: EdgeInsets.zero,
                  ),
                  child: ClipRect(child: body),
                ),
              ),
            ),
          );
        }
        return PlayTime(
          router: _router,
          child: RepaintBoundary(key: _shotKey, child: body),
        );
      },
    );
  }
}
