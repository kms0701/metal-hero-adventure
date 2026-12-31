#!/usr/bin/env python3
"""
Extension asset generator for Stages 2-5 (Desert, Lab, Snow, Space),
new enemy robots (Jumper, Shield, Heavy, Laser, Elite),
and 4 new bosses (Heavy Tank, Giant Robot, Ice Fighter, Mecha Dragon).
"""

import os
from PIL import Image, ImageDraw
from generate_assets import new_img, rect, outline_sprite, SPRITES_DIR, BG_DIR

ENEMY_DIR = os.path.join(SPRITES_DIR, "enemies")
TILE_DIR = os.path.join(SPRITES_DIR, "tiles")


def draw_jumper_robot(step=0):
    img = new_img(26, 28)
    body = (56, 176, 92, 255)
    hi = (120, 230, 140, 255)
    dark = (40, 48, 56, 255)
    visor = (255, 220, 70, 255)
    rect(img, 7, 5, 12, 11, body)
    rect(img, 8, 6, 10, 3, hi)
    rect(img, 8, 9, 6, 3, dark)
    rect(img, 9, 10, 4, 1, visor)
    # Spring legs
    spring_h = 8 if step % 2 == 0 else 5
    rect(img, 10, 16, 6, spring_h, (170, 180, 195, 255))
    rect(img, 9, 16 + spring_h, 8, 3, dark)
    return outline_sprite(img)


def draw_shield_robot(step=0):
    img = new_img(30, 30)
    body = (82, 100, 130, 255)
    shield = (70, 195, 235, 255)
    shield_hi = (180, 240, 255, 255)
    dark = (38, 44, 56, 255)
    visor = (255, 100, 80, 255)
    # Robot body
    rect(img, 11, 5, 13, 15, body)
    rect(img, 12, 8, 6, 3, dark)
    rect(img, 13, 9, 4, 1, visor)
    # Big front riot shield on left
    rect(img, 3, 4, 7, 20, shield)
    rect(img, 4, 5, 2, 18, shield_hi)
    rect(img, 5, 11, 3, 4, dark)
    # Legs
    off = 1 if step % 2 == 0 else -1
    rect(img, 12 + off, 20, 4, 6, dark)
    rect(img, 18 - off, 20, 4, 6, dark)
    return outline_sprite(img)


def draw_heavy_robot(step=0):
    img = new_img(36, 36)
    body = (210, 120, 45, 255)
    hi = (248, 172, 85, 255)
    steel = (95, 104, 118, 255)
    dark = (42, 44, 52, 255)
    visor = (255, 65, 65, 255)
    rect(img, 9, 4, 18, 18, body)
    rect(img, 11, 5, 14, 4, hi)
    rect(img, 10, 9, 8, 4, dark)
    rect(img, 11, 10, 6, 2, visor)
    # Shoulder cannon
    rect(img, 2, 6, 10, 6, dark)
    rect(img, 3, 7, 8, 2, steel)
    # Heavy legs
    off = 1 if step % 2 == 0 else -1
    rect(img, 10 + off, 22, 6, 10, steel)
    rect(img, 20 - off, 22, 6, 10, steel)
    rect(img, 8 + off, 29, 9, 4, dark)
    rect(img, 19 - off, 29, 9, 4, dark)
    return outline_sprite(img)


def draw_laser_robot(step=0):
    img = new_img(28, 30)
    body = (135, 75, 195, 255)
    hi = (190, 130, 245, 255)
    dark = (42, 36, 58, 255)
    cyan = (75, 235, 255, 255)
    rect(img, 9, 4, 12, 10, body)
    rect(img, 10, 5, 10, 2, hi)
    rect(img, 9, 8, 8, 3, dark)
    rect(img, 10, 9, 6, 1, cyan)
    rect(img, 10, 14, 10, 8, dark)
    rect(img, 3, 15, 9, 3, cyan)
    off = 1 if step % 2 == 0 else -1
    rect(img, 10 + off, 22, 3, 6, body)
    rect(img, 16 - off, 22, 3, 6, body)
    return outline_sprite(img)


def draw_elite_robot(step=0):
    img = new_img(28, 30)
    body = (190, 38, 62, 255)
    gold = (245, 200, 62, 255)
    dark = (36, 36, 48, 255)
    rect(img, 8, 3, 13, 10, body)
    rect(img, 9, 4, 11, 2, gold)
    rect(img, 8, 7, 7, 3, dark)
    rect(img, 9, 8, 5, 1, (100, 245, 255, 255))
    rect(img, 9, 13, 11, 9, body)
    rect(img, 11, 14, 7, 3, gold)
    rect(img, 2, 14, 9, 4, dark)
    off = 1 if step % 2 == 0 else -1
    rect(img, 10 + off, 22, 4, 6, dark)
    rect(img, 16 - off, 22, 4, 6, dark)
    return outline_sprite(img)


