#!/usr/bin/env bash
set -euo pipefail

MUSIC="${1:-audio/music.wav}"
VO="${2:-audio/vo90.wav}"
OUT="${3:-audio/mix90.wav}"

ffmpeg -y -i "$MUSIC" -i "$VO" -i "$VO" -filter_complex "\
[0:a]aformat=sample_fmts=fltp:channel_layouts=stereo,volume=0.92[mus];\
[1:a]aformat=sample_fmts=fltp:channel_layouts=stereo,volume=1.0[vo1];\
[2:a]aformat=sample_fmts=fltp:channel_layouts=stereo,volume=1.18[vo2];\
[mus][vo1]sidechaincompress=threshold=0.03:ratio=7:attack=18:release=320:makeup=1.12[ducked];\
[ducked][vo2]amix=inputs=2:duration=first:dropout_transition=0:normalize=0,alimiter=limit=0.96,afade=t=out:st=88.6:d=1.4,apad=whole_dur=90[out]" \
  -map "[out]" -t 90 -ac 2 -ar 48000 "$OUT"

ffprobe -v error -show_entries format=duration -of default=nw=1:nk=1 "$OUT"
