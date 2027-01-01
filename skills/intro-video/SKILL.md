---
name: intro-video
description: Produce a 90-second 1920x1080 HTML-rendered intro film with neural voiceover, ducked music, a 360 exhibit gallery, and a host still. Use when the user asks for an intro video, portfolio reel, 90s film, film.html, or to remake or recut a personal intro.
---

# Intro Video

Build a 90-second personal or portfolio intro as a seekable HTML film, then capture frames and encode an MP4.

Read [reference.md](reference.md) for the film contract, mix recipe, and host-still rules. Read [examples.md](examples.md) for the Wesley Howell worked example. Copy scripts from `scripts/` into the working film directory.

## Output contract

- 1920×1080, 30 fps, exactly 90.000 seconds, 2700 frames
- H.264 + AAC MP4
- Continuous neural voiceover, music ducked under speech
- Host stills favor one side of the frame
- Preview stills inspected before the full render

## Working directory

Create or reuse a film directory such as `intro-video/`. Keep generated frames, preview stills, and MP4s out of git.

```
intro-video/
  script.txt
  film.html
  preview.mjs
  render.mjs
  package.json
  assets/
  audio/
  frames/
  preview/
  qa/
  out/
```

## Workflow

Copy this checklist and track progress:

```
- [ ] 1. Gather brief, script, screenshots, host stills, music license
- [ ] 2. Set up tools
- [ ] 3. Write spoken script and TTS phonetic copy
- [ ] 4. Generate continuous voiceover and VTT timings
- [ ] 5. Prepare music, detect beats, mix 90s bed
- [ ] 6. Key and align host stills
- [ ] 7. Build film.html stations from VTT + beats
- [ ] 8. Preview stills and inspect them
- [ ] 9. Render 2700 frames, encode, QA extracts
```

### 1. Gather inputs

Collect:

- Name, title, URL, 6–8 story beats
- Full-page screenshots of the work being shown
- Host stills: stand and point, full body, matching wardrobe
- Music with a license that allows the intended use

If the user rewrites `script.txt`, treat that file as the source of truth.

### 2. Set up tools

From the film directory:

```bash
bash /path/to/intro-video/scripts/setup.sh
```

Required: `ffmpeg`, `ffprobe`, Node 20+, Google Chrome, Python 3 with Pillow and numpy, `edge-tts`, `librosa`.

Playwright Chrome launch fails in a sandbox on macOS. Run preview and render outside the sandbox.

### 3. Script and pronunciation

Write `script.txt` as spoken prose that lands near 80–85 seconds. Keep on-screen titles in normal spelling.

Write `script_tts.txt` for the synthesizer only. Change pronunciation there, not in `script.txt`. Example: written “Lead software engineer”, spoken “Leed software engineer”. Past-tense “led” stays “led”.

Verify a suspect line with a short TTS clip and a speech-to-text check before regenerating the full read.

### 4. Voiceover

Use one continuous read. Do not splice paragraph clips.

```bash
bash scripts/tts.sh script_tts.txt audio/flow/vo
```

Default voice: `en-US-AndrewNeural` at `+3%` rate and `+0Hz` pitch. If the user rejects the voice, generate 2–3 neural alternatives and let them pick.

Pad the WAV to 90 seconds with a delay equal to the first music downbeat:

```bash
ffmpeg -y -i audio/flow/vo.wav -af "adelay=DELAY_MS|DELAY_MS,apad=whole_dur=90" -t 90 audio/vo90.wav
```

Time `film.html` stations from `audio/flow/vo.vtt`, shifted by the same delay.

### 5. Music and mix

Prefer a licensed cinematic track over a generated bed. For Incompetech, keep the CC BY credit on the CTA frame and in MP4 metadata.

```bash
python3 scripts/detect_beats.py audio/music.mp3 assets/beats.json
bash scripts/mix.sh audio/music.wav audio/vo90.wav audio/mix90.wav
```

Snap camera moves to nearby beats. `OPEN_WALK` in the example film is the first downbeat.

### 6. Host stills

Use static stand and point stills. Talking-head lip sync, walk cycles, and viseme sprites produced choppy results; use them only if the user explicitly asks to retry that path.

Rules that held up:

- Full body, head to shoes, transparent background
- Same shoes and wardrobe on every pose
- Pointing pose faces the exhibit; mirror if needed
- Align both stills onto a 1100×1152 canvas, feet on one baseline
- Keep the host off-center at the open

```bash
python3 scripts/align_still.py assets/host/stills/stand.png assets/host/stills/aligned/stand.png
python3 scripts/align_still.py assets/host/stills/point.png assets/host/stills/aligned/point.png --mirror
```

Inspect the aligned PNGs. Shoe tips, cuffs, and leftover background fringe are common misses.

### 7. Film

Start from [templates/film.html](templates/film.html). Drive every frame through `window.seek(t)` and set `window.filmReady = true` after fonts, images, and stills load.

Station timing comes from the delayed VTT. Exhibit cards that must show a full screenshot use `object-fit: contain`. CTA copy is large and vertically centered.

Copy `assets/beats.json` to `assets/beats.js` as `window.FILM_BEATS = ...`.

### 8. Preview

```bash
node preview.mjs
```

Read the preview PNGs. Check host feet, exhibit crop, copy size, CTA layout, and transition poses. Fix the film, then preview again. Do not start the 2700-frame render until preview stills look right.

### 9. Render, encode, QA

```bash
node render.mjs
bash scripts/encode.sh audio/mix90.wav out/intro.mp4 "Title" "Artist" "Music credit"
bash scripts/qa.sh out/intro.mp4
```

Confirm duration 90.000s, 1920×1080, 30 fps, 2700 frames. Read the QA extracts from the encoded MP4, not only the JPEG frames.

## Defaults

| Item | Default |
| --- | --- |
| Duration | 90s |
| Voice | en-US-AndrewNeural +3% +0Hz |
| Host poses | stand, point |
| Music | licensed track, ducked |
| Frame capture | Playwright + Chrome, JPEG q88 |
| Encode | libx264 CRF 18, AAC 192k |

## Additional resources

- Film contract, mix graph, and still alignment: [reference.md](reference.md)
- Wesley Howell remake notes: [examples.md](examples.md)
