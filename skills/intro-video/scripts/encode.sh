#!/usr/bin/env bash
set -euo pipefail

MIX="${1:-audio/mix90.wav}"
OUT="${2:-out/intro.mp4}"
TITLE="${3:-Intro}"
ARTIST="${4:-}"
COMMENT="${5:-}"

mkdir -p "$(dirname "$OUT")"

ffmpeg -y -framerate 30 -i frames/%05d.jpg -i "$MIX" \
  -c:v libx264 -pix_fmt yuv420p -preset medium -crf 18 \
  -c:a aac -b:a 192k -t 90 \
  -metadata title="$TITLE" \
  -metadata artist="$ARTIST" \
  -metadata comment="$COMMENT" \
  "$OUT"

ffprobe -v error -show_entries format=duration,size \
  -show_entries stream=codec_type,codec_name,width,height,r_frame_rate,nb_frames \
  -of default=nw=1 "$OUT"
