import 'package:flutter_test/flutter_test.dart';
import 'package:l0learn/data/curriculum_loader.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('curriculum JSON loads 18 lessons in order', () async {
    final bundle = await CurriculumLoader().load();
    expect(bundle.pack.packId, 'l0_base');
    expect(bundle.order.sequence.length, 18);
    expect(bundle.order.sequence.first.lessonId, 'u_body_l1');
    expect(bundle.pack.findLesson('u_body_l1')?.steps.length, 5);
  });
}
