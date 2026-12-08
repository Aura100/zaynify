"""Original procedural artwork for Zaynify (no third-party imagery)."""
import math, os, random
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

OUT = "/home/simon/Desktop/tidal/assets/images"

def grid(w, h):
    y, x = np.mgrid[0:h, 0:w]
    return x / w, y / h

def glow(w, h, cx, cy, r, color, power=2.0):
    x, y = grid(w, h)
    d = np.sqrt(((x - cx) * w) ** 2 + ((y - cy) * h) ** 2) / (r * min(w, h))
    a = np.clip(1 - d, 0, 1) ** power
    return a[..., None] * np.array(color, dtype=float)

def base(w, h, c1, c2, seed):
    x, y = grid(w, h)
    t = (0.6 * y + 0.4 * x)[..., None]
    img = np.array(c1, float) * (1 - t) + np.array(c2, float) * t
    return img * 0.35

def finish(arr, w, h, seed):
    rng = np.random.default_rng(seed)
    x, y = grid(w, h)
    vig = 1 - 0.55 * (((x - .5) ** 2 + (y - .5) ** 2) * 2)
    arr = arr * np.clip(vig, 0.25, 1)[..., None]
    arr += rng.normal(0, 3.2, arr.shape)
    return Image.fromarray(np.clip(arr, 0, 255).astype("uint8"), "RGB")

def draw_layer(w, h, fn, blur=0):
    im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    fn(ImageDraw.Draw(im, "RGBA"))
    if blur:
        im = im.filter(ImageFilter.GaussianBlur(blur))
    return im

def comp(arr, layer):
    base_im = Image.fromarray(np.clip(arr, 0, 255).astype("uint8"), "RGB").convert("RGBA")
    base_im.alpha_composite(layer)
    return np.array(base_im.convert("RGB"), dtype=float)

CY = (0, 255, 255); GD = (255, 212, 59); TL = (44, 229, 216)
MG = (224, 86, 253); OR = (255, 122, 69); VI = (155, 135, 245); RD = (220, 48, 85)

