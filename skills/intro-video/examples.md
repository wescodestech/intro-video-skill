# Examples

## Remake the Wesley Howell film

Working files live in `example/wesley-howell/`.

1. Copy that directory to a writable film folder.
2. Run `scripts/setup.sh`.
3. Reuse `script.txt`. For TTS, write `script_tts.txt` with “Leed software engineer” and leave “I led the twenty twenty-six cutover” unchanged.
4. Generate AndrewNeural VO, delay by 859 ms, mix with Cipher.
5. Keep stand and point stills. Do not restore the walk still.
6. Preview, render, encode.

On-screen CTA credit:

```
Music: “Cipher” Kevin MacLeod (incompetech.com) · CC BY 4.0
```

MP4 comment metadata uses the same credit.

Station map from the delayed Andrew VTT:

| Station | VO window | Angle | Host |
| --- | --- | --- | --- |
| hook | 0.00–3.20 | 0 | stand, hero |
| name | 2.96–10.32 | 45 | stand |
| garmin | 10.22–20.50 | 90 | point |
| civic | 20.40–27.88 | 135 | point |
| tmobile | 27.65–45.10 | 180 | point |
| impact | 44.85–65.95 | 225 | point |
| craft | 65.73–75.10 | 270 | stand |
| cta | 74.85–90.00 | 315 | stand, host on the right |

Preview times that caught real defects: `12.4`, `23`, `32`, `54`, `67.2`, `75.4`, `80`, `86`.

## New person, same pipeline

User: “Make a 90 second intro for my portfolio site.”

1. Draft `script.txt` from the resume and site.
2. Capture complete page screenshots.
3. Generate or supply stand and point host stills.
4. Pick a licensed track and detect beats.
5. Fill `templates/film.html` stations from the delayed VTT.
6. Preview, then render.

## Recut after a script rewrite

User: “I rewrote the script. Remake the video.”

Keep visual assets if they still match. Regenerate VO, VTT, station times, mix, preview, render, and encode. Re-check pronunciation on names and titles.
