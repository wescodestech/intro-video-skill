#!/usr/bin/env python3
"""Detect beats and downbeats for camera cuts."""
from __future__ import annotations

import json
import sys
from pathlib import Path

import librosa
import numpy as np


def main() -> None:
    src = Path(sys.argv[1] if len(sys.argv) > 1 else "audio/music.mp3")
    dest = Path(sys.argv[2] if len(sys.argv) > 2 else "assets/beats.json")
    duration = float(sys.argv[3]) if len(sys.argv) > 3 else 90.0

    y, sr = librosa.load(str(src), sr=22050, duration=duration)
    tempo, beats = librosa.beat.beat_track(y=y, sr=sr, units="time")
    beats = [round(float(t), 3) for t in beats if 0 <= t <= duration]
    onset_env = librosa.onset.onset_strength(y=y, sr=sr)
    times = librosa.frames_to_time(np.arange(len(onset_env)), sr=sr)

    best_phase = 0
    best_score = -1.0
    for phase in range(4):
        score = 0.0
        for t in beats[phase::4]:
            i = int(np.argmin(np.abs(times - t)))
            score += float(onset_env[i])
        if score > best_score:
            best_score = score
            best_phase = phase

    payload = {
        "tempo": float(np.atleast_1d(tempo)[0]),
        "beats": beats,
        "downbeats": beats[best_phase::4],
        "phase": best_phase,
    }
    dest.parent.mkdir(parents=True, exist_ok=True)
    dest.write_text(json.dumps(payload) + "\n")
    dest.with_suffix(".js").write_text("window.FILM_BEATS = " + json.dumps(payload) + ";\n")
    print(f"wrote {dest} tempo={payload['tempo']:.2f} beats={len(beats)} downbeats={len(payload['downbeats'])}")


if __name__ == "__main__":
    main()
