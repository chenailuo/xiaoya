import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'data/providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Prefer landscape on tablets; phones can rotate freely.
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);

  final container = ProviderContainer();
  final db = container.read(databaseProvider);
  await db.ensureSeeded();

  try {
    final reminders = await container.read(progressRepositoryProvider).reminders();
    await container.read(reminderSchedulerProvider).syncFromDb(reminders);
  } catch (_) {
    // Notifications may be unavailable on some desktop/test hosts.
  }

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const XiaoyaApp(),
    ),
  );
}
