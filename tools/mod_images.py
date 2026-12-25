#!/usr/bin/env python3
"""Builds the mod.io images, 1920x1080: _metadata/0.png (cover), 1.png (first gallery image, same card), 2.png
(feature card: Cargo & Passenger Station Range), 3.png (feature card: icons and click sound, v1.1),
4.png (feature card: sizes and looks, v2.0) and 5.png (feature card: fleet list, v2.0).
Same look as Line Insights (line-manager-expanded/tools/mod_images.py) and Platform Picker: blue
diagonal gradient, Lato, white bold title, amber bar, light summary, the in-game screenshot as a rounded card on
the right, and the Kesso247 logo bottom-left (24 px in).
Dev only, not shipped. Needs Pillow.

Usage: python3 tools/mod_images.py [brand dir] [output dir]
  brand dir   default ~/Development/kesso247-brand (fonts/Lato-*.ttf, logo/kesso247-logo@2x.png)
  output dir  default src/kesso247_helicopter_maintenance/_metadata
Seb's in-game shots, in assets/screenshots/:
  world.png      3440x2098, the building with its 800 m range circle (cover)
  range_mod.png  1272x556, the depot window with Cargo & Passenger Station Range's slider (2.png)
  bulldozer.png  1334x1716, the bulldozer before v1.1, with the plain garage pin (3.png). The card covers that pin with
                 the v1.1 one, drawn from the game's own images in assets/icons/. With a v1.1 shot, drop draw_pin().
  fleet.png      3466x2254, a medium building and its window with the fleet list, v2.0 (5.png)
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
BULLDOZER = Image.open(os.path.join(SHOTS, "bulldozer.png")).convert("RGB")
BULLDOZER_CROP = (330, 1130, 1130, 1500)  # the building with its pin
PIN_BOX = (650, 1202, 92)  # x, y and width of the pin's body in bulldozer.png
TAG_CROP = (1420, 1010, 1890, 1274)  # the building with its wrench tag in world.png
FLEET = Image.open(os.path.join(SHOTS, "fleet.png")).convert("RGB")
FLEET_CROP = (2256, 1170, 3380, 1524)  # the Helicopter Fleet card in the window
HANGAR_CROP = (590, 1370, 1670, 2090)  # the building with its pool tag
ICONS = os.path.join(ROOT, "assets/icons")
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


def draw_pin(img, x, y, w):
    """The v1.1 bulldozer pin, like heli_maint_bulldoze.css.lua: dark background, white icon, padding 4 4 16 4 (@2x)."""
    mask = Image.open(os.path.join(ICONS, "hud_background.png")).convert("L")
    icon = Image.open(os.path.join(ICONS, "building_depot_helicopter_32.png")).convert("L")
    pin = Image.new("RGB", mask.size, (40, 47, 54))
    pin.paste(WHITE, (8, 8), icon)
    # The body is the mask's opaque part; line it up with the pin in the screenshot.
    left, top, right, _ = mask.point(lambda v: 255 if v > 127 else 0).getbbox()
    k = w / (right - left)
    size = (round(mask.width * k), round(mask.height * k))
    img.paste(pin.resize(size, Image.LANCZOS), (round(x - left * k), round(y - top * k)), mask.resize(size, Image.LANCZOS))


def icons_card():
    bg = background()
    d = ImageDraw.Draw(bg)
    kick = font("Bold", 30)
    x = 118
    for ch in "HELICOPTER MAINTENANCE":
        d.text((x, 190), ch, font=kick, fill=YELLOW)
        x += d.textlength(ch, font=kick) + 5
    big = font("Bold", 96)
    d.text((118, 250), "Helicopter", font=big, fill=WHITE)
    d.text((118, 362), "icon and sound", font=big, fill=WHITE)
    d.rectangle((122, 500, 252, 508), fill=YELLOW)
    y = 556
    body = font("Light", 40)
    text = ("The bulldozer shows a helicopter icon for the building. Click the building to hear rotor blades. "
            "While you place another one, the ones already on the map show their icons.")
    for line in wrap(d, text, body, 700):
        d.text((120, y), line, font=body, fill=SUB)
        y += 54
    small = font("Regular", 28)
    # Scale the shot first, so the pin is drawn sharp.
    x1, y1, x2, y2 = BULLDOZER_CROP
    k = 920 / (x2 - x1)
    shot = BULLDOZER.crop(BULLDOZER_CROP).resize((920, round((y2 - y1) * k)), Image.LANCZOS)
    draw_pin(shot, (PIN_BOX[0] - x1) * k, (PIN_BOX[1] - y1) * k, PIN_BOX[2] * k)
    h = paste_card(bg, shot, 940, 110, 920)
    d.text((940, 110 + h + 16), "In the bulldozer", font=small, fill=SUB)
    h = paste_card(bg, WORLD.crop(TAG_CROP), 1240, 620, 620)
    d.text((1240, 620 + h + 16), "While you place another one", font=small, fill=SUB)
    add_logo(bg)
    return bg


def sizes_card():
    bg = background()
    d = ImageDraw.Draw(bg)
    kick = font("Bold", 30)
    x = 118
    for ch in "HELICOPTER MAINTENANCE":
        d.text((x, 190), ch, font=kick, fill=YELLOW)
        x += d.textlength(ch, font=kick) + 5
    big = font("Bold", 96)
    d.text((118, 250), "Three sizes,", font=big, fill=WHITE)
    d.text((118, 362), "two looks", font=big, fill=WHITE)
    d.rectangle((122, 500, 252, 508), fill=YELLOW)
    y = 556
    name, body = font("Bold", 40), font("Light", 40)
    for size, text in (("Small", "8 helicopters, 500 m"), ("Medium", "16 helicopters, 800 m"),
                       ("Large", "32 helicopters, 1,200 m")):
        d.text((120, y), size, font=name, fill=WHITE)
        d.text((300, y), text, font=body, fill=SUB)
        y += 62
    y += 20
    for line in wrap(d, "The look follows the year you build it.", body, 700):
        d.text((120, y), line, font=body, fill=SUB)
        y += 54
    small = font("Regular", 28)
    for i, (look, label) in enumerate((("shed", "Before 1980"), ("hangar", "From 1980"))):
        shot = Image.open(os.path.join(ICONS, "preview_%s.png" % look)).convert("RGB")
        top = 90 + i * 478
        h = paste_card(bg, shot, 1080, top, 720)
        d.text((1080, top + h + 14), label, font=small, fill=SUB)
    add_logo(bg)
    return bg


def fleet_card():
    bg = background()
    d = ImageDraw.Draw(bg)
    kick = font("Bold", 30)
    x = 118
    for ch in "HELICOPTER MAINTENANCE":
        d.text((x, 190), ch, font=kick, fill=YELLOW)
        x += d.textlength(ch, font=kick) + 5
    big = font("Bold", 96)
    d.text((118, 250), "Helicopter", font=big, fill=WHITE)
    d.text((118, 362), "fleet list", font=big, fill=WHITE)
    d.rectangle((122, 500, 252, 508), fill=YELLOW)
    y = 556
    body = font("Light", 40)
    text = ("Click the building to see the helicopters it maintains, with their line, age and condition. "
            "The one in the worst condition comes first. Click a name to open that helicopter.")
    for line in wrap(d, text, body, 700):
        d.text((120, y), line, font=body, fill=SUB)
        y += 54
    small = font("Regular", 28)
    h = paste_card(bg, FLEET.crop(FLEET_CROP), 940, 130, 920)
    d.text((940, 130 + h + 16), "In the building's window", font=small, fill=SUB)
    h = paste_card(bg, FLEET.crop(HANGAR_CROP), 1160, 510, 700)
    d.text((1160, 510 + h + 16), "The medium building", font=small, fill=SUB)
    add_logo(bg)
    return bg


img = cover()
img.save(os.path.join(OUT, "0.png"), optimize=True)  # cover (mod grid)
img.save(os.path.join(OUT, "1.png"), optimize=True)  # first gallery image
range_card().save(os.path.join(OUT, "2.png"), optimize=True)  # feature card: Cargo & Passenger Station Range
icons_card().save(os.path.join(OUT, "3.png"), optimize=True)  # feature card: icons and click sound (v1.1)
sizes_card().save(os.path.join(OUT, "4.png"), optimize=True)  # feature card: sizes and looks (v2.0)
fleet_card().save(os.path.join(OUT, "5.png"), optimize=True)  # feature card: fleet list (v2.0)
for n in "012345":
    p = os.path.join(OUT, n + ".png")
    print(n, Image.open(p).size, os.path.getsize(p))
