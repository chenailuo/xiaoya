import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../data/providers.dart';

class KidShell extends ConsumerWidget {
  const KidShell({super.key, required this.navigationShell});
  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final labels =
        ref.watch(profileProvider).valueOrNull?.childTextLabels ?? false;
    const tabs = <_TabSpec>[
      _TabSpec(Icons.home_rounded, '今天'),
      _TabSpec(Icons.sports_esports_rounded, '玩玩'),
      _TabSpec(Icons.local_florist_rounded, '花园'),
    ];

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColors.surface.withValues(alpha: 0.98),
          boxShadow: [
            BoxShadow(
              color: AppColors.sky500.withValues(alpha: 0.12),
              blurRadius: 20,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: labels ? 78 : 72,
            child: Row(
              children: [
                for (var i = 0; i < tabs.length; i++)
                  Expanded(
                    child: InkWell(
                      onTap: () => navigationShell.goBranch(
                        i,
                        initialLocation: i == navigationShell.currentIndex,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: navigationShell.currentIndex == i
                                  ? AppColors.sky100
                                  : Colors.transparent,
                              borderRadius:
                                  BorderRadius.circular(AppRadii.md),
                            ),
                            child: Icon(
                              tabs[i].icon,
                              size: 28,
                              color: navigationShell.currentIndex == i
                                  ? AppColors.coral500
                                  : AppColors.ink300,
                            ),
                          ),
                          if (labels) ...[
                            const SizedBox(height: 2),
                            Text(
                              tabs[i].label,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: navigationShell.currentIndex == i
                                    ? AppColors.coral500
                                    : AppColors.ink300,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                // Design shows a 4th video tab; V1 keeps it as inert placeholder.
                Expanded(
                  child: Opacity(
                    opacity: 0.35,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(10),
                          child: Icon(
                            Icons.tv_rounded,
                            size: 28,
                            color: AppColors.ink300,
                          ),
                        ),
                        if (labels)
                          const Text(
                            '动画',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.ink300,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TabSpec {
  const _TabSpec(this.icon, this.label);
  final IconData icon;
  final String label;
}
