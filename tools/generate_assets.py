#!/usr/bin/env python3
"""
Retro Pixel-Art Sprite & Chiptune Audio Generator for Metal Hero Adventure.
Generates crisp pixel-art PNG assets and retro WAV SFX/BGM for Godot 4.
"""

import math
import os
import random
import struct
import wave
from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SPRITES_DIR = os.path.join(ROOT, "assets", "sprites")
BG_DIR = os.path.join(ROOT, "assets", "backgrounds")
AUDIO_DIR = os.path.join(ROOT, "assets", "audio")
UI_DIR = os.path.join(ROOT, "assets", "ui")

for d in [SPRITES_DIR, BG_DIR, AUDIO_DIR, UI_DIR]:
    os.makedirs(d, exist_ok=True)


def new_img(w, h):
    return Image.new("RGBA", (w, h), (0, 0, 0, 0))


def px(img, x, y, color):
    if 0 <= x < img.width and 0 <= y < img.height:
        img.putpixel((x, y), color)


def rect(img, x, y, w, h, color):
    for yy in range(y, y + h):
        for xx in range(x, x + w):
            px(img, xx, yy, color)


def outline_sprite(img, outline_color=(20, 20, 30, 255)):
    """Add crisp 1px dark pixel-art outline around non-transparent pixels."""
    w, h = img.size
    src = img.load()
    out = img.copy()
    dst = out.load()
    for y in range(h):
        for x in range(w):
            if src[x, y][3] == 0:
                for dx, dy in [(-1, 0), (1, 0), (0, -1), (0, 1)]:
                    nx, ny = x + dx, y + dy
                    if 0 <= nx < w and 0 <= ny < h and src[nx, ny][3] > 0:
                        dst[x, y] = outline_color
                        break
    return out


# ---------------------------------------------------------
# 1. PLAYER SPRITES (28x32) - Cute Special Agent Hero
# ---------------------------------------------------------
def draw_player_frame(pose="idle", leg_phase=0):
    img = new_img(28, 32)
    # Palette
    skin = (255, 214, 175, 255)
    skin_sh = (229, 175, 134, 255)
    hair = (74, 48, 32, 255)
    bandana = (230, 57, 70, 255)
    bandana_hi = (255, 107, 107, 255)
    vest = (45, 106, 79, 255)
    vest_hi = (82, 183, 136, 255)
    shirt = (241, 250, 238, 255)
    pants = (58, 90, 120, 255)
    boots = (72, 52, 42, 255)
    gun = (85, 95, 110, 255)
    gun_hi = (155, 168, 185, 255)
    eye = (25, 25, 35, 255)
    goggle = (90, 200, 250, 255)

    y_off = 0
    if pose == "crouch":
        y_off = 6
    elif pose == "run" and leg_phase in (1, 3):
        y_off = -1

    # Head (x: 8..18, y: 4..14)
    hy = 4 + y_off
    rect(img, 9, hy, 9, 4, hair)
    # Red bandana + flying tail
    rect(img, 8, hy + 2, 11, 2, bandana)
    rect(img, 9, hy + 2, 6, 1, bandana_hi)
    # Bandana tails on the left
    tail_dy = 1 if (pose == "run" and leg_phase % 2 == 0) else 0
    rect(img, 4, hy + 2 + tail_dy, 4, 2, bandana)
    rect(img, 3, hy + 3 + tail_dy, 2, 1, bandana_hi)
    # Goggles on forehead
    rect(img, 14, hy + 1, 3, 2, goggle)
    # Face
    rect(img, 9, hy + 4, 9, 6, skin)
    rect(img, 9, hy + 8, 9, 2, skin_sh)
    # Eyes (facing right)
    px(img, 15, hy + 5, eye)
    px(img, 15, hy + 6, eye)
    px(img, 17, hy + 5, eye)
    px(img, 17, hy + 6, eye)

    # Torso / Vest
    ty = hy + 10
    torso_h = 6 if pose == "crouch" else 8
    rect(img, 9, ty, 8, torso_h, vest)
    rect(img, 11, ty, 3, torso_h, vest_hi)
    rect(img, 10, ty + 1, 2, 2, shirt)
    # Belt
    rect(img, 9, ty + torso_h - 1, 8, 1, boots)

    # Legs
    ly = ty + torso_h
    if pose == "crouch":
        rect(img, 8, ly, 4, 3, pants)
        rect(img, 14, ly, 4, 3, pants)
        rect(img, 7, ly + 2, 5, 2, boots)
        rect(img, 14, ly + 2, 5, 2, boots)
    elif pose == "jump":
        rect(img, 8, ly, 4, 4, pants)
        rect(img, 14, ly - 1, 4, 4, pants)
        rect(img, 7, ly + 3, 4, 3, boots)
        rect(img, 14, ly + 2, 5, 3, boots)
    elif pose == "run":
        offsets = [(-2, 2), (0, 0), (2, -2), (0, 0)]
        l1, l2 = offsets[leg_phase % 4]
        rect(img, 10 + l1, ly, 3, 5, pants)
        rect(img, 9 + l1, ly + 4, 5, 3, boots)
        rect(img, 14 + l2, ly, 3, 5, pants)
        rect(img, 14 + l2, ly + 4, 5, 3, boots)
    else:
        rect(img, 9, ly, 3, 5, pants)
        rect(img, 14, ly, 3, 5, pants)
        rect(img, 8, ly + 4, 4, 3, boots)
        rect(img, 14, ly + 4, 5, 3, boots)

    # Arm + Weapon
    if pose == "aim_up":
        rect(img, 13, ty - 2, 3, 4, skin)
        rect(img, 13, ty - 9, 3, 8, gun)
        rect(img, 14, ty - 9, 1, 6, gun_hi)
    else:
        ay = ty + 2
        rect(img, 14, ay, 4, 2, skin)
        rect(img, 16, ay - 1, 9, 3, gun)
        rect(img, 17, ay - 1, 7, 1, gun_hi)
        rect(img, 17, ay + 2, 2, 2, gun)

    return outline_sprite(img)


