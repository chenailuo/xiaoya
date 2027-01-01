import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class PrivacyButton extends StatelessWidget {
  const PrivacyButton({super.key});
  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerRight,
    child: TextButton.icon(
      icon: const Icon(Icons.privacy_tip_outlined, size: 18),
      label: const Text('隐私政策'),
      onPressed: () => showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('小芽隐私政策'),
          content: SizedBox(
            width: 600,
            child: FutureBuilder<String>(
              future: rootBundle.loadString('assets/privacy.txt'),
              builder: (_, snapshot) {
                if (snapshot.hasError) return const Text('无法读取隐私政策，请重新打开。');
                if (!snapshot.hasData) return const LinearProgressIndicator();
                final sections = snapshot.requireData
                    .trim()
                    .split('\n\n')
                    .skip(1);
                return SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final section in sections) ...[
                        Text(
                          section.split('\n').first,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          section.substring(section.indexOf('\n') + 1),
                          style: const TextStyle(height: 1.55),
                        ),
                        const SizedBox(height: 16),
                      ],
                    ],
                  ),
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('关闭'),
            ),
          ],
        ),
      ),
    ),
  );
}
