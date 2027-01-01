#!/usr/bin/env python3
"""
Pixel-art asset generator for Stages 6-10:
- Stage 6: Volcano Base (Magma Mega Tank)
- Stage 7: Deep Sea Base (Mecha Kraken)
- Stage 8: Sky Fortress (Sky Dreadnought)
- Stage 9: Cyber City (Cyber Titan)
- Stage 10: Final Core (Omega Emperor)
"""

import os
from PIL import ImageDraw
from generate_assets import new_img, rect, outline_sprite, SPRITES_DIR, BG_DIR

ENEMY_DIR = os.path.join(SPRITES_DIR, "enemies")
TILE_DIR = os.path.join(SPRITES_DIR, "tiles")


# --- 5 NEW BOSSES (Stages 6-10) ---
def draw_boss_magma_tank(phase=0, enraged=False):
    img = new_img(112, 64)
    hull = (95, 42, 38, 255) if not enraged else (185, 45, 32, 255)
    hi = (165, 78, 56, 255) if not enraged else (245, 115, 65, 255)
    lava = (255, 160, 40, 255) if not enraged else (255, 235, 95, 255)
    dark = (36, 30, 32, 255)
    # Twin magma cannons
    rect(img, 4, 14, 42, 6, dark)
    rect(img, 8, 22, 36, 6, dark)
    rect(img, 6, 15, 10, 4, lava)
    # Heavy turret
    rect(img, 38, 10, 48, 22, hull)
    rect(img, 42, 12, 40, 4, hi)
    rect(img, 46, 18, 16, 6, lava)
    # Armored lower chassis
    rect(img, 18, 30, 86, 18, hull)
    rect(img, 26, 34, 68, 4, lava)
    # Treads
    rect(img, 14, 46, 92, 14, dark)
    shift = 4 if phase % 2 == 0 else 0
    for wx in range(20 + shift, 96, 14):
        rect(img, wx, 49, 8, 8, hi)
    return outline_sprite(img)


def draw_boss_kraken(phase=0, enraged=False):
    img = new_img(108, 76)
    hull = (46, 122, 158, 255) if not enraged else (142, 46, 98, 255)
    hi = (102, 196, 228, 255) if not enraged else (220, 105, 162, 255)
    eye = (255, 220, 60, 255) if not enraged else (255, 65, 65, 255)
    dark = (28, 40, 56, 255)
    # Mechanical dome head
    rect(img, 28, 8, 52, 34, hull)
    rect(img, 36, 4, 36, 8, hi)
    rect(img, 34, 20, 16, 10, dark)
    rect(img, 36, 22, 10, 6, eye)
    # Glowing side vents
    rect(img, 58, 18, 16, 4, hi)
    rect(img, 58, 26, 16, 4, hi)
    # Articulated mecha tentacles
    dy = 4 if phase % 2 == 0 else -3
    for i, tx in enumerate([16, 34, 54, 74]):
        off = dy if i % 2 == 0 else -dy
        rect(img, tx, 42, 12, 16, dark)
        rect(img, tx - 4, 56 + off, 14, 10, hull)
        rect(img, tx - 2, 58 + off, 6, 4, hi)
    return outline_sprite(img)


def draw_boss_dreadnought(phase=0, enraged=False):
    img = new_img(120, 62)
    hull = (88, 104, 128, 255) if not enraged else (148, 56, 62, 255)
    hi = (156, 178, 205, 255) if not enraged else (228, 118, 110, 255)
    gold = (245, 198, 68, 255)
    dark = (36, 42, 54, 255)
    flame = (95, 225, 255, 255) if not enraged else (255, 125, 45, 255)
    # Bridge tower
    rect(img, 46, 6, 30, 14, hull)
    rect(img, 50, 10, 18, 5, gold)
    # Main battleship hull
    rect(img, 12, 18, 92, 24, hull)
    rect(img, 18, 20, 80, 5, hi)
    rect(img, 24, 28, 64, 4, gold)
    # Underside cannon pods
    rect(img, 22, 42, 18, 10, dark)
    rect(img, 56, 42, 18, 10, dark)
    # Rear thrusters
    flen = 14 if phase % 2 == 0 else 8
    rect(img, 104, 22, flen, 8, flame)
    rect(img, 104, 32, flen, 8, flame)
    return outline_sprite(img)


