import 'dart:ffi';
import 'dart:io';

import 'package:sqlite3/open.dart';

/// Bind Dart sqlite3 to the OS library on Apple platforms so we don't need
/// the `sqlite3_flutter_libs` CocoaPod (which downloads sqlite.org sources).
void setupSqliteOpeners() {
  if (Platform.isIOS) {
    open.overrideFor(OperatingSystem.iOS, DynamicLibrary.process);
  } else if (Platform.isMacOS) {
    open.overrideFor(
      OperatingSystem.macOS,
      () => DynamicLibrary.open('/usr/lib/libsqlite3.dylib'),
    );
  }
}
