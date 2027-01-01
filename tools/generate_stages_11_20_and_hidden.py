#!/usr/bin/env python3
"""
Pixel-art asset generator for Stages 11-20 (10 new stages) and 3 Hidden Missions,
including 13 new stage themes (ground tile + 3-layer parallax), 13 new bosses
(normal + enraged frames), and the secret Hidden Key pickup item.
"""

import os
from PIL import ImageDraw
from generate_assets import new_img, rect, outline_sprite, SPRITES_DIR, BG_DIR

ENEMY_DIR = os.path.join(SPRITES_DIR, "enemies")
TILE_DIR = os.path.join(SPRITES_DIR, "tiles")
ITEM_DIR = os.path.join(SPRITES_DIR, "items")

# 13 new stage themes: (key, top_tile, base_tile, sky_top, sky_bot, accent, style)
THEMES = [
    ("ruins",   (168, 152, 112), (96, 86, 68),   (95, 135, 165), (185, 175, 140), (220, 195, 110), "pillars"),
    ("swamp",   (95, 185, 72),   (54, 68, 48),   (36, 62, 52),   (78, 112, 74),   (150, 245, 85),  "trees"),
    ("cavern",  (245, 112, 42),  (58, 34, 38),   (42, 18, 24),   (112, 36, 30),   (255, 185, 60),  "stalactites"),
    ("cloud",   (242, 248, 255), (182, 206, 232),(92, 168, 245), (218, 240, 255), (255, 225, 110), "clouds"),
    ("storm",   (105, 132, 158), (44, 58, 76),   (28, 40, 62),   (64, 86, 112),   (150, 225, 255), "waves"),
    ("highway", (88, 92, 112),   (36, 38, 54),   (24, 18, 56),   (68, 32, 92),    (255, 80, 185),  "neon"),
    ("crystal", (120, 235, 255), (56, 72, 128),  (26, 22, 68),   (66, 54, 126),   (175, 245, 255), "crystals"),
    ("lunar",   (195, 202, 214), (108, 114, 128),(10, 12, 24),   (26, 30, 48),    (245, 245, 255), "stars"),
    ("void",    (175, 72, 235),  (32, 18, 48),   (14, 8, 28),    (54, 20, 78),    (230, 120, 255), "vortex"),
    ("galaxy",  (255, 205, 68),  (42, 26, 68),   (18, 10, 42),   (72, 26, 92),    (255, 125, 85),  "stars"),
    # 3 Hidden Mission themes
    ("golden",  (255, 215, 65),  (168, 122, 32), (82, 54, 16),   (185, 132, 36),  (255, 245, 150), "pillars"),
    ("arena",   (225, 72, 68),   (56, 46, 54),   (38, 18, 24),   (92, 36, 42),    (255, 205, 65),  "pillars"),
    ("zero",    (95, 255, 225),  (18, 24, 34),   (8, 14, 24),    (24, 52, 68),    (120, 255, 235), "vortex"),
]


