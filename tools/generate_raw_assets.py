#!/usr/bin/env python3
"""
Dikiş Payı - Raw Asset Generator (Magenta #FF00FF Background)

Generates strictly ONE 1024x2048 grayscale PNG per character layer on a pure
magenta (#FF00FF) background into `assets_raw/character/`, plus atmospheric
scene backgrounds into `assets/backgrounds/`.

Run `python3 tools/remove_magenta_bg.py` afterwards to key out the magenta
background and produce clean transparent RGBA PNGs in `assets/character/`.
"""

import math
import os
from PIL import Image, ImageDraw, ImageFilter

W, H = 1024, 2048
MAGENTA = (255, 0, 255)
CX = W // 2  # 512

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
RAW_CHAR_DIR = os.path.join(ROOT, "assets_raw", "character")
BG_DIR = os.path.join(ROOT, "assets", "backgrounds")

os.makedirs(RAW_CHAR_DIR, exist_ok=True)
os.makedirs(BG_DIR, exist_ok=True)


def new_canvas():
    """Creates a 1024x2048 RGBA canvas filled with pure transparent, then composites onto magenta on save."""
    return Image.new("RGBA", (W, H), (0, 0, 0, 0))


def save_on_magenta(img: Image.Image, filename: str):
    """Composites an RGBA layer onto a pure #FF00FF magenta background and saves as RGB PNG."""
    bg = Image.new("RGBA", (W, H), (*MAGENTA, 255))
    # Ensure no accidental pure magenta pixels exist in the artwork (all artwork is grayscale)
    out = Image.alpha_composite(bg, img).convert("RGB")
    path = os.path.join(RAW_CHAR_DIR, filename)
    out.save(path, "PNG")
    print(f"  [raw] {path}")


def g(v: int, a: int = 255):
    """Grayscale RGBA helper."""
    v = max(0, min(255, v))
    return (v, v, v, a)


def draw_symmetric_polygon(draw, right_points, fill, outline=None, width=2):
    """Given points on the right half (x >= CX), mirrors to create a symmetric polygon."""
    left_points = [(2 * CX - x, y) for (x, y) in reversed(right_points)]
    poly = right_points + left_points
    draw.polygon(poly, fill=fill, outline=outline)
    if outline and width > 1:
        draw.line(poly + [poly[0]], fill=outline, width=width, joint="curve")


def generate_body():
    img = new_canvas()
    d = ImageDraw.Draw(img)

    # Subtle shadow layer for limbs and torso
    # Arms (relaxed graceful pose)
    for sign in (-1, 1):
        arm = [
            (CX + sign * 145, 585),
            (CX + sign * 185, 610),
            (CX + sign * 212, 850),
            (CX + sign * 238, 1085),
            (CX + sign * 252, 1150),
            (CX + sign * 235, 1185),
            (CX + sign * 212, 1175),
            (CX + sign * 204, 1110),
            (CX + sign * 172, 865),
            (CX + sign * 138, 675),
        ]
        d.polygon(arm, fill=g(228), outline=g(145))
        # Inner arm highlight
        arm_hi = [
            (CX + sign * 155, 615),
            (CX + sign * 174, 625),
            (CX + sign * 198, 855),
            (CX + sign * 222, 1090),
            (CX + sign * 212, 1095),
            (CX + sign * 185, 860),
        ]
        d.polygon(arm_hi, fill=g(242))

    # Legs
    for sign in (-1, 1):
        leg = [
            (CX + sign * 8, 1125),
            (CX + sign * 148, 1065),
            (CX + sign * 134, 1340),
            (CX + sign * 102, 1475),
            (CX + sign * 112, 1625),
            (CX + sign * 82, 1795),
            (CX + sign * 92, 1895),
            (CX + sign * 58, 1922),
            (CX + sign * 30, 1905),
            (CX + sign * 42, 1795),
            (CX + sign * 24, 1610),
            (CX + sign * 36, 1470),
            (CX + sign * 14, 1320),
        ]
        d.polygon(leg, fill=g(232), outline=g(145))
        # Thigh / shin highlight
        leg_hi = [
            (CX + sign * 58, 1130),
            (CX + sign * 98, 1130),
            (CX + sign * 92, 1445),
            (CX + sign * 74, 1770),
            (CX + sign * 58, 1770),
            (CX + sign * 62, 1445),
        ]
        d.polygon(leg_hi, fill=g(246))

    # Torso & Neck
    torso_right = [
        (CX, 495),
        (CX + 42, 495),
        (CX + 46, 565),
        (CX + 158, 588),
        (CX + 168, 635),
        (CX + 136, 760),
        (CX + 104, 885),
        (CX + 148, 1015),
        (CX + 154, 1095),
        (CX + 128, 1155),
        (CX, 1168),
    ]
    draw_symmetric_polygon(d, torso_right, fill=g(236), outline=g(140), width=3)

    # Collarbone & neck shadow
    d.polygon([(CX - 40, 500), (CX + 40, 500), (CX + 35, 535), (CX, 548), (CX - 35, 535)], fill=g(205))
    d.arc([CX - 115, 585, CX - 10, 625], 10, 155, fill=g(175), width=3)
    d.arc([CX + 10, 585, CX + 115, 625], 25, 170, fill=g(175), width=3)

    # Subtle center torso highlight (opaque to avoid magenta bleed on RGB composite)
    d.ellipse([CX - 55, 650, CX + 55, 845], fill=g(244))

    # Ears (behind face_shape)
    d.ellipse([CX - 134, 345, CX - 104, 412], fill=g(224), outline=g(145), width=3)
    d.ellipse([CX + 104, 345, CX + 134, 412], fill=g(224), outline=g(145), width=3)

    # Base bald head silhouette (matched by face_shape)
    d.ellipse([CX - 118, 224, CX + 118, 508], fill=g(236), outline=g(140), width=3)

    save_on_magenta(img, "body.webp")