def generate_player_sprites():
    pdir = os.path.join(SPRITES_DIR, "player")
    os.makedirs(pdir, exist_ok=True)
    draw_player_frame("idle").save(os.path.join(pdir, "idle.png"))
    for i in range(4):
        draw_player_frame("run", i).save(os.path.join(pdir, f"run_{i}.png"))
    draw_player_frame("jump").save(os.path.join(pdir, "jump.png"))
    draw_player_frame("crouch").save(os.path.join(pdir, "crouch.png"))
    draw_player_frame("aim_up").save(os.path.join(pdir, "aim_up.png"))


# ---------------------------------------------------------
# 2. ENEMY SPRITES
# ---------------------------------------------------------
def draw_normal_robot(step=0):
    img = new_img(26, 28)
    body = (210, 75, 75, 255)
    body_hi = (245, 120, 110, 255)
    steel = (120, 132, 148, 255)
    visor = (255, 230, 80, 255)
    dark = (55, 60, 72, 255)

    # Antenna
    rect(img, 12, 2, 2, 4, steel)
    rect(img, 11, 1, 4, 2, visor)
    # Head/Body box
    rect(img, 6, 6, 14, 12, body)
    rect(img, 7, 7, 12, 3, body_hi)
    # Visor (faces left by default)
    rect(img, 7, 9, 7, 3, dark)
    rect(img, 8, 10, 5, 1, visor)
    # Chest vent
    rect(img, 9, 14, 8, 3, steel)
    # Legs
    off = 1 if step % 2 == 0 else -1
    rect(img, 8 + off, 18, 3, 6, steel)
    rect(img, 15 - off, 18, 3, 6, steel)
    rect(img, 7 + off, 23, 5, 3, dark)
    rect(img, 14 - off, 23, 5, 3, dark)
    return outline_sprite(img)


