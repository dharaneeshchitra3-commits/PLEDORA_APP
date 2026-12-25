"""Generate PLEDORA cultural heritage illustrations (no external image downloads)."""
import math
from pathlib import Path
from PIL import Image, ImageDraw

OUT = Path(__file__).resolve().parents[1] / "Source-Code" / "assets" / "images"
OUT.mkdir(parents=True, exist_ok=True)

CREAM = (247, 239, 226)
TERRA = (192, 90, 59)
BROWN = (107, 74, 50)
MAROON = (90, 30, 43)
GOLD = (212, 162, 76)


def gradient(w, h, top, bottom):
    img = Image.new("RGB", (w, h))
    d = ImageDraw.Draw(img)
    for y in range(h):
        t = y / max(1, h - 1)
        c = tuple(int(top[i] * (1 - t) + bottom[i] * t) for i in range(3))
        d.line([(0, y), (w, y)], fill=c)
    return img


def mandala(d, cx, cy, r, color, petals=16):
    d.ellipse([cx - r, cy - r, cx + r, cy + r], outline=color, width=3)
    d.ellipse([cx - r * 0.78, cy - r * 0.78, cx + r * 0.78, cy + r * 0.78], outline=color, width=2)
    for i in range(petals):
        a = i * 2 * math.pi / petals
        x1, y1 = cx + math.cos(a) * r * 0.78, cy + math.sin(a) * r * 0.78
        x2, y2 = cx + math.cos(a) * r, cy + math.sin(a) * r
        d.line([(x1, y1), (x2, y2)], fill=color, width=2)
        p = cx + math.cos(a + math.pi / petals) * r * 0.55
        q = cy + math.sin(a + math.pi / petals) * r * 0.55
        d.ellipse([p - 4, q - 4, p + 4, q + 4], fill=color)


def arches(d, w, h, color):
    for i in range(5):
        x = i * (w // 4) - 40
        top = h - 210
        d.arc([x, top, x + 200, top + 240], 180, 360, fill=color, width=4)
        d.line([(x, top + 120), (x, h)], fill=color, width=3)
        d.line([(x + 200, top + 120), (x + 200, h)], fill=color, width=3)


def make_banner():
    img = gradient(1200, 520, MAROON, BROWN)
    d = ImageDraw.Draw(img)
    arches(d, 1200, 520, (150, 92, 66))
    mandala(d, 600, 210, 165, GOLD, 20)
    mandala(d, 600, 210, 95, TERRA, 12)
    for y in range(430, 520, 18):
        d.line([(0, y), (1200, y)], fill=(120, 70, 52), width=2)
    img.save(OUT / "heritage_banner.png")


def make_splash():
    img = gradient(800, 1200, MAROON, TERRA)
    d = ImageDraw.Draw(img)
    mandala(d, 400, 430, 260, (226, 180, 108), 24)
    mandala(d, 400, 430, 150, (170, 76, 52), 16)
    arches(d, 800, 1200, (132, 60, 52))
    img.save(OUT / "splash_art.png")


def make_motif():
    img = gradient(600, 600, CREAM, (239, 224, 201))
    d = ImageDraw.Draw(img)
    mandala(d, 300, 300, 220, TERRA, 16)
    mandala(d, 300, 300, 130, MAROON, 12)
    img.save(OUT / "pledge_motif.png")


if __name__ == "__main__":
    make_banner()
    make_splash()
    make_motif()
    print("generated", [p.name for p in sorted(OUT.glob("*.png"))])
