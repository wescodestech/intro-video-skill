# intro-video skill

Cursor and Claude skill for producing a 90-second HTML-rendered intro film.

The same skill directory is published at:

- `skills/intro-video/` — canonical skill
- `.cursor/skills/intro-video` — Cursor project skill
- `.claude/skills/intro-video` — Claude Code project skill

Open this repository in Cursor or Claude Code to load the skill automatically.

## Install personally

```bash
./install.sh
```

This copies the skill to:

- Cursor: `~/.cursor/skills/intro-video`
- Claude Code: `~/.claude/skills/intro-video`

If a Cursor user Agent Store is present, the installer also copies the skill there.

## What the skill does

1. Write a spoken 90-second script
2. Generate continuous neural voiceover
3. Mix ducked, beat-aligned music
4. Composite a 360 HTML gallery with host stills
5. Preview stills, render 2700 frames, encode MP4

The Wesley Howell film in `skills/intro-video/example/wesley-howell/` is the reference cut.

## Requirements

- macOS or Linux
- ffmpeg / ffprobe
- Node 20+
- Google Chrome
- Python 3 with Pillow, numpy, and librosa
- edge-tts

## License notes

Example music is “Cipher” by Kevin MacLeod (incompetech.com), licensed under Creative Commons Attribution 4.0. Keep the credit if you reuse that track.

Host stills and screenshots in the example are personal production assets.
