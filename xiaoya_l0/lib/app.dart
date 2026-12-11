import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/auto_shot.dart';
import 'core/constants.dart';
import 'core/theme/app_theme.dart';
import 'router/app_router.dart';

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
    if (AutoShot.enabled) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_shotArmed) return;
        _shotArmed = true;
        AutoShot.maybeCapture(_shotKey);
      });
    }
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
        return RepaintBoundary(key: _shotKey, child: body);
      },
    );
  }
}
