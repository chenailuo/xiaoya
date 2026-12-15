import 'package:flutter_test/flutter_test.dart';
import 'package:l0learn/data/curriculum_loader.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('curriculum JSON loads 23 lessons in order', () async {
    final bundle = await CurriculumLoader().load();
    expect(bundle.pack.packId, 'l0_base');
    expect(bundle.pack.units.map((u) => u.unitId),
        ['u_body', 'u_a1', 'u_colors', 'u_farm', 'u_fruits']);
    expect(bundle.order.sequence.length, 23);
    expect(bundle.order.sequence.first.lessonId, 'u_body_l1');
    expect(bundle.order.sequence.last.lessonId, 'u_fruits_l5');
    expect(bundle.pack.findLesson('u_body_l1')?.steps.length, 5);
  });
}
