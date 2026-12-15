import '../data/models/course_pack.dart';

/// One tappable vocabulary card inside a unit (may span multiple lessons).
class UnitWordCard {
  const UnitWordCard({
    required this.en,
    required this.lessonId,
    required this.wordIndex,
    this.image,
    this.audio,
  });

  final String en;
  final String lessonId;
  final int wordIndex;
  final String? image;
  final String? audio;
}

/// Flatten a unit's word/letter steps into ordered cards for horizontal browse.
List<UnitWordCard> unitWordCards(Unit unit) {
  final out = <UnitWordCard>[];
  final seen = <String>{};
  for (final lesson in unit.lessons) {
    for (final step in lesson.steps) {
      if (step is! WordStep) continue;
      final items = step.displayItems;
      for (var i = 0; i < items.length; i++) {
        final w = items[i];
        final key = w.en.toLowerCase();
        if (key.isEmpty || seen.contains(key)) continue;
        seen.add(key);
        out.add(
          UnitWordCard(
            en: w.en,
            lessonId: lesson.lessonId,
            wordIndex: i,
            image: w.image,
            audio: w.audio,
          ),
        );
      }
    }
  }
  return out;
}
