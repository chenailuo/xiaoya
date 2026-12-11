import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:path_provider/path_provider.dart';

/// When built with `--dart-define=AUTO_SHOT=1`, dump the first frame of each
/// SHOT_ROUTE to a PNG under the app documents `xiaoya_shots/` folder.
/// [AutoWalk] also calls [capture] with explicit labels.
class AutoShot {
  static const enabled = bool.fromEnvironment('AUTO_SHOT');
  static const route = String.fromEnvironment('SHOT_ROUTE');
  static const label = String.fromEnvironment('SHOT_LABEL', defaultValue: 'shot');

  static Future<void> maybeCapture(GlobalKey repaintKey) async {
    if (!enabled) return;
    await capture(repaintKey, label: label);
  }

  static Future<void> capture(
    GlobalKey repaintKey, {
    required String label,
  }) async {
    await SchedulerBinding.instance.endOfFrame;
    await Future<void>.delayed(const Duration(milliseconds: 700));
    final boundary =
        repaintKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) {
      debugPrint('AutoShot: no boundary');
      return;
    }
    final image = await boundary.toImage(pixelRatio: 2);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    if (bytes == null) return;
    final payloads = bytes.buffer.asUint8List();
    final targets = <Directory>[
      Directory('/tmp/xiaoya_shots'),
      Directory(
        '/Users/mac/Library/Application Support/Cursor/AgentStores/'
        'cursor_agent_stores/bc-45128770-9e9a-4bd8-9902-687ec12b3ac7/files/'
        'media/xiaoya-flutter',
      ),
    ];
    try {
      final docs = await getApplicationDocumentsDirectory();
      targets.add(Directory('${docs.path}/xiaoya_shots'));
    } catch (_) {}

    for (final outDir in targets) {
      try {
        await outDir.create(recursive: true);
        final file = File('${outDir.path}/$label.png');
        await file.writeAsBytes(payloads, flush: true);
        debugPrint('AutoShot wrote ${file.path}');
      } catch (e) {
        debugPrint('AutoShot skip ${outDir.path}: $e');
      }
    }
  }
}
