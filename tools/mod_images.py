#!/usr/bin/env python3
"""Builds the mod.io images, 1920x1080: _metadata/0.png (cover), 1.png (first gallery image, same card) and 2.png
(feature card: Cargo & Passenger Station Range).
Same look as Line Manager Stats (line-manager-expanded/tools/mod_images.py) and Easy Platform Choices: blue
diagonal gradient, Lato, white bold title, amber bar, light summary, the in-game screenshot as a rounded card on
the right, and the Kesso247 logo bottom-left (24 px in).
Dev only, not shipped. Needs Pillow.

Usage: python3 tools/mod_images.py [brand dir] [output dir]
  brand dir   default ~/Development/kesso247-brand (fonts/Lato-*.ttf, logo/kesso247-logo@2x.png)
  output dir  default src/kesso247_helicopter_maintenance/_metadata
Screenshots (Seb's in-game shots, 2026-12-14), in assets/screenshots/:
  world.png      3440x2098, the building with its 800 m range circle (cover)
  range_mod.png  1272x556, the depot window with Cargo & Passenger Station Range's slider (2.png)
A new screenshot needs new crops.
"""
import os, sys
from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
BRAND = sys.argv[1] if len(sys.argv) > 1 else os.path.expanduser("~/Development/kesso247-brand")
OUT = sys.argv[2] if len(sys.argv) > 2 else os.path.join(ROOT, "src/kesso247_helicopter_maintenance/_metadata")
SHOTS = os.path.join(ROOT, "assets/screenshots")
WORLD = Image.open(os.path.join(SHOTS, "world.png")).convert("RGB")
WORLD_CROP = (380, 500, 2700, 1805)  # 16:9: the range circle, without the cut-off window on the right
RANGE = Image.open(os.path.join(SHOTS, "range_mod.png")).convert("RGB")
RANGE_CROP = (40, 30, 1198, 552)  # inside of the window: range slider and maintenance pool
CIRCLE_CROP = (420, 540, 2720, 1834)  # the whole range circle around the building
W, H = 1920, 1080
YELLOW = (240, 184, 64)
SUB = (214, 226, 242)
WHITE = (255, 255, 255)


def font(name, size):
    return ImageFont.truetype(os.path.join(BRAND, "fonts", "Lato-" + name + ".ttf"), size)


def background():
    top, bottom = (38, 82, 138), (84, 138, 196)
    bg = Image.new("RGB", (W, H))
    px = bg.load()
    for y in range(H):
        for x in range(W):
            t = min(1.0, max(0.0, (x / W) * 0.65 + (1 - y / H) * 0.35))
            px[x, y] = tuple(int(top[i] + (bottom[i] - top[i]) * t) for i in range(3))
    return bg


def paste_card(bg, img, x, y, w, radius=14):
    h = int(img.height * w / img.width)
    img = img.resize((w, h), Image.LANCZOS)
    shadow = Image.new("RGBA", (w + 60, h + 60), (0, 0, 0, 0))
    ImageDraw.Draw(shadow).rounded_rectangle((30, 36, w + 30, h + 36), radius, fill=(0, 0, 0, 110))
    shadow = shadow.filter(ImageFilter.GaussianBlur(14))
    bg.paste(shadow, (x - 30, y - 30), shadow)
    mask = Image.new("L", (w, h), 0)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, w - 1, h - 1), radius, fill=255)
    bg.paste(img, (x, y), mask)
    return h


def wrap(draw, text, fnt, width):
    lines, line = [], ""
    for word in text.split():
        test = (line + " " + word).strip()
        if draw.textlength(test, font=fnt) <= width:
            line = test
        else:
            lines.append(line)
            line = word
    lines.append(line)
    return lines


def add_logo(bg):
    logo = Image.open(os.path.join(BRAND, "logo", "kesso247-logo@2x.png")).convert("RGBA")
    logo = logo.resize((220, 84), Image.LANCZOS)
    bg.paste(logo, (24, H - 24 - 84), logo)


def cover():
    bg = background()
    d = ImageDraw.Draw(bg)
    big = font("Bold", 124)
    d.text((118, 250), "Helicopter", font=big, fill=WHITE)
    d.text((118, 390), "Maintenance", font=big, fill=WHITE)
    d.rectangle((122, 572, 252, 580), fill=YELLOW)
    y = 630
    body = font("Light", 44)
    for line in wrap(d, "Maintain your helicopters without building a whole heliport with landing pads.", body, 700):
        d.text((120, y), line, font=body, fill=SUB)
        y += 58
    paste_card(bg, WORLD.crop(WORLD_CROP), 940, 170, 920)
    add_logo(bg)
    return bg


def range_card():
    bg = background()
    d = ImageDraw.Draw(bg)
    kick = font("Bold", 30)
    x = 118
    for ch in "HELICOPTER MAINTENANCE":
        d.text((x, 190), ch, font=kick, fill=YELLOW)
        x += d.textlength(ch, font=kick) + 5
    big = font("Bold", 96)
    d.text((118, 250), "Adjustable", font=big, fill=WHITE)
    d.text((118, 362), "range", font=big, fill=WHITE)
    d.rectangle((122, 500, 252, 508), fill=YELLOW)
    y = 556
    body = font("Light", 40)
    text = ("Works with Cargo & Passenger Station Range. With that mod installed, the building gets the same "
            "Maintenance range slider as the game's own maintenance buildings, and the circle grows with it.")
    for line in wrap(d, text, body, 700):
        d.text((120, y), line, font=body, fill=SUB)
        y += 54
    paste_card(bg, RANGE.crop(RANGE_CROP), 940, 130, 920)
    h = paste_card(bg, WORLD.crop(CIRCLE_CROP), 1240, 590, 620)
    small = font("Regular", 28)
    d.text((1240, 600 + h + 18), "The building and its range circle, 800 m at 1.00x", font=small, fill=SUB)
    add_logo(bg)
    return bg


img = cover()
img.save(os.path.join(OUT, "0.png"), optimize=True)  # cover (mod grid)
img.save(os.path.join(OUT, "1.png"), optimize=True)  # first gallery image
range_card().save(os.path.join(OUT, "2.png"), optimize=True)  # feature card: Cargo & Passenger Station Range
for n in "012":
    p = os.path.join(OUT, n + ".png")
    print(n, Image.open(p).size, os.path.getsize(p))