def draw_shooter_robot(step=0):
    img = new_img(28, 30)
    body = (65, 125, 210, 255)
    body_hi = (115, 175, 245, 255)
    steel = (110, 120, 135, 255)
    visor = (255, 90, 90, 255)
    dark = (45, 52, 65, 255)

    # Helmet
    rect(img, 9, 3, 12, 8, body)
    rect(img, 10, 4, 10, 2, body_hi)
    rect(img, 9, 6, 6, 3, dark)
    rect(img, 10, 7, 4, 1, visor)
    # Torso
    rect(img, 10, 11, 11, 10, steel)
    rect(img, 11, 12, 9, 7, body)
    # Cannon arm pointing left
    rect(img, 2, 13, 10, 4, dark)
    rect(img, 3, 14, 8, 1, body_hi)
    # Treads / Legs
    off = 1 if step % 2 == 0 else 0
    rect(img, 9, 21, 12, 5, dark)
    rect(img, 10 + off, 22, 2, 3, steel)
    rect(img, 14 + off, 22, 2, 3, steel)
    rect(img, 18 + off, 22, 2, 3, steel)
    return outline_sprite(img)


def draw_drone_robot(step=0):
    img = new_img(28, 22)
    body = (240, 185, 50, 255)
    body_hi = (255, 225, 120, 255)
    dark = (45, 48, 58, 255)
    eye = (255, 65, 65, 255)
    prop = (180, 210, 230, 255)

    # Rotor
    if step % 2 == 0:
        rect(img, 3, 2, 22, 2, prop)
    else:
        rect(img, 8, 2, 12, 2, prop)
    rect(img, 13, 4, 2, 3, dark)
    # Round body
    rect(img, 6, 7, 16, 9, body)
    rect(img, 8, 6, 12, 2, body_hi)
    rect(img, 7, 10, 14, 2, dark)
    # Eye
    rect(img, 8, 9, 4, 4, dark)
    rect(img, 9, 10, 2, 2, eye)
    # Bottom blaster
    rect(img, 11, 16, 6, 3, dark)
    return outline_sprite(img)


def draw_boss_helicopter(rotor_phase=0, enraged=False):
    img = new_img(104, 60)
    hull = (78, 96, 72, 255) if not enraged else (145, 62, 58, 255)
    hull_hi = (118, 142, 105, 255) if not enraged else (200, 95, 85, 255)
    hull_sh = (48, 60, 46, 255) if not enraged else (92, 36, 36, 255)
    glass = (100, 220, 255, 255) if not enraged else (255, 120, 60, 255)
    glass_hi = (200, 248, 255, 255)
    steel = (110, 118, 130, 255)
    dark = (35, 38, 46, 255)
    warn = (245, 195, 50, 255)

    # Top rotor blades
    if rotor_phase % 2 == 0:
        rect(img, 6, 4, 84, 3, steel)
        rect(img, 16, 5, 64, 1, glass_hi)
    else:
        rect(img, 24, 4, 48, 3, steel)
    rect(img, 45, 7, 6, 8, dark)

    # Tail boom (right side)
    rect(img, 66, 20, 30, 8, hull)
    rect(img, 68, 21, 26, 2, hull_hi)
    rect(img, 90, 12, 8, 20, hull)
    rect(img, 92, 14, 4, 16, warn)
    # Tail rotor
    if rotor_phase % 2 == 0:
        rect(img, 93, 16, 6, 12, steel)
    else:
        rect(img, 91, 20, 10, 4, steel)

    # Main fuselage
    rect(img, 18, 15, 52, 26, hull)
    rect(img, 24, 13, 38, 4, hull_hi)
    rect(img, 14, 21, 10, 16, hull)
    rect(img, 18, 36, 52, 5, hull_sh)

    # Cockpit glass (front left)
    rect(img, 14, 20, 18, 11, dark)
    rect(img, 15, 21, 16, 9, glass)
    rect(img, 17, 22, 6, 3, glass_hi)

    # Warning stripe & emblem
    rect(img, 36, 22, 26, 4, warn)
    rect(img, 38, 23, 4, 2, dark)
    rect(img, 46, 23, 4, 2, dark)
    rect(img, 54, 23, 4, 2, dark)

    # Missile pod
    rect(img, 36, 30, 20, 10, dark)
    rect(img, 38, 32, 4, 3, (230, 70, 70, 255))
    rect(img, 44, 32, 4, 3, (230, 70, 70, 255))
    rect(img, 50, 32, 4, 3, (230, 70, 70, 255))

    # Underside gatling turret
    rect(img, 20, 41, 12, 7, dark)
    rect(img, 10, 43, 12, 4, steel)

    # Landing skids
    rect(img, 28, 41, 3, 10, dark)
    rect(img, 54, 41, 3, 10, dark)
    rect(img, 20, 50, 46, 4, steel)

    return outline_sprite(img)


