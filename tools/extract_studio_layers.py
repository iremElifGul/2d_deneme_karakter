#!/usr/bin/env python3
"""
Dikiş Payı - Studio Layer Extractor v2 (1024x2048 Magenta Chroma-Key + Solid Garment Masking)

Uses exterior flood-fill / interior hole-filling so garments (dress, top, bottom,
shoes, hair_front) are 100% SOLID OPAQUE with zero see-through body/underwear,
and surgical facial feature masks so eyes, eyebrows, nose, and lips tint cleanly.
"""

from collections import deque
import os
from PIL import Image, ImageDraw, ImageFilter

W, H = 1024, 2048
BRAIN = "/Users/irem/.gemini/antigravity/brain/16485544-e9bb-418b-8619-0ef4c3d6a76f"
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT_CHAR = os.path.join(ROOT, "assets", "character")
os.makedirs(OUT_CHAR, exist_ok=True)

FILES = {
    "body": os.path.join(BRAIN, "body_base_master_v2_1796372417085.jpg"),
    "face": os.path.join(BRAIN, "body_base_with_face_v2_1796372502352.jpg"),
    "hair": os.path.join(BRAIN, "body_hair_master_grayscale_v2_1796372500480.jpg"),
    "gown": os.path.join(BRAIN, "couture_gown_pearl_maryjane_grayscale_1796372481722.jpg"),
    "blouse": os.path.join(BRAIN, "parisian_blouse_midi_skirt_pure_grayscale_1796372548112.jpg"),
}


