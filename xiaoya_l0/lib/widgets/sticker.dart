import 'package:flutter/material.dart';

import '../core/picture_book.dart';
import '../data/repositories/activity_log.dart';
import 'story.dart';

const lessonStickers = {
  'stk_u_a2': ('🪁', 'kite'),
  'stk_u_a3': ('🦓', 'zebra'),
  'stk_toys': ('🥁', 'drum'),
  'stk_numbers': ('3️⃣', 'three'),
  'stk_sea': ('🐬', 'dolphin'),
  'stk_home': ('🔑', 'key'),
  'stk_shapes': ('💙', 'heart'),
  'stk_garden': ('🦋', 'butterfly'),
  'stk_feelings': ('😊', 'happy'),
  'stk_sky': ('🌈', 'rainbow'),
  'stk_veg': ('🥕', 'carrot'),
  'stk_people': ('🧑‍🚀', 'astronaut'),
  'stk_birds': ('🦉', 'owl'),
  'stk_school': ('✏️', 'pencil'),
  'stk_places': ('🏰', 'castle'),
  'stk_sports': ('🏀', 'basketball'),
  'stk_a1': ('🅰️', 'A'),
  'stk_farm': ('🐮', 'cow'),
  'stk_food': ('🍞', 'bread'),
  'stk_body': ('👃', 'nose'),
  'stk_fruits': ('🍎', 'apple'),
  'stk_clothes': ('👕', 'shirt'),
  'stk_transport': ('🚌', 'bus'),
  'stk_colors': ('🔴', 'red'),
};
const prizeWords = {
  'grow': 'sunflower',
  'pets': 'dog',
  'lunch': 'sandwich',
  'weather': 'sun',
  'feel': 'happy',
  'night': 'moon',
  'peek': 'cloud',
  'feed': 'strawberry',
  'sea': 'whale',
  'train': 'train',
  'tidy': 'robot',
  'dress': 'scarf',
  'where': 'ball',
  'count': 'chick',
  'balloons': 'balloon',
  'bear': 'teddy bear',
};

String stickerSound(String id) {
  final game = id.replaceFirst('play_', '');
  if (game == 'echo') return 'audio/adventures/jump.wav';
  if (game == 'shapes') return 'audio/studio/shape_done.wav';
  if (id == 'bear') return bookAudio('bear');
  return bookAudio(lessonStickers[id]?.$2 ?? prizeWords[game] ?? 'Great job');
}

class GardenSticker extends StatelessWidget {
  const GardenSticker(this.id, {super.key});
  final String id;
  @override
  Widget build(BuildContext context) {
    if (id == 'bear') return const Friend(bear: true);
    final game = id.replaceFirst('play_', '');
    return FittedBox(
      fit: BoxFit.contain,
      child: Text(
        lessonStickers[id]?.$1 ?? prizes[game] ?? '⭐',
        style: const TextStyle(
          fontSize: 90,
          height: 1.16,
          decoration: TextDecoration.none,
          shadows: [
            Shadow(color: Colors.white, blurRadius: 7),
            Shadow(
              color: Color(0x441c4429),
              offset: Offset(1, 6),
              blurRadius: 7,
            ),
          ],
        ),
      ),
    );
  }
}