def generate_underwear():
    """Modest neutral mannequin-style strapless bandeau + briefs (App Store compliant)."""
    img = new_canvas()
    d = ImageDraw.Draw(img)

    # Strapless bandeau top (fits cleanly under off-shoulder gowns too)
    top_right = [
        (CX, 682),
        (CX + 56, 676),
        (CX + 132, 686),
        (CX + 128, 775),
        (CX + 110, 785),
        (CX, 788),
    ]
    draw_symmetric_polygon(d, top_right, fill=g(244), outline=g(180), width=3)

    # Briefs
    briefs_right = [
        (CX, 985),
        (CX + 138, 988),
        (CX + 152, 1072),
        (CX + 85, 1140),
        (CX + 18, 1166),
        (CX, 1168),
    ]
    draw_symmetric_polygon(d, briefs_right, fill=g(244), outline=g(180), width=3)
    # Waistband line
    d.line([(CX - 138, 1002), (CX + 138, 1002)], fill=g(195), width=4)

    save_on_magenta(img, "underwear.webp")


def generate_face_shape():
    """Sculpted oval face contour in grayscale (tintable with skin color)."""
    img = new_canvas()
    d = ImageDraw.Draw(img)

    face_right = [
        (CX, 224),
        (CX + 78, 236),
        (CX + 114, 295),
        (CX + 118, 372),
        (CX + 102, 442),
        (CX + 56, 494),
        (CX, 512),
    ]
    draw_symmetric_polygon(d, face_right, fill=g(240), outline=g(150), width=3)
    # Soft opaque highlight accents (never semi-transparent over magenta!)
    d.ellipse([CX - 70, 260, CX + 70, 325], fill=g(246))
    d.ellipse([CX - 66, 392, CX - 32, 428], fill=g(245))
    d.ellipse([CX + 32, 392, CX + 66, 428], fill=g(245))
    d.ellipse([CX - 20, 478, CX + 20, 498], fill=g(245))

    save_on_magenta(img, "face_shape.webp")


