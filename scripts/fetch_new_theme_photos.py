#!/usr/bin/env python3
"""Download realistic square JPEGs for Food / Clothes / Transport word cards."""
from __future__ import annotations

import shutil
import subprocess
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "xiaoya_l0/assets/images/words"
UNITS = ROOT / "xiaoya_l0/assets/images/units"
STICKERS = ROOT / "xiaoya_l0/assets/images/stickers"
TMP = Path("/tmp/xiaoya_photos_new")
for d in (OUT, UNITS, STICKERS, TMP):
    d.mkdir(parents=True, exist_ok=True)

# Unsplash photo ids; first successful download wins. Square crop 640.
CANDIDATES: dict[str, list[str]] = {
    "milk": [
        "https://images.unsplash.com/photo-1563636619-e9143da7973b?auto=format&fit=crop&w=640&h=640&q=80",
        "https://images.unsplash.com/photo-1550583724-b2692b85b150?auto=format&fit=crop&w=640&h=640&q=80",
    ],
    "bread": [
        "https://images.unsplash.com/photo-1509440159596-0249088772ff?auto=format&fit=crop&w=640&h=640&q=80",
        "https://images.unsplash.com/photo-1549931319-a545dcf3bc73?auto=format&fit=crop&w=640&h=640&q=80",
    ],
    "rice": [
        "https://images.unsplash.com/photo-1516684732162-798a0062be99?auto=format&fit=crop&w=640&h=640&q=80",
        "https://images.unsplash.com/photo-1536304993881-ff6e9eefa2a6?auto=format&fit=crop&w=640&h=640&q=80",
    ],
    "cake": [
        "https://images.unsplash.com/photo-1578985545062-69928b1d9587?auto=format&fit=crop&w=640&h=640&q=80",
        "https://images.unsplash.com/photo-1464349095431-e9a21285b5f3?auto=format&fit=crop&w=640&h=640&q=80",
    ],
    "juice": [
        "https://images.unsplash.com/photo-1600271886742-f049cd451bba?auto=format&fit=crop&w=640&h=640&q=80",
        "https://images.unsplash.com/photo-1621506289937-a8e4df240d0b?auto=format&fit=crop&w=640&h=640&q=80",
    ],
    "cookie": [
        "https://images.unsplash.com/photo-1499636136210-6f4ee915583e?auto=format&fit=crop&w=640&h=640&q=80",
        "https://images.unsplash.com/photo-1558961363-fa8fdf82db35?auto=format&fit=crop&w=640&h=640&q=80",
    ],
    "cheese": [
        "https://images.unsplash.com/photo-1486297678162-eb2a19b0a32d?auto=format&fit=crop&w=640&h=640&q=80",
        "https://images.unsplash.com/photo-1452195100486-9cc805987862?auto=format&fit=crop&w=640&h=640&q=80",
    ],
    "water": [
        "https://images.unsplash.com/photo-1548839140-29a749e1cf4d?auto=format&fit=crop&w=640&h=640&q=80",
        "https://images.unsplash.com/photo-1523362628745-0c100150b504?auto=format&fit=crop&w=640&h=640&q=80",
        "https://images.unsplash.com/photo-1559839734-2b71ea197ec2?auto=format&fit=crop&w=640&h=640&q=80",
    ],
    "hat": [
        "https://images.unsplash.com/photo-1521369909029-2afed882baee?auto=format&fit=crop&w=640&h=640&q=80",
        "https://images.unsplash.com/photo-1575428652377-a2d80e2277fc?auto=format&fit=crop&w=640&h=640&q=80",
    ],
    "shoe": [
        "https://images.unsplash.com/photo-1542291026-7eec264c27ff?auto=format&fit=crop&w=640&h=640&q=80",
        "https://images.unsplash.com/photo-1460353581641-37baddab0fa2?auto=format&fit=crop&w=640&h=640&q=80",
    ],
    "shirt": [
        "https://images.unsplash.com/photo-1521572163474-6864f9cf17ab?auto=format&fit=crop&w=640&h=640&q=80",
        "https://images.unsplash.com/photo-1583743814966-8936f5b7be1a?auto=format&fit=crop&w=640&h=640&q=80",
    ],
    "pants": [
        "https://images.unsplash.com/photo-1542272604-787c3835535d?auto=format&fit=crop&w=640&h=640&q=80",
        "https://images.unsplash.com/photo-1541099649105-f69ad21f3246?auto=format&fit=crop&w=640&h=640&q=80",
    ],
    "sock": [
        "https://images.unsplash.com/photo-1586350977771-b3b0abd50c82?auto=format&fit=crop&w=640&h=640&q=80",
        "https://images.unsplash.com/photo-1582966772680-860e372bb558?auto=format&fit=crop&w=640&h=640&q=80",
    ],
    "coat": [
        "https://images.unsplash.com/photo-1539533018447-63fcce2678e3?auto=format&fit=crop&w=640&h=640&q=80",
        "https://images.unsplash.com/photo-1544022613-e87ca75a784a?auto=format&fit=crop&w=640&h=640&q=80",
    ],
    "dress": [
        "https://images.unsplash.com/photo-1595777457583-95e059d581b8?auto=format&fit=crop&w=640&h=640&q=80",
        "https://images.unsplash.com/photo-1515372039744-b8f02a3ae446?auto=format&fit=crop&w=640&h=640&q=80",
    ],
    "scarf": [
        "https://images.unsplash.com/photo-1520903920243-00d872a2d1c9?auto=format&fit=crop&w=640&h=640&q=80",
        "https://images.unsplash.com/photo-1601924994987-69e26d50dc26?auto=format&fit=crop&w=640&h=640&q=80",
    ],
    "car": [
        "https://images.unsplash.com/photo-1494976388531-d1058494cdd8?auto=format&fit=crop&w=640&h=640&q=80",
        "https://images.unsplash.com/photo-1503376780353-7e6692767b70?auto=format&fit=crop&w=640&h=640&q=80",
    ],
    "bus": [
        "https://images.unsplash.com/photo-1570125909232-eb263c188f7e?auto=format&fit=crop&w=640&h=640&q=80",
        "https://images.unsplash.com/photo-1544620347-c4fd4a3d5957?auto=format&fit=crop&w=640&h=640&q=80",
    ],
    "bike": [
        "https://images.unsplash.com/photo-1485965120184-e220f721d03e?auto=format&fit=crop&w=640&h=640&q=80",
        "https://images.unsplash.com/photo-1507035895480-2b3156c31fc8?auto=format&fit=crop&w=640&h=640&q=80",
    ],
    "train": [
        "https://images.unsplash.com/photo-1474487548417-781cb71495f3?auto=format&fit=crop&w=640&h=640&q=80",
        "https://images.unsplash.com/photo-1532105956626-9569c03602f6?auto=format&fit=crop&w=640&h=640&q=80",
    ],
    "boat": [
        "https://images.unsplash.com/photo-1544551763-46a013bb70d5?auto=format&fit=crop&w=640&h=640&q=80",
        "https://images.unsplash.com/photo-1500375592092-40eb2168fd21?auto=format&fit=crop&w=640&h=640&q=80",
        "https://images.unsplash.com/photo-1567899378494-47b22a2ae96a?auto=format&fit=crop&w=640&h=640&q=80",
    ],
    "plane": [
        "https://images.unsplash.com/photo-1436491865332-7a61a109cc05?auto=format&fit=crop&w=640&h=640&q=80",
        "https://images.unsplash.com/photo-1464037866556-6812c9d1c72e?auto=format&fit=crop&w=640&h=640&q=80",
    ],
    "truck": [
        "https://images.unsplash.com/photo-1601584115197-04ecc0da31d7?auto=format&fit=crop&w=640&h=640&q=80",
        "https://images.unsplash.com/photo-1519003722824-194d4455a60c?auto=format&fit=crop&w=640&h=640&q=80",
    ],
    "taxi": [
        "https://images.unsplash.com/photo-1449965408869-eaa3f722e40d?auto=format&fit=crop&w=640&h=640&q=80",
        "https://images.unsplash.com/photo-1511527661048-7fe73d85e9a4?auto=format&fit=crop&w=640&h=640&q=80",
        "https://images.unsplash.com/photo-1544620347-c4fd4a3d5957?auto=format&fit=crop&w=640&h=640&q=80",
    ],
}