# --- BOSSES (Stages 2-5) ---
def draw_boss_tank(phase=0, enraged=False):
    img = new_img(108, 62)
    hull = (186, 148, 86, 255) if not enraged else (175, 68, 52, 255)
    hi = (224, 188, 122, 255) if not enraged else (230, 115, 92, 255)
    dark = (46, 44, 42, 255)
    steel = (115, 120, 128, 255)
    # Main cannon pointing left
    rect(img, 4, 16, 42, 8, dark)
    rect(img, 6, 17, 38, 3, steel)
    # Turret
    rect(img, 36, 10, 44, 20, hull)
    rect(img, 40, 12, 36, 4, hi)
    rect(img, 44, 18, 12, 6, (255, 90, 65, 255) if enraged else (90, 220, 255, 255))
    # Lower armored body
    rect(img, 18, 28, 82, 18, hull)
    rect(img, 22, 30, 74, 4, hi)
    # Treads + wheels
    rect(img, 14, 44, 88, 14, dark)
    shift = 3 if phase % 2 == 0 else 0
    for wx in range(20 + shift, 94, 14):
        rect(img, wx, 47, 8, 8, steel)
    return outline_sprite(img)


def draw_boss_giant_robot(phase=0, enraged=False):
    img = new_img(84, 88)
    hull = (76, 112, 168, 255) if not enraged else (168, 52, 68, 255)
    hi = (128, 172, 228, 255) if not enraged else (235, 105, 118, 255)
    dark = (36, 40, 52, 255)
    core = (255, 220, 60, 255) if not enraged else (255, 85, 45, 255)
    # Head
    rect(img, 28, 6, 28, 18, hull)
    rect(img, 32, 8, 20, 4, hi)
    rect(img, 30, 13, 18, 6, dark)
    rect(img, 32, 15, 14, 2, core)
    # Torso + Reactor Core
    rect(img, 18, 24, 48, 32, hull)
    rect(img, 22, 26, 40, 6, hi)
    rect(img, 32, 34, 20, 14, dark)
    rect(img, 35, 37, 14, 8, core)
    # Left Cannon Arm
    rect(img, 4, 28, 16, 12, dark)
    rect(img, 6, 30, 12, 4, hi)
    # Right Arm
    rect(img, 66, 28, 14, 22, dark)
    # Giant Legs
    off = 2 if phase % 2 == 0 else -2
    rect(img, 22 + off, 56, 14, 26, dark)
    rect(img, 48 - off, 56, 14, 26, dark)
    rect(img, 18 + off, 76, 20, 8, hull)
    rect(img, 46 - off, 76, 20, 8, hull)
    return outline_sprite(img)


def draw_boss_ice_fighter(phase=0, enraged=False):
    img = new_img(104, 52)
    hull = (120, 200, 245, 255) if not enraged else (90, 125, 245, 255)
    hi = (210, 245, 255, 255)
    dark = (36, 52, 78, 255)
    flame = (80, 225, 255, 255) if not enraged else (255, 120, 60, 255)
    # Sleek nosecone + fuselage
    rect(img, 10, 22, 74, 14, hull)
    rect(img, 22, 16, 52, 8, hi)
    rect(img, 24, 18, 22, 8, dark)
    rect(img, 26, 20, 16, 4, (255, 240, 120, 255) if enraged else (150, 240, 255, 255))
    # Tail fin & wings
    rect(img, 68, 6, 16, 16, hull)
    rect(img, 36, 34, 34, 10, dark)
    # Thruster flame
    flen = 16 if phase % 2 == 0 else 10
    rect(img, 84, 24, flen, 10, flame)
    return outline_sprite(img)


def draw_boss_mecha_dragon(phase=0, enraged=False):
    img = new_img(116, 72)
    hull = (95, 72, 145, 255) if not enraged else (165, 38, 52, 255)
    hi = (155, 120, 215, 255) if not enraged else (240, 95, 85, 255)
    gold = (245, 195, 65, 255)
    dark = (32, 28, 44, 255)
    eye = (255, 70, 70, 255)
    # Dragon Head (left)
    rect(img, 8, 20, 28, 18, hull)
    rect(img, 12, 16, 18, 6, gold)
    rect(img, 12, 25, 8, 4, eye)
    rect(img, 6, 34, 22, 6, dark) # Jaw
    # Neck & Armored Body
    rect(img, 32, 26, 44, 24, hull)
    rect(img, 36, 28, 36, 6, hi)
    rect(img, 40, 38, 26, 8, gold)
    # Mechanical Wings (flap with phase)
    wy = 6 if phase % 2 == 0 else 14
    rect(img, 40, wy, 36, 18, dark)
    rect(img, 44, wy + 2, 28, 6, hi)
    # Tail
    rect(img, 76, 34, 30, 10, hull)
    rect(img, 98, 26, 12, 12, gold)
    return outline_sprite(img)