def generate_eyes():
    """Single grayscale almond fashion-doll eyes (tintable iris + dark lashes)."""
    img = new_canvas()
    d = ImageDraw.Draw(img)

    for sign in (-1, 1):
        ex = CX + sign * 56
        ey = 362
        # Eye aperture (light neutral base)
        d.ellipse([ex - 30, ey - 17, ex + 30, ey + 17], fill=g(245), outline=g(65), width=3)
        # Iris (bright grayscale so modulate tints cleanly)
        d.ellipse([ex - 16, ey - 15, ex + 16, ey + 15], fill=g(215), outline=g(85), width=2)
        # Inner iris ring
        d.ellipse([ex - 11, ey - 10, ex + 11, ey + 10], fill=g(235))
        # Pupil (very dark so it stays dark under modulate)
        d.ellipse([ex - 7, ey - 7, ex + 7, ey + 7], fill=g(28))
        # Catchlight
        d.ellipse([ex - 8, ey - 9, ex - 2, ey - 3], fill=g(255))
        d.ellipse([ex + 4, ey + 3, ex + 8, ey + 7], fill=g(250))
        # Upper dramatic lash line
        lash_pts = [
            (ex - 32 * sign, ey + 2),
            (ex - 14 * sign, ey - 16),
            (ex + 12 * sign, ey - 17),
            (ex + 34 * sign, ey - 6),
            (ex + 38 * sign, ey - 12),
        ]
        d.line(lash_pts, fill=g(30), width=6, joint="curve")
        # Subtle eyelid crease
        d.arc([ex - 30, ey - 28, ex + 30, ey - 4], 195, 345, fill=g(110), width=2)

    save_on_magenta(img, "eyes.webp")


def generate_eyebrows():
    """Single grayscale arched eyebrows (tintable)."""
    img = new_canvas()
    d = ImageDraw.Draw(img)

    for sign in (-1, 1):
        pts = [
            (CX + sign * 20, 326),
            (CX + sign * 56, 314),
            (CX + sign * 88, 322),
            (CX + sign * 96, 330),
            (CX + sign * 86, 331),
            (CX + sign * 56, 324),
            (CX + sign * 22, 334),
        ]
        d.polygon(pts, fill=g(210), outline=g(130))

    save_on_magenta(img, "eyebrows.webp")


def generate_nose():
    """Single subtle grayscale nose shading."""
    img = new_canvas()
    d = ImageDraw.Draw(img)

    # Nose bridge highlight & soft side shadow (opaque)
    d.line([(CX - 4, 372), (CX - 7, 418), (CX, 427), (CX + 7, 418)], fill=g(165), width=3, joint="curve")
    d.line([(CX, 375), (CX, 418)], fill=g(248), width=4)
    # Soft nostrils
    d.ellipse([CX - 14, 418, CX - 5, 425], fill=g(135))
    d.ellipse([CX + 5, 418, CX + 14, 425], fill=g(135))

    save_on_magenta(img, "nose.webp")


def generate_lips():
    """Single grayscale sculpted lips (tintable)."""
    img = new_canvas()
    d = ImageDraw.Draw(img)

    # Upper lip (cupid's bow)
    upper = [
        (CX - 34, 464),
        (CX - 14, 452),
        (CX, 457),
        (CX + 14, 452),
        (CX + 34, 464),
        (CX, 468),
    ]
    d.polygon(upper, fill=g(215), outline=g(125))
    # Lower lip (fuller, brighter highlight)
    lower = [
        (CX - 32, 464),
        (CX, 468),
        (CX + 32, 464),
        (CX + 20, 480),
        (CX, 484),
        (CX - 20, 480),
    ]
    d.polygon(lower, fill=g(236), outline=g(130))
    # Lip gloss highlight
    d.ellipse([CX - 14, 471, CX + 14, 478], fill=g(254))
    # Lip parting line
    d.line([(CX - 33, 464), (CX, 468), (CX + 33, 464)], fill=g(95), width=2)

    save_on_magenta(img, "lips.webp")


def generate_makeup():
    """Single grayscale blush + eyeshadow layer (tintable, opaque before key)."""
    img = new_canvas()
    d = ImageDraw.Draw(img)

    for sign in (-1, 1):
        cx = CX + sign * 64
        cy = 408
        d.ellipse([cx - 26, cy - 12, cx + 26, cy + 12], fill=g(228))
        ex = CX + sign * 56
        ey = 348
        d.ellipse([ex - 32, ey - 12, ex + 32, ey + 5], fill=g(215))

    save_on_magenta(img, "makeup.webp")


