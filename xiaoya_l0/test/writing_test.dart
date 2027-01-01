import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l0learn/core/picture_book.dart';
import 'package:l0learn/features/write/letters.dart';
import 'package:l0learn/features/write/writing.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'all 52 models can be followed in order without tracing outside the board',
    () {
      expect(
        models.keys.join(),
        'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz',
      );
      for (final glyph in models.keys) {
        expect(File('assets/${bookAudio(glyph)}').existsSync(), isTrue);
        for (final path in strokes(glyph)) {
          double distance = 0;
          for (double i = 0; i < path.length + 3; i += 3) {
            final tip = path
                .getTangentForOffset(i.clamp(0, path.length))!
                .position;
            expect(
              const Rect.fromLTWH(0, 0, 100, 120).contains(tip),
              isTrue,
              reason: glyph,
            );
            expect(
              advanceTrace(path, distance, const Offset(-50, 0)),
              distance,
            );
            distance = advanceTrace(path, distance, tip);
            if (distance == path.length) break;
          }
          expect(distance, path.length, reason: glyph);
        }
      }
      expect(advanceTrace(strokes('I').first, 0, const Offset(50, 90)), 0);
      for (final word in practiceWords) {
        expect(File('assets/${bookAudio(word)}').existsSync(), isTrue);
        expect(
          pictures.containsKey(word) || swatches.containsKey(word),
          isTrue,
          reason: word,
        );
      }
    },
  );
  test('every chant cue is ordered and fits its own WAV', () {
    final data = jsonDecode(
      File('assets/audio/songs/songs.json').readAsStringSync(),
    ) as List;
    expect(data, hasLength(3));
    for (final song in data) {
      final file = File('assets/audio/songs/${song["id"]}.wav');
      final ms = (file.lengthSync() - 44) / 48;
      expect(ms, closeTo(24000, 2));
      int prev = -1;
      for (final cue in song['lines']) {
        expect(cue[0], greaterThan(prev));
        expect(cue[0], lessThan(ms));
        expect(cue[1], isNotEmpty);
        expect(cue[2], isNotEmpty);
        prev = cue[0];
      }
    }
  });
}
