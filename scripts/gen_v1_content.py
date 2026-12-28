#!/usr/bin/env python3
"""Generate V1 lesson pack JSON, TTS CSV, and assets_manifest samples."""
from __future__ import annotations

import csv
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def word(en: str, zh: str, theme: str) -> dict:
    wid = en.lower().replace(" ", "_")
    return {
        "id": wid,
        "en": en,
        "zh": zh,
        "image": f"images/words/{wid}.webp",
        "audio": f"audio/words/{wid}.mp3",
        "theme": theme,
    }


BODY = [
    word("eye", "眼睛", "body"),
    word("nose", "鼻子", "body"),
    word("mouth", "嘴巴", "body"),
    word("ear", "耳朵", "body"),
    word("hand", "手", "body"),
    word("foot", "脚", "body"),
    word("head", "头", "body"),
    word("arm", "胳膊", "body"),
    word("leg", "腿", "body"),
]
COLORS = [
    word("red", "红色", "colors"),
    word("blue", "蓝色", "colors"),
    word("yellow", "黄色", "colors"),
    word("green", "绿色", "colors"),
    word("orange", "橙色", "colors"),
    word("purple", "紫色", "colors"),
    word("black", "黑色", "colors"),
    word("white", "白色", "colors"),
    word("pink", "粉色", "colors"),
]
FARM = [
    word("cat", "猫", "farm"),
    word("dog", "狗", "farm"),
    word("cow", "牛", "farm"),
    word("duck", "鸭子", "farm"),
    word("pig", "猪", "farm"),
    word("sheep", "羊", "farm"),
    word("chicken", "鸡", "farm"),
    word("horse", "马", "farm"),
]
FRUITS = [
    word("banana", "香蕉", "fruits"),
    word("grape", "葡萄", "fruits"),
    word("strawberry", "草莓", "fruits"),
    word("watermelon", "西瓜", "fruits"),
    word("pear", "梨", "fruits"),
    word("peach", "桃子", "fruits"),
    word("lemon", "柠檬", "fruits"),
    word("cherry", "樱桃", "fruits"),
]
EXTRA = [
    word("apple", "苹果", "a1"),
    word("ball", "球", "a1"),
    word("egg", "鸡蛋", "a1"),
    word("fish", "鱼", "a1"),
    word("goat", "山羊", "a1"),
]
A1_LETTERS = [
    {
        "letter": "A",
        "nameAudio": "audio/words/letter_a.mp3",
        "example": "apple",
        "exampleZh": "苹果",
        "image": "images/words/apple.webp",
        "audio": "audio/words/apple.mp3",
    },
    {
        "letter": "B",
        "nameAudio": "audio/words/letter_b.mp3",
        "example": "ball",
        "exampleZh": "球",
        "image": "images/words/ball.webp",
        "audio": "audio/words/ball.mp3",
    },
    {
        "letter": "C",
        "nameAudio": "audio/words/letter_c.mp3",
        "example": "cat",
        "exampleZh": "猫",
        "image": "images/words/cat.webp",
        "audio": "audio/words/cat.mp3",
    },
    {
        "letter": "D",
        "nameAudio": "audio/words/letter_d.mp3",
        "example": "dog",
        "exampleZh": "狗",
        "image": "images/words/dog.webp",
        "audio": "audio/words/dog.mp3",
    },
    {
        "letter": "E",
        "nameAudio": "audio/words/letter_e.mp3",
        "example": "egg",
        "exampleZh": "鸡蛋",
        "image": "images/words/egg.webp",
        "audio": "audio/words/egg.mp3",
    },
    {
        "letter": "F",
        "nameAudio": "audio/words/letter_f.mp3",
        "example": "fish",
        "exampleZh": "鱼",
        "image": "images/words/fish.webp",
        "audio": "audio/words/fish.mp3",
    },
    {
        "letter": "G",
        "nameAudio": "audio/words/letter_g.mp3",
        "example": "goat",
        "exampleZh": "山羊",
        "image": "images/words/goat.webp",
        "audio": "audio/words/goat.mp3",
    },
    {
        "letter": "H",
        "nameAudio": "audio/words/letter_h.mp3",
        "example": "hand",
        "exampleZh": "手",
        "image": "images/words/hand.webp",
        "audio": "audio/words/hand.mp3",
    },
]


def strip_theme(w: dict) -> dict:
    return {k: v for k, v in w.items() if k != "theme"}


