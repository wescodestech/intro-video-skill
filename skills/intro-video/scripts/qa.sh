#!/usr/bin/env bash
set -euo pipefail

SRC="${1:-out/intro.mp4}"
OUT_DIR="${2:-qa}"
mkdir -p "$OUT_DIR"

for t in 1.7 3.4 12.4 23 32 54 67.2 75.4 80 86; do
  ffmpeg -y -ss "$t" -i "$SRC" -frames:v 1 "$OUT_DIR/enc_${t}.png" >/dev/null 2>&1
done

ls -lh "$OUT_DIR"/enc_*.png
