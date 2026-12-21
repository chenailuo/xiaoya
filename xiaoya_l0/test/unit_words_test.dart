import 'package:flutter_test/flutter_test.dart';
import 'package:l0learn/core/unit_words.dart';
import 'package:l0learn/data/curriculum_loader.dart';
import 'package:l0learn/data/models/course_pack.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('theme word cards teach the tapped word, not a neighbor', () async {
    final bundle = await CurriculumLoader().load();
    for (final unitId in ['u_food', 'u_clothes', 'u_transport', 'u_fruits']) {
      final unit = bundle.pack.units.firstWhere((u) => u.unitId == unitId);
      final cards = unitWordCards(unit);
      expect(cards, hasLength(8), reason: unitId);
      expect(cards.map((c) => c.en).toSet(), hasLength(8));

      for (final card in cards) {
        final lesson = bundle.pack.findLesson(card.lessonId);
        expect(lesson, isNotNull, reason: card.en);
        WordStep? wordStep;
        for (final step in lesson!.steps) {
          if (step is WordStep) {
            wordStep = step;
            break;
          }
        }
        expect(wordStep, isNotNull);
        final taught = wordStep!.displayItems[card.wordIndex].en;
        expect(
          taught.toLowerCase(),
          card.en.toLowerCase(),
          reason: 'tap ${card.en} must open that same word',
        );
      }
    }
  });
}
