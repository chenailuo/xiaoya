import 'package:flutter/material.dart';

/// Offline-friendly type styles. Prefer these over runtime GoogleFonts fetch
/// so tests / first launch never block on network. Visual still maps to
/// Fredoka / Nunito / Noto Sans SC roles from the UI spec.
abstract final class AppFonts {
  static TextStyle display({
    double fontSize = 28,
    FontWeight fontWeight = FontWeight.w600,
    Color? color,
    double? height,
  }) {
    return TextStyle(
      fontFamily: 'Nunito',
      fontFamilyFallback: const [
        'Fredoka',
        'PingFang SC',
        'Hiragino Sans GB',
        'sans-serif',
      ],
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
      fontFamily: 'Nunito',
      fontFamilyFallback: const ['PingFang SC', 'sans-serif'],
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
      fontFamily: 'Noto Sans SC',
      fontFamilyFallback: const [
        'Nunito',
        'PingFang SC',
        'Hiragino Sans GB',
        'sans-serif',
      ],
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
    );
  }
}