def make_theme_assets(key, top_c, base_c, sky_t, sky_b, acc_c, style):
    # Ground tile 32x32
    g = new_img(32, 32)
    rect(g, 0, 0, 32, 6, (*top_c, 255))
    rect(g, 0, 6, 32, 26, (*base_c, 255))
    for x in range(2, 30, 8):
        rect(g, x, 12, 4, 4, (*acc_c, 255))
    g.save(os.path.join(TILE_DIR, f"ground_{key}.png"))

    # Sky layer 480x270
    sky = new_img(480, 270)
    for y in range(270):
        t = y / 270.0
        c = tuple(int(sky_t[i] + (sky_b[i] - sky_t[i]) * t) for i in range(3)) + (255,)
        rect(sky, 0, y, 480, 1, c)
    d = ImageDraw.Draw(sky)
    if style in ("stars", "vortex"):
        for i in range(55):
            sx = (i * 61 + 17) % 474
            sy = (i * 37 + 9) % 210
            d.rectangle((sx, sy, sx + 1, sy + 1), fill=(*acc_c, 255))
    if style == "vortex":
        d.ellipse((180, 42, 300, 162), outline=(*acc_c, 200), width=3)
        d.ellipse((212, 74, 268, 130), fill=(*top_c, 160))
    elif style == "clouds":
        for cx, cy in [(40, 150), (180, 130), (330, 155)]:
            d.ellipse((cx, cy, cx + 100, cy + 44), fill=(255, 255, 255, 225))
    else:
        d.polygon([(0, 270), (0, 185), (105, 118), (220, 178), (350, 110), (480, 175), (480, 270)], fill=(*base_c, 255))
    sky.save(os.path.join(BG_DIR, f"{key}_sky.png"))

    # Mid layer 480x270
    mid = new_img(480, 270)
    d = ImageDraw.Draw(mid)
    for x in range(16, 460, 92):
        h = 75 + (x * 11) % 55
        d.rectangle((x, 270 - h, x + 42, 270), fill=(*base_c, 240))
        d.rectangle((x + 8, 270 - h + 10, x + 34, 270 - h + 18), fill=(*acc_c, 210))
    mid.save(os.path.join(BG_DIR, f"{key}_mid.png"))

    # Near layer 480x270
    near = new_img(480, 270)
    d = ImageDraw.Draw(near)
    for x in range(0, 480, 120):
        d.rectangle((x, 0, x + 12, 270), fill=(*base_c, 220))
        d.rectangle((x + 3, 20, x + 7, 250), fill=(*acc_c, 160))
    near.save(os.path.join(BG_DIR, f"{key}_near.png"))


# 13 new boss specs: (prefix, primary, highlight, accent, shape)
BOSS_SPECS = [
    ("boss_golem",      (138, 122, 92),  (196, 178, 138), (255, 205, 65),  "mech"),
    ("boss_spider",     (72, 138, 64),   (135, 215, 98),  (210, 255, 65),  "walker"),
    ("boss_driller",    (145, 58, 42),   (225, 118, 62),  (255, 210, 68),  "tank"),
    ("boss_phoenix",    (225, 148, 42),  (255, 220, 92),  (90, 225, 255),  "flyer"),
    ("boss_battleship", (74, 98, 128),   (142, 172, 205), (255, 195, 65),  "ship"),
    ("boss_train",      (86, 56, 132),   (152, 108, 215), (255, 78, 185),  "tank"),
    ("boss_crystal",    (76, 185, 228),  (178, 242, 255), (245, 115, 255), "flyer"),
    ("boss_lunar",      (148, 158, 178), (218, 226, 242), (95, 235, 255),  "walker"),
    ("boss_void",       (86, 36, 132),   (162, 82, 225),  (255, 72, 165),  "flyer"),
    ("boss_galaxy",     (72, 42, 126),   (248, 202, 72),  (255, 82, 82),   "emperor"),
    # 3 Hidden Bosses
    ("boss_golden",     (228, 176, 42),  (255, 238, 128), (255, 85, 65),   "tank"),
    ("boss_shadow",     (42, 42, 58),    (112, 118, 148), (255, 58, 72),   "mech"),
    ("boss_zero",       (32, 165, 168),  (128, 255, 242), (255, 225, 75),  "emperor"),
]