def generate_hair_back():
    """Single grayscale flowing back hair silhouette (tintable)."""
    img = new_canvas()
    d = ImageDraw.Draw(img)

    back_right = [
        (CX, 172),
        (CX + 115, 185),
        (CX + 185, 275),
        (CX + 205, 425),
        (CX + 225, 620),
        (CX + 240, 820),
        (CX + 195, 965),
        (CX + 110, 1005),
        (CX, 985),
    ]
    draw_symmetric_polygon(d, back_right, fill=g(195), outline=g(110), width=4)

    # Soft wave shading lines
    for sign in (-1, 1):
        for offset in (45, 95, 145):
            pts = [
                (CX + sign * offset, 260),
                (CX + sign * (offset + 22), 480),
                (CX + sign * (offset + 10), 720),
                (CX + sign * (offset + 26), 940),
            ]
            d.line(pts, fill=g(165), width=6, joint="curve")

    save_on_magenta(img, "hair_back.webp")


def generate_hair_front():
    """Single grayscale parted bangs + face-framing front hair (tintable)."""
    img = new_canvas()
    d = ImageDraw.Draw(img)

    # Crown volume
    crown_right = [
        (CX, 166),
        (CX + 105, 180),
        (CX + 158, 250),
        (CX + 156, 365),
        (CX + 122, 345),
        (CX + 108, 268),
        (CX + 46, 240),
        (CX, 248),
    ]
    draw_symmetric_polygon(d, crown_right, fill=g(228), outline=g(120), width=3)

    # Side sweeping bangs & framing locks
    left_lock = [
        (CX - 8, 224),
        (CX - 112, 232),
        (CX - 155, 315),
        (CX - 165, 515),
        (CX - 135, 615),
        (CX - 108, 575),
        (CX - 122, 420),
        (CX - 98, 295),
        (CX - 35, 265),
    ]
    d.polygon(left_lock, fill=g(236), outline=g(125))

    right_lock = [
        (CX + 8, 224),
        (CX + 112, 232),
        (CX + 155, 315),
        (CX + 165, 515),
        (CX + 135, 615),
        (CX + 108, 575),
        (CX + 122, 420),
        (CX + 98, 295),
        (CX + 35, 265),
    ]
    d.polygon(right_lock, fill=g(236), outline=g(125))

    # Gloss highlight band across crown
    d.arc([CX - 120, 195, CX + 120, 295], 200, 340, fill=g(254), width=12)

    save_on_magenta(img, "hair_front.webp")


def generate_bottom():
    """Single grayscale high-waisted pleated midi skirt (tintable)."""
    img = new_canvas()
    d = ImageDraw.Draw(img)

    skirt_right = [
        (CX, 878),
        (CX + 112, 878),
        (CX + 164, 1020),
        (CX + 235, 1340),
        (CX + 258, 1485),
        (CX, 1502),
    ]
    draw_symmetric_polygon(d, skirt_right, fill=g(226), outline=g(120), width=4)

    # Waistband
    d.rectangle([CX - 114, 876, CX + 114, 916], fill=g(205), outline=g(115), width=3)

    # Pleat shadows & highlights
    for offset in (-150, -90, -35, 35, 90, 150):
        top_x = CX + int(offset * 0.52)
        bot_x = CX + offset
        d.line([(top_x, 918), (bot_x, 1492)], fill=g(180), width=6)
        d.line([(top_x + 8, 918), (bot_x + 10, 1492)], fill=g(244), width=4)

    save_on_magenta(img, "bottom.webp")


def generate_top():
    """Single grayscale tailored vintage-atelier blouse (tintable)."""
    img = new_canvas()
    d = ImageDraw.Draw(img)

    # Puffed short sleeves
    for sign in (-1, 1):
        sleeve = [
            (CX + sign * 120, 578),
            (CX + sign * 208, 610),
            (CX + sign * 224, 715),
            (CX + sign * 195, 760),
            (CX + sign * 140, 745),
        ]
        d.polygon(sleeve, fill=g(232), outline=g(125))

    # Blouse bodice
    bodice_right = [
        (CX, 578),
        (CX + 56, 565),
        (CX + 148, 588),
        (CX + 150, 748),
        (CX + 116, 895),
        (CX, 905),
    ]
    draw_symmetric_polygon(d, bodice_right, fill=g(240), outline=g(125), width=4)

    # Vintage collar lapels
    for sign in (-1, 1):
        lapel = [
            (CX, 632),
            (CX + sign * 58, 568),
            (CX + sign * 92, 618),
            (CX + sign * 38, 660),
        ]
        d.polygon(lapel, fill=g(250), outline=g(135))

    # Center placket & buttons
    d.line([(CX, 632), (CX, 902)], fill=g(155), width=3)
    for by in (675, 730, 785, 840):
        d.ellipse([CX - 6, by - 6, CX + 6, by + 6], fill=g(252), outline=g(130), width=2)

    save_on_magenta(img, "top.webp")


