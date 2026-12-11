import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';

class VoiceWave extends StatefulWidget {
  const VoiceWave({super.key, this.active = true, this.size = 56});

  final bool active;
  final double size;

  @override
  State<VoiceWave> createState() => _VoiceWaveState();
}

class _VoiceWaveState extends State<VoiceWave>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    if (widget.active) _c.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(covariant VoiceWave oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !_c.isAnimating) {
      _c.repeat(reverse: true);
    } else if (!widget.active && _c.isAnimating) {
      _c.stop();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          return CustomPaint(
            painter: _BarsPainter(t: widget.active ? _c.value : 0.2),
          );
        },
      ),
    );
  }
}

class _BarsPainter extends CustomPainter {
  _BarsPainter({required this.t});
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.sky500
      ..strokeCap = StrokeCap.round
      ..strokeWidth = size.width / 10;
    final midY = size.height / 2;
    final xs = [0.2, 0.4, 0.6, 0.8];
    final hs = [0.35, 0.7, 0.5, 0.85];
    for (var i = 0; i < xs.length; i++) {
      final h = size.height * (0.2 + hs[i] * (0.4 + 0.6 * t));
      final x = size.width * xs[i];
      canvas.drawLine(Offset(x, midY - h / 2), Offset(x, midY + h / 2), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _BarsPainter oldDelegate) => oldDelegate.t != t;
}
