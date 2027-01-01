import 'privacy.dart';

import 'dart:math';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_fonts.dart';
import '../../core/theme/app_theme.dart';

class ParentGatePage extends StatefulWidget {
  const ParentGatePage({super.key, this.redirectTo = '/parent/plan'});
  final String redirectTo;

  @override
  State<ParentGatePage> createState() => _ParentGatePageState();
}

class _ParentGatePageState extends State<ParentGatePage> {
  late int _a;
  late int _b;
  final _controller = TextEditingController();
  int _fails = 0;
  DateTime? _cooldownUntil;
  String? _error;

  @override
  void initState() {
    super.initState();
    _roll();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _roll() {
    final r = Random();
    _a = 10 + r.nextInt(40);
    _b = 10 + r.nextInt(40);
  }

  void _submit() {
    final now = DateTime.now();
    if (_cooldownUntil != null && now.isBefore(_cooldownUntil!)) {
      setState(() => _error = '请稍后再试');
      return;
    }
    final ans = int.tryParse(_controller.text.trim());
    if (ans == _a + _b) {
      context.go(widget.redirectTo);
      return;
    }
    _fails++;
    _controller.clear();
    if (_fails >= AppConstants.parentGateMaxFails) {
      _cooldownUntil = now.add(
        const Duration(seconds: AppConstants.parentGateCooldownSeconds),
      );
      _fails = 0;
      setState(() => _error = '答错多次，请休息一会儿再回来');
    } else {
      setState(() {
        _error = '再试一次';
        _roll();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: buildParentTheme(),
      child: Scaffold(
        backgroundColor: AppColors.surfaceSoft,
        appBar: AppBar(
          title: const Text('家长验证'),
          leading: IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => context.go('/today'),
          ),
        ),
        body: Padding(
          padding: const EdgeInsets.all(24),
          child: ListView(
            children: [
              Text(
                '请计算：$_a + $_b = ?',
                style: AppFonts.kid(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: AppColors.ink900,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '这是为了确认是大人在操作。',
                style: AppFonts.parent(color: AppColors.ink500),
              ),
              const SizedBox(height: 24),
              TextField(
                controller: _controller,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: AppColors.surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadii.md),
                  ),
                  hintText: '答案',
                ),
                onSubmitted: (_) => _submit(),
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(
                  _error!,
                  style: const TextStyle(color: AppColors.coral600),
                ),
              ],
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _submit,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.teal600,
                  minimumSize: const Size.fromHeight(52),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadii.md),
                  ),
                ),
                child: const Text('进入'),
              ),
              const PrivacyButton(),
            ],
          ),
        ),
      ),
    );
  }
}
