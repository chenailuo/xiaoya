import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/picture_book.dart';
import 'picture.dart';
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

  static List<String> _candidates(String relative) {
    final normalized = relative.startsWith('assets/')
        ? relative
        : 'assets/$relative';
    final out = <String>[normalized];
    if (normalized.endsWith('.webp')) {
      final stem = normalized.substring(0, normalized.length - 5);
      out.addAll(['$stem.jpg', '$stem.jpeg', '$stem.png']);
    } else if (normalized.endsWith('.jpg') || normalized.endsWith('.jpeg')) {
      final stem = normalized.contains('.')
          ? normalized.substring(0, normalized.lastIndexOf('.'))
          : normalized;
      out.addAll(['$stem.webp', '$stem.png']);
    } else if (normalized.endsWith('.png')) {
      final stem = normalized.substring(0, normalized.length - 4);
      out.addAll(['$stem.jpg', '$stem.webp']);
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final p = path;
    if (p == null || p.isEmpty) return _fallback();
    if (p.startsWith('picture:')) return Picture(p.substring(8));
    if (p.contains('images/words/')) {
      final key = p.split('/').last.split('.').first;
      if (key.startsWith('letter_')) {
        return Picture(key.substring(7).toUpperCase());
      }
      if (swatches.containsKey(key) || pictures.containsKey(key)) {
        return Picture(key);
      }
    }
    if (p.contains('images/units/')) {
      final key = p.split('/').last.split('.').first;
      for (final topic in topics) {
        if (topic.id == key) return Picture(topic.icon);
      }
    }
    final candidates = _candidates(p);
    return _TryAssets(candidates: candidates, fit: fit, fallback: _fallback());
  }

  Widget _fallback() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.sky100, AppColors.mint300.withValues(alpha: 0.7)],
        ),
        borderRadius: BorderRadius.circular(AppRadii.md),
      ),
      alignment: Alignment.center,
      child: Text(label ?? '🐥', style: const TextStyle(fontSize: 48)),
    );
  }
}

class _TryAssets extends StatefulWidget {
  const _TryAssets({
    required this.candidates,
    required this.fit,
    required this.fallback,
  });

  final List<String> candidates;
  final BoxFit fit;
  final Widget fallback;

  @override
  State<_TryAssets> createState() => _TryAssetsState();
}

class _TryAssetsState extends State<_TryAssets> {
  int _i = 0;

  @override
  Widget build(BuildContext context) {
    if (_i >= widget.candidates.length) return widget.fallback;
    final asset = widget.candidates[_i];
    return Image.asset(
      asset,
      fit: widget.fit,
      errorBuilder: (context, error, stackTrace) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) setState(() => _i += 1);
        });
        return widget.fallback;
      },
    );
  }
}