def draw_boss_cyber_titan(phase=0, enraged=False):
    img = new_img(92, 92)
    hull = (44, 52, 86, 255) if not enraged else (102, 32, 88, 255)
    neon = (60, 245, 255, 255) if not enraged else (255, 65, 165, 255)
    dark = (22, 24, 38, 255)
    # Cyber head
    rect(img, 32, 6, 28, 18, hull)
    rect(img, 34, 12, 20, 6, dark)
    rect(img, 36, 14, 16, 2, neon)
    # Shoulder pads with neon trims
    rect(img, 10, 22, 72, 12, hull)
    rect(img, 12, 24, 68, 3, neon)
    # Chest + plasma reactor
    rect(img, 22, 34, 48, 26, hull)
    rect(img, 36, 40, 20, 14, dark)
    rect(img, 40, 44, 12, 6, neon)
    # Plasma arm cannon
    rect(img, 4, 36, 18, 12, dark)
    rect(img, 6, 39, 12, 4, neon)
    # Legs
    off = 2 if phase % 2 == 0 else -2
    rect(img, 24 + off, 60, 14, 26, dark)
    rect(img, 54 - off, 60, 14, 26, dark)
    rect(img, 22 + off, 80, 18, 6, neon)
    rect(img, 52 - off, 80, 18, 6, neon)
    return outline_sprite(img)


def draw_boss_omega(phase=0, enraged=False):
    img = new_img(112, 92)
    hull = (58, 42, 78, 255) if not enraged else (142, 24, 38, 255)
    gold = (255, 205, 62, 255)
    core = (255, 72, 72, 255) if not enraged else (255, 240, 95, 255)
    dark = (24, 20, 32, 255)
    # Crown & Emperor Head
    rect(img, 42, 4, 28, 8, gold)
    rect(img, 40, 12, 32, 18, hull)
    rect(img, 44, 18, 20, 6, dark)
    rect(img, 46, 20, 16, 2, core)
    # Floating energy wings
    wy = 12 if phase % 2 == 0 else 18
    rect(img, 6, wy, 26, 28, dark)
    rect(img, 10, wy + 4, 18, 6, gold)
    rect(img, 80, wy, 26, 28, dark)
    rect(img, 84, wy + 4, 18, 6, gold)
    # Armored Core Body
    rect(img, 30, 30, 52, 36, hull)
    rect(img, 34, 34, 44, 6, gold)
    rect(img, 44, 44, 24, 16, dark)
    rect(img, 48, 48, 16, 8, core)
    # Lower hover thrusters
    rect(img, 36, 66, 40, 12, dark)
    flen = 12 if phase % 2 == 0 else 6
    rect(img, 44, 78, 24, flen, core)
    return outline_sprite(img)


