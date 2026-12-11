import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';

class SafeAssetImage extends StatelessWidget {
  const SafeAssetImage({
    super.key,
    required this.path,
    this.fit = BoxFit.cover,
    this.label,
  });

  /// Relative to assets/ or already prefixed with assets/
  final String? path;
  final BoxFit fit;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final p = path;
    if (p == null || p.isEmpty) return _fallback();
    final asset = p.startsWith('assets/') ? p : 'assets/$p';
    return Image.asset(
      asset,
      fit: fit,
      errorBuilder: (context, error, stackTrace) => _fallback(),
    );
  }

  Widget _fallback() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.sky100,
            AppColors.mint300.withValues(alpha: 0.7),
          ],
        ),
        borderRadius: BorderRadius.circular(AppRadii.md),
      ),
      alignment: Alignment.center,
      child: Text(
        label ?? '🐥',
        style: const TextStyle(fontSize: 48),
      ),
    );
  }
}
