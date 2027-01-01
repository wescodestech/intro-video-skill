#!/usr/bin/env bash
set -euo pipefail

SCRIPT="${1:-script_tts.txt}"
OUT_BASE="${2:-audio/flow/vo}"
VOICE="${VOICE:-en-US-AndrewNeural}"
RATE="${RATE:-+3%}"
PITCH="${PITCH:-+0Hz}"
TTS="${TTS:-/tmp/tts-venv/bin/edge-tts}"

mkdir -p "$(dirname "$OUT_BASE")"

"$TTS" --voice "$VOICE" --rate="$RATE" --pitch="$PITCH" \
  --file "$SCRIPT" \
  --write-media "${OUT_BASE}.mp3" \
  --write-subtitles "${OUT_BASE}.vtt"

ffmpeg -y -i "${OUT_BASE}.mp3" -ac 1 -ar 44100 "${OUT_BASE}.wav"
ffprobe -v error -show_entries format=duration -of default=nw=1:nk=1 "${OUT_BASE}.wav"
