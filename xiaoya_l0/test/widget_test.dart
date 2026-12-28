import 'package:flutter_test/flutter_test.dart';
import 'package:l0learn/data/curriculum_loader.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('curriculum JSON loads 100 lessons in order', () async {
    final bundle = await CurriculumLoader().load();
    expect(bundle.pack.packId, 'l0_base');
    expect(bundle.pack.units.map((u) => u.unitId), [
      'u_body',
      'u_a1',
      'u_colors',
      'u_farm',
      'u_a2',
      'u_fruits',
      'u_food',
      'u_a3',
      'u_clothes',
      'u_transport',
      'toys',
      'numbers',
      'sea',
      'home',
      'shapes',
      'garden',
      'feelings',
      'sky',
      'veg',
      'people',
      'birds',
      'school',
      'places',
      'sports',
    ]);
    expect(bundle.order.sequence.length, 100);
    expect(bundle.order.sequence.first.lessonId, 'u_body_l1');
    // Letters stay interleaved after body, not clustered at the start.
    expect(bundle.order.sequence[5].lessonId, 'u_a1_l1');
    expect(bundle.order.sequence.last.lessonId, 'sports_l4');
    expect(bundle.pack.findLesson('u_body_l1')?.steps.length, 5);
    expect(bundle.pack.findLesson('u_food_l1')?.steps.length, 5);
  });
}
