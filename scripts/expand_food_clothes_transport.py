#!/usr/bin/env python3
"""Append Food / Clothes / Transport units to L0 curriculum JSON + TTS CSV.

Idempotent: re-running replaces the three units if they already exist.
App reads xiaoya_l0/assets/curriculum/; content/v1 is the authoring copy.
"""
from __future__ import annotations

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]

UNITS = [
    {
        "unitId": "u_food",
        "title": "Food",
        "titleZh": "食物",
        "scene": "images/scenes/scene_food.webp",
        "sticker": "stk_food",
        "words": [
            ("milk", "牛奶"),
            ("bread", "面包"),
            ("rice", "米饭"),
            ("cake", "蛋糕"),
            ("juice", "果汁"),
            ("cookie", "饼干"),
            ("cheese", "奶酪"),
            ("water", "水"),
        ],
    },
    {
        "unitId": "u_clothes",
        "title": "Clothes",
        "titleZh": "衣物",
        "scene": "images/scenes/scene_clothes.webp",
        "sticker": "stk_clothes",
        "words": [
            ("hat", "帽子"),
            ("shoe", "鞋子"),
            ("shirt", "衬衫"),
            ("pants", "裤子"),
            ("sock", "袜子"),
            ("coat", "外套"),
            ("dress", "连衣裙"),
            ("scarf", "围巾"),
        ],
    },
    {
        "unitId": "u_transport",
        "title": "Transport",
        "titleZh": "交通",
        "scene": "images/scenes/scene_transport.webp",
        "sticker": "stk_transport",
        "words": [
            ("car", "小汽车"),
            ("bus", "公交车"),
            ("bike", "自行车"),
            ("train", "火车"),
            ("boat", "小船"),
            ("plane", "飞机"),
            ("truck", "卡车"),
            ("taxi", "出租车"),
        ],
    },
]

# Lesson pairs: 4 new-word lessons + review of last pair (same as fruits).
PAIR_INDEXES = [(0, 1), (2, 3), (4, 5), (6, 7), (6, 7)]
GAME_TYPES = ["find_object", "flip_cards", "match_pairs", "find_object", "flip_cards"]


def word_ref(word_id: str, zh: str) -> dict:
    return {
        "id": word_id,
        "en": word_id,
        "zh": zh,
        "image": f"images/words/{word_id}.jpg",
        "audio": f"audio/words/{word_id}.mp3",
    }


def choice(word_id: str) -> dict:
    return {
        "id": word_id,
        "image": f"images/words/{word_id}.jpg",
        "audio": f"audio/words/{word_id}.mp3",
    }


def reward(sticker: str | None) -> dict:
    return {
        "type": "reward",
        "stars": 1,
        "sticker": sticker,
        "encourageAudio": "audio/rewards/great_job.mp3",
        "encourageVoiceText": "Great job!",
        "encourageCanPic": False,
    }


def build_lesson(unit: dict, order: int) -> dict:
    words = unit["words"]
    a, b = PAIR_INDEXES[order - 1]
    wa, za = words[a]
    wb, zb = words[b]
    # Distractor for find games: next unused word, else first word.
    distractor = words[(b + 1) % len(words)][0]
    if distractor in (wa, wb):
        distractor = words[(a + 2) % len(words)][0]
    game = GAME_TYPES[order - 1]
    unit_id = unit["unitId"]
    lesson_id = f"{unit_id}_l{order}"
    review = order == 5
    intro_voice = "Let's play again!" if review else "Let's learn!"
    if game == "find_object":
        game_step = {
            "type": "game",
            "gameType": "find_object",
            "config": {
                "scene": unit["scene"],
                "promptAudio": f"audio/prompts/find_{wa}.mp3",
                "promptVoiceText": f"Find the {wa}!",
                "targets": [
                    {"answer": wa, "rect": [0.35, 0.3, 0.65, 0.7]},
                ],
                "choices": [choice(wa), choice(wb), choice(distractor)],
            },
        }
    elif game == "flip_cards":
        game_step = {
            "type": "game",
            "gameType": "flip_cards",
            "config": {
                "pairs": [choice(wa), choice(wb)],
                "promptAudio": "audio/prompts/flip_match.mp3",
                "promptVoiceText": "Tap and listen!",
            },
        }
    else:
        game_step = {
            "type": "game",
            "gameType": "match_pairs",
            "config": {
                "left": [
                    {"id": wa, "image": f"images/words/{wa}.jpg"},
                    {"id": wb, "image": f"images/words/{wb}.jpg"},
                ],
                "right": [
                    {"id": wa, "audio": f"audio/words/{wa}.mp3"},
                    {"id": wb, "audio": f"audio/words/{wb}.mp3"},
                ],
                "promptAudio": "audio/prompts/match_pairs.mp3",
                "promptVoiceText": "Match the picture!",
            },
        }
    return {
        "lessonId": lesson_id,
        "order": order,
        "kind": "review" if review else "new_word",
        "titleEn": f"{wa}, {wb}",
        "steps": [
            {
                "type": "intro",
                "audio": f"audio/prompts/{lesson_id}_intro.mp3",
                "image": f"images/units/{unit_id}.jpg",
                "voiceText": intro_voice,
            },
            {
                "type": "word",
                "words": [word_ref(wa, za), word_ref(wb, zb)],
            },
            {
                "type": "read_aloud",
                "targets": [
                    {
                        "en": wa,
                        "image": f"images/words/{wa}.jpg",
                        "audio": f"audio/words/{wa}.mp3",
                    },
                    {
                        "en": wb,
                        "image": f"images/words/{wb}.jpg",
                        "audio": f"audio/words/{wb}.mp3",
                    },
                ],
            },
            game_step,
            reward(unit["sticker"] if review else None),
        ],
    }


