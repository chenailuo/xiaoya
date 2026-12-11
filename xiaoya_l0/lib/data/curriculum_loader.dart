import 'dart:convert';

import 'package:flutter/services.dart';

import '../core/constants.dart';
import 'models/course_pack.dart';

class CurriculumBundle {
  CurriculumBundle({required this.pack, required this.order});
  final CoursePack pack;
  final LessonOrder order;
}

class CurriculumLoader {
  Future<CurriculumBundle> load() async {
    final packRaw =
        await rootBundle.loadString(AppConstants.curriculumAsset);
    final orderRaw =
        await rootBundle.loadString(AppConstants.lessonOrderAsset);
    final pack = CoursePack.fromJson(
      jsonDecode(packRaw) as Map<String, dynamic>,
    );
    final order = LessonOrder.fromJson(
      jsonDecode(orderRaw) as Map<String, dynamic>,
    );
    return CurriculumBundle(pack: pack, order: order);
  }
}
