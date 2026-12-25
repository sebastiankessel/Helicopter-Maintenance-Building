#!/usr/bin/env python3
"""Builds the building's menu icons (240x150) and previews (720x405) as TGA from the pictures in assets/icons/.
menu_hangar.png and preview_hangar.png are crops of the base game's heliport icons; menu_shed.png and
preview_shed.png are renders of the base game's saw mill shed. Each size gets its letter in the corner.
Dev only, not shipped. Needs Pillow.

Usage: python3 tools/menu_icons.py [bold .ttf font]
"""
import os, sys
from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ICONS = os.path.join(ROOT, "assets/icons")
OUT = os.path.join(ROOT, "src/kesso247_helicopter_maintenance/content/depots/air")
FONT = sys.argv[1] if len(sys.argv) > 1 else os.path.expanduser("~/Development/kesso247-brand/fonts/Lato-Bold.ttf")
SCALES = {"small": 0.72, "medium": 0.86, "large": 1.0}


def menu_icon(look, size):
    picture = Image.open(os.path.join(ICONS, "menu_%s.png" % look)).convert("RGBA")
    k = SCALES[size]
    small = picture.resize((round(240 * k), round(150 * k)), Image.LANCZOS)
    icon = Image.new("RGBA", (240, 150), (0, 0, 0, 0))
    icon.alpha_composite(small, ((240 - small.width) // 2, (150 - small.height) // 2))
    # The letter, drawn four times larger for smooth edges.
    badge = Image.new("RGBA", (176, 176), (0, 0, 0, 0))
    draw = ImageDraw.Draw(badge)
    draw.rounded_rectangle((0, 0, 175, 175), 36, fill=(28, 34, 40, 235))
    draw.text((88, 88), size[0].upper(), font=ImageFont.truetype(FONT, 136), fill=(255, 255, 255, 255), anchor="mm")
    icon.alpha_composite(badge.resize((44, 44), Image.LANCZOS), (190, 100))
    return icon


for look in ("shed", "hangar"):
    if not os.path.exists(os.path.join(ICONS, "menu_%s.png" % look)):
        sys.exit("missing assets/icons/menu_%s.png" % look)
    for size in SCALES:
        menu_icon(look, size).save(os.path.join(OUT, "heli_maint_%s_%s@2x.tga" % (look, size)))
    preview = Image.open(os.path.join(ICONS, "preview_%s.png" % look)).convert("RGB")
    assert preview.size == (720, 405), preview.size
    preview.save(os.path.join(OUT, "heli_maint_%s_preview@2x.tga" % look))
