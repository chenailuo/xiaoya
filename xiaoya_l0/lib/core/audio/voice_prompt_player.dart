import 'package:audio_session/audio_session.dart';
import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

/// Plays local asset audio when present; silently no-ops on missing files.
///
/// Curriculum JSON keeps `.mp3` paths for Azure production audio. Until those
/// land, interim macOS-`say` `.wav` files of the same stem are tried next.
class VoicePromptPlayer {
  VoicePromptPlayer();

  AudioPlayer? _player;
  bool _busy = false;
  static Future<void>? _sessionReady;

  /// Widget tests have no audio plugin channels; set true to no-op playback.
  @visibleForTesting
  static bool skipPlaybackForTests = false;

  AudioPlayer get _audio {
    return _player ??= AudioPlayer();
  }

  /// Configure iOS/Android audio session once so word playback is audible
  /// even when the sim/device silent switch or prior mic use would mute it.
  static Future<void> ensurePlaybackSession() {
    if (skipPlaybackForTests) return Future<void>.value();
    return _sessionReady ??= () async {
      try {
        final session = await AudioSession.instance;
        await session.configure(const AudioSessionConfiguration.speech());
        await session.setActive(true);
      } catch (e) {
        debugPrint('AudioSession configure skipped: $e');
      }
    }();
  }

  /// Ordered asset candidates for a curriculum-relative path.
  static List<String> resolveCandidates(String? relativePath) {
    if (relativePath == null || relativePath.isEmpty) return const [];
    final normalized = relativePath.startsWith('assets/')
        ? relativePath
        : 'assets/$relativePath';
    final out = <String>[normalized];
    if (normalized.endsWith('.mp3')) {
      out.add('${normalized.substring(0, normalized.length - 4)}.wav');
    } else if (normalized.endsWith('.wav')) {
      out.add('${normalized.substring(0, normalized.length - 4)}.mp3');
    }
    return out;
  }

  Future<void> playAsset(
    String? relativePath, {
    String? fallback,
  }) async {
    if (skipPlaybackForTests) return;
    final candidates = <String>[
      ...resolveCandidates(relativePath),
      ...resolveCandidates(fallback),
    ];
    if (candidates.isEmpty) return;
    await ensurePlaybackSession();
    if (_busy) {
      try {
        await _audio.stop();
      } catch (_) {}
    }
    _busy = true;
    try {
      Object? lastError;
      for (final assetPath in candidates) {
        try {
          await _audio.setAsset(assetPath);
          await _audio.play();
          return;
        } catch (e) {
          lastError = e;
        }
      }
      debugPrint('VoicePromptPlayer skip ${candidates.first}: $lastError');
    } finally {
      _busy = false;
    }
  }

  Future<void> dispose() async {
    final player = _player;
    _player = null;
    if (player == null) return;
    await player.dispose();
  }
}
