#!/usr/bin/env bash
# Download realistic reference photos (Unsplash) → assets/images/words/*.jpg
# Curriculum paths are updated separately to prefer .jpg over abstract webp.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$ROOT/xiaoya_l0/assets/images/words"
mkdir -p "$OUT" /tmp/xiaoya_photos

# word|unsplash_photo_path (crop 640 square)
PHOTOS=(
  "cat|photo-1514888286974-6c03e2ca1dba"
  "dog|photo-1587300003388-59208cc962cb"
  "cow|photo-1546445317-29f4545e9d53"
  "duck|photo-1459682687441-77626539795c"
  "pig|photo-1516467507684-9e4d0e4f0f0d"
  "sheep|photo-1484557985045-edf25e08da73"
  "chicken|photo-1548550023-2bdb3c5beed7"
  "horse|photo-1553284965-83fd3e82fa5a"
  "apple|photo-1568702846914-96b541d2465f"
  "banana|photo-1571771894821-ce9b6c11b08e"
  "grape|photo-1537640538966-79f369143f8f"
  "strawberry|photo-1464965911861-746a04b4bca6"
  "watermelon|photo-1587049352846-4a222e784d38"
  "pear|photo-1519996529931-28324d5a630e"
  "peach|photo-1629828874514-d8e0b2564d33"
  "lemon|photo-1590502593749-7c0c0c0c0c0c"
  "cherry|photo-1528821152333-91c96507fa93"
  "fish|photo-1524704654690-b56c05c78a00"
  "egg|photo-1582722872445-44dc5f7e3c8f"
  "ball|photo-1516567727899-5924a814675e"
  "goat|photo-1569288063643-5d29ad64df09"
  "eye|photo-1494869042586-fd6eab50f5f6"
  "nose|photo-1507003211169-0a1dd7228f2d"
  "mouth|photo-1521119989659-a83eee488052"
  "ear|photo-1506794778202-cad84cf45f1d"
  "hand|photo-1587654780291-39c9404d746b"
  "foot|photo-1519415943484-9fa1873496d4"
  "head|photo-1507003211169-0a1dd7228f2d"
  "arm|photo-1571019614242-c5c5dee9f50b"
  "leg|photo-1434608519344-49d77a699e1d"
  "red|photo-1512149177596-f817c7ef5d4c"
  "blue|photo-1579546929518-9e396f3cc809"
  "yellow|photo-1495616811223-4d98c6e9c869"
  "green|photo-1441974231531-c6227db76b6e"
  "orange|photo-1557800636-894a64c1696f"
  "purple|photo-1557683316-973635b79982"
  "black|photo-1550684848-fac1c5b4e853"
  "white|photo-1550684848-86a5b1c4c4c4"
  "pink|photo-1518895949257-7621c3c786d7"
)

fetch_one() {
  local word="$1" id="$2"
  local url="https://images.unsplash.com/${id}?auto=format&fit=crop&w=640&h=640&q=80"
  local tmp="/tmp/xiaoya_photos/${word}.jpg"
  local dest="$OUT/${word}.jpg"
  if curl -fsSL --connect-timeout 20 --max-time 60 -o "$tmp" "$url"; then
    # Normalize to sRGB JPEG via sips
    sips -s format jpeg "$tmp" --out "$dest" >/dev/null
    echo "ok $word"
  else
    echo "FAIL $word $url" >&2
    return 1
  fi
}

ok=0
fail=0
for entry in "${PHOTOS[@]}"; do
  word="${entry%%|*}"
  id="${entry#*|}"
  if fetch_one "$word" "$id"; then
    ok=$((ok + 1))
  else
    fail=$((fail + 1))
  fi
done
echo "done ok=$ok fail=$fail → $OUT"
