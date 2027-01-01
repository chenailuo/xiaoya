import 'dart:convert';

import 'package:drift/drift.dart';

import '../../core/date_keys.dart';
import '../db/database.dart';

const storyNames = {'pet': '寻找丢失的小狗', 'sky': '消失的彩色气球', 'shop': '小熊的水果商店'};

// A single log for optional play. No transcript, voice file, or personal data.
const prizes = <String, String>{
  'feed': '🍓',
  'sea': '🐳',
  'train': '🚂',
  'tidy': '🤖',
  'dress': '🧣',
  'where': '⚽',
  'shapes': '🏡',
  'echo': '🎤',
  'count': '🐣',
  'balloons': '🎈',
  'bear': '🧸',
  'grow': '🌻',
  'pets': '🐶',
  'lunch': '🥪',
  'weather': '☀️',
  'feel': '😄',
  'night': '🌙',
  'peek': '☁️',
};
const activityNames = <String, String>{
  'feed': '喂小熊',
  'sea': '海底泡泡',
  'train': '动物小火车',
  'tidy': '玩具收纳',
  'dress': '雪天穿衣',
  'where': '小球在哪里',
  'shapes': '形状小屋',
  'echo': '动作跟读',
  'count': '数小鸡',
  'balloons': '彩色气球',
  'bear': '小熊五官',
  'grow': '种花',
  'pets': '花丛捉迷藏',
  'lunch': '做三明治',
  'weather': '变天气',
  'feel': '猜表情',
  'night': '晚安小芽',
  'peek': '擦云猜图',
};

class ActivityLog {
  ActivityLog(this.db);
  final AppDatabase db;
  Future<bool> complete(String kind, String item) async {
    await db.ensureSeeded();
    return db.transaction(() async {
      await db.customStatement(
        '''
 INSERT INTO activities(day,kind,item,completed) VALUES(?,?,?,1)
 ON CONFLICT(day,kind,item) DO UPDATE SET completed=completed+1
 ''',
        [todayKey(), kind, item],
      );
      if (kind == 'mia' && storyNames.containsKey(item)) {
        await (db.update(db.rewards)..where((r) => r.id.equals(1))).write(
          RewardsCompanion.custom(
            starsTotal: db.rewards.starsTotal + const Constant(1),
          ),
        );
        return true;
      }
      if (kind != 'game' || !prizes.containsKey(item)) return false;
      final key = 'play_$item';
      final reward = await (db.select(
        db.rewards,
      )..where((r) => r.id.equals(1))).getSingle();
      final stickers = (jsonDecode(reward.stickersJson) as List).cast<String>();
      if (stickers.contains(key)) return false;
      await (db.update(db.rewards)..where((r) => r.id.equals(1))).write(
        RewardsCompanion(
          stickersJson: Value(jsonEncode([...stickers, key])),
          starsTotal: Value(reward.starsTotal + 1),
        ),
      );
      return true;
    });
  }

  /// One entry per activity, even after repeats on different days.
  Future<Map<String, Map<String, String>>> lastDates() async {
    await db.ensureSeeded();
    final rows = await db
        .customSelect(
          'SELECT kind,item,MAX(day) AS last_day FROM activities WHERE completed>0 GROUP BY kind,item',
        )
        .get();
    final dates = <String, Map<String, String>>{};
    for (final row in rows) {
      (dates[row.read<String>('kind')] ??= {})[row.read<String>('item')] = row
          .read<String>('last_day');
    }
    return dates;
  }

  Future<Set<String>> seen(String kind) async {
    final rows = await db
        .customSelect(
          'SELECT DISTINCT item FROM activities WHERE kind=? AND completed>0',
          variables: [Variable(kind)],
        )
        .get();
    return rows.map((r) => r.read<String>('item')).toSet();
  }

  Future<Map<String, int>> today(String kind, {String? date}) async {
    final rows = await db
        .customSelect(
          'SELECT item,completed FROM activities WHERE day=? AND kind=?',
          variables: [Variable(date ?? todayKey()), Variable(kind)],
        )
        .get();
    return {
      for (final r in rows) r.read<String>('item'): r.read<int>('completed'),
    };
  }
}
