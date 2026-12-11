import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';

class StageDots extends StatelessWidget {
  const StageDots({
    super.key,
    required this.total,
    required this.current,
    this.completedThrough = -1,
  });

  final int total;
  final int current;
  final int completedThrough;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(total, (i) {
        final isNow = i == current;
        final isDone = i <= completedThrough || i < current;
        final size = isNow ? 16.0 : 12.0;
        final color = isNow
            ? AppColors.coral500
            : isDone
                ? AppColors.teal400
                : AppColors.sky100;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          margin: const EdgeInsets.symmetric(horizontal: 5),
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            boxShadow: isNow
                ? [
                    BoxShadow(
                      color: AppColors.coral400.withValues(alpha: 0.55),
                      blurRadius: 10,
                      spreadRadius: 1,
                    ),
                  ]
                : null,
          ),
        );
      }),
    );
  }
}

class ProgressSoftDots extends StatelessWidget {
  const ProgressSoftDots({
    super.key,
    required this.filled,
    required this.total,
  });

  final int filled;
  final int total;

  @override
  Widget build(BuildContext context) {
    final n = total.clamp(1, 6);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text('☀️', style: TextStyle(fontSize: 18)),
        const SizedBox(width: 8),
        ...List.generate(n, (i) {
          final done = i < filled;
          final now = i == filled && filled < n;
          return Container(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            width: now ? 14 : 10,
            height: now ? 14 : 10,
            decoration: BoxDecoration(
              color: done
                  ? AppColors.teal400
                  : now
                      ? AppColors.coral500
                      : AppColors.sky100,
              shape: BoxShape.circle,
            ),
          );
        }),
      ],
    );
  }
}
