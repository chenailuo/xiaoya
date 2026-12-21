#!/usr/bin/env bash
# Interim demo audio for new Food / Clothes / Transport words + find prompts + intros.
# Same macOS `say` + afconvert WAV path as gen_interim_tts_say.sh. Do not copy demo vendor audio.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
APP_ASSETS="$ROOT/xiaoya_l0/assets/audio"
VOICE="${SAY_VOICE:-Samantha}"
RATE="${SAY_RATE:-165}"

if [[ ! -x /usr/bin/say || ! -x /usr/bin/afconvert ]]; then
  echo "need /usr/bin/say and afconvert" >&2
  exit 1
fi

mkdir -p "$APP_ASSETS/words" "$APP_ASSETS/prompts"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

say_wav() {
  local text="$1" out="$2"
  mkdir -p "$(dirname "$out")"
  /usr/bin/say -v "$VOICE" -r "$RATE" -o "$tmp/u.aiff" "$text"
  /usr/bin/afconvert -f WAVE -d LEI16 "$tmp/u.aiff" "$out"
  echo "ok $out"
}

WORDS=(milk bread rice cake juice cookie cheese water hat shoe shirt pants sock coat dress scarf car bus bike train boat plane truck taxi)
for w in "${WORDS[@]}"; do
  say_wav "$w" "$APP_ASSETS/words/${w}.wav"
done

# Find-game prompts used by l1 / l4 of each new unit.
for w in milk cheese hat dress car truck; do
  say_wav "Find the ${w}!" "$APP_ASSETS/prompts/find_${w}.wav"
done

for unit in u_food u_clothes u_transport; do
  for i in 1 2 3 4; do
    say_wav "Let's learn!" "$APP_ASSETS/prompts/${unit}_l${i}_intro.wav"
  done
  say_wav "Let's play again!" "$APP_ASSETS/prompts/${unit}_l5_intro.wav"
done

echo "done new-theme interim wav"
