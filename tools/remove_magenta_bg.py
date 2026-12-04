#!/usr/bin/env python3
"""
Dikiş Payı - Magenta (#FF00FF) Chroma-Key Background Remover

Usage:
  python3 tools/remove_magenta_bg.py [input_dir] [output_dir]

Defaults:
  input_dir  = assets_raw/character
  output_dir = assets/character

Removes pure magenta (#FF00FF) backgrounds with smooth edge feathering and
magenta spill suppression so both placeholder and hand-drawn 1024x2048 PNG
layers composite cleanly in Flutter's Stack(Positioned.fill).
"""

import os
import sys
from PIL import Image


def remove_magenta(img: Image.Image, low_thresh: float = 45.0, high_thresh: float = 140.0) -> Image.Image:
    """
    Keys out magenta (#FF00FF) background cleanly with despill.
    For a pixel (r, g, b), magenta-ness is measured by how close it is to (255, 0, 255):
      dist = sqrt((255 - r)^2 + g^2 + (255 - b)^2)
    Pixels with dist <= low_thresh become fully transparent (alpha = 0).
    Pixels with dist >= high_thresh keep full alpha (alpha = 255).
    Edge pixels in between get smoothly feathered alpha + magenta spill removal.
    """
    rgba = img.convert("RGBA")
    pixels = rgba.load()
    w, h = rgba.size

    low_sq = low_thresh * low_thresh
    high_sq = high_thresh * high_thresh
    span = high_thresh - low_thresh

    for y in range(h):
        for x in range(w):
            r, g, b, a = pixels[x, y]
            if a == 0:
                continue

            dr = 255 - r
            dg = g
            db = 255 - b
            dist_sq = dr * dr + dg * dg + db * db

            if dist_sq <= low_sq:
                pixels[x, y] = (0, 0, 0, 0)
            elif dist_sq < high_sq:
                dist = dist_sq ** 0.5
                alpha_factor = (dist - low_thresh) / span
                new_a = int(a * alpha_factor)
                # Suppress magenta fringe: pull excess R and B toward G
                spill = min(r, b) - g
                if spill > 0:
                    r = max(0, r - int(spill * 0.85))
                    b = max(0, b - int(spill * 0.85))
                pixels[x, y] = (r, g, b, new_a)
            else:
                # Subtle despill on anti-aliased boundary pixels
                if r > g + 35 and b > g + 35:
                    spill = min(r, b) - g
                    r = max(0, r - int(spill * 0.5))
                    b = max(0, b - int(spill * 0.5))
                    pixels[x, y] = (r, g, b, a)

    return rgba


def main():
    root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    in_dir = sys.argv[1] if len(sys.argv) > 1 else os.path.join(root, "assets_raw", "character")
    out_dir = sys.argv[2] if len(sys.argv) > 2 else os.path.join(root, "assets", "character")

    os.makedirs(out_dir, exist_ok=True)
    files = sorted(f for f in os.listdir(in_dir) if f.lower().endswith(".png"))
    if not files:
        print(f"No PNG files found in {in_dir}")
        return

    print(f"Removing magenta (#FF00FF) background from {len(files)} files...")
    for fname in files:
        src = os.path.join(in_dir, fname)
        dst = os.path.join(out_dir, fname)
        with Image.open(src) as im:
            cleaned = remove_magenta(im)
            cleaned.save(dst, "PNG")
        print(f"  [cutout] {dst}")

    print("All character layers cleanly keyed to transparent PNGs!")


if __name__ == "__main__":
    main()
