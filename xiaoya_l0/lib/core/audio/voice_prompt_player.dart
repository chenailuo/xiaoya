import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

/// Plays local asset audio when present; silently no-ops on missing files.
///
/// Curriculum JSON keeps `.mp3` paths for Azure production audio. Until those
/// land, interim macOS-`say` `.wav` files of the same stem are tried next.
class VoicePromptPlayer {
  VoicePromptPlayer() : _player = AudioPlayer();

  final AudioPlayer _player;
  bool _busy = false;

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

  Future<void> playAsset(String? relativePath) async {
    final candidates = resolveCandidates(relativePath);
    if (candidates.isEmpty) return;
    if (_busy) {
      try {
        await _player.stop();
      } catch (_) {}
    }
    _busy = true;
    try {
      Object? lastError;
      for (final assetPath in candidates) {
        try {
          await _player.setAsset(assetPath);
          await _player.play();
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

  Future<void> dispose() => _player.dispose();
}
