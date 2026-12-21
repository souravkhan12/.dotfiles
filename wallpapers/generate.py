#!/usr/bin/env python3
"""Rosé Pine 'ridges' wallpaper generator — dark (moon) and light/dawn (sun).

Usage: python3 generate.py [dark|light|dawn] [out.jpg] [width] [height] [seed]
Needs numpy + pillow.
"""
import sys
import numpy as np
from PIL import Image, ImageFilter

THEME = sys.argv[1] if len(sys.argv) > 1 else "dark"
OUT = sys.argv[2] if len(sys.argv) > 2 else {"dark": "rose-pine-dusk.jpg", "light": "soft-mist.jpg"}.get(THEME, f"{THEME}.jpg")
W = int(sys.argv[3]) if len(sys.argv) > 3 else 5120
H = int(sys.argv[4]) if len(sys.argv) > 4 else 2880
SEED = int(sys.argv[5]) if len(sys.argv) > 5 else 7
rng = np.random.default_rng(SEED)


def hx(c):
    c = c.lstrip("#")
    return np.array([int(c[i:i + 2], 16) for i in (0, 2, 4)], dtype=np.float64)


def lerp(a, b, t):
    return a + (b - a) * t


def smooth(t):
    t = np.clip(t, 0, 1)
    return t * t * (3 - 2 * t)


if THEME == "dark":  # Rosé Pine
    IRIS, ROSE, GOLD, PINE = hx("c4a7e7"), hx("ebbcba"), hx("f6c177"), hx("31748f")
    SKY = [(0.00, "12101b"), (0.30, "191724"), (0.52, "2a2440"), (0.66, "4a3a5e"),
           (0.74, "8a6a86"), (0.80, "c99aa6")]
    ORB_A, ORB_B, GLOW, GLOW_K = hx("f4d6cf"), GOLD, ROSE, 0.6
    STARS, STAR_COL = True, hx("e0def4")
    LAYERS = [(lerp(hx("524f67"), IRIS, 0.35), 0.55), (lerp(hx("403d52"), IRIS, 0.18), 0.40),
              (lerp(hx("26233a"), PINE, 0.25), 0.28), (lerp(hx("1f1d2e"), PINE, 0.12), 0.16),
              (hx("100e18"), 0.0)]
    FOG, RIM, DARKEN, VIGNETTE = lerp(IRIS, ROSE, 0.5), ROSE, 0.72, 0.35
elif THEME == "light":  # Soft light: misty slate morning, low glare
    IRIS, ROSE, GOLD, PINE = hx("6e62b8"), hx("4f7bb5"), hx("a8791f"), hx("2f7a72")
    SKY = [(0.00, "cdd3dc"), (0.30, "d6dbe2"), (0.52, "dfe2e7"), (0.66, "e3e2e3"),
           (0.74, "e5ded9"), (0.80, "e2d6cf")]
    ORB_A, ORB_B, GLOW, GLOW_K = hx("eeebe6"), hx("e6d9c8"), hx("e8e1da"), 0.45
    STARS, STAR_COL = False, None
    LAYERS = [(hx("c9cfd9"), 0.45), (hx("b3bccb"), 0.35), (hx("97a4b6"), 0.25),
              (hx("7b8aa0"), 0.15), (hx("5d6b80"), 0.0)]
    FOG, RIM, DARKEN, VIGNETTE = hx("e6e9ee"), hx("eeebe6"), 0.88, 0.18
else:  # "dawn": Rosé Pine Dawn
    IRIS, ROSE, GOLD, PINE = hx("907aa9"), hx("d7827e"), hx("ea9d34"), hx("286983")
    SKY = [(0.00, "e9dfe6"), (0.30, "f2e9e1"), (0.52, "faf4ed"), (0.66, "fbe7d6"),
           (0.74, "f8d6c0"), (0.80, "f3c6b0")]
    ORB_A, ORB_B, GLOW, GLOW_K = hx("fff4e0"), hx("f6c177"), hx("f6c9a0"), 0.55
    STARS, STAR_COL = False, None
    LAYERS = [(hx("e4d6e2"), 0.55), (hx("cdbfd6"), 0.42), (hx("a9bfca"), 0.30),
              (hx("7fa3b2"), 0.18), (hx("56768a"), 0.0)]
    FOG, RIM, DARKEN, VIGNETTE = hx("fffaf3"), hx("fff4e0"), 0.86, 0.12

