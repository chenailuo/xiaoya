import 'package:drift/drift.dart';

import '../../core/date_keys.dart';
import '../db/database.dart';

String? activityArea(String path) {
  final parts = Uri.parse(path).pathSegments;
  return switch (parts.firstOrNull) {
    'mia' => 'mia',
    'write' => 'write',
    'songs' => 'songs',
    'lesson' => 'lesson',
    'adventures' => parts.length > 1 ? 'game' : 'browse',
    'videos' || 'today' => 'browse',
    'watch' => 'film',
    'play' => 'book',
    'quiz' => 'quiz',
    'garden' => 'garden',
    'talk' => 'talk',
    _ => null,
  };
}

const areaNames = {
  'mia': 'Mia 故事课',
  'write': '学写字',
  'songs': '儿歌',
  'lesson': '课程',
  'game': '互动乐园',
  'film': '短片',
  'book': '点读',
  'quiz': '听音选图',
  'garden': '花园',
  'browse': '浏览',
  'talk': '说句子',
};

/// Carries sub-second remainders over short visits to the same area.
/// A null area denotes background time, rest or a parent page.
class ActivityClock {
  final _remainders = <(String, String), int>{};
  Duration? _last;
  String? _area;
  String? _day;

  ({String day, String area, int seconds})? switchTo(
    String? next,
    Duration now,
    DateTime local,
  ) {
    final before = _last;
    final area = _area;
    final day = _day;
    _last = now;
    _area = next;
    _day = todayKey(local);
    if (before == null || area == null || day == null || now <= before) {
      return null;
    }
    final key = (day, area);
    final ms = (now - before).inMilliseconds + (_remainders[key] ?? 0);
    _remainders[key] = ms % 1000;
    if (ms < 1000) return null;
    return (day: day, area: area, seconds: ms ~/ 1000);
  }
}

class Usage {
  const Usage(this.db);
  final AppDatabase db;
  Future<void> add(String day, String area, int seconds) async {
    if (seconds <= 0) return;
    await db.customStatement(
      '''
 INSERT INTO daily_time(day,area,seconds) VALUES(?,?,?)
 ON CONFLICT(day,area) DO UPDATE SET seconds=seconds+excluded.seconds
 ''',
      [day, area, seconds],
    );
  }

  Future<Map<String, int>> read([String? day]) async {
    final rows = await db
        .customSelect(
          'SELECT area,seconds FROM daily_time WHERE day=?',
          variables: [Variable(day ?? todayKey())],
        )
        .get();
    return {
      for (final r in rows) r.read<String>('area'): r.read<int>('seconds'),
    };
  }
}
