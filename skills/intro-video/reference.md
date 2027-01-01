# Intro video reference

## Film contract

`film.html` is a 1920×1080 stage. Playwright loads it as a `file://` URL, waits for `window.filmReady === true`, then calls `window.seek(t)` for each frame.

`seek(t)` must:

1. Draw the background for time `t`
2. Rotate the 360 exhibit ring
3. Place and pose the host
4. Fade station copy
5. Update logo, credit, and progress bar

Keep `seek` deterministic. No CSS animations that depend on wall-clock time.

Station objects need `id`, `start`, `end`, `angle`, `title`, `kicker`, `body`, `chips`, `point`, and `hostX`. Hero stations set `hero: true`. The close sets `url`.

Camera rotation eases between station angles. Host travel uses `MOVE_DUR` of about 1.7s, or 2.3s when `hostX` changes by more than 36px. Start each move on the nearest beat, leading the next station by `MOVE_LEAD` (0.55s).

## Timing

1. Generate VTT with the voiceover.
2. Delay the VO by the first downbeat, in milliseconds.
3. Add that delay to every VTT cue.
4. Set station `start`/`end` from the delayed cues, with ~0.2s overlap so copy can crossfade.

If speech ends before 90s, hold the CTA through 90.00.

## Screenshots

Capture complete pages at 1920×1080. Incomplete captures show up as cropped exhibit cards.

Default exhibit cards are 600×440 with `object-fit: cover`. For 16:9 page screenshots that must stay complete, add class `page` and use `object-fit: contain`.

## Host stills

Aligned canvas: 1100×1152. Foot center near x=540. Baseline near y=1110.

`align_still.py` keys a near-black or green studio backdrop, crops to the opaque bounds, scales to fit, and plants the feet on the baseline.

Inspect:

- Both shoe tips fully visible
- Matching shoes across poses
- No leftover cable, fringe, or studio backdrop
- Pointing still faces the exhibit after optional mirror

Film poses in the working cut: `stand` and `point` only.

## Audio mix

Convert music to 48 kHz stereo WAV first.

```bash
ffmpeg -y -i audio/music.mp3 -ac 2 -ar 48000 audio/music.wav
```

Pad VO:

```bash
ffmpeg -y -i audio/flow/vo.wav -af "adelay=859|859,apad=whole_dur=90" -t 90 audio/vo90.wav
```

Replace `859` with the first downbeat in milliseconds.

Mix graph used for the reference film:

```
[music] volume=0.92 [mus]
[vo] asplit -> sidechain key [vo1] and mix voice [vo2]
[vo2] volume=1.18
[mus][vo1] sidechaincompress=threshold=0.03:ratio=7:attack=18:release=320:makeup=1.12 [ducked]
[ducked][vo2] amix=inputs=2:duration=first:dropout_transition=0:normalize=0,
  alimiter=limit=0.96, afade=t=out:st=88.6:d=1.4, apad=whole_dur=90
```

`scripts/mix.sh` runs this graph.

## Capture and encode

`preview.mjs` writes PNG stills at story beats and transitions.

`render.mjs` writes `frames/00000.jpg` … `frames/02699.jpg` at 30 fps, JPEG quality 88.

Encode:

```bash
ffmpeg -y -framerate 30 -i frames/%05d.jpg -i audio/mix90.wav \
  -c:v libx264 -pix_fmt yuv420p -preset medium -crf 18 \
  -c:a aac -b:a 192k -t 90 \
  -metadata title="Title" \
  -metadata artist="Artist" \
  -metadata comment="Music credit" \
  out/intro.mp4
```

QA extracts from the MP4 at the same times used in preview, especially transitions, exhibit holds, and the CTA.

## TTS setup

```bash
python3 -m venv /tmp/tts-venv
/tmp/tts-venv/bin/pip install edge-tts
/tmp/tts-venv/bin/edge-tts --voice en-US-AndrewNeural --rate=+3% --pitch=+0Hz \
  --file script_tts.txt --write-media audio/flow/vo.mp3 --write-subtitles audio/flow/vo.vtt
ffmpeg -y -i audio/flow/vo.mp3 -ac 1 -ar 44100 audio/flow/vo.wav
```

If `edge-tts` writes a 0-byte file, retry.

## Beat detection

```bash
python3 scripts/detect_beats.py audio/music.mp3 assets/beats.json
```

Writes tempo, beat times, downbeats, and the downbeat phase. Convert JSON to JS:

```bash
python3 - <<'PY'
from pathlib import Path
p = Path("assets/beats.json")
Path("assets/beats.js").write_text("window.FILM_BEATS = " + p.read_text() + ";\n")
PY
```

## Retired path

Lip-sync talking clips, viseme sprites, and walk stills live in the original production folder as experiments. The delivered film uses static stills. Do not revive that path unless the user asks.
