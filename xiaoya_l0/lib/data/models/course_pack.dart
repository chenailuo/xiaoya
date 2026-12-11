class CoursePack {
  CoursePack({
    required this.packId,
    required this.version,
    required this.displayName,
    required this.defaults,
    required this.units,
    required this.stickers,
    required this.videos,
  });

  final String packId;
  final int version;
  final String displayName;
  final CourseDefaults defaults;
  final List<Unit> units;
  final List<Sticker> stickers;
  final Videos videos;

  factory CoursePack.fromJson(Map<String, dynamic> json) {
    return CoursePack(
      packId: json['packId'] as String,
      version: json['version'] as int,
      displayName: json['displayName'] as String? ?? '小芽',
      defaults: CourseDefaults.fromJson(
        json['defaults'] as Map<String, dynamic>? ?? {},
      ),
      units: (json['units'] as List? ?? [])
          .map((e) => Unit.fromJson(e as Map<String, dynamic>))
          .toList(),
      stickers: (json['stickers'] as List? ?? [])
          .map((e) => Sticker.fromJson(e as Map<String, dynamic>))
          .toList(),
      videos: Videos.fromJson(json['videos'] as Map<String, dynamic>? ?? {}),
    );
  }

  Lesson? findLesson(String lessonId) {
    for (final u in units) {
      for (final l in u.lessons) {
        if (l.lessonId == lessonId) return l;
      }
    }
    return null;
  }

  Unit? findUnitForLesson(String lessonId) {
    for (final u in units) {
      if (u.lessons.any((l) => l.lessonId == lessonId)) return u;
    }
    return null;
  }
}

class CourseDefaults {
  CourseDefaults({
    required this.paceTier,
    required this.dailyMinuteHints,
    required this.dailySoftCapMinutes,
    required this.externalVideoEnabled,
    required this.localVideoEnabled,
    required this.childTextLabels,
  });

  final String paceTier;
  final Map<String, int> dailyMinuteHints;
  final int dailySoftCapMinutes;
  final bool externalVideoEnabled;
  final bool localVideoEnabled;
  final bool childTextLabels;

  factory CourseDefaults.fromJson(Map<String, dynamic> json) {
    final hints = <String, int>{};
    final raw = json['dailyMinuteHints'] as Map<String, dynamic>? ?? {};
    raw.forEach((k, v) => hints[k] = (v as num).toInt());
    return CourseDefaults(
      paceTier: json['paceTier'] as String? ?? 'normal',
      dailyMinuteHints: hints.isEmpty
          ? const {'easy': 10, 'normal': 15, 'hard': 20}
          : hints,
      dailySoftCapMinutes: (json['dailySoftCapMinutes'] as num?)?.toInt() ?? 120,
      externalVideoEnabled: json['externalVideoEnabled'] as bool? ?? false,
      localVideoEnabled: json['localVideoEnabled'] as bool? ?? true,
      childTextLabels: json['childTextLabels'] as bool? ?? false,
    );
  }
}

class Videos {
  Videos({required this.local, required this.external});
  final List<dynamic> local;
  final List<dynamic> external;

  factory Videos.fromJson(Map<String, dynamic> json) => Videos(
        local: json['local'] as List? ?? const [],
        external: json['external'] as List? ?? const [],
      );

  bool get hasAnyLocal => local.isNotEmpty;
  bool get hasAnyExternal => external.isNotEmpty;
}

class Sticker {
  Sticker({
    required this.id,
    required this.image,
    required this.unlockAfterLesson,
  });
  final String id;
  final String image;
  final String unlockAfterLesson;

  factory Sticker.fromJson(Map<String, dynamic> json) => Sticker(
        id: json['id'] as String,
        image: json['image'] as String,
        unlockAfterLesson: json['unlockAfterLesson'] as String,
      );
}

class Unit {
  Unit({
    required this.unitId,
    required this.type,
    required this.title,
    this.titleZh,
    required this.icon,
    required this.lessons,
  });

  final String unitId;
  final String type;
  final String title;
  final String? titleZh;
  final String icon;
  final List<Lesson> lessons;

