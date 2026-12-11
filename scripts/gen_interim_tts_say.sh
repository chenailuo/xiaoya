#!/usr/bin/env bash
# Interim demo audio via macOS `say` + afconvert → WAV.
# Production path remains Azure Speech S0 → mp3 (see Docs/内容资源方案_v1.md).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
APP_ASSETS="$ROOT/xiaoya_l0/assets/audio"
CSV="$ROOT/content/v1/scripts/tts_utterances.csv"
VOICE="${SAY_VOICE:-Samantha}"
RATE="${SAY_RATE:-165}"

if [[ ! -x /usr/bin/say || ! -x /usr/bin/afconvert ]]; then
  echo "need /usr/bin/say and afconvert" >&2
  exit 1
fi

mkdir -p "$APP_ASSETS/words" "$APP_ASSETS/prompts" "$APP_ASSETS/rewards"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

count=0
# Skip header; columns: utterance_id,text,voice,rate,rel_path,category,lesson_ids
tail -n +2 "$CSV" | while IFS=, read -r uid text _voice _rate rel_path category _rest; do
  # Strip surrounding quotes if csv quoted
  text="${text%\"}"
  text="${text#\"}"
  rel_path="${rel_path%\"}"
  rel_path="${rel_path#\"}"
  [[ -z "$text" || -z "$rel_path" ]] && continue
  # Only words + shared prompts/rewards first (skip per-lesson intros / find_* to save disk)
  case "$category" in
    word|letter|reward) ;;
    prompt)
      case "$uid" in
        lets_learn|lets_play_again|letters_time|flip_match|match_pairs) ;;
        *) continue ;;
      esac
      ;;
    *) continue ;;
  esac
  stem="${rel_path%.mp3}"
  out="$APP_ASSETS/${stem#audio/}.wav"
  mkdir -p "$(dirname "$out")"
  /usr/bin/say -v "$VOICE" -r "$RATE" -o "$tmp/u.aiff" "$text"
  /usr/bin/afconvert -f WAVE -d LEI16 "$tmp/u.aiff" "$out"
  count=$((count + 1))
  echo "ok $out"
done

echo "done interim wav under $APP_ASSETS"
