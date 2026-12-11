import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: AppConstants.appDisplayName,
      debugShowCheckedModeBanner: false,
      theme: buildKidTheme(),
      routerConfig: _router,
    );
  }
}