def generate_enemy_sprites():
    edir = os.path.join(SPRITES_DIR, "enemies")
    os.makedirs(edir, exist_ok=True)
    for i in range(2):
        draw_normal_robot(i).save(os.path.join(edir, f"normal_{i}.png"))
        draw_shooter_robot(i).save(os.path.join(edir, f"shooter_{i}.png"))
        draw_drone_robot(i).save(os.path.join(edir, f"drone_{i}.png"))
        draw_boss_helicopter(i, False).save(os.path.join(edir, f"boss_heli_{i}.png"))
        draw_boss_helicopter(i, True).save(os.path.join(edir, f"boss_heli_enraged_{i}.png"))


# ---------------------------------------------------------
# 3. PROJECTILES, ITEMS, VFX
# ---------------------------------------------------------
def generate_projectiles_and_items():
    pdir = os.path.join(SPRITES_DIR, "projectiles")
    idir = os.path.join(SPRITES_DIR, "items")
    vdir = os.path.join(SPRITES_DIR, "vfx")
    for d in (pdir, idir, vdir):
        os.makedirs(d, exist_ok=True)

    # Pistol / MG bullet
    img = new_img(10, 6)
    rect(img, 1, 1, 8, 4, (255, 220, 80, 255))
    rect(img, 4, 2, 4, 2, (255, 255, 220, 255))
    outline_sprite(img).save(os.path.join(pdir, "bullet_player.png"))

    # Enemy orb
    img = new_img(10, 10)
    rect(img, 2, 2, 6, 6, (255, 70, 70, 255))
    rect(img, 3, 3, 4, 4, (255, 210, 120, 255))
    outline_sprite(img).save(os.path.join(pdir, "bullet_enemy.png"))

    # Rocket / Boss missile
    img = new_img(16, 8)
    rect(img, 2, 2, 11, 4, (210, 215, 225, 255))
    rect(img, 11, 2, 3, 4, (235, 65, 65, 255))
    rect(img, 1, 1, 3, 6, (255, 165, 40, 255))
    outline_sprite(img).save(os.path.join(pdir, "rocket.png"))

    # Laser beam
    img = new_img(24, 6)
    rect(img, 0, 1, 24, 4, (60, 220, 255, 255))
    rect(img, 0, 2, 24, 2, (220, 250, 255, 255))
    img.save(os.path.join(pdir, "laser.png"))

    # Flame puff
    img = new_img(14, 14)
    rect(img, 3, 3, 8, 8, (255, 120, 30, 230))
    rect(img, 5, 5, 4, 4, (255, 235, 100, 255))
    img.save(os.path.join(pdir, "flame.png"))

    # Grenade
    img = new_img(12, 12)
    rect(img, 3, 4, 6, 6, (70, 120, 75, 255))
    rect(img, 4, 2, 4, 2, (170, 180, 190, 255))
    rect(img, 7, 1, 2, 2, (255, 200, 60, 255))
    outline_sprite(img).save(os.path.join(pdir, "grenade.png"))

    # Items (18x18)
    # Medkit
    img = new_img(18, 18)
    rect(img, 2, 4, 14, 12, (245, 245, 248, 255))
    rect(img, 6, 2, 6, 2, (180, 185, 195, 255))
    rect(img, 7, 6, 4, 8, (230, 50, 60, 255))
    rect(img, 5, 8, 8, 4, (230, 50, 60, 255))
    outline_sprite(img).save(os.path.join(idir, "medkit.png"))

    # Weapon Crate
    img = new_img(18, 18)
    rect(img, 2, 2, 14, 14, (195, 145, 75, 255))
    rect(img, 3, 3, 12, 12, (225, 175, 95, 255))
    rect(img, 5, 5, 8, 8, (55, 125, 220, 255))
    rect(img, 7, 7, 4, 4, (255, 240, 120, 255))
    outline_sprite(img).save(os.path.join(idir, "weapon_crate.png"))

    # Bomb Crate
    img = new_img(18, 18)
    rect(img, 2, 2, 14, 14, (80, 110, 75, 255))
    rect(img, 4, 4, 10, 10, (110, 145, 95, 255))
    rect(img, 6, 6, 6, 6, (255, 185, 50, 255))
    outline_sprite(img).save(os.path.join(idir, "bomb_crate.png"))

    # Shield Orb
    img = new_img(18, 18)
    rect(img, 4, 2, 10, 14, (65, 185, 255, 255))
    rect(img, 2, 4, 14, 10, (65, 185, 255, 255))
    rect(img, 5, 5, 8, 8, (175, 235, 255, 255))
    outline_sprite(img).save(os.path.join(idir, "shield.png"))

    # Coin
    img = new_img(14, 14)
    rect(img, 3, 2, 8, 10, (255, 200, 40, 255))
    rect(img, 2, 3, 10, 8, (255, 200, 40, 255))
    rect(img, 5, 4, 4, 6, (255, 240, 140, 255))
    outline_sprite(img).save(os.path.join(idir, "coin.png"))

    # Explosion frames (32x32, 4 frames)
    radii = [6, 12, 14, 10]
    colors = [
        [(255, 255, 200, 255), (255, 200, 60, 255)],
        [(255, 230, 100, 255), (255, 120, 30, 255)],
        [(255, 140, 40, 240), (190, 50, 30, 220)],
        [(140, 130, 130, 180), (90, 85, 85, 120)],
    ]
    for i, (r, cols) in enumerate(zip(radii, colors)):
        img = new_img(32, 32)
        d = ImageDraw.Draw(img)
        d.ellipse((16 - r, 16 - r, 16 + r, 16 + r), fill=cols[1])
        r2 = max(2, r // 2)
        d.ellipse((16 - r2, 16 - r2, 16 + r2, 16 + r2), fill=cols[0])
        img.save(os.path.join(vdir, f"explosion_{i}.png"))


# ---------------------------------------------------------
# 4. TILES & JUNGLE PARALLAX BACKGROUNDS
# ---------------------------------------------------------
def generate_tiles_and_backgrounds():
    tdir = os.path.join(SPRITES_DIR, "tiles")
    os.makedirs(tdir, exist_ok=True)

    # Ground tile (32x32) - Jungle grass top + rich earth
    img = new_img(32, 32)
    rect(img, 0, 0, 32, 7, (62, 158, 72, 255))
    rect(img, 0, 0, 32, 3, (104, 205, 92, 255))
    rect(img, 0, 7, 32, 25, (118, 76, 48, 255))
    for x in range(0, 32, 8):
        rect(img, x + 2, 11, 4, 3, (95, 58, 36, 255))
        rect(img, x + 5, 21, 5, 3, (140, 94, 62, 255))
        rect(img, x + 1, 6, 3, 2, (48, 128, 58, 255))
    img.save(os.path.join(tdir, "ground_jungle.png"))

    # Platform tile (32x12) - Metal/wood jungle base bridge
    img = new_img(32, 12)
    rect(img, 0, 0, 32, 12, (88, 98, 112, 255))
    rect(img, 0, 0, 32, 3, (148, 162, 178, 255))
    rect(img, 0, 9, 32, 3, (52, 58, 68, 255))
    for x in range(2, 30, 8):
        rect(img, x, 4, 4, 4, (235, 185, 50, 255))
    img.save(os.path.join(tdir, "platform_metal.png"))

    # Crate obstacle (24x24)
    img = new_img(24, 24)
    rect(img, 1, 1, 22, 22, (145, 95, 52, 255))
    rect(img, 3, 3, 18, 18, (182, 126, 72, 255))
    rect(img, 3, 10, 18, 4, (130, 82, 42, 255))
    outline_sprite(img).save(os.path.join(tdir, "crate.png"))

    # Parallax Layer 1: Sky & distant jungle mountains (480x270)
    sky = new_img(480, 270)
    for y in range(270):
        t = y / 270.0
        r = int(82 + 110 * t)
        g = int(175 + 55 * t)
        b = int(235 - 20 * t)
        rect(sky, 0, y, 480, 1, (r, g, b, 255))
    d = ImageDraw.Draw(sky)
    # Clouds
    for cx, cy, cw in [(60, 42, 54), (200, 28, 70), (350, 48, 60)]:
        d.rectangle((cx, cy, cx + cw, cy + 12), fill=(245, 252, 255, 230))
        d.rectangle((cx + 10, cy - 6, cx + cw - 12, cy + 4), fill=(255, 255, 255, 245))
    # Distant mountains
    pts = [(0, 270), (0, 185), (75, 130), (150, 175), (240, 118), (330, 170), (410, 125), (480, 165), (480, 270)]
    d.polygon(pts, fill=(70, 130, 118, 255))
    sky.save(os.path.join(BG_DIR, "jungle_sky.png"))

    # Parallax Layer 2: Midground jungle canopy & base silhouettes (480x270)
    mid = new_img(480, 270)
    d = ImageDraw.Draw(mid)
    for x in range(0, 480, 40):
        h = 55 + (x * 17) % 35
        d.ellipse((x - 10, 220 - h, x + 52, 255), fill=(42, 108, 72, 255))
        d.rectangle((x + 14, 220 - h // 2, x + 22, 270), fill=(68, 52, 42, 255))
    # Distant radar tower silhouette
    d.rectangle((290, 145, 314, 250), fill=(55, 72, 78, 255))
    d.rectangle((298, 125, 306, 145), fill=(72, 92, 98, 255))
    d.ellipse((292, 114, 312, 132), fill=(95, 118, 125, 255))
    mid.save(os.path.join(BG_DIR, "jungle_mid.png"))

    # Parallax Layer 3: Near foliage silhouettes (480x270)
    near = new_img(480, 270)
    d = ImageDraw.Draw(near)
    for x in range(0, 480, 80):
        d.rectangle((x + 12, 195, x + 22, 270), fill=(52, 40, 32, 255))
        d.ellipse((x - 6, 168, x + 42, 212), fill=(28, 84, 52, 255))
        d.ellipse((x + 8, 160, x + 48, 198), fill=(38, 106, 62, 255))
    near.save(os.path.join(BG_DIR, "jungle_near.png"))

    # Game Icon (128x128)
    icon = draw_player_frame("idle").resize((112, 128), Image.NEAREST)
    bg_icon = Image.new("RGBA", (128, 128), (38, 92, 68, 255))
    bg_icon.paste(icon, (8, 0), icon)
    bg_icon.save(os.path.join(ROOT, "icon.png"))


# ---------------------------------------------------------
# 5. RETRO CHIPTUNE SFX & BGM (WAV)
# ---------------------------------------------------------
SAMPLE_RATE = 22050


def save_wav(filename, samples):
    path = os.path.join(AUDIO_DIR, filename)
    with wave.open(path, "w") as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)
        wf.setframerate(SAMPLE_RATE)
        frames = bytearray()
        for s in samples:
            v = max(-1.0, min(1.0, s))
            frames.extend(struct.pack("<h", int(v * 32767)))
        wf.writeframes(bytes(frames))


def synth_sweep(f0, f1, dur, wave_type="square", vol=0.35):
    n = int(SAMPLE_RATE * dur)
    out = []
    phase = 0.0
    for i in range(n):
        t = i / n
        freq = f0 + (f1 - f0) * t
        phase += 2.0 * math.pi * freq / SAMPLE_RATE
        env = 1.0 - t
        if wave_type == "square":
            val = 1.0 if math.sin(phase) >= 0 else -1.0
        elif wave_type == "noise":
            val = random.uniform(-1.0, 1.0)
        else:
            val = math.sin(phase)
        out.append(val * env * vol)
    return out


def synth_notes(notes, tempo=150, vol=0.22):
    beat = 60.0 / tempo
    out = []
    for freq, beats in notes:
        n = int(SAMPLE_RATE * beat * beats)
        for i in range(n):
            t = i / n
            env = min(1.0, t * 20.0) * (1.0 - 0.35 * t)
            if freq <= 0:
                val = 0.0
            else:
                val = 1.0 if math.sin(2.0 * math.pi * freq * i / SAMPLE_RATE) >= 0 else -1.0
            out.append(val * env * vol)
    return out


def generate_audio():
    random.seed(42)
    save_wav("shoot_pistol.wav", synth_sweep(720, 220, 0.09, "square", 0.3))
    save_wav("shoot_mg.wav", synth_sweep(880, 300, 0.06, "square", 0.28))
    save_wav("shoot_shotgun.wav", synth_sweep(300, 60, 0.16, "noise", 0.42))
    save_wav("shoot_rocket.wav", synth_sweep(260, 90, 0.22, "noise", 0.38))
    save_wav("shoot_laser.wav", synth_sweep(1300, 420, 0.14, "sine", 0.32))
    save_wav("shoot_flame.wav", synth_sweep(420, 140, 0.12, "noise", 0.25))
    save_wav("jump.wav", synth_sweep(240, 560, 0.12, "square", 0.25))
    save_wav("explosion.wav", synth_sweep(140, 32, 0.35, "noise", 0.45))
    save_wav("hit_enemy.wav", synth_sweep(500, 180, 0.06, "square", 0.24))
    save_wav("player_hurt.wav", synth_sweep(320, 110, 0.18, "square", 0.35))
    save_wav("pickup_item.wav", synth_notes([(523, 0.2), (659, 0.2), (784, 0.35)], 240, 0.26))
    save_wav("pickup_weapon.wav", synth_notes([(440, 0.18), (554, 0.18), (659, 0.18), (880, 0.4)], 240, 0.28))
    save_wav("pickup_coin.wav", synth_notes([(988, 0.15), (1319, 0.3)], 260, 0.22))
    save_wav("boss_warning.wav", synth_notes([(440, 0.35), (0, 0.15), (440, 0.35), (0, 0.15), (587, 0.5)], 180, 0.32))
    save_wav("stage_clear.wav", synth_notes([(523, 0.25), (659, 0.25), (784, 0.25), (1046, 0.6)], 180, 0.28))
    save_wav("game_over.wav", synth_notes([(392, 0.3), (349, 0.3), (330, 0.3), (262, 0.7)], 150, 0.28))

    # Upbeat Jungle Action BGM Loop
    melody = [
        (330, 0.5), (392, 0.5), (440, 0.5), (523, 0.5),
        (494, 0.5), (440, 0.5), (392, 1.0),
        (330, 0.5), (392, 0.5), (523, 0.5), (587, 0.5),
        (523, 1.0), (440, 1.0),
        (349, 0.5), (440, 0.5), (523, 0.5), (440, 0.5),
        (392, 0.5), (330, 0.5), (294, 1.0),
        (330, 0.5), (392, 0.5), (440, 0.5), (494, 0.5),
        (523, 1.5), (0, 0.5),
    ]
    save_wav("bgm_jungle.wav", synth_notes(melody, tempo=155, vol=0.14))

    # Intense Boss BGM Loop
    boss_mel = [
        (220, 0.5), (220, 0.25), (262, 0.25), (294, 0.5), (262, 0.5),
        (220, 0.5), (196, 0.5), (220, 1.0),
        (294, 0.5), (294, 0.25), (330, 0.25), (349, 0.5), (330, 0.5),
        (294, 0.5), (262, 0.5), (247, 1.0),
    ]
    save_wav("bgm_boss.wav", synth_notes(boss_mel, tempo=168, vol=0.16))


if __name__ == "__main__":
    generate_player_sprites()
    generate_enemy_sprites()
    generate_projectiles_and_items()
    generate_tiles_and_backgrounds()
    generate_audio()
    print("All retro pixel-art sprites and chiptune audio generated successfully!")