def generate_dress():
    """Single grayscale couture A-line atelier gown (tintable)."""
    img = new_canvas()
    d = ImageDraw.Draw(img)

    # Flowing gown skirt
    gown_right = [
        (CX, 870),
        (CX + 112, 875),
        (CX + 195, 1085),
        (CX + 295, 1460),
        (CX + 335, 1745),
        (CX + 185, 1778),
        (CX, 1785),
    ]
    draw_symmetric_polygon(d, gown_right, fill=g(234), outline=g(125), width=4)

    # Skirt drape folds
    for offset in (-210, -130, -55, 55, 130, 210):
        tx = CX + int(offset * 0.36)
        bx = CX + offset
        d.line([(tx, 895), (bx, 1765)], fill=g(192), width=8)
        d.line([(tx + 12, 895), (bx + 14, 1765)], fill=g(250), width=5)

    # Sweetheart fitted bodice
    bodice_right = [
        (CX, 658),
        (CX + 58, 630),
        (CX + 135, 652),
        (CX + 138, 755),
        (CX + 112, 882),
        (CX, 888),
    ]
    draw_symmetric_polygon(d, bodice_right, fill=g(242), outline=g(125), width=4)

    # Delicate off-shoulder drape straps
    for sign in (-1, 1):
        strap = [
            (CX + sign * 126, 648),
            (CX + sign * 195, 655),
            (CX + sign * 204, 695),
            (CX + sign * 136, 692),
        ]
        d.polygon(strap, fill=g(248), outline=g(135))

    # Satin waist sash
    d.rectangle([CX - 114, 862, CX + 114, 902], fill=g(210), outline=g(120), width=3)

    save_on_magenta(img, "dress.webp")


def generate_shoes():
    """Single grayscale classic Mary Jane / couture heels (tintable)."""
    img = new_canvas()
    d = ImageDraw.Draw(img)

    for sign in (-1, 1):
        shoe = [
            (CX + sign * 40, 1805),
            (CX + sign * 84, 1805),
            (CX + sign * 96, 1898),
            (CX + sign * 58, 1930),
            (CX + sign * 28, 1906),
        ]
        d.polygon(shoe, fill=g(212), outline=g(105))
        # Ankle strap
        d.rectangle(
            [min(CX + sign * 38, CX + sign * 86), 1808, max(CX + sign * 38, CX + sign * 86), 1824],
            fill=g(228),
            outline=g(105),
            width=2,
        )
        # Toe cap highlight
        d.ellipse(
            [min(CX + sign * 38, CX + sign * 84), 1882, max(CX + sign * 38, CX + sign * 84), 1922],
            fill=g(242),
        )

    save_on_magenta(img, "shoes.webp")


def generate_accessory():
    """Single grayscale vintage pearl necklace + hair comb/ribbon (tintable)."""
    img = new_canvas()
    d = ImageDraw.Draw(img)

    # Pearl necklace around collarbone
    num_pearls = 13
    for i in range(num_pearls):
        t = i / (num_pearls - 1)
        angle = math.pi * (0.15 + 0.70 * t)
        px = CX + int(math.cos(angle) * 74)
        py = 568 + int(math.sin(angle) * 58)
        r = 8 if i == num_pearls // 2 else 6
        d.ellipse([px - r, py - r, px + r, py + r], fill=g(246), outline=g(135), width=2)
        d.ellipse([px - r + 2, py - r + 2, px - r + 5, py - r + 5], fill=g(255))

    # Hairpin / vintage comb on right temple
    d.polygon(
        [(CX + 62, 224), (CX + 124, 212), (CX + 136, 242), (CX + 72, 246)],
        fill=g(242),
        outline=g(125),
    )
    d.ellipse([CX + 90, 220, CX + 110, 240], fill=g(255), outline=g(135), width=2)

    save_on_magenta(img, "accessory.webp")


