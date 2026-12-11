import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

/// Plays local asset audio when present; silently no-ops on missing files.
class VoicePromptPlayer {
  VoicePromptPlayer() : _player = AudioPlayer();

  final AudioPlayer _player;
  bool _busy = false;

  Future<void> playAsset(String? relativePath) async {
    if (relativePath == null || relativePath.isEmpty) return;
    final normalized = relativePath.startsWith('assets/')
        ? relativePath
        : 'assets/$relativePath';
    if (_busy) {
      try {
        await _player.stop();
      } catch (_) {}
    }
    _busy = true;
    try {
      // Prefer packaged mp3; fall back to interim macOS-say .wav of same stem.
      final candidates = <String>{normalized};
      if (normalized.endsWith('.mp3')) {
        candidates.add('${normalized.substring(0, normalized.length - 4)}.wav');
      }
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
      debugPrint('VoicePromptPlayer skip $normalized: $lastError');
    } finally {
      _busy = false;
    }
  }

  Future<void> dispose() => _player.dispose();
}
