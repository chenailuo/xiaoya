import 'package:flutter/material.dart';

/// Tokens aligned with design/css/tokens.css
abstract final class AppColors {
  static const sky50 = Color(0xFFEEF9FC);
  static const sky100 = Color(0xFFD7F0F7);
  static const sky300 = Color(0xFF7EC8D8);
  static const sky500 = Color(0xFF3AA8BD);

  static const teal400 = Color(0xFF3DCEB8);
  static const teal600 = Color(0xFF1F9F8C);

  static const coral400 = Color(0xFFFF8B6A);
  static const coral500 = Color(0xFFFF6F4D);
  static const coral600 = Color(0xFFE85A3A);

  static const sun300 = Color(0xFFFFE08A);
  static const sun500 = Color(0xFFFFC94A);

  static const mint300 = Color(0xFFB8EFD4);
  static const mint500 = Color(0xFF6FD4A8);

  static const ink900 = Color(0xFF2C3A4A);
  static const ink700 = Color(0xFF4A5B6C);
  static const ink500 = Color(0xFF6B7C8D);
  static const ink300 = Color(0xFFA8B4C0);

  static const surface = Color(0xFFFFFFFF);
  static const surfaceSoft = Color(0xFFF7FCFD);
  static const bgTop = Color(0xFFDFF4FA);
  static const bgBottom = Color(0xFFFFF4EA);
  static const success = Color(0xFF3CBC8D);
  static const star = Color(0xFFFFC94A);
  static const dangerSoft = Color(0xFFFFB4A8);

  static const kidGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [bgTop, bgBottom],
  );
}
