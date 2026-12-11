import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_fonts.dart';
import '../../core/theme/app_theme.dart';
import '../../data/providers.dart';
import '../../widgets/star_wallet.dart';

class GardenPage extends ConsumerWidget {
  const GardenPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rewards = ref.watch(rewardsProvider);
    return DecoratedBox(
      decoration: const BoxDecoration(gradient: AppColors.kidGradient),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Row(
                children: [
                  Text(
                    '🌼',
                    style: AppFonts.display(fontSize: 32),
                  ),
                  const Spacer(),
                  StarWallet(stars: rewards.valueOrNull?.starsTotal ?? 0),
                ],
              ),
              const SizedBox(height: 24),
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppColors.mint300.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(AppRadii.xl),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '贴纸花园即将开放\n先去完成一课收集星星吧',
                    textAlign: TextAlign.center,
                    style: AppFonts.parent(
                      fontSize: 16,
                      color: AppColors.ink700,
                      height: 1.5,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
