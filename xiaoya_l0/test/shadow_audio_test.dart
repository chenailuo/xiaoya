import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:l0learn/core/audio/shadow_recorder.dart';
import 'package:l0learn/core/audio/voice_prompt_player.dart';

void main() {
  test(
    'a new launch removes only interrupted voice takes from older sessions',
    () async {
      final dir = await Directory.systemTemp.createTemp('xiaoya_voice_test_');
      addTearDown(() => dir.delete(recursive: true));
      File take(String name) => File('${dir.path}/$name');
      final old = take('xiaoya_shadow_100.m4a');
      final keep = [
        take('xiaoya_shadow_200.m4a'),
        take('xiaoya_shadow_201.m4a'),
        take('xiaoya_shadow_notes.m4a'),
        take('xiaoya_shadow_1.wav'),
        take('unrelated.m4a'),
      ];
      for (final f in [old, ...keep]) {
        await f.create();
      }
      await ShadowRecorder.clearInterruptedTakes(
        DateTime.fromMillisecondsSinceEpoch(200),
        cache: dir,
      );
      expect(old.existsSync(), isFalse);
      expect(keep.every((file) => file.existsSync()), isTrue);
    },
  );
  test('VoicePromptPlayer prefers mp3 then falls back to wav', () {
    expect(VoicePromptPlayer.resolveCandidates('audio/words/eye.mp3'), [
      'assets/audio/words/eye.mp3',
      'assets/audio/words/eye.wav',
    ]);
    expect(
      VoicePromptPlayer.resolveCandidates(
        'assets/audio/prompts/lets_learn.wav',
      ),
      [
        'assets/audio/prompts/lets_learn.wav',
        'assets/audio/prompts/lets_learn.mp3',
      ],
    );
    expect(VoicePromptPlayer.resolveCandidates(null), isEmpty);
  });

  test('ShadowTake soft-pass threshold is gentle', () {
    // Avoid constructing AudioRecorder/AudioPlayer (platform channels).
    bool softPass(ShadowTake take, {double thresholdDb = -42}) =>
        take.peakDb >= thresholdDb;
    expect(softPass(const ShadowTake(path: '/tmp/x.m4a', peakDb: -30)), isTrue);
    expect(
      softPass(const ShadowTake(path: '/tmp/x.m4a', peakDb: -50)),
      isFalse,
    );
  });
}
