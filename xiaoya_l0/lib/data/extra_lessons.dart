import '../core/picture_book.dart';
import 'models/course_pack.dart';

// Keep the original lesson IDs and use the same offline illustrations and
// pronunciations as the book. Each group is one two- or three-word session.
const extraGroups = <String, List<String>>{
  'u_a2': ['I J K', 'L M N', 'O P Q'],
  'u_a3': ['R S T', 'U V W', 'X Y Z'],
  'toys': [
    'ball kite robot',
    'balloon puzzle yo-yo',
    'drum violin guitar',
    'teddy_bear trumpet yarn',
  ],
  'numbers': ['one two three', 'four five', 'six seven eight', 'nine ten'],
  'sea': [
    'fish whale dolphin',
    'crab turtle seal',
    'shark octopus jellyfish',
    'squid shrimp lobster',
  ],
  'home': [
    'chair bed sofa',
    'door window key',
    'toothbrush soap mirror',
    'spoon bowl cup',
  ],
  'shapes': [
    'circle square triangle',
    'oval rectangle',
    'diamond heart star',
    'crescent hexagon',
  ],
  'garden': [
    'bee butterfly ladybug',
    'ant snail caterpillar',
    'tree leaf flower',
    'mushroom sunflower grass',
  ],
  'feelings': [
    'happy sad angry',
    'sleepy scared surprised',
    'hot cold sick',
    'shy silly excited',
  ],
  'sky': [
    'sun moon star',
    'rain cloud rainbow',
    'wind snow snowman',
    'mountain island earth',
  ],
  'veg': [
    'carrot corn potato',
    'tomato cucumber broccoli',
    'onion garlic eggplant',
    'peas pepper lettuce',
  ],
  'people': [
    'baby boy girl',
    'grandma grandpa teacher',
    'doctor farmer cook',
    'artist astronaut firefighter',
  ],
  'birds': [
    'chick turkey rooster',
    'owl eagle parrot',
    'peacock swan flamingo',
    'penguin dove goose',
  ],
  'school': [
    'book pen pencil',
    'paintbrush crayon paper',
    'ruler scissors notebook',
    'magnifying_glass paper_clip calculator',
  ],
  'places': [
    'house school hospital',
    'tent castle beach',
    'bridge fountain stadium',
    'hotel factory post_office',
  ],
  'sports': [
    'soccer basketball tennis',
    'baseball badminton ping-pong',
    'swimming running cycling',
    'skiing skating surfing',
  ],
};
const extendedOrder = [
  'u_body',
  'u_a1',
  'u_colors',
  'u_farm',
  'u_a2',
  'u_fruits',
  'u_food',
  'u_a3',
  'u_clothes',
  'u_transport',
  'toys',
  'numbers',
  'sea',
  'home',
  'shapes',
  'garden',
  'feelings',
  'sky',
  'veg',
  'people',
  'birds',
  'school',
  'places',
  'sports',
];

Unit extraUnit(String id) {
  final alphabet = id == 'u_a2' || id == 'u_a3';
  final topic = topics.firstWhere((t) => t.id == (alphabet ? 'u_a1' : id));
  final groups = extraGroups[id]!;
  final title = alphabet ? (id == 'u_a2' ? 'I–Q' : 'R–Z') : topic.name;
  final icon = 'images/units/${topic.id}.webp';
  WordItem item(String w) {
    final example = examples[w];
    return WordItem(
      id: w,
      en: w,
      image: 'picture:$w',
      audio: bookAudio(w),
      example: example == null ? null : item(example),
    );
  }

  final lessons = <Lesson>[];
  for (final (i, group) in groups.indexed) {
    final words = group
        .split(' ')
        .map((w) => item(w.replaceAll('_', ' ')))
        .toList();
    final flip = i == 1;
    final cards = [
      for (final w in words)
        <String, dynamic>{
          'id': w.id,
          'image': w.image,
          'audio': w.audio,
          'en': w.en,
        },
    ];
    final game = GameStep(
      gameType: flip
          ? 'flip_cards'
          : i == 3
          ? 'drag_match'
          : 'match_pairs',
      config: flip ? {'pairs': cards} : {'left': cards, 'right': cards},
    );
    lessons.add(
      Lesson(
        lessonId: '${id}_l${i + 1}',
        order: i + 1,
        kind: alphabet ? 'alphabet' : 'new_word',
        titleEn: words.map((w) => w.en).join(', '),
        steps: [
          IntroStep(
            audio: alphabet
                ? 'audio/prompts/letters_time.wav'
                : 'audio/prompts/lets_learn.wav',
            image: icon,
          ),
          alphabet
              ? WordStep(mode: 'alphabet', letters: words)
              : WordStep(words: words),
          ReadAloudStep(
            targets: [
              for (final w in words)
                ReadTarget(en: w.en, image: w.image, audio: w.audio),
            ],
          ),
          game,
          RewardStep(
            stars: 1,
            sticker: i == groups.length - 1 ? 'stk_$id' : null,
            encourageAudio: 'audio/book/great_job.wav',
          ),
        ],
      ),
    );
  }
  return Unit(
    unitId: id,
    type: alphabet ? 'alphabet' : 'vocabulary',
    title: title,
    titleZh: alphabet ? '字母 $title' : title,
    icon: icon,
    lessons: lessons,
  );
}
