#!/usr/bin/env python3
"""
Fetches 4 free public-domain / CC Wikimedia Commons architectural & coastal photos
and applies a rich painterly visual-novel illustration stylization (warm vintage
atelier color grading, edge-preserving smoothing, soft golden-hour bloom & vignette)
to produce 900x1600 backgrounds for Dikiş Payı.
"""

import json
import os
import urllib.parse
import urllib.request
from PIL import Image, ImageEnhance, ImageFilter, ImageOps

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT_DIR = os.path.join(ROOT, "assets", "backgrounds")
os.makedirs(OUT_DIR, exist_ok=True)

HEADERS = {"User-Agent": "DikisPayiGameAssetBuilder/1.0 (https://github.com/iremElifGul/2d_deneme_karakter)"}

SCENES = [
    (
        "liman_kenti",
        "Mediterranean harbor sunset",
        (255, 224, 192),  # warm golden hour tint
        1.25,
    ),
    (
        "atolye_13",
        "tailor shop interior",
        (248, 220, 196),  # warm atelier amber
        1.18,
    ),
    (
        "ayna_gecis",
        "Versailles Hall of Mirrors",
        (196, 184, 245),  # mystical violet-gold mirror glow
        1.22,
    ),
    (
        "dugun_salonu",
        "palace ballroom chandelier",
        (255, 232, 206),  # gilded ballroom glow
        1.20,
    ),
]


def search_wikimedia_image(query: str):
    params = urllib.parse.urlencode({
        "action": "query",
        "generator": "search",
        "gsrsearch": f"filetype:bitmap {query}",
        "gsrnamespace": 6,
        "gsrlimit": 8,
        "prop": "imageinfo",
        "iiprop": "url|size|mime",
        "iiurlwidth": 1400,
        "format": "json",
    })
    url = f"https://commons.wikimedia.org/w/api.php?{params}"
    req = urllib.request.Request(url, headers=HEADERS)
    with urllib.request.urlopen(req, timeout=20) as resp:
        data = json.loads(resp.read().decode("utf-8"))

    pages = data.get("query", {}).get("pages", {}).values()
    best_url = None
    best_score = -1
    for p in pages:
        infos = p.get("imageinfo", [])
        if not infos:
            continue
        info = infos[0]
        mime = info.get("mime", "")
        if mime not in ("image/jpeg", "image/png"):
            continue
        w = info.get("width", 0)
        h = info.get("height", 0)
        if w < 800 or h < 600:
            continue
        thumb = info.get("thumburl") or info.get("url")
        score = min(w, h)
        if score > best_score:
            best_score = score
            best_url = thumb
    return best_url


def stylize_visual_novel(img: Image.Image, tint_rgb, saturation: float) -> Image.Image:
    # Smart portrait 9:16 crop (900x1600)
    img = ImageOps.fit(img.convert("RGB"), (900, 1600), method=Image.Resampling.LANCZOS)

    # Painterly smoothing: median filter removes photographic noise into brush-like planes
    painted = img.filter(ImageFilter.MedianFilter(size=5))
    painted = painted.filter(ImageFilter.SMOOTH_MORE)

    # Blend subtle original detail back so architecture stays crisp
    base = Image.blend(painted, img, 0.28)

    # Soft romantic bloom on highlights
    bloom = base.filter(ImageFilter.GaussianBlur(radius=18))
    bloom = ImageEnhance.Brightness(bloom).enhance(1.15)
    base = Image.blend(base, bloom, 0.22)

    # Warm vintage color grading
    tint_layer = Image.new("RGB", base.size, tint_rgb)
    base = Image.blend(base, tint_layer, 0.14)
    base = ImageEnhance.Color(base).enhance(saturation)
    base = ImageEnhance.Contrast(base).enhance(1.12)

    return base


def main():
    for name, query, tint, sat in SCENES:
        print(f"Fetching Wikimedia photo for {name} ({query})...")
        url = search_wikimedia_image(query)
        if not url:
            print(f"  WARNING: No image found for {name}")
            continue
        req = urllib.request.Request(url, headers=HEADERS)
        tmp_path = os.path.join(OUT_DIR, f"_{name}_src.jpg")
        with urllib.request.urlopen(req, timeout=25) as resp, open(tmp_path, "wb") as f:
            f.write(resp.read())

        with Image.open(tmp_path) as im:
            out = stylize_visual_novel(im, tint, sat)
            # Save as webp (matching git hook) AND png
            webp_path = os.path.join(OUT_DIR, f"{name}.webp")
            out.save(webp_path, "WEBP", quality=88)
            print(f"  [saved] {webp_path}")
        os.remove(tmp_path)


if __name__ == "__main__":
    main()