# --- 5 NEW STAGE THEMES (Stages 6-10) ---
def generate_themes_6_10():
    # Stage 6: Volcano Base
    g = new_img(32, 32)
    rect(g, 0, 0, 32, 6, (235, 95, 38, 255))
    rect(g, 0, 6, 32, 26, (62, 44, 44, 255))
    for x in range(2, 30, 8):
        rect(g, x, 12, 4, 4, (255, 165, 45, 255))
    g.save(os.path.join(TILE_DIR, "ground_volcano.png"))

    sky = new_img(480, 270)
    for y in range(270):
        t = y / 270.0
        rect(sky, 0, y, 480, 1, (int(78 + 135 * t), int(22 + 52 * t), int(22 + 18 * t), 255))
    d = ImageDraw.Draw(sky)
    d.polygon([(0, 270), (60, 120), (140, 270)], fill=(58, 34, 34, 255))
    d.polygon([(260, 270), (350, 105), (440, 270)], fill=(68, 36, 34, 255))
    d.rectangle((340, 105, 360, 118), fill=(255, 140, 40, 255))
    sky.save(os.path.join(BG_DIR, "volcano_sky.png"))

    mid = new_img(480, 270)
    d = ImageDraw.Draw(mid)
    for x in range(10, 460, 110):
        d.rectangle((x, 165, x + 44, 270), fill=(52, 38, 42, 255))
        d.rectangle((x + 12, 180, x + 28, 200), fill=(255, 120, 40, 220))
    mid.save(os.path.join(BG_DIR, "volcano_mid.png"))

    near = new_img(480, 270)
    d = ImageDraw.Draw(near)
    for x in range(24, 480, 72):
        d.ellipse((x, 80 + (x % 110), x + 4, 84 + (x % 110)), fill=(255, 185, 65, 220))
    near.save(os.path.join(BG_DIR, "volcano_near.png"))

    # Stage 7: Deep Sea Base
    g = new_img(32, 32)
    rect(g, 0, 0, 32, 6, (58, 178, 198, 255))
    rect(g, 0, 6, 32, 26, (28, 66, 92, 255))
    for x in range(2, 30, 8):
        rect(g, x, 12, 4, 4, (110, 230, 240, 255))
    g.save(os.path.join(TILE_DIR, "ground_ocean.png"))

    sky = new_img(480, 270)
    for y in range(270):
        t = y / 270.0
        rect(sky, 0, y, 480, 1, (int(12 + 12 * t), int(62 + 34 * t), int(115 + 32 * t), 255))
    d = ImageDraw.Draw(sky)
    for x in range(30, 460, 75):
        d.ellipse((x, 50 + (x % 90), x + 8, 58 + (x % 90)), outline=(145, 235, 255, 190))
    sky.save(os.path.join(BG_DIR, "ocean_sky.png"))

    mid = new_img(480, 270)
    d = ImageDraw.Draw(mid)
    for x in range(20, 460, 120):
        d.ellipse((x, 145, x + 76, 225), fill=(26, 78, 108, 255))
        d.ellipse((x + 14, 160, x + 62, 205), fill=(72, 205, 225, 175))
    mid.save(os.path.join(BG_DIR, "ocean_mid.png"))

    near = new_img(480, 270)
    d = ImageDraw.Draw(near)
    for x in range(0, 480, 120):
        d.rectangle((x, 0, x + 14, 270), fill=(22, 52, 74, 255))
    near.save(os.path.join(BG_DIR, "ocean_near.png"))

    # Stage 8: Sky Fortress
    g = new_img(32, 32)
    rect(g, 0, 0, 32, 6, (195, 208, 225, 255))
    rect(g, 0, 6, 32, 26, (92, 106, 126, 255))
    for x in range(2, 30, 8):
        rect(g, x, 10, 4, 4, (245, 195, 65, 255))
    g.save(os.path.join(TILE_DIR, "ground_sky.png"))

    sky = new_img(480, 270)
    for y in range(270):
        t = y / 270.0
        rect(sky, 0, y, 480, 1, (int(70 + 130 * t), int(155 + 75 * t), int(238 + 12 * t), 255))
    d = ImageDraw.Draw(sky)
    for cx, cy in [(40, 175), (170, 155), (310, 180), (410, 160)]:
        d.ellipse((cx, cy, cx + 90, cy + 44), fill=(245, 252, 255, 235))
    sky.save(os.path.join(BG_DIR, "sky_sky.png"))

    mid = new_img(480, 270)
    d = ImageDraw.Draw(mid)
    for x in range(30, 460, 140):
        d.rectangle((x, 125, x + 84, 152), fill=(115, 130, 150, 255))
        d.rectangle((x + 26, 108, x + 52, 125), fill=(145, 162, 185, 255))
    mid.save(os.path.join(BG_DIR, "sky_mid.png"))

    near = new_img(480, 270)
    d = ImageDraw.Draw(near)
    for x in range(0, 480, 160):
        d.rectangle((x, 210, x + 160, 224), fill=(72, 82, 98, 255))
    near.save(os.path.join(BG_DIR, "sky_near.png"))

    # Stage 9: Cyber City
    g = new_img(32, 32)
    rect(g, 0, 0, 32, 6, (62, 240, 255, 255))
    rect(g, 0, 6, 32, 26, (28, 26, 52, 255))
    for x in range(2, 30, 8):
        rect(g, x, 12, 4, 4, (255, 72, 178, 255))
    g.save(os.path.join(TILE_DIR, "ground_cyber.png"))

    sky = new_img(480, 270)
    for y in range(270):
        t = y / 270.0
        rect(sky, 0, y, 480, 1, (int(22 + 38 * t), int(14 + 18 * t), int(58 + 52 * t), 255))
    d = ImageDraw.Draw(sky)
    d.ellipse((190, 45, 290, 145), fill=(255, 82, 165, 200))
    sky.save(os.path.join(BG_DIR, "cyber_sky.png"))

    mid = new_img(480, 270)
    d = ImageDraw.Draw(mid)
    for x in range(10, 460, 56):
        h = 90 + (x * 13) % 75
        d.rectangle((x, 270 - h, x + 42, 270), fill=(32, 30, 62, 255))
        d.rectangle((x + 6, 270 - h + 10, x + 36, 270 - h + 14), fill=(65, 235, 255, 230))
        d.rectangle((x + 6, 270 - h + 24, x + 36, 270 - h + 28), fill=(255, 75, 175, 230))
    mid.save(os.path.join(BG_DIR, "cyber_mid.png"))

    near = new_img(480, 270)
    d = ImageDraw.Draw(near)
    for x in range(0, 480, 120):
        d.rectangle((x, 0, x + 10, 270), fill=(42, 36, 76, 255))
        d.rectangle((x + 3, 0, x + 6, 270), fill=(60, 235, 255, 180))
    near.save(os.path.join(BG_DIR, "cyber_near.png"))

    # Stage 10: Final Core
    g = new_img(32, 32)
    rect(g, 0, 0, 32, 6, (255, 195, 58, 255))
    rect(g, 0, 6, 32, 26, (48, 24, 34, 255))
    for x in range(2, 30, 8):
        rect(g, x, 12, 4, 4, (255, 62, 68, 255))
    g.save(os.path.join(TILE_DIR, "ground_final.png"))

    sky = new_img(480, 270)
    for y in range(270):
        t = y / 270.0
        rect(sky, 0, y, 480, 1, (int(36 + 52 * t), int(12 + 16 * t), int(26 + 24 * t), 255))
    d = ImageDraw.Draw(sky)
    d.ellipse((170, 35, 310, 175), outline=(255, 195, 65, 210), width=4)
    d.ellipse((205, 70, 275, 140), fill=(255, 72, 68, 190))
    sky.save(os.path.join(BG_DIR, "final_sky.png"))

    mid = new_img(480, 270)
    d = ImageDraw.Draw(mid)
    for x in range(20, 460, 100):
        d.rectangle((x, 100, x + 36, 270), fill=(52, 28, 42, 255))
        d.rectangle((x + 10, 120, x + 26, 220), fill=(255, 85, 65, 200))
    mid.save(os.path.join(BG_DIR, "final_mid.png"))

    near = new_img(480, 270)
    d = ImageDraw.Draw(near)
    for x in range(0, 480, 160):
        d.rectangle((x, 0, x + 16, 270), fill=(38, 20, 30, 255))
        d.rectangle((x + 4, 0, x + 8, 270), fill=(255, 195, 60, 180))
    near.save(os.path.join(BG_DIR, "final_near.png"))