def make_vocab_lessons(unit_id: str, words: list, scene: str, sticker: str, game_types: list) -> list:
    if len(words) == 9:
        groups = [words[0:2], words[2:4], words[4:6], words[6:8], words[8:9]]
    elif len(words) == 8:
        groups = [words[0:2], words[2:4], words[4:6], words[6:8], words[6:8]]
    else:
        raise ValueError(f"unexpected word count for {unit_id}")

    lessons = []
    for i, group in enumerate(groups, 1):
        lid = f"{unit_id}_l{i}"
        kind = "review" if (len(words) == 8 and i == 5) else "new_word"
        gtype = game_types[(i - 1) % len(game_types)]
        primary = group[0]
        distractors = [w["id"] for w in words if w["id"] not in {x["id"] for x in group}][:2]

        if gtype == "find_object":
            config = {
                "scene": scene,
                "promptAudio": f"audio/prompts/find_{primary['id']}.mp3",
                "promptVoiceText": f"Find the {primary['en']}!",
                "targets": [{"answer": primary["id"], "rect": [0.35, 0.30, 0.65, 0.70]}],
                "choices": (
                    [{"id": w["id"], "image": w["image"], "audio": w["audio"]} for w in group]
                    + [
                        {
                            "id": d,
                            "image": f"images/words/{d}.webp",
                            "audio": f"audio/words/{d}.mp3",
                        }
                        for d in distractors[:1]
                    ]
                ),
            }
        elif gtype == "flip_cards":
            cards = list(group)
            if len(cards) == 1:
                review = "hand" if unit_id == "u_body" else "red"
                cards.append(next(w for w in words if w["id"] == review))
            config = {
                "pairs": [{"id": w["id"], "image": w["image"], "audio": w["audio"]} for w in cards],
                "promptAudio": "audio/prompts/flip_match.mp3",
                "promptVoiceText": "Tap and listen!",
            }
        else:
            config = {
                "left": [{"id": w["id"], "image": w["image"]} for w in group],
                "right": [{"id": w["id"], "audio": w["audio"]} for w in group],
                "promptAudio": "audio/prompts/match_pairs.mp3",
                "promptVoiceText": "Match the picture!",
            }

        steps = [
            {
                "type": "intro",
                "audio": f"audio/prompts/{lid}_intro.mp3",
                "image": f"images/units/{unit_id}.webp",
                "voiceText": "Let's learn!" if kind == "new_word" else "Let's play again!",
            },
            {"type": "word", "words": [strip_theme(w) for w in group]},
            {
                "type": "read_aloud",
                "targets": [
                    {"en": w["en"], "image": w["image"], "audio": w["audio"]} for w in group
                ],
            },
            {"type": "game", "gameType": gtype, "config": config},
            {
                "type": "reward",
                "stars": 1,
                "sticker": "bear" if lid == "u_body_l1" else sticker if i == 5 else None,
                "encourageAudio": "audio/rewards/great_job.mp3",
                "encourageVoiceText": "Great job!",
                "encourageCanPic": unit_id == "u_body" and i == 5,
            },
        ]
        lessons.append(
            {
                "lessonId": lid,
                "order": i,
                "kind": kind,
                "titleEn": ", ".join(w["en"] for w in group),
                "steps": steps,
            }
        )
    return lessons


def make_a1_lessons() -> list:
    groups = [A1_LETTERS[0:3], A1_LETTERS[3:6], A1_LETTERS[6:8]]
    lessons = []
    for i, group in enumerate(groups, 1):
        lid = f"u_a1_l{i}"
        letters = []
        for item in group:
            letters.append(
                {
                    "letter": item["letter"],
                    "nameAudio": item["nameAudio"],
                    "image": f"images/words/letter_{item['letter'].lower()}.webp",
                    "example": {
                        "en": item["example"],
                        "zh": item["exampleZh"],
                        "image": item["image"],
                        "audio": item["audio"],
                    },
                }
            )
        steps = [
            {
                "type": "intro",
                "audio": f"audio/prompts/{lid}_intro.mp3",
                "image": "images/units/u_a1.webp",
                "voiceText": "Letters time!",
            },
            {"type": "word", "mode": "alphabet", "letters": letters},
            {
                "type": "read_aloud",
                "targets": [
                    {
                        "en": item["letter"],
                        "image": f"images/words/letter_{item['letter'].lower()}.webp",
                        "audio": item["nameAudio"],
                    }
                    for item in group
                ],
            },
            {
                "type": "game",
                "gameType": "flip_cards",
                "config": {
                    "pairs": [
                        {
                            "id": item["letter"].lower(),
                            "image": f"images/words/letter_{item['letter'].lower()}.webp",
                            "audio": item["nameAudio"],
                        }
                        for item in group
                    ],
                    "promptAudio": "audio/prompts/flip_match.mp3",
                    "promptVoiceText": "Find the letter!",
                },
            },
            {
                "type": "reward",
                "stars": 1,
                "sticker": "stk_a1" if i == 3 else None,
                "encourageAudio": "audio/rewards/great_job.mp3",
                "encourageVoiceText": "Great job!",
                "encourageCanPic": False,
            },
        ]
        lessons.append(
            {
                "lessonId": lid,
                "order": i,
                "kind": "alphabet",
                "titleEn": "-".join(item["letter"] for item in group),
                "steps": steps,
            }
        )
    return lessons