def load_normalized(path: str) -> Image.Image:
    im = Image.open(path).convert("RGB")
    scale = min(W / im.width, H / im.height)
    nw = int(round(im.width * scale))
    nh = int(round(im.height * scale))
    resized = im.resize((nw, nh), Image.Resampling.LANCZOS)
    canvas = Image.new("RGB", (W, H), (255, 0, 255))
    canvas.paste(resized, ((W - nw) // 2, (H - nh) // 2))
    return canvas


def remove_magenta(img: Image.Image, low: float = 55.0, high: float = 150.0) -> Image.Image:
    rgba = img.convert("RGBA")
    px = rgba.load()
    low_sq = low * low
    high_sq = high * high
    span = high - low

    for y in range(H):
        for x in range(W):
            r, g, b, a = px[x, y]
            dr = 255 - r
            dg = g
            db = 255 - b
            d_sq = dr * dr + dg * dg + db * db
            if d_sq <= low_sq:
                px[x, y] = (0, 0, 0, 0)
            elif d_sq < high_sq:
                d = d_sq ** 0.5
                na = int(255 * (d - low) / span)
                lum = int(0.299 * r + 0.587 * g + 0.114 * b)
                px[x, y] = (lum, lum, lum, na)
            else:
                if r > g + 30 and b > g + 30:
                    spill = min(r, b) - g
                    r = max(0, r - int(spill * 0.85))
                    b = max(0, b - int(spill * 0.85))
                    px[x, y] = (r, g, b, 255)
    return rgba


def to_neutral_grayscale(rgba: Image.Image) -> Image.Image:
    out = rgba.copy()
    px = out.load()
    for y in range(H):
        for x in range(W):
            r, g, b, a = px[x, y]
            if a == 0:
                continue
            lum = int(0.299 * r + 0.587 * g + 0.114 * b)
            px[x, y] = (lum, lum, lum, a)
    return out


def fill_mask_holes(mask_img: Image.Image) -> Image.Image:
    """
    Removes 1px JPEG noise speckles (opening), closes small outline gaps,
    and fills all interior holes via exterior BFS flood-fill.
    """
    # Remove isolated 1-2px JPEG diff noise on bare arms/legs first
    clean = mask_img.filter(ImageFilter.MinFilter(size=3)).filter(ImageFilter.MaxFilter(size=7))
    # Close tiny gaps along garment seams before flood-filling
    closed = clean.filter(ImageFilter.MaxFilter(size=9)).filter(ImageFilter.MinFilter(size=5))
    px = closed.load()
    visited = bytearray(W * H)
    q = deque()

    for x in range(W):
        if px[x, 0] == 0:
            visited[x] = 1
            q.append((x, 0))
        if px[x, H - 1] == 0:
            visited[(H - 1) * W + x] = 1
            q.append((x, H - 1))
    for y in range(H):
        if px[0, y] == 0:
            visited[y * W] = 1
            q.append((0, y))
        if px[W - 1, y] == 0:
            visited[y * W + (W - 1)] = 1
            q.append((W - 1, y))

    while q:
        x, y = q.popleft()
        for nx, ny in ((x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)):
            if 0 <= nx < W and 0 <= ny < H:
                idx = ny * W + nx
                if not visited[idx] and px[nx, ny] == 0:
                    visited[idx] = 1
                    q.append((nx, ny))

    filled = Image.new("L", (W, H), 0)
    fpx = filled.load()
    for y in range(H):
        row = y * W
        for x in range(W):
            if not visited[row + x]:
                fpx[x, y] = 255
    return filled


def extract_solid_garment(
    edited_rgba: Image.Image,
    base_rgba: Image.Image,
    y_min: int,
    y_max: int,
    x_min: int = 0,
    x_max: int = W,
    diff_thresh: int = 16,
    fill_holes: bool = True,
) -> Image.Image:
    """
    Extracts a 100% solid opaque grayscale garment layer from edited_rgba by
    detecting changed/new pixels against base_rgba, filling all interior holes
    inside the garment outline, and copying crisp grayscale pixels from edited_rgba.
    """
    ep = edited_rgba.load()
    bp = base_rgba.load()

    mask = Image.new("L", (W, H), 0)
    mp = mask.load()

    for y in range(max(0, y_min), min(H, y_max)):
        for x in range(max(0, x_min), min(W, x_max)):
            er, eg, eb, ea = ep[x, y]
            if ea < 60:
                continue
            br, bg, bb, ba = bp[x, y]
            if ba < 40:
                mp[x, y] = 255
            else:
                diff = max(abs(er - br), abs(eg - bg), abs(eb - bb))
                if diff >= diff_thresh:
                    mp[x, y] = 255

    if fill_holes:
        mask = fill_mask_holes(mask)

    mp = mask.load()
    out = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    op = out.load()
    for y in range(max(0, y_min), min(H, y_max)):
        for x in range(max(0, x_min), min(W, x_max)):
            if mp[x, y] > 0:
                er, eg, eb, ea = ep[x, y]
                if ea == 0:
                    continue
                lum = int(0.299 * er + 0.587 * eg + 0.114 * eb)
                op[x, y] = (lum, lum, lum, ea)
    return out


def extract_soft_diff(
    edited_rgba: Image.Image,
    base_rgba: Image.Image,
    y_min: int,
    y_max: int,
    x_min: int,
    x_max: int,
    diff_low: float = 14.0,
    diff_high: float = 34.0,
    only_where_base_transparent: bool = False,
) -> Image.Image:
    out = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    ep = edited_rgba.load()
    bp = base_rgba.load()
    op = out.load()
    span = max(1.0, diff_high - diff_low)

    for y in range(max(0, y_min), min(H, y_max)):
        for x in range(max(0, x_min), min(W, x_max)):
            er, eg, eb, ea = ep[x, y]
            if ea == 0:
                continue
            br, bg, bb, ba = bp[x, y]
            if only_where_base_transparent and ba > 120:
                continue
            if ba < 40:
                na = ea
            else:
                diff = max(abs(er - br), abs(eg - bg), abs(eb - bb))
                if diff <= diff_low:
                    continue
                elif diff >= diff_high:
                    na = ea
                else:
                    na = int(ea * (diff - diff_low) / span)
            lum = int(0.299 * er + 0.587 * eg + 0.114 * eb)
            op[x, y] = (lum, lum, lum, na)
    return out


def remove_small_islands(rgba: Image.Image, min_area: int = 180) -> Image.Image:
    """Removes tiny stray disconnected outline flecks while keeping real garment/hair shapes."""
    px = rgba.load()
    visited = bytearray(W * H)
    out = rgba.copy()
    opx = out.load()

    for y in range(H):
        row = y * W
        for x in range(W):
            idx = row + x
            if visited[idx] or px[x, y][3] < 25:
                continue
            # BFS component
            comp = []
            q = deque([(x, y)])
            visited[idx] = 1
            while q:
                cx, cy = q.popleft()
                comp.append((cx, cy))
                for nx, ny in ((cx - 1, cy), (cx + 1, cy), (cx, cy - 1), (cx, cy + 1)):
                    if 0 <= nx < W and 0 <= ny < H:
                        nidx = ny * W + nx
                        if not visited[nidx] and px[nx, ny][3] >= 25:
                            visited[nidx] = 1
                            q.append((nx, ny))
            if len(comp) < min_area:
                for cx, cy in comp:
                    opx[cx, cy] = (0, 0, 0, 0)
    return out


def extract_underwear_layer(body_rgba: Image.Image) -> Image.Image:
    out = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    bp = body_rgba.load()
    op = out.load()
    for y in range(520, 1120):
        for x in range(340, 684):
            r, g, b, a = bp[x, y]
            if a < 100:
                continue
            if (r - b) >= 6 and r > 150:
                lum = int(0.299 * r + 0.587 * g + 0.114 * b)
                op[x, y] = (lum, lum, lum, a)
    return out


def save_layer(img: Image.Image, name: str):
    path = os.path.join(OUT_CHAR, f"{name}.webp")
    img.save(path, "WEBP", quality=92, method=4)
    print(f"  [layer] {path}")


def tint_image(rgba: Image.Image, rgb) -> Image.Image:
    out = rgba.copy()
    px = out.load()
    tr, tg, tb = rgb
    for y in range(H):
        for x in range(W):
            r, g, b, a = px[x, y]
            if a == 0:
                continue
            px[x, y] = ((r * tr) // 255, (g * tg) // 255, (b * tb) // 255, a)
    return out


def main():
    raw = {k: load_normalized(v) for k, v in FILES.items()}
    keyed = {k: remove_magenta(v) for k, v in raw.items()}

    body_rgba = keyed["body"]
    face_rgba = keyed["face"]
    hair_rgba = keyed["hair"]
    gown_rgba = keyed["gown"]
    blouse_rgba = keyed["blouse"]

    # 1. Body + Underwear + Face Shape (head region extracted in pure grayscale)
    body_gray = to_neutral_grayscale(body_rgba)
    underwear = extract_underwear_layer(body_rgba)
    face_shape = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    fsp = face_shape.load()
    bgp = body_gray.load()
    for y in range(160, 424):
        for x in range(405, 619):
            if bgp[x, y][3] > 0:
                fsp[x, y] = bgp[x, y]
    save_layer(body_gray, "body")
    save_layer(underwear, "underwear")
    save_layer(face_shape, "face_shape")

    # 2. Surgical facial feature bands (tightly bounded to avoid nose/chin bleed!)
    # Inspecting body_base_with_face_v2 normalized to 1024x2048:
    # Head y is ~165..430. Eyebrows ~262..294, Eyes ~292..332, Nose ~326..364, Lips ~366..406
    eyebrows = extract_soft_diff(face_rgba, body_rgba, 260, 294, 424, 600, 18, 38)
    # Eyes: left (424..496) & right (528..600) so nose bridge between 496..528 stays untouched!
    eyes_l = extract_soft_diff(face_rgba, body_rgba, 290, 332, 424, 496, 16, 36)
    eyes_r = extract_soft_diff(face_rgba, body_rgba, 290, 332, 528, 600, 16, 36)
    eyes = Image.alpha_composite(eyes_l, eyes_r)
    nose = extract_soft_diff(face_rgba, body_rgba, 316, 366, 484, 540, 16, 36)
    lips = extract_soft_diff(face_rgba, body_rgba, 368, 408, 470, 554, 16, 36)

    save_layer(eyebrows, "eyebrows")
    save_layer(eyes, "eyes")
    save_layer(nose, "nose")
    save_layer(lips, "lips")

    # Soft cheek blush + eyelid shadow
    makeup = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    md = ImageDraw.Draw(makeup)
    for sign in (-1, 1):
        md.ellipse([512 + sign * 48 - 20, 342 - 12, 512 + sign * 48 + 20, 342 + 12], fill=(235, 235, 235, 195))
        md.ellipse([512 + sign * 44 - 22, 300 - 10, 512 + sign * 44 + 22, 300 + 6], fill=(215, 215, 215, 175))
    makeup = makeup.filter(ImageFilter.GaussianBlur(radius=9))
    save_layer(makeup, "makeup")

    # 3. Solid Hair (back behind body, front over crown/bangs/shoulders)
    hair_back = extract_soft_diff(
        hair_rgba, body_rgba, 100, 1180, 0, W, 16, 40, only_where_base_transparent=True
    )
    hair_front = extract_solid_garment(
        hair_rgba, body_rgba, 100, 1180, 0, W, diff_thresh=18, fill_holes=True
    )
    # Remove hair_back pixels from hair_front so back hair stays strictly behind dresses!
    hbp = hair_back.load()
    hfp = hair_front.load()
    bp = body_rgba.load()
    for y in range(100, 1180):
        for x in range(W):
            if bp[x, y][3] < 40 and hbp[x, y][3] > 200:
                hfp[x, y] = (0, 0, 0, 0)
    save_layer(remove_small_islands(hair_back, 160), "hair_back")
    save_layer(remove_small_islands(hair_front, 260), "hair_front")

    # 4. Solid Couture Gown + Pearl Necklace + Solid Mary-Jane Shoes
    accessory = extract_soft_diff(gown_rgba, body_rgba, 415, 535, 420, 604, 22, 46)
    dress = remove_small_islands(
        extract_solid_garment(gown_rgba, body_rgba, 540, 1735, 0, W, diff_thresh=26, fill_holes=True),
        300,
    )
    shoes = remove_small_islands(
        extract_solid_garment(gown_rgba, body_rgba, 1735, 2020, 0, W, diff_thresh=26, fill_holes=True),
        120,
    )
    save_layer(accessory, "accessory")
    save_layer(dress, "dress")
    save_layer(shoes, "shoes")

    # 5. Solid Parisian Blouse (top) + Solid Pleated Midi Skirt (bottom)
    y_waist = 788
    top = remove_small_islands(
        extract_solid_garment(blouse_rgba, body_rgba, 400, y_waist, 0, W, diff_thresh=26, fill_holes=True),
        300,
    )
    bottom = remove_small_islands(
        extract_solid_garment(blouse_rgba, body_rgba, y_waist - 3, 1700, 0, W, diff_thresh=26, fill_holes=True),
        300,
    )
    save_layer(top, "top")
    save_layer(bottom, "bottom")

    # 6. 3-panel QA preview sheet
    sheet = Image.new("RGB", (W * 3 // 2, H // 2), (246, 239, 228))

    def compose(skin, hair_c, eye_c, lip_c, outfit_mode):
        c = Image.new("RGBA", (W, H), (246, 239, 228, 255))
        if outfit_mode != "base":
            c = Image.alpha_composite(c, tint_image(hair_back, hair_c))
        c = Image.alpha_composite(c, tint_image(body_gray, skin))
        c = Image.alpha_composite(c, underwear)
        if outfit_mode != "base":
            c = Image.alpha_composite(c, tint_image(eyes, eye_c))
            c = Image.alpha_composite(c, tint_image(eyebrows, hair_c))
            c = Image.alpha_composite(c, tint_image(nose, skin))
            c = Image.alpha_composite(c, tint_image(lips, lip_c))
        if outfit_mode == "gown":
            c = Image.alpha_composite(c, tint_image(dress, (248, 240, 228)))
            c = Image.alpha_composite(c, tint_image(shoes, (195, 165, 130)))
            c = Image.alpha_composite(c, tint_image(hair_front, hair_c))
            c = Image.alpha_composite(c, tint_image(accessory, (245, 225, 185)))
        elif outfit_mode == "blouse":
            c = Image.alpha_composite(c, tint_image(bottom, (107, 29, 47)))
            c = Image.alpha_composite(c, tint_image(top, (244, 234, 218)))
            c = Image.alpha_composite(c, tint_image(shoes, (48, 34, 38)))
            c = Image.alpha_composite(c, tint_image(hair_front, hair_c))
        return c.convert("RGB").resize((W // 2, H // 2), Image.Resampling.LANCZOS)

    sheet.paste(compose((230, 194, 168), (58, 37, 32), (94, 123, 104), (184, 92, 104), "base"), (0, 0))
    sheet.paste(compose((242, 211, 190), (62, 36, 28), (76, 118, 96), (186, 86, 98), "gown"), (W // 2, 0))
    sheet.paste(compose((205, 152, 118), (34, 26, 30), (76, 110, 138), (155, 41, 60), "blouse"), (W, 0))
    preview_path = os.path.join(ROOT, "tools", "preview_sheet.webp")
    sheet.save(preview_path, "PNG")
    print(f"Saved v2 QA preview sheet: {preview_path}")


if __name__ == "__main__":
    main()