def draw_boss_variant(primary, hi, acc, shape, phase=0, enraged=False):
    if enraged:
        primary = (min(255, primary[0] + 55), max(20, primary[1] - 35), max(20, primary[2] - 35))
        acc = (255, 235, 80)
    p_c = (*primary, 255)
    h_c = (*hi, 255)
    a_c = (*acc, 255)
    dark = (28, 28, 38, 255)

    img = new_img(112, 84)
    shift = 3 if phase % 2 == 0 else -3

    if shape == "tank":
        rect(img, 6, 22, 44, 8, dark)
        rect(img, 8, 24, 14, 4, a_c)
        rect(img, 36, 14, 52, 24, p_c)
        rect(img, 40, 16, 44, 5, h_c)
        rect(img, 44, 24, 16, 6, a_c)
        rect(img, 18, 36, 84, 22, p_c)
        rect(img, 24, 42, 70, 5, a_c)
        rect(img, 14, 56, 92, 18, dark)
        for wx in range(20 + max(0, shift), 96, 14):
            rect(img, wx, 60, 8, 10, h_c)
    elif shape == "flyer":
        wy = 8 if phase % 2 == 0 else 18
        rect(img, 34, wy, 48, 18, dark)
        rect(img, 38, wy + 3, 40, 6, h_c)
        rect(img, 14, 26, 76, 24, p_c)
        rect(img, 20, 28, 60, 6, h_c)
        rect(img, 18, 36, 18, 8, a_c)
        rect(img, 90, 32, 16 if phase % 2 == 0 else 10, 10, a_c)
    elif shape == "ship":
        rect(img, 42, 8, 34, 16, p_c)
        rect(img, 48, 12, 20, 6, a_c)
        rect(img, 10, 24, 92, 28, p_c)
        rect(img, 16, 26, 80, 6, h_c)
        rect(img, 22, 38, 64, 5, a_c)
        rect(img, 22, 52, 20, 12, dark)
        rect(img, 60, 52, 20, 12, dark)
    elif shape == "walker":
        rect(img, 24, 10, 64, 34, p_c)
        rect(img, 30, 14, 52, 6, h_c)
        rect(img, 28, 24, 20, 10, dark)
        rect(img, 32, 27, 12, 4, a_c)
        for i, lx in enumerate([16, 38, 62, 82]):
            dy = shift if i % 2 == 0 else -shift
            rect(img, lx, 44, 10, 20, dark)
            rect(img, lx - 3, 62 + dy, 16, 12, p_c)
    elif shape == "emperor":
        rect(img, 40, 4, 32, 10, a_c)
        rect(img, 36, 14, 40, 18, p_c)
        rect(img, 42, 20, 24, 6, dark)
        rect(img, 46, 22, 16, 2, a_c)
        wy = 16 + shift
        rect(img, 4, wy, 26, 32, dark)
        rect(img, 8, wy + 5, 18, 8, h_c)
        rect(img, 82, wy, 26, 32, dark)
        rect(img, 86, wy + 5, 18, 8, h_c)
        rect(img, 28, 32, 56, 34, p_c)
        rect(img, 42, 42, 28, 14, dark)
        rect(img, 46, 46, 20, 6, a_c)
        rect(img, 42, 66, 28, 12, a_c)
    else:  # mech
        rect(img, 34, 6, 44, 20, p_c)
        rect(img, 38, 14, 24, 6, dark)
        rect(img, 42, 16, 16, 2, a_c)
        rect(img, 20, 26, 72, 28, p_c)
        rect(img, 26, 28, 60, 6, h_c)
        rect(img, 44, 36, 24, 12, a_c)
        rect(img, 4, 30, 18, 12, dark)
        rect(img, 28 + shift, 54, 18, 24, dark)
        rect(img, 64 - shift, 54, 18, 24, dark)

    return outline_sprite(img)


def generate_hidden_key():
    img = new_img(18, 18)
    gold = (255, 215, 65, 255)
    hi = (255, 248, 170, 255)
    gem = (90, 240, 255, 255)
    # Key ring + shaft + teeth
    rect(img, 2, 4, 8, 8, gold)
    rect(img, 4, 6, 4, 4, gem)
    rect(img, 10, 7, 6, 3, gold)
    rect(img, 10, 7, 5, 1, hi)
    rect(img, 13, 10, 2, 3, gold)
    rect(img, 15, 10, 2, 2, gold)
    outline_sprite(img).save(os.path.join(ITEM_DIR, "hidden_key.png"))


def main():
    for t in THEMES:
        make_theme_assets(*t)
    for prefix, p, h, a, shape in BOSS_SPECS:
        for i in range(2):
            draw_boss_variant(p, h, a, shape, i, False).save(os.path.join(ENEMY_DIR, f"{prefix}_{i}.png"))
            draw_boss_variant(p, h, a, shape, i, True).save(os.path.join(ENEMY_DIR, f"{prefix}_enraged_{i}.png"))
    generate_hidden_key()
    print("Generated all Stages 11-20 & 3 Hidden Mission themes, 13 bosses, and Hidden Key!")


if __name__ == "__main__":
    main()
