#!/usr/bin/env python3
"""Rosé Pine 'dusk ridges' wallpaper generator.

Usage: python3 generate.py [out.jpg] [width] [height] [seed]
Needs numpy + pillow.
"""
import sys
import numpy as np
from PIL import Image, ImageFilter

OUT = sys.argv[1] if len(sys.argv) > 1 else "rose-pine-dusk.jpg"
W = int(sys.argv[2]) if len(sys.argv) > 2 else 5120
H = int(sys.argv[3]) if len(sys.argv) > 3 else 2880
SEED = int(sys.argv[4]) if len(sys.argv) > 4 else 7
rng = np.random.default_rng(SEED)


def hx(c):
    c = c.lstrip("#")
    return np.array([int(c[i:i + 2], 16) for i in (0, 2, 4)], dtype=np.float64)


# Rosé Pine palette
BASE, SURFACE, OVERLAY = hx("191724"), hx("1f1d2e"), hx("26233a")
MUTED, SUBTLE, TEXT = hx("6e6a86"), hx("908caa"), hx("e0def4")
LOVE, GOLD, ROSE = hx("eb6f92"), hx("f6c177"), hx("ebbcba")
PINE, FOAM, IRIS = hx("31748f"), hx("9ccfd8"), hx("c4a7e7")
HL_MED, HL_HIGH = hx("403d52"), hx("524f67")


def lerp(a, b, t):
    return a + (b - a) * t


def smooth(t):
    t = np.clip(t, 0, 1)
    return t * t * (3 - 2 * t)


ys = np.linspace(0, 1, H)[:, None]
xs = np.linspace(0, 1, W)[None, :]

# ---- sky: vertical multi-stop gradient --------------------------------------
stops = [
    (0.00, hx("12101b")),
    (0.30, BASE),
    (0.52, hx("2a2440")),
    (0.66, hx("4a3a5e")),
    (0.74, hx("8a6a86")),
    (0.80, hx("c99aa6")),
]
img = np.zeros((H, W, 3))
for (p0, c0), (p1, c1) in zip(stops, stops[1:]):
    m = ((ys >= p0) & (ys <= p1)).astype(float)
    t = smooth((ys - p0) / (p1 - p0))
    img += m[..., None] * lerp(c0, c1, t[..., None]) * np.ones((1, W, 1))
img[ys[:, 0] > stops[-1][0]] = stops[-1][1]

# ---- moon + glow ------------------------------------------------------------
mx, my, mr = 0.70 * W, 0.50 * H, 0.055 * W
yy, xx = np.mgrid[0:H, 0:W]
d = np.sqrt((xx - mx) ** 2 + (yy - my) ** 2)
glow = np.exp(-((d / (mr * 5.5)) ** 2)) * 0.55 + np.exp(-((d / (mr * 1.8)) ** 2)) * 0.35
img = lerp(img, ROSE, glow[..., None] * 0.6)
disk = smooth((mr - d) / 3.0)
moon_col = lerp(hx("f4d6cf"), GOLD, smooth((yy - (my - mr)) / (2 * mr))[..., None] * 0.35)
img = lerp(img, moon_col, disk[..., None])

# ---- stars ------------------------------------------------------------------
n = int(W * H / 9000)
sx = rng.integers(0, W, n)
sy = (rng.random(n) ** 1.6 * H * 0.62).astype(int)
sb = rng.random(n) ** 3
star = np.zeros((H, W))
star[sy, sx] = sb
star = np.array(Image.fromarray((star * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(1.2)),
                dtype=np.float64) / 255 * 6
fade = smooth(1 - ys / 0.66) * (1 - smooth((d / (mr * 3.5)) ** 0.5 * 1.2 - 0.6))
img = lerp(img, TEXT, np.clip(star * fade, 0, 1)[..., None])


# ---- mountain ridges --------------------------------------------------------
def ridge(base_y, amp, rough, seed, octaves=7):
    r = np.random.default_rng(seed)
    x = np.linspace(0, 1, W)
    y = np.zeros(W)
    a, f = 1.0, 2.0
    for _ in range(octaves):
        pts = r.random(int(f) + 3)
        px = np.linspace(0, 1, len(pts))
        idx = np.clip((x * (len(pts) - 1)).astype(int), 0, len(pts) - 2)
        t = x * (len(pts) - 1) - idx
        t = (1 - np.cos(t * np.pi)) / 2
        y += a * (pts[idx] * (1 - t) + pts[idx + 1] * t)
        a *= rough
        f *= 2.1
    y = (y - y.min()) / (y.max() - y.min())
    return (base_y - y * amp) * H


layers = [
    # base_y, amp,  rough, color,                         haze
    (0.70, 0.16, 0.52, lerp(HL_HIGH, IRIS, 0.35), 0.55),
    (0.76, 0.17, 0.55, lerp(HL_MED, IRIS, 0.18), 0.40),
    (0.83, 0.18, 0.55, lerp(OVERLAY, PINE, 0.25), 0.28),
    (0.90, 0.17, 0.57, lerp(SURFACE, PINE, 0.12), 0.16),
    (0.99, 0.15, 0.58, hx("100e18"), 0.0),
]
for i, (by, amp, rough, col, haze) in enumerate(layers):
    top = ridge(by, amp, rough, SEED * 31 + i)
    depth = (yy - top[None, :]) / (H * 0.25)
    mask = smooth((yy - top[None, :]) / 2.0)
    shade = lerp(col, col * 0.72, smooth(depth)[..., None])
    # rim light from the moon on each ridge crest
    rim = np.exp(-np.maximum(yy - top[None, :], 0) / 10.0) * mask
    side = np.clip(1 - np.abs(xs - mx / W) * 1.6, 0, 1)
    shade = lerp(shade, ROSE, (rim * side * 0.35 * (1 - i / len(layers)))[..., None])
    img = lerp(img, shade, mask[..., None])
    # mist at the foot of each layer
    if haze:
        fog = np.exp(-((yy - (by * H)) / (H * 0.05)) ** 2) * haze * 0.35
        img = lerp(img, lerp(IRIS, ROSE, 0.5), fog[..., None])

# ---- vignette + grain -------------------------------------------------------
vig = 1 - 0.35 * smooth(np.sqrt(((xs - 0.5) / 0.75) ** 2 + ((ys - 0.5) / 0.85) ** 2))
img *= vig[..., None]
img += rng.normal(0, 2.2, (H, W, 1))
Image.fromarray(np.clip(img, 0, 255).astype(np.uint8)).save(OUT, quality=95, subsampling=0)
print("wrote", OUT, W, H)