UNIT_FROM_WORD = {
    "u_food": "bread",
    "u_clothes": "hat",
    "u_transport": "car",
    "u_fruits": None,  # filled from existing banana.jpg if present
}
STICKER_FROM_WORD = {
    "stk_food": "cake",
    "stk_clothes": "shoe",
    "stk_transport": "bus",
}


def download(url: str, dest: Path) -> bool:
    try:
        req = urllib.request.Request(url, headers={"User-Agent": "XiaoyaL0PhotoFetch/1.0"})
        with urllib.request.urlopen(req, timeout=45) as resp:
            data = resp.read()
        if len(data) < 2000 or data[:2] != b"\xff\xd8":
            print("  not jpeg", len(data))
            return False
        dest.write_bytes(data)
        return True
    except Exception as e:
        print("  skip", e)
        return False


def to_jpeg(src: Path, dest: Path) -> None:
    subprocess.run(
        ["sips", "-s", "format", "jpeg", "-Z", "640", str(src), "--out", str(dest)],
        check=True,
        capture_output=True,
    )


def fetch_word(word: str, urls: list[str]) -> bool:
    tmp = TMP / f"{word}.jpg"
    dest = OUT / f"{word}.jpg"
    # Keep a reviewed photo; re-running must not overwrite QA replacements.
    if dest.exists() and dest.stat().st_size > 2000:
        print("keep", word, dest.stat().st_size)
        return True
    for url in urls:
        print("try", word, url.split("?")[0].rsplit("/", 1)[-1])
        if download(url, tmp):
            to_jpeg(tmp, dest)
            print("ok", word, dest.stat().st_size)
            return True
    print("FAIL", word)
    return False


def main() -> None:
    ok = fail = 0
    for word, urls in CANDIDATES.items():
        if fetch_word(word, urls):
            ok += 1
        else:
            fail += 1
    banana = OUT / "banana.jpg"
    if banana.exists():
        shutil.copy2(banana, UNITS / "u_fruits.jpg")
        shutil.copy2(banana, STICKERS / "stk_fruits.jpg")
    for unit, word in UNIT_FROM_WORD.items():
        if not word:
            continue
        src = OUT / f"{word}.jpg"
        if src.exists():
            shutil.copy2(src, UNITS / f"{unit}.jpg")
    for sticker, word in STICKER_FROM_WORD.items():
        src = OUT / f"{word}.jpg"
        if src.exists():
            shutil.copy2(src, STICKERS / f"{sticker}.jpg")
    print(f"done ok={ok} fail={fail}")
    if fail:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
