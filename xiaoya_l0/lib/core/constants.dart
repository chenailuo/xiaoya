class AppConstants {
  static const appDisplayName = '小芽';
  static const packageId = 'com.xiaoya.l0learn';
  static const curriculumAsset = 'assets/curriculum/l0_base.json';
  static const lessonOrderAsset = 'assets/curriculum/lesson_order.json';
  static const dbFileName = 'xiaoya_l0.sqlite';

  static const defaultPaceTier = 'normal';
  static const dailyMinuteHints = {'easy': 10, 'normal': 15, 'hard': 20};
  static const dailySoftCapMinutes = 120;

  /// Parent gate cool-down after 3 wrong answers.
  static const parentGateCooldownSeconds = 60;
  static const parentGateMaxFails = 3;

  static const softCapHintZh = '今天已经玩很久啦，休息一下眼睛更舒服哦～';
}

class PaceTier {
  static const easy = 'easy';
  static const normal = 'normal';
  static const hard = 'hard';

  static String labelZh(String tier) => switch (tier) {
        easy => '轻松',
        hard => '勤奋',
        _ => '适中',
      };

  static int minutes(String tier) =>
      AppConstants.dailyMinuteHints[tier] ?? 15;
}