ys = np.linspace(0, 1, H)[:, None]
xs = np.linspace(0, 1, W)[None, :]

# ---- sky ---------------------------------------------------------------------
stops = [(p, hx(c)) for p, c in SKY]
img = np.zeros((H, W, 3))
for (p0, c0), (p1, c1) in zip(stops, stops[1:]):
    m = ((ys >= p0) & (ys <= p1)).astype(float)
    t = smooth((ys - p0) / (p1 - p0))
    img += m[..., None] * lerp(c0, c1, t[..., None]) * np.ones((1, W, 1))
img[ys[:, 0] > stops[-1][0]] = stops[-1][1]

# ---- moon / sun + glow -------------------------------------------------------
mx, my, mr = 0.70 * W, 0.50 * H, 0.055 * W
yy, xx = np.mgrid[0:H, 0:W]
d = np.sqrt((xx - mx) ** 2 + (yy - my) ** 2)
glow = np.exp(-((d / (mr * 5.5)) ** 2)) * 0.55 + np.exp(-((d / (mr * 1.8)) ** 2)) * 0.35
img = lerp(img, GLOW, glow[..., None] * GLOW_K)
disk = smooth((mr - d) / 3.0)
orb = lerp(ORB_A, ORB_B, smooth((yy - (my - mr)) / (2 * mr))[..., None] * 0.35)
img = lerp(img, orb, disk[..., None])

# ---- stars (dark only) -------------------------------------------------------
if STARS:
    n = int(W * H / 9000)
    sx = rng.integers(0, W, n)
    sy = (rng.random(n) ** 1.6 * H * 0.62).astype(int)
    star = np.zeros((H, W))
    star[sy, sx] = rng.random(n) ** 3
    star = np.array(Image.fromarray((star * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(1.2)),
                    dtype=np.float64) / 255 * 6
    fade = smooth(1 - ys / 0.66) * (1 - smooth((d / (mr * 3.5)) ** 0.5 * 1.2 - 0.6))
    img = lerp(img, STAR_COL, np.clip(star * fade, 0, 1)[..., None])


# ---- mountain ridges ---------------------------------------------------------
def ridge(base_y, amp, rough, seed, octaves=7):
    r = np.random.default_rng(seed)
    x = np.linspace(0, 1, W)
    y = np.zeros(W)
    a, f = 1.0, 2.0
    for _ in range(octaves):
        pts = r.random(int(f) + 3)
        idx = np.clip((x * (len(pts) - 1)).astype(int), 0, len(pts) - 2)
        t = x * (len(pts) - 1) - idx
        t = (1 - np.cos(t * np.pi)) / 2
        y += a * (pts[idx] * (1 - t) + pts[idx + 1] * t)
        a *= rough
        f *= 2.1
    y = (y - y.min()) / (y.max() - y.min())
    return (base_y - y * amp) * H


GEOM = [(0.70, 0.16, 0.52), (0.76, 0.17, 0.55), (0.83, 0.18, 0.55), (0.90, 0.17, 0.57), (0.99, 0.15, 0.58)]
for i, ((by, amp, rough), (col, haze)) in enumerate(zip(GEOM, LAYERS)):
    top = ridge(by, amp, rough, SEED * 31 + i)
    depth = (yy - top[None, :]) / (H * 0.25)
    mask = smooth((yy - top[None, :]) / 2.0)
    shade = lerp(col, col * DARKEN, smooth(depth)[..., None])
    rim = np.exp(-np.maximum(yy - top[None, :], 0) / 10.0) * mask
    side = np.clip(1 - np.abs(xs - mx / W) * 1.6, 0, 1)
    shade = lerp(shade, RIM, (rim * side * 0.35 * (1 - i / len(LAYERS)))[..., None])
    img = lerp(img, shade, mask[..., None])
    if haze:
        fog = np.exp(-((yy - (by * H)) / (H * 0.05)) ** 2) * haze * 0.35
        img = lerp(img, FOG, fog[..., None])

# ---- vignette + grain --------------------------------------------------------
vig = 1 - VIGNETTE * smooth(np.sqrt(((xs - 0.5) / 0.75) ** 2 + ((ys - 0.5) / 0.85) ** 2))
img *= vig[..., None]
img += rng.normal(0, 2.2, (H, W, 1))
Image.fromarray(np.clip(img, 0, 255).astype(np.uint8)).save(OUT, quality=95, subsampling=0)
print("wrote", OUT, W, H)
