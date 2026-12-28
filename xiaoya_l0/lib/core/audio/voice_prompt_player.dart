import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';
import 'package:audio_session/audio_session.dart';
import 'package:just_audio/just_audio.dart';

/// Plays local asset audio when present; silently no-ops on missing files.
///
/// Curriculum JSON keeps `.mp3` paths for Azure production audio. Until those
/// land, interim macOS-`say` `.wav` files of the same stem are tried next.
class VoicePromptPlayer with WidgetsBindingObserver {
  VoicePromptPlayer() {
    WidgetsBinding.instance.addObserver(this);
    final state = WidgetsBinding.instance.lifecycleState;
    if (state != null) didChangeAppLifecycleState(state);
  }
  Completer<void>? _background;
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_disposed) return;
    if (state == AppLifecycleState.resumed) {
      _background?.complete();
      _background = null;
    } else if (state == AppLifecycleState.hidden ||
        state == AppLifecycleState.paused) {
      _background ??= Completer<void>();
      _enqueue(() async {
        if (_background != null) await _player?.pause();
      });
    }
  }

  // A paused prompt must not count as a completed word. Preserve its
  // position and let only the latest request continue on return.
  Future<void> _whenActive(int ticket) async {
    while (!_disposed && ticket == _generation) {
      if (_background != null) await _background!.future;
      if (_disposed || ticket != _generation) return;
      await _audio.play();
      if (_disposed ||
          ticket != _generation ||
          _background == null ||
          _player?.processingState == ProcessingState.completed) {
        return;
      }
    }
  }

  AudioPlayer? _player;
  int _generation = 0;
  bool _disposed = false;
  // Serialize native source changes, not the duration of playback. Disposing
  // or stopping just_audio in the middle of its first load can abort AVPlayer.
  Future<void> _tail = Future.value();
  Future<void> _enqueue(Future<void> Function() operation) {
    _tail = _tail.then((_) => operation()).catchError((Object e) {
      debugPrint('Voice operation: $e');
    });
    return _tail;
  }

  Future<void> stop() {
    _generation++;
    return _enqueue(() async {
      await _player?.pause();
    });
  }

  static Future<Set<String>>? _assets;
  static Future<Set<String>> _loadAssets() async {
    try {
      return (await AssetManifest.loadFromAssetBundle(rootBundle))
          .listAssets()
          .toSet();
    } catch (_) {
      return {};
    }
  }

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

  Future<void> playAsset(String? relativePath, {String? fallback}) async {
    if (skipPlaybackForTests) return;
    final candidates = <String>[
      ...resolveCandidates(relativePath),
      ...resolveCandidates(fallback),
    ];
    if (candidates.isEmpty) return;
    if (_disposed) return;
    final ticket = ++_generation;
    bool stale() => ticket != _generation || _disposed;
    Future<void>? playing;
    await _enqueue(() async {
      if (stale()) return;
      await ensurePlaybackSession();
      final bundled = await (_assets ??= _loadAssets());
      if (stale()) return;
      await _player?.pause();
      Object? error;
      for (final path in candidates) {
        if (stale()) return;
        if (bundled.isNotEmpty && !bundled.contains(path)) continue;
        try {
          await _audio.setAsset(path);
          if (stale()) return;
          playing = _whenActive(ticket).catchError((Object e) {
            if (!stale()) debugPrint('Voice playback: $e');
          });
          return;
        } catch (e) {
          error = e;
        }
      }
      if (!stale()) {
        debugPrint('VoicePromptPlayer skip ${candidates.first}: $error');
      }
    });
    await playing;
  }

  Future<void> dispose() {
    if (_disposed) return _tail;
    WidgetsBinding.instance.removeObserver(this);
    _disposed = true;
    _background?.complete();
    _background = null;
    return _enqueue(() async {
      final player = _player;
      _player = null;
      await player?.dispose();
    });
  }
}
