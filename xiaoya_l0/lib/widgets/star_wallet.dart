import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_fonts.dart';
import '../core/theme/app_theme.dart';

class StarWallet extends StatelessWidget {
  const StarWallet({super.key, required this.stars});

  final int stars;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(AppRadii.pill),
        boxShadow: [
          BoxShadow(
            color: AppColors.sky500.withValues(alpha: 0.12),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('★', style: TextStyle(color: AppColors.star, fontSize: 20)),
          const SizedBox(width: 6),
          Text(
            '$stars',
            style: AppFonts.kid(
              fontWeight: FontWeight.w800,
              fontSize: 18,
              color: AppColors.ink900,
            ),
          ),
        ],
      ),
    );
  }
}
