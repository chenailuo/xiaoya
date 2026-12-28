import 'dart:async';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';

/// Soft shadowing: temporary mic capture + optional playback.
/// No scoring UI; amplitude is only used for gentle retry / auto-pass.
class ShadowRecorder with WidgetsBindingObserver {
  ShadowRecorder({AudioRecorder? recorder, AudioPlayer? playback})
    : _recorder = recorder ?? AudioRecorder(),
      _playback = playback ?? AudioPlayer() {
    WidgetsBinding.instance.addObserver(this);
  }

  // A process kill can bypass dispose(). At startup remove only this app's
  // own timestamped takes from earlier launches, never the whole cache.
  static Future<void> clearInterruptedTakes(
    DateTime launchedAt, {
    Directory? cache,
  }) async {
    final pattern = RegExp(r'^xiaoya_shadow_([0-9]+)\.m4a$');
    try {
      final dir = cache ?? await getTemporaryDirectory();
      await for (final entry in dir.list(followLinks: false)) {
        if (entry is! File) continue;
        final match = pattern.firstMatch(p.basename(entry.path));
        if (match == null) continue;
        final stamp = int.tryParse(match[1]!);
        if (stamp == null || stamp >= launchedAt.millisecondsSinceEpoch) {
          continue;
        }
        try {
          await entry.delete();
        } on FileSystemException {
          // iOS may reclaim a cache entry between listing and deleting it.
        }
      }
    } catch (_) {
      debugPrint('Temporary voice cleanup unavailable');
    }
  }

  int _generation = 0;
  bool get _allowed {
    final state = WidgetsBinding.instance.lifecycleState;
    return !_disposed && (state == null || state == AppLifecycleState.resumed);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if ((state == AppLifecycleState.hidden ||
            state == AppLifecycleState.paused) &&
        !_disposed) {
      _generation++;
      _cancelTake();
    }
  }

  Future<void> _cancelTake() async {
    await _ampSub?.cancel();
    _ampSub = null;
    await stopPlayback();
    try {
      if (await _recorder.isRecording()) await _recorder.stop();
    } catch (_) {}
    await _cleanupLast();
  }

  final AudioRecorder _recorder;
  final AudioPlayer _playback;

  bool _disposed = false;
  String? _lastPath;
  StreamSubscription<Amplitude>? _ampSub;
  double _peakDb = -160;

  /// Peak dBFS observed during the last recording (higher = louder).
  double get lastPeakDb => _peakDb;

  String? get lastRecordingPath => _lastPath;

  Future<bool> ensureMicPermission() async {
    try {
      var status = await Permission.microphone.status;
      if (status.isGranted) return true;
      if (status.isPermanentlyDenied) return false;
      status = await Permission.microphone.request();
      if (status.isGranted) return true;
      // record plugin may still grant on some desktop builds
      return await _recorder.hasPermission();
    } catch (e) {
      debugPrint('ShadowRecorder permission: $e');
      try {
        return await _recorder.hasPermission();
      } catch (_) {
        return false;
      }
    }
  }

  Future<String> _tempPath() async {
    final dir = await getTemporaryDirectory();
    final name = 'xiaoya_shadow_${DateTime.now().millisecondsSinceEpoch}.m4a';
    return p.join(dir.path, name);
  }

  /// Record ~[duration], track amplitude, keep a temp file for playback.
  Future<ShadowTake?> recordTake({
    Duration duration = const Duration(milliseconds: 2000),
  }) async {
    if (!_allowed) return null;
    final generation = ++_generation;
    bool interrupted() => !_allowed || generation != _generation;
    await stopPlayback();
    await _cleanupLast();
    _peakDb = -160;

    try {
      final path = await _tempPath();
      if (interrupted() || !await ensureMicPermission() || interrupted()) {
        return null;
      }
      _lastPath = path;

      const config = RecordConfig(
        encoder: AudioEncoder.aacLc,
        bitRate: 96000,
        sampleRate: 44100,
        numChannels: 1,
      );
      await _recorder.start(config, path: path);

      if (interrupted()) {
        try {
          await _recorder.stop();
        } catch (_) {}
        await _cleanupLast();
        return null;
      }
      _ampSub?.cancel();
      _ampSub = _recorder
          .onAmplitudeChanged(const Duration(milliseconds: 80))
          .listen((amp) {
            if (amp.current > _peakDb) _peakDb = amp.current;
          });

      await Future<void>.delayed(duration);
      if (interrupted()) {
        await _cancelTake();
        return null;
      }
      final saved = await _recorder.stop();
      await _ampSub?.cancel();
      _ampSub = null;

      final out = saved ?? path;
      if (interrupted() || !File(out).existsSync()) return null;
      _lastPath = out;
      return ShadowTake(path: out, peakDb: _peakDb);
    } catch (e) {
      debugPrint('ShadowRecorder record failed: $e');
      try {
        await _recorder.stop();
      } catch (_) {}
      await _ampSub?.cancel();
      _ampSub = null;
      await _cleanupLast();
      return null;
    }
  }

  /// Soft pass: anything above a quiet room (~-42 dBFS) counts.
  bool isSoftPass(ShadowTake take, {double thresholdDb = -42}) {
    return take.peakDb >= thresholdDb;
  }

  Future<void> playLast() async {
    final path = _lastPath;
    if (!_allowed || path == null || !File(path).existsSync()) return;
    try {
      await _playback.stop();
      await _playback.setFilePath(path);
      if (_allowed && path == _lastPath) await _playback.play();
    } catch (e) {
      debugPrint('ShadowRecorder playback: $e');
    }
  }

  Future<void> stopPlayback() async {
    try {
      await _playback.stop();
    } catch (_) {}
  }

  Future<void> _cleanupLast() async {
    final path = _lastPath;
    _lastPath = null;
    if (path == null) return;
    try {
      final f = File(path);
      if (await f.exists()) await f.delete();
    } catch (_) {}
  }

  Future<void> dispose() async {
    if (_disposed) return;
    WidgetsBinding.instance.removeObserver(this);
    _disposed = true;
    _generation++;
    await _ampSub?.cancel();
    await stopPlayback();
    try {
      if (await _recorder.isRecording()) await _recorder.stop();
    } catch (_) {}
    await _recorder.dispose();
    await _playback.dispose();
    await _cleanupLast();
  }
}

class ShadowTake {
  const ShadowTake({required this.path, required this.peakDb});
  final String path;
  final double peakDb;
}