def generate_background(name: str, top_rgb, mid_rgb, bot_rgb, accent_rgb, motif: str):
    """Generates an atmospheric 900x1600 vintage-atelier scene background PNG."""
    bw, bh = 900, 1600
    img = Image.new("RGB", (bw, bh), top_rgb)
    d = ImageDraw.Draw(img)

    # Vertical smooth 3-stop gradient
    for y in range(bh):
        if y < bh * 0.55:
            t = y / (bh * 0.55)
            c = tuple(int(top_rgb[i] * (1 - t) + mid_rgb[i] * t) for i in range(3))
        else:
            t = (y - bh * 0.55) / (bh * 0.45)
            c = tuple(int(mid_rgb[i] * (1 - t) + bot_rgb[i] * t) for i in range(3))
        d.line([(0, y), (bw, y)], fill=c)

    # Subtle architectural / atmospheric motifs
    if motif == "harbor":
        # Sun/moon glow over Liman Kenti sea
        d.ellipse([270, 260, 630, 620], fill=accent_rgb)
        # Distant coastal hills
        d.polygon([(0, 860), (240, 740), (540, 810), (900, 720), (900, 960), (0, 960)], fill=(38, 46, 68))
        # Sea horizon shimmer
        for sy in range(960, 1280, 18):
            w = max(40, 320 - (sy - 960))
            d.line([(450 - w, sy), (450 + w, sy)], fill=accent_rgb, width=3)
    elif motif == "atelier":
        # Vintage arched tall windows & warm golden sunbeams
        for wx in (140, 560):
            d.rounded_rectangle([wx, 180, wx + 200, 760], radius=100, outline=accent_rgb, width=6)
            d.line([(wx + 100, 180), (wx + 100, 760)], fill=accent_rgb, width=3)
            d.line([(wx, 470), (wx + 200, 470)], fill=accent_rgb, width=3)
        # Ornate standing mirror frame silhouette in center
        d.rounded_rectangle([320, 240, 580, 1020], radius=130, outline=accent_rgb, width=10)
        d.rounded_rectangle([340, 260, 560, 1000], radius=115, outline=(246, 239, 228), width=3)
    elif motif == "mirror":
        # Magical swirling concentric mirror rings
        for r in range(80, 700, 65):
            d.ellipse([450 - r, 720 - r, 450 + r, 720 + r], outline=accent_rgb, width=4)
    elif motif == "wedding":
        # Grand gilded ballroom arches & chandelier glow
        d.ellipse([260, 90, 640, 470], fill=accent_rgb)
        for ax in (60, 330, 600):
            d.rounded_rectangle([ax, 220, ax + 240, 960], radius=120, outline=(240, 220, 180), width=5)

    img = img.filter(ImageFilter.GaussianBlur(radius=3))
    path = os.path.join(BG_DIR, name)
    img.save(path, "PNG")
    print(f"  [bg]  {path}")


def main():
    print("Generating raw 1024x2048 character layers on pure magenta (#FF00FF)...")
    generate_body()
    generate_underwear()
    generate_face_shape()
    generate_eyes()
    generate_eyebrows()
    generate_nose()
    generate_lips()
    generate_makeup()
    generate_hair_back()
    generate_hair_front()
    generate_bottom()
    generate_top()
    generate_dress()
    generate_shoes()
    generate_accessory()

    print("Generating atmospheric scene backgrounds...")
    generate_background("liman_kenti.webp", (26, 34, 56), (92, 62, 78), (201, 146, 108), (235, 198, 138), "harbor")
    generate_background("atolye_13.webp", (48, 22, 32), (82, 36, 48), (34, 24, 30), (201, 162, 91), "atelier")
    generate_background("ayna_gecis.webp", (18, 24, 48), (44, 34, 78), (22, 18, 40), (218, 190, 128), "mirror")
    generate_background("dugun_salonu.webp", (74, 32, 44), (138, 92, 86), (52, 30, 38), (242, 214, 158), "wedding")
    print("Done! Next step: run `python3 tools/remove_magenta_bg.py`")


if __name__ == "__main__":
    main()
