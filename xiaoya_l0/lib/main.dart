import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/sqlite_setup.dart';
import 'core/audio/shadow_recorder.dart';
import 'data/providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    debugPrint('FlutterError: ${details.exceptionAsString()}');
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    debugPrint('Uncaught: $error\n$stack');
    return true;
  };

  try {
    setupSqliteOpeners();
  } catch (e, st) {
    debugPrint('sqlite setup failed: $e\n$st');
  }

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);

  final launchedAt = DateTime.now();
  final container = ProviderContainer();

  runApp(
    UncontrolledProviderScope(container: container, child: const XiaoyaApp()),
  );

  // Seed after first frame so a DB failure doesn't block UI boot.
  WidgetsBinding.instance.addPostFrameCallback((_) async {
    await ShadowRecorder.clearInterruptedTakes(launchedAt);
    try {
      final db = container.read(databaseProvider);
      await db.ensureSeeded();
      final reminders = await container
          .read(progressRepositoryProvider)
          .reminders();
      await container.read(reminderSchedulerProvider).syncFromDb(reminders);
    } catch (e, st) {
      debugPrint('post-frame init failed: $e\n$st');
    }
  });
}