def generate_stage_themes():
    # Stage 2: Desert Fortress
    g = new_img(32, 32)
    rect(g, 0, 0, 32, 7, (232, 192, 112, 255))
    rect(g, 0, 7, 32, 25, (186, 134, 72, 255))
    for x in range(0, 32, 8):
        rect(g, x + 2, 12, 4, 3, (150, 102, 52, 255))
    g.save(os.path.join(TILE_DIR, "ground_desert.png"))

    sky = new_img(480, 270)
    for y in range(270):
        t = y / 270.0
        rect(sky, 0, y, 480, 1, (int(235 - 20 * t), int(155 + 45 * t), int(85 + 30 * t), 255))
    d = ImageDraw.Draw(sky)
    d.ellipse((360, 24, 412, 76), fill=(255, 236, 165, 255))
    d.polygon([(0, 270), (0, 180), (110, 125), (220, 180), (340, 115), (480, 185), (480, 270)], fill=(195, 138, 76, 255))
    sky.save(os.path.join(BG_DIR, "desert_sky.png"))

    mid = new_img(480, 270)
    d = ImageDraw.Draw(mid)
    for x in range(20, 460, 120):
        d.rectangle((x, 150, x + 46, 270), fill=(142, 98, 56, 255))
        d.rectangle((x - 6, 140, x + 52, 154), fill=(166, 118, 68, 255))
    mid.save(os.path.join(BG_DIR, "desert_mid.png"))

    near = new_img(480, 270)
    d = ImageDraw.Draw(near)
    for x in range(40, 480, 95):
        d.rectangle((x, 200, x + 10, 270), fill=(72, 128, 62, 255))
        d.rectangle((x - 8, 212, x + 18, 220), fill=(72, 128, 62, 255))
    near.save(os.path.join(BG_DIR, "desert_near.png"))

    # Stage 3: Underground Lab
    g = new_img(32, 32)
    rect(g, 0, 0, 32, 6, (105, 130, 158, 255))
    rect(g, 0, 6, 32, 26, (56, 66, 82, 255))
    for x in range(2, 30, 8):
        rect(g, x, 10, 4, 4, (75, 225, 255, 255))
    g.save(os.path.join(TILE_DIR, "ground_lab.png"))

    sky = new_img(480, 270)
    for y in range(270):
        t = y / 270.0
        rect(sky, 0, y, 480, 1, (int(24 + 18 * t), int(30 + 22 * t), int(48 + 30 * t), 255))
    d = ImageDraw.Draw(sky)
    for x in range(0, 480, 48):
        d.line((x, 0, x, 270), fill=(42, 54, 78, 255), width=2)
    sky.save(os.path.join(BG_DIR, "lab_sky.png"))

    mid = new_img(480, 270)
    d = ImageDraw.Draw(mid)
    for x in range(30, 460, 100):
        d.rectangle((x, 90, x + 36, 250), fill=(46, 62, 82, 255))
        d.rectangle((x + 6, 106, x + 30, 210), fill=(40, 195, 225, 180))
    mid.save(os.path.join(BG_DIR, "lab_mid.png"))

    near = new_img(480, 270)
    d = ImageDraw.Draw(near)
    for x in range(0, 480, 120):
        d.rectangle((x, 0, x + 16, 270), fill=(36, 44, 58, 255))
    near.save(os.path.join(BG_DIR, "lab_near.png"))

    # Stage 4: Snow Base
    g = new_img(32, 32)
    rect(g, 0, 0, 32, 8, (235, 248, 255, 255))
    rect(g, 0, 8, 32, 24, (118, 168, 212, 255))
    for x in range(0, 32, 8):
        rect(g, x + 2, 13, 4, 4, (86, 132, 178, 255))
    g.save(os.path.join(TILE_DIR, "ground_snow.png"))

    sky = new_img(480, 270)
    for y in range(270):
        t = y / 270.0
        rect(sky, 0, y, 480, 1, (int(125 + 85 * t), int(175 + 65 * t), int(235 + 15 * t), 255))
    d = ImageDraw.Draw(sky)
    d.polygon([(0, 270), (0, 165), (90, 95), (190, 170), (310, 85), (430, 160), (480, 130), (480, 270)], fill=(175, 210, 238, 255))
    sky.save(os.path.join(BG_DIR, "snow_sky.png"))

    mid = new_img(480, 270)
    d = ImageDraw.Draw(mid)
    for x in range(10, 470, 56):
        d.polygon([(x + 20, 155), (x, 255), (x + 40, 255)], fill=(72, 118, 135, 255))
        d.polygon([(x + 20, 155), (x + 10, 195), (x + 30, 195)], fill=(235, 248, 255, 255))
    mid.save(os.path.join(BG_DIR, "snow_mid.png"))

    near = new_img(480, 270)
    d = ImageDraw.Draw(near)
    for x in range(20, 480, 64):
        d.ellipse((x, 60 + (x % 90), x + 4, 64 + (x % 90)), fill=(255, 255, 255, 220))
    near.save(os.path.join(BG_DIR, "snow_near.png"))

    # Stage 5: Space Station
    g = new_img(32, 32)
    rect(g, 0, 0, 32, 6, (165, 115, 230, 255))
    rect(g, 0, 6, 32, 26, (44, 40, 64, 255))
    for x in range(2, 30, 8):
        rect(g, x, 10, 4, 3, (255, 200, 65, 255))
    g.save(os.path.join(TILE_DIR, "ground_space.png"))

    sky = new_img(480, 270)
    for y in range(270):
        t = y / 270.0
        rect(sky, 0, y, 480, 1, (int(12 + 24 * t), int(10 + 18 * t), int(34 + 42 * t), 255))
    d = ImageDraw.Draw(sky)
    for i in range(60):
        sx = (i * 53) % 476
        sy = (i * 29) % 210
        d.rectangle((sx, sy, sx + 1, sy + 1), fill=(255, 255, 240, 255))
    d.ellipse((320, 36, 408, 124), fill=(92, 130, 230, 255))
    d.arc((300, 66, 428, 96), 0, 360, fill=(230, 195, 120, 255), width=3)
    sky.save(os.path.join(BG_DIR, "space_sky.png"))

    mid = new_img(480, 270)
    d = ImageDraw.Draw(mid)
    for x in range(0, 480, 96):
        d.rectangle((x + 12, 135, x + 68, 270), fill=(48, 44, 72, 255))
        d.rectangle((x + 20, 150, x + 60, 166), fill=(120, 220, 255, 190))
    mid.save(os.path.join(BG_DIR, "space_mid.png"))

    near = new_img(480, 270)
    d = ImageDraw.Draw(near)
    for x in range(0, 480, 160):
        d.rectangle((x, 0, x + 12, 270), fill=(68, 62, 92, 255))
        d.rectangle((x, 22, x + 160, 30), fill=(68, 62, 92, 255))
    near.save(os.path.join(BG_DIR, "space_near.png"))


