import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class Cue {
  const Cue(this.at, this.text);
  final Duration at;
  final String text;
}

class Film {
  Film.fromMap(Map<String, dynamic> map)
    : id = map['id'] as String,
      title = map['title'] as String,
      name = map['name'] as String,
      game = map['game'] as String,
      length = Duration(seconds: map['length'] as int),
      practice = List<int>.from(map['practice'] as List),
      words = List<String>.from(map['words'] as List),
      cues = [
        for (final row in (map['lines'] as List).cast<List>())
          Cue(
            Duration(milliseconds: ((row[0] as num) * 1000).round()),
            row[1] as String,
          ),
      ];
  final String id, title, name, game;
  final List<String> words;
  final Duration length;
  final List<Cue> cues;
  final List<int> practice;
  Cue example(int i) => cues[practice[i]];
  Duration startAt(int i) => example(i).at - const Duration(milliseconds: 240);
  Duration pauseAt(int i) {
    final n = practice[i];
    final next = n + 1 < cues.length ? cues[n + 1].at : length;
    return next - const Duration(milliseconds: 550);
  }

  String get video => 'assets/movies/$id.mp4';
  String get poster => 'assets/movies/$id.jpg';

  Cue? cueAt(Duration time) {
    for (final cue in cues.reversed) {
      if (cue.at <= time) return cue;
    }
    return null;
  }

  String? captionAt(Duration time) {
    final cue = cueAt(time);
    if (cue == null || time - cue.at > const Duration(milliseconds: 2800)) {
      return null;
    }
    return cue.text;
  }

  static Future<List<Film>> load() async {
    final rows = jsonDecode(
      await rootBundle.loadString('assets/movies/episodes.json'),
    ) as List;
    return rows
        .cast<Map<String, dynamic>>()
        .map(Film.fromMap)
        .toList(growable: false);
  }
}

final filmsProvider = FutureProvider((ref) => Film.load());