def main():
    for i in range(2):
        draw_boss_magma_tank(i, False).save(os.path.join(ENEMY_DIR, f"boss_magma_tank_{i}.png"))
        draw_boss_magma_tank(i, True).save(os.path.join(ENEMY_DIR, f"boss_magma_tank_enraged_{i}.png"))
        draw_boss_kraken(i, False).save(os.path.join(ENEMY_DIR, f"boss_kraken_{i}.png"))
        draw_boss_kraken(i, True).save(os.path.join(ENEMY_DIR, f"boss_kraken_enraged_{i}.png"))
        draw_boss_dreadnought(i, False).save(os.path.join(ENEMY_DIR, f"boss_dreadnought_{i}.png"))
        draw_boss_dreadnought(i, True).save(os.path.join(ENEMY_DIR, f"boss_dreadnought_enraged_{i}.png"))
        draw_boss_cyber_titan(i, False).save(os.path.join(ENEMY_DIR, f"boss_cyber_titan_{i}.png"))
        draw_boss_cyber_titan(i, True).save(os.path.join(ENEMY_DIR, f"boss_cyber_titan_enraged_{i}.png"))
        draw_boss_omega(i, False).save(os.path.join(ENEMY_DIR, f"boss_omega_{i}.png"))
        draw_boss_omega(i, True).save(os.path.join(ENEMY_DIR, f"boss_omega_enraged_{i}.png"))

    generate_themes_6_10()
    print("Generated all Stages 6-10 bosses, ground tiles, and parallax backgrounds!")


if __name__ == "__main__":
    main()
