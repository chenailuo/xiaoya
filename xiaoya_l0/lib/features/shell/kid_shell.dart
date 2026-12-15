import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';

class KidShell extends StatelessWidget {
  const KidShell({super.key, required this.navigationShell});
  final StatefulNavigationShell navigationShell;

  static const _tabs = <_TabSpec>[
    _TabSpec(Icons.home_rounded, '今天'),
    _TabSpec(Icons.sports_esports_rounded, '玩玩'),
    _TabSpec(Icons.local_florist_rounded, '花园'),
    _TabSpec(Icons.tv_rounded, '动画'),
  ];

  @override
  Widget build(BuildContext context) {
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
            height: 78,
            child: Row(
              children: [
                for (var i = 0; i < _tabs.length; i++)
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
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: navigationShell.currentIndex == i
                                  ? AppColors.sky100
                                  : Colors.transparent,
                              borderRadius:
                                  BorderRadius.circular(AppRadii.md),
                            ),
                            child: Icon(
                              _tabs[i].icon,
                              size: 26,
                              color: navigationShell.currentIndex == i
                                  ? AppColors.coral500
                                  : AppColors.ink300,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _tabs[i].label,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: navigationShell.currentIndex == i
                                  ? AppColors.coral500
                                  : AppColors.ink300,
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
