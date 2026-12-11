import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

/// Plays local asset audio when present; silently no-ops on missing files.
class VoicePromptPlayer {
  VoicePromptPlayer() : _player = AudioPlayer();

  final AudioPlayer _player;
  bool _busy = false;

  Future<void> playAsset(String? relativePath) async {
    if (relativePath == null || relativePath.isEmpty) return;
    final assetPath = relativePath.startsWith('assets/')
        ? relativePath
        : 'assets/$relativePath';
    if (_busy) {
      try {
        await _player.stop();
      } catch (_) {}
    }
    _busy = true;
    try {
      await _player.setAsset(assetPath);
      await _player.play();
    } catch (e) {
      // Placeholder / missing TTS — keep path convention, never crash.
      debugPrint('VoicePromptPlayer skip $assetPath: $e');
    } finally {
      _busy = false;
    }
  }

  Future<void> dispose() => _player.dispose();
}