def build_unit(spec: dict) -> dict:
    return {
        "unitId": spec["unitId"],
        "type": "vocabulary",
        "title": spec["title"],
        "titleZh": spec["titleZh"],
        "icon": f"images/units/{spec['unitId']}.jpg",
        "lessons": [build_lesson(spec, i) for i in range(1, 6)],
    }


def dump(path: Path, data: object) -> None:
    path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def merge_pack(path: Path) -> dict:
    pack = json.loads(path.read_text(encoding="utf-8"))
    new_ids = {u["unitId"] for u in UNITS}
    pack["units"] = [u for u in pack["units"] if u["unitId"] not in new_ids]
    built = [build_unit(spec) for spec in UNITS]
    pack["units"].extend(built)
    stickers = [s for s in pack.get("stickers", []) if s["id"] not in {u["sticker"] for u in UNITS}]
    for spec in UNITS:
        stickers.append(
            {
                "id": spec["sticker"],
                "image": f"images/stickers/{spec['sticker']}.jpg",
                "unlockAfterLesson": f"{spec['unitId']}_l5",
            }
        )
    pack["stickers"] = stickers
    pack["version"] = max(int(pack.get("version", 2)), 3)
    dump(path, pack)
    for unit in built:
        dump(ROOT / "content/v1/units" / f"{unit['unitId']}.json", unit)
    return pack


def merge_order(path: Path) -> None:
    order = json.loads(path.read_text(encoding="utf-8"))
    new_ids = {u["unitId"] for u in UNITS}
    seq = [item for item in order["sequence"] if item["unitId"] not in new_ids]
    for spec in UNITS:
        for i in range(1, 6):
            seq.append({"lessonId": f"{spec['unitId']}_l{i}", "unitId": spec["unitId"]})
    for i, item in enumerate(seq, start=1):
        item["index"] = i
    order["sequence"] = seq
    order["version"] = max(int(order.get("version", 2)), 3)
    dump(path, order)


def merge_csv(path: Path) -> None:
    lines = path.read_text(encoding="utf-8").splitlines()
    header, rows = lines[0], lines[1:]
    keep = []
    new_prefixes = tuple(f"{u['unitId']}_" for u in UNITS)
    new_words = {w for u in UNITS for w, _ in u["words"]}
    for row in rows:
        uid = row.split(",", 1)[0]
        if uid.startswith("w_") and uid[2:] in new_words:
            continue
        if uid.startswith("find_") and uid[5:] in new_words:
            continue
        if uid.startswith(new_prefixes) and uid.endswith("_intro"):
            continue
        keep.append(row)
    extra = []
    for spec in UNITS:
        for word, _zh in spec["words"]:
            extra.append(
                f"w_{word},{word},en-US-JennyNeural,-15%,audio/words/{word}.mp3,word,"
            )
    find_targets = []
    for spec in UNITS:
        # l1 and l4 find the first word of that pair
        find_targets.append(spec["words"][0][0])
        find_targets.append(spec["words"][6][0])
    for word in find_targets:
        extra.append(
            f"find_{word},Find the {word}!,en-US-JennyNeural,-15%,audio/prompts/find_{word}.mp3,prompt,"
        )
    for spec in UNITS:
        for i in range(1, 6):
            text = "Let's play again!" if i == 5 else "Let's learn!"
            extra.append(
                f"{spec['unitId']}_l{i}_intro,{text},en-US-JennyNeural,-15%,"
                f"audio/prompts/{spec['unitId']}_l{i}_intro.mp3,intro,{spec['unitId']}_l{i}"
            )
    path.write_text("\n".join([header, *keep, *extra]) + "\n", encoding="utf-8")


def main() -> None:
    packs = [
        ROOT / "xiaoya_l0/assets/curriculum/l0_base.json",
        ROOT / "content/v1/l0_base.json",
        ROOT / "assets/curriculum/l0_base.json",
    ]
    orders = [
        ROOT / "xiaoya_l0/assets/curriculum/lesson_order.json",
        ROOT / "content/v1/lesson_order.json",
        ROOT / "assets/curriculum/lesson_order.json",
    ]
    for p in packs:
        if p.exists():
            merge_pack(p)
            print("pack", p)
    for p in orders:
        if p.exists():
            merge_order(p)
            print("order", p)
    csv = ROOT / "content/v1/scripts/tts_utterances.csv"
    merge_csv(csv)
    print("csv", csv)
    app = json.loads((ROOT / "xiaoya_l0/assets/curriculum/l0_base.json").read_text())
    print("units", [u["unitId"] for u in app["units"]])
    print("lessons", sum(len(u["lessons"]) for u in app["units"]))


if __name__ == "__main__":
    main()