def prism(w, h, c1, c2, seed):
    arr = base(w, h, (5, 8, 14), (3, 3, 6), seed)
    arr += glow(w, h, .5, .5, .9, c1, 2.4) * .55
    cx, cy = w / 2, h / 2
    def f(d):
        for i in range(14, 0, -1):
            r = min(w, h) * (0.035 * i)
            col = c1 if i % 2 else c2
            d.polygon([(cx, cy - r), (cx + r * .86, cy + r * .5), (cx - r * .86, cy + r * .5)],
                      outline=col + (int(40 + 12 * (14 - i)),), width=max(2, w // 300))
        for k in range(7):
            ang = math.radians(-90 + k * 51 + seed * 7)
            d.line([(cx, cy), (cx + math.cos(ang) * w, cy + math.sin(ang) * w)], fill=c2 + (46,), width=max(2, w // 260))
    return finish(comp(arr, draw_layer(w, h, f, 0.6)), w, h, seed)

def waves(w, h, c1, c2, seed):
    arr = base(w, h, (14, 9, 4), (4, 3, 3), seed)
    arr += glow(w, h, .3, .25, 1.0, c1, 2.2) * .45
    def f(d):
        for k in range(34):
            pts = []
            by = h * (0.1 + 0.027 * k)
            for xx in range(0, w + 8, 8):
                yy = by + math.sin(xx * 0.011 + k * 0.4 + seed) * h * 0.04 + math.cos(xx * 0.005 - k * 0.2) * h * 0.025
                pts.append((xx, yy))
            d.line(pts, fill=(c1 if k % 4 else c2) + (int(60 + 3.5 * k),), width=max(2, w // 250))
    return finish(comp(arr, draw_layer(w, h, f, 0.5)), w, h, seed)

def aurora(w, h, c1, c2, seed):
    arr = base(w, h, (2, 8, 12), (3, 4, 8), seed)
    arr += glow(w, h, .55, .3, .8, c1, 2.0) * .5 + glow(w, h, .25, .35, .7, c2, 2.2) * .35
    def f(d):
        for xx in range(0, w, 3):
            top = h * (0.12 + 0.1 * math.sin(xx * 0.007 + seed))
            bot = top + h * (0.34 + 0.12 * math.cos(xx * 0.012))
            d.line([(xx, top), (xx, bot)], fill=c1 + (40,), width=4)
        pts = [(0, h)]
        for xx in range(0, w + 30, 30):
            pts.append((xx, h * (0.66 - 0.17 * abs(math.sin(xx * 0.0052 + .7 + seed)))))
        pts.append((w, h))
        d.polygon(pts, fill=(4, 6, 10, 255))
    return finish(comp(arr, draw_layer(w, h, f, 2)), w, h, seed)

def reels(w, h, c1, c2, seed):
    arr = base(w, h, (14, 10, 4), (3, 3, 4), seed)
    arr += glow(w, h, .5, .5, .8, c1, 2.2) * .4
    def f(d):
        for rx in (w * .31, w * .69):
            ry = h * .46; rr = min(w, h) * .22
            d.ellipse((rx - rr, ry - rr, rx + rr, ry + rr), outline=c1 + (230,), width=max(3, w // 160))
            for a in range(0, 360, 60):
                ar = math.radians(a)
                d.line([(rx, ry), (rx + math.cos(ar) * rr, ry + math.sin(ar) * rr)], fill=c1 + (150,), width=max(2, w // 220))
            d.ellipse((rx - rr / 4, ry - rr / 4, rx + rr / 4, ry + rr / 4), fill=c2 + (230,))
        d.line([(w * .31, h * .68), (w * .5, h * .78), (w * .69, h * .68)], fill=(60, 40, 20, 255), width=max(4, w // 120))
    return finish(comp(arr, draw_layer(w, h, f, 0.5)), w, h, seed)

def stage(w, h, c1, c2, seed):
    arr = base(w, h, (4, 5, 10), (2, 2, 4), seed)
    arr += glow(w, h, .5, .0, 1.1, c1, 2.0) * .6
    rng = random.Random(seed)
    def f(d):
        cx = w / 2
        for b in range(-5, 6):
            xt = cx + b * w * .06
            xb = cx + b * w * .2
            d.polygon([(xt - 6, 0), (xt + 6, 0), (xb + w * .05, h * .8), (xb - w * .05, h * .8)],
                      fill=(c1 if b % 2 == 0 else c2) + (34,))
        d.rectangle((0, h * .8, w, h), fill=(3, 3, 5, 255))
        for _ in range(int(w / 6)):
            hx = rng.uniform(0, w); hy = h * rng.uniform(.82, 1.0); r = h * rng.uniform(.03, .07)
            d.ellipse((hx - r, hy - r, hx + r, hy + r), fill=(0, 0, 0, 255))
        for _ in range(60):
            sx = rng.uniform(0, w); sy = rng.uniform(0, h * .5)
            d.ellipse((sx - 2, sy - 2, sx + 2, sy + 2), fill=c2 + (120,))
    return finish(comp(arr, draw_layer(w, h, f, 1.2)), w, h, seed)

def tunnel(w, h, c1, c2, seed):
    arr = base(w, h, (8, 3, 12), (2, 2, 6), seed)
    arr += glow(w, h, .5, .5, .6, c2, 2.0) * .6
    def f(d):
        cx, cy = w / 2, h * .52
        for i in range(1, 26):
            s = i / 25
            rw, rh = w * .62 * (1 - s) + 10, h * .5 * (1 - s) + 6
            d.rectangle((cx - rw, cy - rh, cx + rw, cy + rh), outline=(c1 if i % 2 else c2) + (int(40 + 150 * s),), width=max(2, int(w / 300)))
        d.polygon([(w * .36, h * .86), (w * .64, h * .86), (w * .58, h * .7), (w * .42, h * .7)], fill=(5, 5, 8, 255))
        d.rectangle((w * .4, h * .82, w * .44, h * .84), fill=(255, 77, 106, 255))
        d.rectangle((w * .56, h * .82, w * .6, h * .84), fill=(255, 77, 106, 255))
    return finish(comp(arr, draw_layer(w, h, f, .8)), w, h, seed)

def orchestra(w, h, c1, c2, seed):
    arr = base(w, h, (3, 6, 8), (2, 2, 4), seed)
    arr += glow(w, h, .5, .5, .85, c1, 2.2) * .4
    rng = random.Random(seed)
    def f(d):
        cx, cy = w / 2, h / 2
        for ring, n in [(0.12, 6), (0.22, 12), (0.33, 18), (0.44, 26)]:
            R = min(w, h) * ring * 1.15
            d.ellipse((cx - R * 1.7, cy - R, cx + R * 1.7, cy + R), outline=c2 + (70,), width=2)
            for k in range(n):
                a = 2 * math.pi * k / n
                px = cx + math.cos(a) * R * 1.7; py = cy + math.sin(a) * R
                r = h * .016
                d.ellipse((px - r, py - r, px + r, py + r), fill=c1 + (220,))
        d.ellipse((cx - 10, cy - 10, cx + 10, cy + 10), fill=c2 + (255,))
    return finish(comp(arr, draw_layer(w, h, f, .7)), w, h, seed)

JOBS = [
    ("albums/midnight_flac.png", 1024, 1024, prism, CY, VI, 1),
    ("albums/velvet_gold.png", 1024, 1024, waves, GD, OR, 2),
    ("albums/nordic_echoes.png", 1024, 1024, aurora, TL, VI, 3),
    ("albums/analog_tape.png", 1024, 1024, reels, OR, GD, 4),
    ("albums/symphony_noir.png", 1024, 1024, waves, (212, 175, 55), (160, 120, 40), 5),
    ("artists/metro_cipher.png", 1280, 720, stage, CY, (200, 210, 220), 6),
    ("videos/video_cyber_live.png", 1280, 720, stage, CY, VI, 7),
    ("videos/video_studio_session.png", 1280, 720, reels, GD, OR, 8),
    ("videos/video_neon_drive.png", 1280, 720, tunnel, CY, MG, 9),
    ("videos/video_orchestra_360.png", 1280, 720, orchestra, TL, GD, 10),
]
for rel, w, h, fn, c1, c2, seed in JOBS:
    im = fn(w, h, c1, c2, seed)
    im.save(os.path.join(OUT, rel), optimize=True)
    print("wrote", rel)
