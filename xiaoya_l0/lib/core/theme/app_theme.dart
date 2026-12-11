import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_fonts.dart';

abstract final class AppRadii {
  static const sm = 12.0;
  static const md = 20.0;
  static const lg = 28.0;
  static const xl = 36.0;
  static const pill = 999.0;
}

abstract final class AppTouch {
  static const min = 64.0;
  static const kid = 80.0;
  static const kidIpad = 96.0;

  static double kidCta(BuildContext context) {
    final w = MediaQuery.sizeOf(context).shortestSide;
    return w >= 600 ? kidIpad : kid;
  }
}

ThemeData buildKidTheme() {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.sky500,
      primary: AppColors.coral500,
      secondary: AppColors.teal600,
      surface: AppColors.surface,
      brightness: Brightness.light,
    ),
    scaffoldBackgroundColor: AppColors.bgTop,
  );
  return base.copyWith(
    textTheme: base.textTheme.copyWith(
      displayLarge: AppFonts.display(fontSize: 40, color: AppColors.ink900),
      displayMedium: AppFonts.display(fontSize: 32, color: AppColors.ink900),
      headlineMedium: AppFonts.display(fontSize: 26, color: AppColors.ink900),
      titleLarge: AppFonts.display(fontSize: 22, color: AppColors.ink900),
      bodyLarge: AppFonts.kid(fontSize: 16, color: AppColors.ink900),
      bodyMedium: AppFonts.kid(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: AppColors.ink700,
      ),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      foregroundColor: AppColors.ink900,
      titleTextStyle: AppFonts.kid(
        fontSize: 20,
        fontWeight: FontWeight.w800,
        color: AppColors.ink900,
      ),
    ),
  );
}

ThemeData buildParentTheme() {
  final base = buildKidTheme();
  return base.copyWith(
    textTheme: base.textTheme.copyWith(
      bodyLarge: AppFonts.parent(fontSize: 16, color: AppColors.ink900),
      bodyMedium: AppFonts.parent(fontSize: 14, color: AppColors.ink700),
      titleLarge: AppFonts.parent(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: AppColors.ink900,
      ),
    ),
  );
}