def main():
    for i in range(2):
        draw_jumper_robot(i).save(os.path.join(ENEMY_DIR, f"jumper_{i}.png"))
        draw_shield_robot(i).save(os.path.join(ENEMY_DIR, f"shield_{i}.png"))
        draw_heavy_robot(i).save(os.path.join(ENEMY_DIR, f"heavy_{i}.png"))
        draw_laser_robot(i).save(os.path.join(ENEMY_DIR, f"laser_{i}.png"))
        draw_elite_robot(i).save(os.path.join(ENEMY_DIR, f"elite_{i}.png"))

        draw_boss_tank(i, False).save(os.path.join(ENEMY_DIR, f"boss_tank_{i}.png"))
        draw_boss_tank(i, True).save(os.path.join(ENEMY_DIR, f"boss_tank_enraged_{i}.png"))
        draw_boss_giant_robot(i, False).save(os.path.join(ENEMY_DIR, f"boss_giant_{i}.png"))
        draw_boss_giant_robot(i, True).save(os.path.join(ENEMY_DIR, f"boss_giant_enraged_{i}.png"))
        draw_boss_ice_fighter(i, False).save(os.path.join(ENEMY_DIR, f"boss_jet_{i}.png"))
        draw_boss_ice_fighter(i, True).save(os.path.join(ENEMY_DIR, f"boss_jet_enraged_{i}.png"))
        draw_boss_mecha_dragon(i, False).save(os.path.join(ENEMY_DIR, f"boss_dragon_{i}.png"))
        draw_boss_mecha_dragon(i, True).save(os.path.join(ENEMY_DIR, f"boss_dragon_enraged_{i}.png"))

    generate_stage_themes()
    print("Generated all Stages 2-5 pixel-art enemies, bosses, tiles, and parallax backgrounds!")


if __name__ == "__main__":
    main()
