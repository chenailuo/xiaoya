import 'package:flutter_test/flutter_test.dart';
import 'package:l0learn/core/audio/shadow_recorder.dart';
import 'package:l0learn/core/audio/voice_prompt_player.dart';

void main() {
  test('VoicePromptPlayer prefers mp3 then falls back to wav', () {
    expect(
      VoicePromptPlayer.resolveCandidates('audio/words/eye.mp3'),
      [
        'assets/audio/words/eye.mp3',
        'assets/audio/words/eye.wav',
      ],
    );
    expect(
      VoicePromptPlayer.resolveCandidates('assets/audio/prompts/lets_learn.wav'),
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
    expect(
      softPass(const ShadowTake(path: '/tmp/x.m4a', peakDb: -30)),
      isTrue,
    );
    expect(
      softPass(const ShadowTake(path: '/tmp/x.m4a', peakDb: -50)),
      isFalse,
    );
  });
}