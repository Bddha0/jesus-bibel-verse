#!/usr/bin/env python3
"""Zeichnet alle App-Icons (Kreuz im Licht) beim Bauen – Klassik + 5 freischaltbare Varianten."""
import json
import os
import subprocess
import sys

try:
    from PIL import Image, ImageDraw, ImageFilter
except ImportError:
    subprocess.check_call([sys.executable, "-m", "pip", "install", "--quiet", "--user",
                           "--break-system-packages", "pillow"])
    import site
    sys.path.append(site.getusersitepackages())
    from PIL import Image, ImageDraw, ImageFilter

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
S = 1024

# Name: (oben, unten, Lichtschein, Kreuzfarbe)
ICONS = {
    "AppIcon": ((0x2A, 0x35, 0x54), (0x14, 0x18, 0x24), (150, 115, 70), (0xF4, 0xDD, 0xB3)),
    "AppIcon-Gold": ((0xE9, 0xC8, 0x8E), (0xA8, 0x76, 0x30), (255, 240, 200), (0x2A, 0x1F, 0x10)),
    "AppIcon-Morgenrot": ((0xF3, 0xB2, 0x8A), (0x8C, 0x4A, 0x6E), (255, 220, 180), (0xFF, 0xF4, 0xEA)),
    "AppIcon-Salbei": ((0xB9, 0xD3, 0xC4), (0x4E, 0x6F, 0x62), (230, 245, 235), (0x14, 0x20, 0x1C)),
    "AppIcon-Lavendel": ((0xD4, 0xC8, 0xF2), (0x5D, 0x4C, 0x94), (240, 230, 255), (0xFF, 0xFF, 0xFF)),
    "AppIcon-Nacht": ((0x2A, 0x2F, 0x45), (0x05, 0x07, 0x0D), (120, 95, 60), (0xE6, 0xBE, 0x85)),
    "AppIcon-Ozean": ((91, 168, 214), (18, 58, 92), (200, 235, 255), (255, 255, 255)),
    "AppIcon-Bordeaux": ((156, 47, 74), (58, 14, 26), (240, 170, 170), (246, 220, 176)),
    "AppIcon-Purpur": ((142, 92, 214), (46, 22, 92), (220, 200, 255), (246, 220, 176)),
    "AppIcon-Smaragd": ((63, 168, 126), (14, 58, 42), (200, 255, 225), (255, 246, 224)),
    "AppIcon-Hell": ((251, 247, 238), (230, 219, 198), (255, 255, 255), (154, 107, 36)),
    "AppIcon-Schwarz": ((26, 26, 26), (0, 0, 0), (90, 70, 30), (212, 175, 55)),
}


def gradient(top, bottom):
    col = Image.new("RGB", (1, S))
    for y in range(S):
        t = y / (S - 1)
        col.putpixel((0, y), tuple(int(top[i] + (bottom[i] - top[i]) * t) for i in range(3)))
    return col.resize((S, S))


def draw(top, bottom, glow_col, cross):
    img = gradient(top, bottom)
    glow = Image.new("RGB", (S, S), (0, 0, 0))
    ImageDraw.Draw(glow).ellipse((150, 120, 874, 844), fill=glow_col)
    glow = glow.filter(ImageFilter.GaussianBlur(150))
    mask = Image.new("L", (S, S), 0)
    ImageDraw.Draw(mask).ellipse((150, 120, 874, 844), fill=140)
    mask = mask.filter(ImageFilter.GaussianBlur(150))
    img = Image.composite(glow, img, mask)
    d = ImageDraw.Draw(img)
    d.rounded_rectangle((478, 225, 546, 798), radius=22, fill=cross)
    d.rounded_rectangle((338, 369, 686, 433), radius=22, fill=cross)
    return img


def main():
    base = os.path.join(ROOT, "App", "Assets.xcassets")
    for name, (top, bottom, glow, cross) in ICONS.items():
        folder = os.path.join(base, name + ".appiconset")
        os.makedirs(folder, exist_ok=True)
        if name != "AppIcon" and os.path.exists(os.path.join(folder, "icon.png")):
            print("Icon vorhanden:", name)
            continue
        draw(top, bottom, glow, cross).save(os.path.join(folder, "icon.png"))
        contents = {
            "images": [{"filename": "icon.png", "idiom": "universal", "platform": "ios", "size": "1024x1024"}],
            "info": {"author": "xcode", "version": 1},
        }
        with open(os.path.join(folder, "Contents.json"), "w") as f:
            json.dump(contents, f)
        print("Icon gespeichert:", name)


if __name__ == "__main__":
    main()
