#!/usr/bin/env python3
"""Fetch realistic square JPEGs for L0 words into xiaoya_l0/assets/images/words/."""
from __future__ import annotations

import subprocess
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "xiaoya_l0/assets/images/words"
TMP = Path("/tmp/xiaoya_photos")
OUT.mkdir(parents=True, exist_ok=True)
TMP.mkdir(parents=True, exist_ok=True)

# Multiple Unsplash candidates per word (first that downloads wins).
CANDIDATES: dict[str, list[str]] = {
    "cat": [
        "https://images.unsplash.com/photo-1514888286974-6c03e2ca1dba?auto=format&fit=crop&w=640&h=640&q=80",
        "https://images.unsplash.com/photo-1574158622682-e40e69881006?auto=format&fit=crop&w=640&h=640&q=80",
    ],
    "dog": [
        "https://images.unsplash.com/photo-1587300003388-59208cc962cb?auto=format&fit=crop&w=640&h=640&q=80",
        "https://images.unsplash.com/photo-1552053831-71594a27632d?auto=format&fit=crop&w=640&h=640&q=80",
    ],
    "cow": [
        "https://images.unsplash.com/photo-1546445317-29f4545e9d53?auto=format&fit=crop&w=640&h=640&q=80",
        "https://images.unsplash.com/photo-1527153818091-1a963856acb1?auto=format&fit=crop&w=640&h=640&q=80",
    ],
    "duck": [
        "https://images.unsplash.com/photo-1459682687441-77626539795c?auto=format&fit=crop&w=640&h=640&q=80",
        "https://images.unsplash.com/photo-1465153691418-4a0b0b4b8b8b?auto=format&fit=crop&w=640&h=640&q=80",
    ],
    "pig": [
        "https://images.unsplash.com/photo-1516466723877-e4ec1d736c8a?auto=format&fit=crop&w=640&h=640&q=80",
        "https://images.unsplash.com/photo-1535295971028-4c0c0c0c0c0c?auto=format&fit=crop&w=640&h=640&q=80",
        "https://images.unsplash.com/photo-1567201085295-95f471fbc4f0?auto=format&fit=crop&w=640&h=640&q=80",
    ],
    "sheep": [
        "https://images.unsplash.com/photo-1484557985045-edf25e08da73?auto=format&fit=crop&w=640&h=640&q=80",
        "https://images.unsplash.com/photo-1583337130417-3346a1be7dee?auto=format&fit=crop&w=640&h=640&q=80",
    ],
    "chicken": [
        "https://images.unsplash.com/photo-1548550023-2bdb3c5beed7?auto=format&fit=crop&w=640&h=640&q=80",
        "https://images.unsplash.com/photo-1612170153134-0c1b0b0b0b0b?auto=format&fit=crop&w=640&h=640&q=80",
        "https://images.unsplash.com/photo-1569428034239-f5975b0c0b0b?auto=format&fit=crop&w=640&h=640&q=80",
        "https://images.unsplash.com/photo-1598103442097-8b74394b95c6?auto=format&fit=crop&w=640&h=640&q=80",
    ],
    "horse": [
        "https://images.unsplash.com/photo-1553284965-83fd3e82fa5a?auto=format&fit=crop&w=640&h=640&q=80",
        "https://images.unsplash.com/photo-1506905925346-21bda4d32df4?auto=format&fit=crop&w=640&h=640&q=80",
    ],
    "apple": [
        "https://images.unsplash.com/photo-1568702846914-96b541d2465f?auto=format&fit=crop&w=640&h=640&q=80",
        "https://images.unsplash.com/photo-1560806887-1e4cd0b6cbd6?auto=format&fit=crop&w=640&h=640&q=80",
    ],
    "banana": [
        "https://images.unsplash.com/photo-1571771894821-ce9b6c11b08e?auto=format&fit=crop&w=640&h=640&q=80",
        "https://images.unsplash.com/photo-1528825871115-3581a7407b90?auto=format&fit=crop&w=640&h=640&q=80",
    ],
    "grape": [
        "https://images.unsplash.com/photo-1537640538966-79f369143f8f?auto=format&fit=crop&w=640&h=640&q=80",
        "https://images.unsplash.com/photo-1596363505724-0c0b0b0b0b0b?auto=format&fit=crop&w=640&h=640&q=80",
        "https://images.unsplash.com/photo-1599819177626-b58e6c6c0b0b?auto=format&fit=crop&w=640&h=640&q=80",
        "https://images.unsplash.com/photo-1601275868399-1e4b0b0b0b0b?auto=format&fit=crop&w=640&h=640&q=80",
        "https://images.unsplash.com/photo-1423483641154-5411ec9c0ddf?auto=format&fit=crop&w=640&h=640&q=80",
    ],
    "strawberry": [
        "https://images.unsplash.com/photo-1464965911861-746a04b4bca6?auto=format&fit=crop&w=640&h=640&q=80",
    ],
    "watermelon": [
        "https://images.unsplash.com/photo-1587049352846-4a222e784d38?auto=format&fit=crop&w=640&h=640&q=80",
        "https://images.unsplash.com/photo-1563114773-84201eed0b0b?auto=format&fit=crop&w=640&h=640&q=80",
    ],
    "pear": [
        "https://images.unsplash.com/photo-1519996529931-28324d5a630e?auto=format&fit=crop&w=640&h=640&q=80",
        "https://images.unsplash.com/photo-1619546813926-a78fa6372cd2?auto=format&fit=crop&w=640&h=640&q=80",
    ],
    "peach": [
        "https://images.unsplash.com/photo-1629828874514-d8e0b2564d33?auto=format&fit=crop&w=640&h=640&q=80",
        "https://images.unsplash.com/photo-1595747577206-0c0b0b0b0b0b?auto=format&fit=crop&w=640&h=640&q=80",
        "https://images.unsplash.com/photo-1639587423896-0b0b0b0b0b0b?auto=format&fit=crop&w=640&h=640&q=80",
        "https://images.unsplash.com/photo-1601493700631-2b16ec4b4716?auto=format&fit=crop&w=640&h=640&q=80",
    ],
    "lemon": [
        "https://images.unsplash.com/photo-1590502593749-7c0c0c0c0c0c?auto=format&fit=crop&w=640&h=640&q=80",
        "https://images.unsplash.com/photo-1587049352847-81a26d809808?auto=format&fit=crop&w=640&h=640&q=80",
        "https://images.unsplash.com/photo-1590502593749-c9cdf1c3f3c3?auto=format&fit=crop&w=640&h=640&q=80",
        "https://images.unsplash.com/photo-1572635148818-ef6fd45beb63?auto=format&fit=crop&w=640&h=640&q=80",
    ],
    "cherry": [
        "https://images.unsplash.com/photo-1528821152333-91c96507fa93?auto=format&fit=crop&w=640&h=640&q=80",
        "https://images.unsplash.com/photo-1615485290382-441e4d049cb5?auto=format&fit=crop&w=640&h=640&q=80",
    ],
    "fish": [
        "https://images.unsplash.com/photo-1524704654690-b56c05c78a00?auto=format&fit=crop&w=640&h=640&q=80",
        "https://images.unsplash.com/photo-1535591273668-578e31182c4f?auto=format&fit=crop&w=640&h=640&q=80",
    ],
    "egg": [
        "https://images.unsplash.com/photo-1582722872445-44dc5f7e3c8f?auto=format&fit=crop&w=640&h=640&q=80",
        "https://images.unsplash.com/photo-1506976785307-8732e854ad03?auto=format&fit=crop&w=640&h=640&q=80",
    ],
    "ball": [
        "https://images.unsplash.com/photo-1516567727899-5924a814675e?auto=format&fit=crop&w=640&h=640&q=80",
        "https://images.unsplash.com/photo-1575361204480-aadea25e6e68?auto=format&fit=crop&w=640&h=640&q=80",
    ],
    "goat": [
        "https://images.unsplash.com/photo-1569288063643-5d29ad64df09?auto=format&fit=crop&w=640&h=640&q=80",
        "https://images.unsplash.com/photo-1524024973431-2ec2b9f0b8b0?auto=format&fit=crop&w=640&h=640&q=80",
        "https://images.unsplash.com/photo-1545468800-85cc9bc6ecf7?auto=format&fit=crop&w=640&h=640&q=80",
    ],
    # Body: clear close-ups (teaching reference, not abstract icons)
    "eye": [
        "https://images.unsplash.com/photo-1494869042586-fd6eab50f5f6?auto=format&fit=crop&w=640&h=640&q=80",
        "https://images.unsplash.com/photo-1485206412256-701ccc5b93ca?auto=format&fit=crop&w=640&h=640&q=80",
    ],
    "nose": [
        "https://images.unsplash.com/photo-1610276198568-eb6d0ff53e48?auto=format&fit=crop&w=640&h=640&q=80",
        "https://images.unsplash.com/photo-1544005313-94ddf0286df2?auto=format&fit=crop&w=640&h=640&q=80",
    ],
    "mouth": [
        "https://images.unsplash.com/photo-1521119989659-a83eee488052?auto=format&fit=crop&w=640&h=640&q=80",
        "https://images.unsplash.com/photo-1581382575275-97901dc52870?auto=format&fit=crop&w=640&h=640&q=80",
    ],
    "ear": [
        "https://images.unsplash.com/photo-1506794778202-cad84cf45f1d?auto=format&fit=crop&w=640&h=640&q=80",
        "https://images.unsplash.com/photo-1531746020798-e6953c6e8e04?auto=format&fit=crop&w=640&h=640&q=80",
    ],
    "hand": [
        "https://images.unsplash.com/photo-1587654780291-39c9404d746b?auto=format&fit=crop&w=640&h=640&q=80",
        "https://images.unsplash.com/photo-1582750433449-648ed127bb54?auto=format&fit=crop&w=640&h=640&q=80",
    ],
    "foot": [
        "https://images.unsplash.com/photo-1519415943484-9fa1873496d4?auto=format&fit=crop&w=640&h=640&q=80",
        "https://images.unsplash.com/photo-1515347619252-60a4bf4fff4f?auto=format&fit=crop&w=640&h=640&q=80",
    ],
    "head": [
        "https://images.unsplash.com/photo-1544005313-94ddf0286df2?auto=format&fit=crop&w=640&h=640&q=80",
        "https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&w=640&h=640&q=80",
    ],
    "arm": [
        "https://images.unsplash.com/photo-1571019614242-c5c5dee9f50b?auto=format&fit=crop&w=640&h=640&q=80",
        "https://images.unsplash.com/photo-1518611012118-696072aa579a?auto=format&fit=crop&w=640&h=640&q=80",
    ],
    "leg": [
        "https://images.unsplash.com/photo-1434608519344-49d77a699e1d?auto=format&fit=crop&w=640&h=640&q=80",
        "https://images.unsplash.com/photo-1571019613454-1cb2f99b2d8b?auto=format&fit=crop&w=640&h=640&q=80",
    ],
    # Colors: one unmistakable real object dominated by that color (not scenes/blobs).
    "red": [
        # red rose close-up
        "https://images.unsplash.com/photo-1518709268805-4e9042af9f23?auto=format&fit=crop&w=640&h=640&q=80",
        "https://images.unsplash.com/photo-1496062031456-07b3da7bdf8d?auto=format&fit=crop&w=640&h=640&q=80",
        "https://images.unsplash.com/photo-1568702846914-96b541d2465f?auto=format&fit=crop&w=640&h=640&q=80",
    ],
    "blue": [
        # blue balloon / clear blue object
        "https://images.unsplash.com/photo-1578662996442-48f60103fc96?auto=format&fit=crop&w=640&h=640&q=80",
        "https://images.unsplash.com/photo-1559827260-dc66d52bef19?auto=format&fit=crop&w=640&h=640&q=80",
        "https://images.unsplash.com/photo-1507525428034-b723cf961d3e?auto=format&fit=crop&w=640&h=640&q=80",
    ],
    "yellow": [
        # yellow lemon (not sunset / not banana-as-color confusion)
        "https://images.unsplash.com/photo-1572635148818-ef6fd45beb63?auto=format&fit=crop&w=640&h=640&q=80",
        "https://images.unsplash.com/photo-1587049352847-81a26d809808?auto=format&fit=crop&w=640&h=640&q=80",
        "https://images.unsplash.com/photo-1494253109108-2e07c172c2f0?auto=format&fit=crop&w=640&h=640&q=80",
    ],
    "green": [
        # green leaves
        "https://images.unsplash.com/photo-1501004318641-b39e6451bec6?auto=format&fit=crop&w=640&h=640&q=80",
        "https://images.unsplash.com/photo-1464226184884-fa280b87c399?auto=format&fit=crop&w=640&h=640&q=80",
    ],
    "orange": [
        # orange fruit
        "https://images.unsplash.com/photo-1547514701-42782126124d?auto=format&fit=crop&w=640&h=640&q=80",
        "https://images.unsplash.com/photo-1557800636-894a64c1696f?auto=format&fit=crop&w=640&h=640&q=80",
    ],
    "purple": [
        # purple flowers / grapes tone
        "https://images.unsplash.com/photo-1499002238440-d36257196543?auto=format&fit=crop&w=640&h=640&q=80",
        "https://images.unsplash.com/photo-1537640538966-79f369143f8f?auto=format&fit=crop&w=640&h=640&q=80",
    ],
    "black": [
        # black cat / dark object
        "https://images.unsplash.com/photo-1514888286974-6c03e2ca1dba?auto=format&fit=crop&w=640&h=640&q=80",
        "https://images.unsplash.com/photo-1494438639946-1ebd1d20bf85?auto=format&fit=crop&w=640&h=640&q=80",
    ],
    "white": [
        # white flower / white object
        "https://images.unsplash.com/photo-1490750967868-88aa4486c946?auto=format&fit=crop&w=640&h=640&q=80",
        "https://images.unsplash.com/photo-1516450360452-9312f5e86fc7?auto=format&fit=crop&w=640&h=640&q=80",
    ],
    "pink": [
        # pink flower
        "https://images.unsplash.com/photo-1496062031456-07b3da7bdf8d?auto=format&fit=crop&w=640&h=640&q=80",
        "https://images.unsplash.com/photo-1518895949257-7621c3c786d7?auto=format&fit=crop&w=640&h=640&q=80",
    ],
}


def download(url: str, dest: Path) -> bool:
    try:
        req = urllib.request.Request(
            url,
            headers={"User-Agent": "XiaoyaL0PhotoFetch/1.0"},
        )
        with urllib.request.urlopen(req, timeout=45) as resp:
            data = resp.read()
        if len(data) < 2000 or data[:2] != b"\xff\xd8":
            return False
        dest.write_bytes(data)
        return True
    except Exception as e:
        print("  skip", e)
        return False


def to_jpeg(src: Path, dest: Path) -> None:
    subprocess.run(
        ["sips", "-s", "format", "jpeg", str(src), "--out", str(dest)],
        check=True,
        capture_output=True,
    )


def main() -> None:
    ok = fail = 0
    for word, urls in CANDIDATES.items():
        tmp = TMP / f"{word}.jpg"
        dest = OUT / f"{word}.jpg"
        got = False
        for url in urls:
            print("try", word, url.split("?")[0].split("/")[-1])
            if download(url, tmp):
                to_jpeg(tmp, dest)
                print("ok", word, dest.stat().st_size)
                got = True
                break
        if got:
            ok += 1
        else:
            fail += 1
            print("FAIL", word)
    print(f"done ok={ok} fail={fail}")


if __name__ == "__main__":
    main()
