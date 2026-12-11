import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';

/// Soft shadowing: temporary mic capture + optional playback.
/// No scoring UI; amplitude is only used for gentle retry / auto-pass.
class ShadowRecorder {
  ShadowRecorder({
    AudioRecorder? recorder,
    AudioPlayer? playback,
  })  : _recorder = recorder ?? AudioRecorder(),
        _playback = playback ?? AudioPlayer();

  final AudioRecorder _recorder;
  final AudioPlayer _playback;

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
    final name =
        'xiaoya_shadow_${DateTime.now().millisecondsSinceEpoch}.m4a';
    return p.join(dir.path, name);
  }

  /// Record ~[duration], track amplitude, keep a temp file for playback.
  Future<ShadowTake?> recordTake({
    Duration duration = const Duration(milliseconds: 2000),
  }) async {
    await stopPlayback();
    await _cleanupLast();
    _peakDb = -160;

    final path = await _tempPath();
    try {
      if (!await ensureMicPermission()) return null;

      const config = RecordConfig(
        encoder: AudioEncoder.aacLc,
        bitRate: 96000,
        sampleRate: 44100,
        numChannels: 1,
      );
      await _recorder.start(config, path: path);

      _ampSub?.cancel();
      _ampSub = _recorder
          .onAmplitudeChanged(const Duration(milliseconds: 80))
          .listen((amp) {
        if (amp.current > _peakDb) _peakDb = amp.current;
      });

      await Future<void>.delayed(duration);
      final saved = await _recorder.stop();
      await _ampSub?.cancel();
      _ampSub = null;

      final out = saved ?? path;
      if (!File(out).existsSync()) return null;
      _lastPath = out;
      return ShadowTake(path: out, peakDb: _peakDb);
    } catch (e) {
      debugPrint('ShadowRecorder record failed: $e');
      try {
        await _recorder.stop();
      } catch (_) {}
      await _ampSub?.cancel();
      _ampSub = null;
      return null;
    }
  }

  /// Soft pass: anything above a quiet room (~-42 dBFS) counts.
  bool isSoftPass(ShadowTake take, {double thresholdDb = -42}) {
    return take.peakDb >= thresholdDb;
  }

  Future<void> playLast() async {
    final path = _lastPath;
    if (path == null || !File(path).existsSync()) return;
    try {
      await _playback.stop();
      await _playback.setFilePath(path);
      await _playback.play();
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
