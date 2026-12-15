import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_fonts.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/safe_asset_image.dart';

/// V1 placeholder for the 4th tab — videos stay off until assets/compliance ready.
class VideosPage extends StatelessWidget {
  const VideosPage({super.key});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(gradient: AppColors.kidGradient),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
          child: Column(
            children: [
              Row(
                children: [
                  Text('🎬', style: AppFonts.display(fontSize: 28)),
                  const SizedBox(width: 8),
                  Text(
                    '动画',
                    style: AppFonts.display(
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                      color: AppColors.ink900,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadii.xl),
                ),
                child: Column(
                  children: [
                    const SizedBox(
                      width: 120,
                      height: 120,
                      child: SafeAssetImage(
                        path: 'images/mascot/chick_wave.webp',
                        label: '🐥',
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      '动画马上就来',
                      style: AppFonts.display(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink900,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '先去「今天」学单词、跟读，\n再来「玩玩」做小游戏吧',
                      textAlign: TextAlign.center,
                      style: AppFonts.parent(
                        color: AppColors.ink500,
                        fontSize: 15,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}
