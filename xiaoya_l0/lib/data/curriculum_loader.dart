import 'dart:convert';

import 'package:flutter/services.dart';

import '../core/constants.dart';
import 'models/course_pack.dart';
import 'extra_lessons.dart';

class CurriculumBundle {
  CurriculumBundle({required this.pack, required this.order});
  final CoursePack pack;
  final LessonOrder order;
}

class CurriculumLoader {
  Future<CurriculumBundle> load() async {
    final packRaw = await rootBundle.loadString(AppConstants.curriculumAsset);
    final orderRaw = await rootBundle.loadString(AppConstants.lessonOrderAsset);
    final pack = CoursePack.fromJson(
      jsonDecode(packRaw) as Map<String, dynamic>,
    );
    final order = LessonOrder.fromJson(
      jsonDecode(orderRaw) as Map<String, dynamic>,
    );
    final byId = {for (final u in pack.units) u.unitId: u};
    for (final id in extraGroups.keys) {
      final unit = extraUnit(id);
      byId[id] = unit;
      pack.stickers.add(
        Sticker(
          id: 'stk_$id',
          image: unit.icon,
          unlockAfterLesson: unit.lessons.last.lessonId,
        ),
      );
    }
    pack.units
      ..clear()
      ..addAll(extendedOrder.map((id) => byId[id]!));
    final sequence = <LessonOrderItem>[];
    for (final u in pack.units) {
      final ids = extraGroups.containsKey(u.unitId)
          ? u.lessons.map((l) => l.lessonId)
          : order.sequence
                .where((e) => e.unitId == u.unitId)
                .map((e) => e.lessonId);
      for (final id in ids) {
        sequence.add(
          LessonOrderItem(
            index: sequence.length + 1,
            lessonId: id,
            unitId: u.unitId,
          ),
        );
      }
    }
    return CurriculumBundle(
      pack: pack,
      order: LessonOrder(
        packId: order.packId,
        version: order.version,
        sequence: sequence,
      ),
    );
  }
}