  factory Unit.fromJson(Map<String, dynamic> json) => Unit(
        unitId: json['unitId'] as String,
        type: json['type'] as String? ?? 'vocabulary',
        title: json['title'] as String? ?? '',
        titleZh: json['titleZh'] as String?,
        icon: json['icon'] as String? ?? '',
        lessons: (json['lessons'] as List? ?? [])
            .map((e) => Lesson.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class Lesson {
  Lesson({
    required this.lessonId,
    required this.order,
    required this.kind,
    this.titleEn,
    required this.steps,
  });

  final String lessonId;
  final int order;
  final String kind;
  final String? titleEn;
  final List<LessonStep> steps;

  factory Lesson.fromJson(Map<String, dynamic> json) => Lesson(
        lessonId: json['lessonId'] as String,
        order: (json['order'] as num?)?.toInt() ?? 0,
        kind: json['kind'] as String? ?? 'new_word',
        titleEn: json['titleEn'] as String?,
        steps: (json['steps'] as List? ?? [])
            .map((e) => LessonStep.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

sealed class LessonStep {
  LessonStep(this.type);
  final String type;

  factory LessonStep.fromJson(Map<String, dynamic> json) {
    final type = json['type'] as String? ?? '';
    return switch (type) {
      'intro' => IntroStep.fromJson(json),
      'word' => WordStep.fromJson(json),
      'read_aloud' => ReadAloudStep.fromJson(json),
      'game' => GameStep.fromJson(json),
      'reward' => RewardStep.fromJson(json),
      _ => IntroStep.fromJson({...json, 'type': 'intro'}),
    };
  }
}

class IntroStep extends LessonStep {
  IntroStep({this.audio, this.image, this.voiceText}) : super('intro');
  final String? audio;
  final String? image;
  final String? voiceText;

  factory IntroStep.fromJson(Map<String, dynamic> json) => IntroStep(
        audio: json['audio'] as String?,
        image: json['image'] as String?,
        voiceText: json['voiceText'] as String?,
      );
}

class WordItem {
  WordItem({
    required this.id,
    required this.en,
    this.zh,
    this.image,
    this.audio,
    this.example,
  });
  final String id;
  final String en;
  final String? zh;
  final String? image;
  final String? audio;
  final WordItem? example;

  factory WordItem.fromJson(Map<String, dynamic> json) => WordItem(
        id: json['id'] as String? ?? json['en'] as String? ?? '',
        en: json['en'] as String? ?? '',
        zh: json['zh'] as String?,
        image: json['image'] as String?,
        audio: json['audio'] as String?,
        example: json['example'] is Map<String, dynamic>
            ? WordItem.fromJson(json['example'] as Map<String, dynamic>)
            : null,
      );
}

class WordStep extends LessonStep {
  WordStep({this.words, this.mode, this.letters}) : super('word');
  final List<WordItem>? words;
  final String? mode;
  final List<WordItem>? letters;

  factory WordStep.fromJson(Map<String, dynamic> json) => WordStep(
        words: (json['words'] as List?)
            ?.map((e) => WordItem.fromJson(e as Map<String, dynamic>))
            .toList(),
        mode: json['mode'] as String?,
        letters: (json['letters'] as List?)
            ?.map((e) => WordItem.fromJson(e as Map<String, dynamic>))
            .toList(),
      );

  List<WordItem> get displayItems =>
      (mode == 'alphabet' ? letters : words) ?? const [];
}

class ReadTarget {
  ReadTarget({required this.en, this.image, this.audio});
  final String en;
  final String? image;
  final String? audio;

  factory ReadTarget.fromJson(Map<String, dynamic> json) => ReadTarget(
        en: json['en'] as String? ?? '',
        image: json['image'] as String?,
        audio: json['audio'] as String?,
      );
}

class ReadAloudStep extends LessonStep {
  ReadAloudStep({required this.targets}) : super('read_aloud');
  final List<ReadTarget> targets;

  factory ReadAloudStep.fromJson(Map<String, dynamic> json) => ReadAloudStep(
        targets: (json['targets'] as List? ?? [])
            .map((e) => ReadTarget.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class GameStep extends LessonStep {
  GameStep({required this.gameType, required this.config}) : super('game');
  final String gameType;
  final Map<String, dynamic> config;

  factory GameStep.fromJson(Map<String, dynamic> json) => GameStep(
        gameType: json['gameType'] as String? ?? 'find_object',
        config: Map<String, dynamic>.from(json['config'] as Map? ?? {}),
      );
}

class RewardStep extends LessonStep {
  RewardStep({
    required this.stars,
    this.sticker,
    this.encourageAudio,
    this.encourageVoiceText,
    this.encourageCanPic = false,
  }) : super('reward');

  final int stars;
  final String? sticker;
  final String? encourageAudio;
  final String? encourageVoiceText;
  final bool encourageCanPic;

  factory RewardStep.fromJson(Map<String, dynamic> json) => RewardStep(
        stars: (json['stars'] as num?)?.toInt() ?? 1,
        sticker: json['sticker'] as String?,
        encourageAudio: json['encourageAudio'] as String?,
        encourageVoiceText: json['encourageVoiceText'] as String?,
        encourageCanPic: json['encourageCanPic'] as bool? ?? false,
      );
}

class LessonOrder {
  LessonOrder({
    required this.packId,
    required this.version,
    required this.sequence,
  });

  final String packId;
  final int version;
  final List<LessonOrderItem> sequence;

  factory LessonOrder.fromJson(Map<String, dynamic> json) => LessonOrder(
        packId: json['packId'] as String? ?? 'l0_base',
        version: (json['version'] as num?)?.toInt() ?? 1,
        sequence: (json['sequence'] as List? ?? [])
            .map((e) => LessonOrderItem.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class LessonOrderItem {
  LessonOrderItem({
    required this.index,
    required this.lessonId,
    required this.unitId,
  });
  final int index;
  final String lessonId;
  final String unitId;

  factory LessonOrderItem.fromJson(Map<String, dynamic> json) =>
      LessonOrderItem(
        index: (json['index'] as num?)?.toInt() ?? 0,
        lessonId: json['lessonId'] as String,
        unitId: json['unitId'] as String,
      );
}
