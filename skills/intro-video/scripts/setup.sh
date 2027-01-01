#!/usr/bin/env bash
set -euo pipefail

need() {
  if ! command -v "$1" >/dev/null 2>&1; then
    echo "missing: $1" >&2
    exit 1
  fi
}

need ffmpeg
need ffprobe
need node
need python3

if [[ ! -d node_modules/playwright-core ]]; then
  npm install playwright-core
fi

if [[ ! -x /tmp/tts-venv/bin/edge-tts ]]; then
  python3 -m venv /tmp/tts-venv
  /tmp/tts-venv/bin/pip install edge-tts
fi

python3 - <<'PY'
import importlib.util
missing = [name for name in ("PIL", "numpy", "librosa") if importlib.util.find_spec(name) is None]
if missing:
    raise SystemExit("missing python packages: " + ", ".join(missing))
print("python packages ok")
PY

echo "setup ok"
