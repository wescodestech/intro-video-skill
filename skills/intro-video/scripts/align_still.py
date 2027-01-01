#!/usr/bin/env python3
"""Key a studio still and plant it on the 1100x1152 host canvas."""
from __future__ import annotations

import argparse
from collections import deque
from pathlib import Path

from PIL import Image


CANVAS = (1100, 1152)
FOOT_X = 540
BASELINE = 1110
TOL = 38


def dist(a, b) -> int:
    return abs(a[0] - b[0]) + abs(a[1] - b[1]) + abs(a[2] - b[2])


def key_background(im: Image.Image) -> Image.Image:
    im = im.convert("RGBA")
    w, h = im.size
    px = im.load()
    seed = px[2, 2][:3]
    seen = bytearray(w * h)
    q = deque()

    def push(x: int, y: int) -> None:
        i = y * w + x
        if seen[i]:
            return
        r, g, b, _a = px[x, y]
        dark = (r + g + b) < 90
        green = g > r + 40 and g > b + 40
        if dist((r, g, b), seed) <= TOL and (dark or green or dist((r, g, b), seed) <= 18):
            seen[i] = 1
            q.append((x, y))

    for x in range(w):
        push(x, 0)
        push(x, h - 1)
    for y in range(h):
        push(0, y)
        push(w - 1, y)

    while q:
        x, y = q.popleft()
        px[x, y] = (0, 0, 0, 0)
        if x > 0:
            push(x - 1, y)
        if x + 1 < w:
            push(x + 1, y)
        if y > 0:
            push(x, y - 1)
        if y + 1 < h:
            push(x, y + 1)
    return im


def opaque_bbox(im: Image.Image):
    alpha = im.getchannel("A")
    return alpha.getbbox()


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("src")
    parser.add_argument("dest")
    parser.add_argument("--mirror", action="store_true")
    parser.add_argument("--already-keyed", action="store_true")
    args = parser.parse_args()

    im = Image.open(args.src).convert("RGBA")
    if args.mirror:
        im = im.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
    if not args.already_keyed:
        im = key_background(im)

    bbox = opaque_bbox(im)
    if not bbox:
        raise SystemExit("no opaque pixels after key")
    cropped = im.crop(bbox)
    max_w, max_h = 980, 1080
    scale = min(max_w / cropped.width, max_h / cropped.height, 1.0)
    new_size = (max(1, int(cropped.width * scale)), max(1, int(cropped.height * scale)))
    fitted = cropped.resize(new_size, Image.Resampling.LANCZOS)

    canvas = Image.new("RGBA", CANVAS, (0, 0, 0, 0))
    x = FOOT_X - fitted.width // 2
    y = BASELINE - fitted.height
    canvas.paste(fitted, (x, y), fitted)
    dest = Path(args.dest)
    dest.parent.mkdir(parents=True, exist_ok=True)
    canvas.save(dest)
    print(f"wrote {dest} size={fitted.size} origin=({x},{y})")


if __name__ == "__main__":
    main()
