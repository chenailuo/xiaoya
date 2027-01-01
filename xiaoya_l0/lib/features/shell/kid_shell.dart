import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../widgets/story.dart';
import '../../data/providers.dart';
import '../play/quiz.dart';

class KidShell extends ConsumerWidget {
  const KidShell({super.key, required this.navigationShell});
  final StatefulNavigationShell navigationShell;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = navigationShell.currentIndex;
    final plan = ref.watch(todayPlanProvider).valueOrNull;
    final labels =
        plan?.childTextLabels == true &&
        MediaQuery.sizeOf(context).height > 480;
    void open(int i) {
      ref.read(bookVoice).stop();
      ref.read(lastWord.notifier).state = null;
      navigationShell.goBranch(i);
      if (i == 3) ref.read(bookVoice).playAsset('audio/studio/cinema.wav');
      if (i == 1) ref.read(bookVoice).playAsset('audio/book/tap_a_picture.wav');
    }

    Widget tab(int i, IconData icon, String label) {
      final selected =
          current ==
          (i == 5
              ? 3
              : i == 3
              ? -1
              : i);
      final button = Semantics(
        selected: selected,
        child: Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              width: 3,
              color: selected ? const Color(0xff22576c) : Colors.transparent,
            ),
          ),
          child: StoryButton(
            icon,
            label,
            () {
              if (i >= 6) {
                ref.read(bookVoice).stop();
                context.push(i == 6 ? '/write' : '/songs');
                return;
              }
              if (i == 4) {
                ref.read(bookVoice).stop();
                ref.read(lastWord.notifier).state = null;
                context.push('/adventures');
                return;
              }
              if (i == 3) {
                startQuiz(context, ref);
                return;
              }
              if (!selected) {
                open(i == 5 ? 3 : i);
                return;
              }
              if (i == 1) {
                ref.read(bookVoice).playAsset('audio/book/tap_a_picture.wav');
              }
              if (i == 2) {
                ref.read(bookVoice).playAsset('audio/book/great_job.wav');
              }
              if (i == 5) {
                ref.read(bookVoice).playAsset('audio/studio/cinema.wav');
              }
              if (i == 0) {
                ref.read(bookVoice).playAsset('audio/prompts/hello.wav');
              }
            },
            size: i == 4 ? 76 : 64,
            color: const [
              Color(0xff509ace),
              Color(0xff16ab9c),
              Color(0xffe97394),
              Color(0xffff7747),
              Color(0xff8662d7),
              Color(0xfff05974),
              Color(0xffe79a23),
              Color(0xffce52a2),
            ][i],
          ),
        ),
      );
      if (!labels) return button;
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          button,
          ExcludeSemantics(
            child: Text(
              i == 5 ? '放映厅' : label,
              style: TextStyle(
                color: selected
                    ? const Color(0xff164363)
                    : const Color(0xff4f748b),
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      );
    }

    return Scaffold(
      body: Column(
        children: [
          Expanded(child: navigationShell),
          if (plan?.softCapHit != true)
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: SizedBox(
                    width: MediaQuery.sizeOf(context).width
                        .clamp(616, 870)
                        .toDouble(),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        tab(0, Icons.home_rounded, '今天'),
                        tab(1, Icons.menu_book_rounded, '点读'),
                        tab(4, Icons.auto_awesome_rounded, '互动乐园'),
                        if (plan?.localVideoEnabled != false)
                          tab(5, Icons.smart_display_rounded, '小芽放映厅'),
                        tab(6, Icons.edit_rounded, '学写字'),
                        tab(7, Icons.music_note_rounded, '儿歌'),
                        tab(3, Icons.headphones_rounded, '听音选图'),
                        tab(2, Icons.local_florist_rounded, '花园'),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
