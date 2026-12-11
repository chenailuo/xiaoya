import 'package:flutter/material.dart';

/// Type roles from UI 规范.
///
/// Self-host: drop OFL Fredoka/Nunito into `assets/fonts/` and declare under
/// `flutter.fonts` in pubspec. **As of 2026-12-12 fonts were not bundled**
/// (egress fetch failed); named families fall through to system rounded /
/// PingFang via [fontFamilyFallback]. Do not pull Noto Sans SC full CJK
/// on disk-tight machines — parent copy keeps PingFang.
abstract final class AppFonts {
  static const displayFamily = 'Fredoka';
  static const kidFamily = 'Nunito';
  static const parentFamily = 'Noto Sans SC';

  static const _displayFallback = <String>[
    'SF Pro Rounded',
    '.SF Compact Rounded',
    'Arial Rounded MT Bold',
    'PingFang SC',
    'Hiragino Sans GB',
    'sans-serif',
  ];

  static const _kidFallback = <String>[
    'SF Pro Rounded',
    'Nunito',
    'PingFang SC',
    'Hiragino Sans GB',
    'sans-serif',
  ];

  static const _parentFallback = <String>[
    'PingFang SC',
    'Hiragino Sans GB',
    'Noto Sans CJK SC',
    'Nunito',
    'sans-serif',
  ];

  static TextStyle display({
    double fontSize = 28,
    FontWeight fontWeight = FontWeight.w600,
    Color? color,
    double? height,
  }) {
    return TextStyle(
      fontFamily: displayFamily,
      fontFamilyFallback: _displayFallback,
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
    );
  }

  static TextStyle kid({
    double fontSize = 16,
    FontWeight fontWeight = FontWeight.w700,
    Color? color,
  }) {
    return TextStyle(
      fontFamily: kidFamily,
      fontFamilyFallback: _kidFallback,
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
    );
  }

  static TextStyle parent({
    double fontSize = 15,
    FontWeight fontWeight = FontWeight.w500,
    Color? color,
    double? height,
  }) {
    return TextStyle(
      fontFamily: parentFamily,
      fontFamilyFallback: _parentFallback,
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
    );
  }
}
