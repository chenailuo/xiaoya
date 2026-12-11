import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';

class BigCTA extends StatefulWidget {
  const BigCTA({
    super.key,
    required this.onPressed,
    this.icon = Icons.play_arrow_rounded,
    this.semanticLabel = '开始',
  });

  final VoidCallback? onPressed;
  final IconData icon;
  final String semanticLabel;

  @override
  State<BigCTA> createState() => _BigCTAState();
}

class _BigCTAState extends State<BigCTA> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final size = AppTouch.kidCta(context);
    return Semantics(
      button: true,
      label: widget.semanticLabel,
      child: GestureDetector(
        onTapDown: widget.onPressed == null
            ? null
            : (_) => setState(() => _pressed = true),
        onTapUp: widget.onPressed == null
            ? null
            : (_) {
                setState(() => _pressed = false);
                widget.onPressed?.call();
              },
        onTapCancel: () => setState(() => _pressed = false),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          width: size,
          height: size,
          transform: Matrix4.translationValues(0, _pressed ? 6 : 0, 0),
          decoration: BoxDecoration(
            color: AppColors.coral500,
            borderRadius: BorderRadius.circular(AppRadii.xl),
            boxShadow: [
              BoxShadow(
                color: AppColors.coral600,
                offset: Offset(0, _pressed ? 3 : 10),
              ),
              BoxShadow(
                color: AppColors.coral600.withValues(alpha: 0.28),
                blurRadius: _pressed ? 8 : 20,
                offset: Offset(0, _pressed ? 4 : 14),
              ),
            ],
          ),
          child: Icon(widget.icon, color: Colors.white, size: size * 0.45),
        ),
      ),
    );
  }
}
