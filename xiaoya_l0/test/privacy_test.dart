import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l0learn/core/sqlite_setup.dart';
import 'package:l0learn/data/db/database.dart';
import 'package:l0learn/features/parent/privacy.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setupSqliteOpeners();
  test('new profiles start with recording off', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await db.ensureSeeded();
    expect(
      (await db.select(db.profiles).getSingle()).readAloudEnabled,
      isFalse,
    );
    for (final file in Directory(
      'lib',
    ).listSync(recursive: true).whereType<File>()) {
      if (!file.path.endsWith('.dart') || file.path.contains('/parent/'))
        continue;
      expect(
        file.readAsStringSync(),
        isNot(contains('Permission.microphone.request(')),
        reason: file.path,
      );
    }
  });
  testWidgets('policy can be read offline without parent access', (t) async {
    await t.pumpWidget(
      const MaterialApp(home: Scaffold(body: PrivacyButton())),
    );
    await t.tap(find.text('隐私政策'));
    await t.pumpAndSettle();
    expect(find.text('麦克风与跟读'), findsOneWidget);
    expect(find.text('保存、撤回与删除'), findsOneWidget);
    await t.tap(find.text('关闭'));
    await t.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
  });
}