def main() -> None:
    body_lessons = make_vocab_lessons(
        "u_body",
        BODY,
        "images/scenes/scene_body.webp",
        "stk_body",
        ["find_object", "flip_cards", "match_pairs", "find_object", "flip_cards"],
    )
    color_lessons = make_vocab_lessons(
        "u_colors",
        COLORS,
        "images/scenes/scene_colors.webp",
        "stk_colors",
        ["find_object", "flip_cards", "match_pairs", "find_object", "flip_cards"],
    )
    farm_lessons = make_vocab_lessons(
        "u_farm",
        FARM,
        "images/scenes/scene_farm.webp",
        "stk_farm",
        ["find_object", "flip_cards", "match_pairs", "find_object", "flip_cards"],
    )
    fruit_lessons = make_vocab_lessons(
        "u_fruits",
        FRUITS,
        "images/scenes/scene_fruits.webp",
        "stk_fruits",
        ["find_object", "flip_cards", "match_pairs", "find_object", "flip_cards"],
    )
    a1_lessons = make_a1_lessons()

    pack = {
        "packId": "l0_base",
        "version": 2,
        "displayName": "小芽 L0",
        "localeDefault": "en-US",
        "parentLocale": "zh-CN",
        "mascot": "chick",
        "defaults": {
            "paceTier": "normal",
            "dailyMinuteHints": {"easy": 10, "normal": 15, "hard": 20},
            "dailySoftCapMinutes": 120,
            "externalVideoEnabled": False,
            "localVideoEnabled": True,
            "childTextLabels": False,
        },
        "videos": {"local": [], "external": []},
        "stickers": [
            {
                "id": "stk_body",
                "image": "images/stickers/stk_body.webp",
                "unlockAfterLesson": "u_body_l5",
            },
            {
                "id": "stk_a1",
                "image": "images/stickers/stk_a1.webp",
                "unlockAfterLesson": "u_a1_l3",
            },
            {
                "id": "stk_colors",
                "image": "images/stickers/stk_colors.webp",
                "unlockAfterLesson": "u_colors_l5",
            },
            {
                "id": "stk_farm",
                "image": "images/stickers/stk_farm.webp",
                "unlockAfterLesson": "u_farm_l5",
            },
            {
                "id": "stk_fruits",
                "image": "images/stickers/stk_fruits.webp",
                "unlockAfterLesson": "u_fruits_l5",
            },
        ],
        "units": [
            {
                "unitId": "u_body",
                "type": "vocabulary",
                "title": "My Body",
                "titleZh": "身体",
                "icon": "images/units/u_body.webp",
                "lessons": body_lessons,
            },
            {
                "unitId": "u_a1",
                "type": "alphabet",
                "title": "Alphabet A1",
                "titleZh": "字母 A–H",
                "icon": "images/units/u_a1.webp",
                "lessons": a1_lessons,
            },
            {
                "unitId": "u_colors",
                "type": "vocabulary",
                "title": "Colors",
                "titleZh": "颜色",
                "icon": "images/units/u_colors.webp",
                "lessons": color_lessons,
            },
            {
                "unitId": "u_farm",
                "type": "vocabulary",
                "title": "Farm Animals",
                "titleZh": "农场动物",
                "icon": "images/units/u_farm.webp",
                "lessons": farm_lessons,
            },
            {
                "unitId": "u_fruits",
                "type": "vocabulary",
                "title": "Fruits",
                "titleZh": "水果",
                "icon": "images/units/u_fruits.webp",
                "lessons": fruit_lessons,
            },
        ],
    }

    order = []
    for les in body_lessons:
        order.append({"lessonId": les["lessonId"], "unitId": "u_body"})
    for les in a1_lessons:
        order.append({"lessonId": les["lessonId"], "unitId": "u_a1"})
    for les in color_lessons:
        order.append({"lessonId": les["lessonId"], "unitId": "u_colors"})
    for les in farm_lessons:
        order.append({"lessonId": les["lessonId"], "unitId": "u_farm"})
    for les in fruit_lessons:
        order.append({"lessonId": les["lessonId"], "unitId": "u_fruits"})

    lesson_order = {
        "packId": "l0_base",
        "version": 2,
        "strategy": "fixed_sequence_alphabet_interleaved",
        "sequence": [{"index": i + 1, **item} for i, item in enumerate(order)],
    }

    out_main = ROOT / "content/v1/l0_base.json"
    out_curriculum = ROOT / "assets/curriculum/l0_base.json"
    out_order = ROOT / "content/v1/lesson_order.json"
    for path, data in (
        (out_main, pack),
        (out_curriculum, pack),
        (out_order, lesson_order),
    ):
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
        print("wrote", path)

    units_dir = ROOT / "content/v1/units"
    units_dir.mkdir(parents=True, exist_ok=True)
    for unit in pack["units"]:
        up = units_dir / f"{unit['unitId']}.json"
        up.write_text(json.dumps(unit, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
        print("wrote", up)

    utterances: list[dict] = []

    def add_utt(utt_id: str, text: str, rel_path: str, category: str, lesson_ids: str = "") -> None:
        utterances.append(
            {
                "utterance_id": utt_id,
                "text": text,
                "voice": "en-US-JennyNeural",
                "rate": "-15%",
                "rel_path": rel_path,
                "category": category,
                "lesson_ids": lesson_ids,
            }
        )

    seen: set[str] = set()
    for w in BODY + COLORS + FARM + FRUITS + EXTRA:
        if w["id"] in seen:
            continue
        seen.add(w["id"])
        add_utt(f"w_{w['id']}", w["en"], w["audio"], "word")

    for item in A1_LETTERS:
        add_utt(
            f"letter_{item['letter'].lower()}",
            item["letter"],
            item["nameAudio"],
            "letter",
        )

    for uid, text, path, cat in [
        ("lets_learn", "Let's learn!", "audio/prompts/lets_learn.mp3", "prompt"),
        ("lets_play_again", "Let's play again!", "audio/prompts/lets_play_again.mp3", "prompt"),
        ("letters_time", "Letters time!", "audio/prompts/letters_time.mp3", "prompt"),
        ("flip_match", "Tap and listen!", "audio/prompts/flip_match.mp3", "prompt"),
        ("match_pairs", "Match the picture!", "audio/prompts/match_pairs.mp3", "prompt"),
        ("great_job", "Great job!", "audio/rewards/great_job.mp3", "reward"),
        ("try_again", "Try again!", "audio/rewards/try_again.mp3", "reward"),
        ("you_did_it", "You did it!", "audio/rewards/you_did_it.mp3", "reward"),
        ("today_done", "All done for today!", "audio/rewards/today_done.mp3", "reward"),
    ]:
        add_utt(uid, text, path, cat)

    for w in BODY + COLORS + FARM + FRUITS:
        add_utt(
            f"find_{w['id']}",
            f"Find the {w['en']}!",
            f"audio/prompts/find_{w['id']}.mp3",
            "prompt",
        )

    for item in order:
        lid = item["lessonId"]
        text = "Letters time!" if lid.startswith("u_a1") else "Let's learn!"
        add_utt(f"{lid}_intro", text, f"audio/prompts/{lid}_intro.mp3", "intro", lid)

    tts_path = ROOT / "content/v1/scripts/tts_utterances.csv"
    tts_path.parent.mkdir(parents=True, exist_ok=True)
    fields = [
        "utterance_id",
        "text",
        "voice",
        "rate",
        "rel_path",
        "category",
        "lesson_ids",
    ]
    with tts_path.open("w", encoding="utf-8", newline="") as fh:
        writer = csv.DictWriter(fh, fieldnames=fields)
        writer.writeheader()
        writer.writerows(utterances)
    print("wrote", tts_path, "rows", len(utterances))

    manifest_path = ROOT / "assets_manifest.csv"
    rows = [
        {
            "asset_id": "aud_word_eye",
            "rel_path": "assets/audio/words/eye.mp3",
            "kind": "audio",
            "lesson_ids": "u_body_l1",
            "word_or_key": "eye",
            "source_type": "tts_azure",
            "source_url_or_tool": "Azure Speech S0 en-US-JennyNeural",
            "license": "azure_tts_paid_output",
            "attribution_required": "no",
            "attribution_text": "",
            "commercial_ok": "yes",
            "redistribute_in_app_ok": "yes",
            "reviewed_by": "pending",
            "reviewed_at": "",
            "notes": "placeholder path; generate via tts_utterances.csv",
        },
        {
            "asset_id": "img_word_eye",
            "rel_path": "assets/images/words/eye.webp",
            "kind": "image",
            "lesson_ids": "u_body_l1",
            "word_or_key": "eye",
            "source_type": "placeholder",
            "source_url_or_tool": "pending_ai_or_draw",
            "license": "owned",
            "attribution_required": "no",
            "attribution_text": "",
            "commercial_ok": "yes",
            "redistribute_in_app_ok": "yes",
            "reviewed_by": "pending",
            "reviewed_at": "",
            "notes": "V1 target: self AI flat kids cartoon",
        },
        {
            "asset_id": "img_unit_body",
            "rel_path": "assets/images/units/u_body.webp",
            "kind": "image",
            "lesson_ids": "u_body_l1;u_body_l2;u_body_l3;u_body_l4;u_body_l5",
            "word_or_key": "u_body",
            "source_type": "placeholder",
            "source_url_or_tool": "pending",
            "license": "owned",
            "attribution_required": "no",
            "attribution_text": "",
            "commercial_ok": "yes",
            "redistribute_in_app_ok": "yes",
            "reviewed_by": "pending",
            "reviewed_at": "",
            "notes": "unit hero icon",
        },
        {
            "asset_id": "stk_body",
            "rel_path": "assets/images/stickers/stk_body.webp",
            "kind": "sticker",
            "lesson_ids": "u_body_l5",
            "word_or_key": "stk_body",
            "source_type": "placeholder",
            "source_url_or_tool": "pending",
            "license": "owned",
            "attribution_required": "no",
            "attribution_text": "",
            "commercial_ok": "yes",
            "redistribute_in_app_ok": "yes",
            "reviewed_by": "pending",
            "reviewed_at": "",
            "notes": "",
        },
        {
            "asset_id": "aud_reward_great",
            "rel_path": "assets/audio/rewards/great_job.mp3",
            "kind": "audio",
            "lesson_ids": "*",
            "word_or_key": "great_job",
            "source_type": "tts_azure",
            "source_url_or_tool": "Azure Speech S0 en-US-JennyNeural",
            "license": "azure_tts_paid_output",
            "attribution_required": "no",
            "attribution_text": "",
            "commercial_ok": "yes",
            "redistribute_in_app_ok": "yes",
            "reviewed_by": "pending",
            "reviewed_at": "",
            "notes": "",
        },
        {
            "asset_id": "img_mascot_wave",
            "rel_path": "assets/images/mascot/chick_wave.webp",
            "kind": "image",
            "lesson_ids": "",
            "word_or_key": "chick",
            "source_type": "placeholder",
            "source_url_or_tool": "pending",
            "license": "owned",
            "attribution_required": "no",
            "attribution_text": "",
            "commercial_ok": "yes",
            "redistribute_in_app_ok": "yes",
            "reviewed_by": "pending",
            "reviewed_at": "",
            "notes": "mascot chick",
        },
        {
            "asset_id": "photo_cancan_encourage",
            "rel_path": "canPics/20261211183735_41_25.jpg",
            "kind": "photo",
            "lesson_ids": "u_body_l5",
            "word_or_key": "encourage",
            "source_type": "family_photo",
            "source_url_or_tool": "local_canPics",
            "license": "family_private",
            "attribution_required": "no",
            "attribution_text": "",
            "commercial_ok": "no",
            "redistribute_in_app_ok": "home_build_only",
            "reviewed_by": "parent",
            "reviewed_at": "2026-12-11",
            "notes": "occasional reward only; exclude from store build by default",
        },
        {
            "asset_id": "vid_local_none",
            "rel_path": "assets/video/local/.gitkeep",
            "kind": "video",
            "lesson_ids": "",
            "word_or_key": "",
            "source_type": "none",
            "source_url_or_tool": "",
            "license": "n/a",
            "attribution_required": "no",
            "attribution_text": "",
            "commercial_ok": "n/a",
            "redistribute_in_app_ok": "n/a",
            "reviewed_by": "",
            "reviewed_at": "",
            "notes": "V1 default: 0 local videos; hide 小动画 tab until asset added",
        },
    ]
    with manifest_path.open("w", encoding="utf-8", newline="") as fh:
        writer = csv.DictWriter(fh, fieldnames=list(rows[0].keys()))
        writer.writeheader()
        writer.writerows(rows)
    print("wrote", manifest_path)

    readme = ROOT / "assets/content/README.md"
    readme.write_text(
        "# assets/content\n\n"
        "内容侧备注占位。课包 JSON 权威源：`../../content/v1/`；"
        "Flutter 随包入口：`../curriculum/l0_base.json`。\n",
        encoding="utf-8",
    )
    print("wrote", readme)
    print("OK lessons", len(order), "utterances", len(utterances))


if __name__ == "__main__":
    main()
