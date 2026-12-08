#!/usr/bin/env python3
# PROTOTYPE - NOT FOR PRODUCTION
# Turns photo-sourced CC0 colour maps (Poly Haven, ambientCG) into period tiles:
# 32 texels per metre, at most 16 colours per tile, hard cut-out edges.
# Sources are listed in ../textures/SOURCES.md and are not kept in the repository.
# Usage: python3 textures.py <sources directory> <output directory>
#   <sources directory>/ph/<asset>.jpg                    Poly Haven 1k diffuse maps
#   <sources directory>/acg/<Asset>_1K-JPG_Color.jpg      ambientCG colour maps
#   <sources directory>/acg/<Asset>_1K-JPG_Opacity.jpg    ambientCG opacity maps
import os
import sys

import numpy as np
from PIL import Image

SRC = sys.argv[1]
OUT = sys.argv[2]
os.makedirs(OUT, exist_ok=True)
TEXELS_PER_METRE = 32
LUMA = np.array([0.299, 0.587, 0.114])
RNG = np.random.default_rng(11)

BAYER8 = np.array([
    [0, 32, 8, 40, 2, 34, 10, 42], [48, 16, 56, 24, 50, 18, 58, 26],
    [12, 44, 4, 36, 14, 46, 6, 38], [60, 28, 52, 20, 62, 30, 54, 22],
    [3, 35, 11, 43, 1, 33, 9, 41], [51, 19, 59, 27, 49, 17, 57, 25],
    [15, 47, 7, 39, 13, 45, 5, 37], [63, 31, 55, 23, 61, 29, 53, 21]]) / 64.0


def bayer(h, w):
    return np.tile(BAYER8, (h // 8 + 1, w // 8 + 1))[:h, :w]


def tile_noise(size, cells, rng=RNG):
    """Smooth noise that wraps, 0 to 1."""
    g = rng.random((cells, cells))
    u = np.arange(size) * cells / size
    i0 = np.floor(u).astype(int) % cells
    i1 = (i0 + 1) % cells
    f = u - np.floor(u)
    f = f * f * (3 - 2 * f)
    fx, fy = f[None, :], f[:, None]
    return ((g[np.ix_(i0, i0)] * (1 - fx) + g[np.ix_(i0, i1)] * fx) * (1 - fy)
            + (g[np.ix_(i1, i0)] * (1 - fx) + g[np.ix_(i1, i1)] * fx) * fy)


def load_ph(name):
    return np.asarray(Image.open(os.path.join(SRC, "ph", name + ".jpg")).convert("RGB"), float) / 255.0


def load_acg(name, opacity=False):
    kind = "Opacity" if opacity else "Color"
    im = Image.open(os.path.join(SRC, "acg", "%s_1K-JPG_%s.jpg" % (name, kind)))
    return np.asarray(im.convert("L" if opacity else "RGB"), float) / 255.0


def grade(a, mean, std, sat=1.0, tint=(0.0, 0.0, 0.0)):
    """Set the tile's brightness and spread, scale its colour, lean it toward a hue."""
    lum = a @ LUMA
    new = (lum - lum.mean()) / (lum.std() + 1e-6) * std + mean
    chroma = (a - lum[..., None]) * sat
    return np.clip(new[..., None] + chroma + np.array(tint), 0.0, 1.0)


def box(a, px):
    """Area-average an image down to px by px."""
    im = Image.fromarray((np.clip(a, 0, 1) * 255).astype(np.uint8))
    return np.asarray(im.resize((px, px), Image.BOX), float) / 255.0


def crisp(a, amount=0.6):
    """Wrap-around unsharp mask, so texels stay distinct after the downsample."""
    blur = sum(np.roll(np.roll(a, dy, 0), dx, 1) for dy in (-1, 0, 1) for dx in (-1, 0, 1)) / 9.0
    return np.clip(a + (a - blur) * amount, 0.0, 1.0)


def quantise(a, colours=16, mask=None):
    """k-means to a fixed palette, nearest colour, no blending."""
    flat = a.reshape(-1, 3)
    pick = flat if mask is None else flat[mask.reshape(-1)]
    rng = np.random.default_rng(5)
    order = np.argsort(pick @ LUMA)
    centres = pick[order[np.linspace(0, len(order) - 1, colours).astype(int)]].copy()
    for _ in range(14):
        d = ((pick[:, None, :] - centres[None, :, :]) ** 2).sum(2)
        lab = d.argmin(1)
        for k in range(colours):
            sel = pick[lab == k]
            centres[k] = sel.mean(0) if len(sel) else pick[rng.integers(len(pick))]
    d = ((flat[:, None, :] - centres[None, :, :]) ** 2).sum(2)
    return centres[d.argmin(1)].reshape(a.shape)


def save(name, rgb, alpha=None):
    h, w = rgb.shape[:2]
    a = np.ones((h, w)) if alpha is None else alpha
    out = np.dstack([np.clip(rgb, 0, 1), a])
    Image.fromarray((out * 255 + 0.5).astype(np.uint8), "RGBA").save(os.path.join(OUT, name + ".png"))


def surface(name, src, metres, mean, std, sat=1.0, tint=(0, 0, 0), sharpen=0.6):
    """A tiling surface: metres is how much wall or ground one repeat covers."""
    px = int(round(metres * TEXELS_PER_METRE))
    a = crisp(box(grade(src, mean, std, sat, tint), px), sharpen)
    save(name, quantise(a))
    return a


# --- cut-outs built from photographed leaves -------------------------------------------

def sprites(asset, min_area=40):
    """Split an atlas into its separate leaves (RGBA images), using the opacity map."""
    col = load_acg(asset)
    op = load_acg(asset, opacity=True)
    small = np.asarray(Image.fromarray((op * 255).astype(np.uint8)).resize((128, 128), Image.BOX)) > 60
    seen = np.zeros_like(small)
    out = []
    for y0 in range(128):
        for x0 in range(128):
            if not small[y0, x0] or seen[y0, x0]:
                continue
            stack, cells = [(y0, x0)], []
            seen[y0, x0] = True
            while stack:
                y, x = stack.pop()
                cells.append((y, x))
                for dy in (-1, 0, 1):
                    for dx in (-1, 0, 1):
                        yy, xx = y + dy, x + dx
                        if 0 <= yy < 128 and 0 <= xx < 128 and small[yy, xx] and not seen[yy, xx]:
                            seen[yy, xx] = True
                            stack.append((yy, xx))
            if len(cells) < min_area:
                continue
            ys = [c[0] for c in cells]
            xs = [c[1] for c in cells]
            y1, y2, x1, x2 = min(ys) * 8, (max(ys) + 1) * 8, min(xs) * 8, (max(xs) + 1) * 8
            rgba = np.dstack([col[y1:y2, x1:x2], op[y1:y2, x1:x2]])
            out.append(Image.fromarray((rgba * 255).astype(np.uint8), "RGBA"))
    return out


def tinted(sprite, gain, sat=1.0, tint=(0, 0, 0)):
    a = np.asarray(sprite, float) / 255.0
    rgb = a[..., :3]
    lum = rgb @ LUMA
    rgb = np.clip((lum[..., None] + (rgb - lum[..., None]) * sat) * gain + np.array(tint), 0, 1)
    return Image.fromarray((np.dstack([rgb, a[..., 3]]) * 255).astype(np.uint8), "RGBA")


def paste(canvas, sprite, anchor, angle_deg, length, base_anchor=False):
    """Paste a leaf, its long side scaled to `length` canvas pixels. With base_anchor the
    leaf's lower end sits on the anchor; otherwise its centre does."""
    w, h = sprite.size
    k = length / max(w, h)
    s = sprite.resize((max(1, int(w * k)), max(1, int(h * k))), Image.BILINEAR)
    s = s.rotate(angle_deg, resample=Image.BICUBIC, expand=True)
    cx, cy = anchor
    if base_anchor:
        r = np.radians(angle_deg)
        half = (h * k) / 2.0
        cx -= np.sin(r) * half
        cy -= np.cos(r) * half
    layer = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    layer.paste(s, (int(round(cx - s.size[0] / 2)), int(round(cy - s.size[1] / 2))))
    canvas.alpha_composite(layer)


def cutout(name, canvas, px, colours=15, cover=0.5):
    """Premultiplied area-average down to px, then a hard alpha edge and a small palette."""
    a = np.asarray(canvas, float) / 255.0
    f = a.shape[0] // px
    rgb = a[..., :3] * a[..., 3:4]
    rgb = rgb.reshape(px, f, px, f, 3).mean((1, 3))
    al = a[..., 3].reshape(px, f, px, f).mean((1, 3))
    rgb = rgb / np.maximum(al[..., None], 1e-4)
    mask = al >= cover
    if mask.sum() > colours:
        rgb = quantise(rgb, colours, mask)
    save(name, rgb * mask[..., None], mask.astype(float))


def leaf_cluster(name, leaves, seed, count=70, size=(34, 58), px=64, f=4):
    rng = np.random.default_rng(seed)
    n = px * f
    canvas = Image.new("RGBA", (n, n), (0, 0, 0, 0))
    yy, xx = np.mgrid[0:n, 0:n]
    ang = np.arctan2(yy - n / 2, xx - n / 2)
    edge = n * (0.36 + 0.07 * np.sin(ang * 3 + rng.uniform(0, 6)) + 0.05 * np.sin(ang * 5 + rng.uniform(0, 6)))
    placed = 0
    while placed < count:
        x, y = rng.uniform(0.1 * n, 0.9 * n, 2)
        if np.hypot(x - n / 2, y - n / 2) > edge[int(y), int(x)]:
            continue
        depth = placed / count                       # back leaves dark, front leaves light
        up = (n / 2 - y) / n                         # top of the cluster catches more light
        gain = 0.42 + 0.5 * depth + 0.25 * up + rng.uniform(-0.06, 0.06)
        leaf = tinted(leaves[rng.integers(len(leaves))], gain, 0.95, (-0.02, 0.02, -0.03))
        paste(canvas, leaf, (x, y), rng.uniform(0, 360), rng.uniform(*size))
        placed += 1
    cutout(name, canvas, px)


def climbing(name, leaves, seed, hang=False, px=64, f=4, count=130):
    """A clump of leaves thick along one edge, thinning upward and to both sides: ivy on a
    wall, or growth hanging from a wall top. Clumps overlap on the wall; they do not tile."""
    rng = np.random.default_rng(seed)
    n = px * f
    canvas = Image.new("RGBA", (n, n), (0, 0, 0, 0))
    column = tile_noise(px, 5, rng)[0]
    stems = canvas.load()
    for _ in range(7):
        x = rng.uniform(0.25, 0.75) * n
        top = rng.uniform(0.1, 0.55) * n
        y = float(n - 1)
        while y > top:
            x = min(max(x + rng.uniform(-1.8, 1.8), 4), n - 5)
            for dx in range(-2, 2):
                stems[int(x + dx), int(y)] = (84, 78, 50, 255)
            y -= 1.0
    placed = 0
    while placed < count:
        x = rng.uniform(0.06, 0.94) * n
        t = rng.uniform(0, 1) ** 0.5                 # 1 = at the rooted edge
        side = np.sin(np.pi * x / n) ** 0.7          # thin toward both sides
        reach = (0.2 + 0.85 * column[int(x / f) % px]) * side
        if (1 - t) > reach:
            continue
        y = t * (n - 14)
        gain = 0.5 + 0.45 * placed / count + rng.uniform(-0.08, 0.08)
        leaf = tinted(leaves[rng.integers(len(leaves))], gain, 0.9, (-0.03, 0.01, -0.03))
        paste(canvas, leaf, (x, y), rng.uniform(-70, 70), rng.uniform(30, 46))
        placed += 1
    if hang:
        canvas = canvas.transpose(Image.FLIP_TOP_BOTTOM)
    cutout(name, canvas, px)


def fan(name, blades, seed, px, count, length, spread, f=4, gain=(0.6, 1.0), sat=1.0, tint=(0, 0, 0)):
    """Blades or fronds fanned out from the middle of the bottom edge."""
    rng = np.random.default_rng(seed)
    n = px * f
    canvas = Image.new("RGBA", (n, n), (0, 0, 0, 0))
    angles = np.linspace(-spread, spread, count) + rng.uniform(-6, 6, count)
    order = np.argsort(-np.abs(angles))               # outer blades first, upright ones on top
    for i in order:
        blade = tinted(blades[rng.integers(len(blades))], rng.uniform(*gain), sat, tint)
        anchor = (n / 2 + rng.uniform(-0.08, 0.08) * n, n - 2)
        paste(canvas, blade, anchor, -angles[i], rng.uniform(*length) * f, base_anchor=True)
    cutout(name, canvas, px, cover=0.35)


def upright(sprite_list):
    """Rotate each sprite so its long side stands up."""
    return [s.rotate(90, expand=True) if s.size[0] > s.size[1] else s for s in sprite_list]


def pads(name, leaves, seed, px=64, f=4):
    rng = np.random.default_rng(seed)
    n = px * f
    canvas = Image.new("RGBA", (n, n), (0, 0, 0, 0))
    placed = []
    tries = 0
    while len(placed) < 9 and tries < 500:
        tries += 1
        r = rng.uniform(16, 34)
        x, y = rng.uniform(r + 4, n - r - 4, 2)
        if any(np.hypot(x - px_, y - py_) < r + pr + 6 for px_, py_, pr in placed):
            continue
        placed.append((x, y, r))
        leaf = tinted(leaves[rng.integers(len(leaves))], rng.uniform(0.55, 0.8), 0.7, (-0.08, 0.0, -0.02))
        paste(canvas, leaf, (x, y), rng.uniform(0, 360), r * 2)
    cutout(name, canvas, px)


def moss_blob(name, moss, seed, px=64, colours=12):
    rng = np.random.default_rng(seed)
    yy, xx = np.mgrid[0:px, 0:px]
    rad = np.hypot(xx - px / 2 + 0.5, yy - px / 2 + 0.5)
    cover = 1.3 - rad / (px * 0.36) + (tile_noise(px, 6, rng) - 0.5) * 0.9
    mask = (cover > bayer(px, px) * 0.9 + 0.05) & (rad < px / 2 - 1)
    save(name, quantise(moss, colours) * mask[..., None], mask.astype(float))


def flame(name, w=16, h=24):
    ember = np.array([[0xE8, 0x70, 0x28], [0xC8, 0x58, 0x20], [0xA0, 0x40, 0x18]]) / 255.0
    rgb = np.zeros((h, w, 3))
    al = np.zeros((h, w))
    for y in range(h):
        t = y / (h - 1.0)
        half = 6.6 * np.sin(np.pi * t ** 1.6) ** 0.8 * (0.35 + 0.65 * t)
        lean = 1.5 * np.sin(t * 5.0) * (1 - t)
        for x in range(w):
            d = abs(x - (w / 2 - 0.5) - lean)
            if d <= half:
                al[y, x] = 1
                rgb[y, x] = ember[0 if d < half * 0.45 and t > 0.45 else (1 if d < half * 0.8 else 2)]
    save(name, rgb, al)


def water(name, px=64):
    """A calm flat band in a lighter step of the haze hue, with a few pale dashes."""
    rng = np.random.default_rng(3)
    rgb = np.tile(np.array([0x86, 0xB0, 0xA6]) / 255.0, (px, px, 1))
    n = tile_noise(px, 5, rng)
    rgb[n > 0.7] = np.array([0x8C, 0xB6, 0xAC]) / 255.0
    rgb[n < 0.2] = np.array([0x80, 0xAA, 0xA0]) / 255.0
    for _ in range(9):
        y, x, run = rng.integers(0, px), rng.integers(0, px), rng.integers(3, 8)
        for k in range(run):
            rgb[y, (x + k) % px] = np.array([0xA8, 0xCC, 0xC0]) / 255.0
    save(name, rgb)


def main():
    # Stone. Brightness targets sit under the art bible's Lichen grey and Mortar ceilings.
    rubble = surface("rubble", load_ph("castle_wall_slates"), 3.0, 0.50, 0.115, 0.55, (0.0, 0.012, -0.03))
    # The same wall with growth climbing it: moss fills the joints and thins with height,
    # so the two tiles join course for course.
    moss = grade(load_acg("Moss002"), 0.30, 0.075, 0.9, (-0.03, 0.02, -0.05))
    px = rubble.shape[0]
    lum = rubble @ LUMA
    height = (np.arange(px)[:, None] / (px - 1.0)) ** 1.5         # 0 at the top row, 1 at the ground
    joints = np.clip((lum.mean() + 0.02 - lum) / 0.16, 0, 1)
    cover = height * 1.25 + joints * 0.55 * (0.3 + height) + (tile_noise(px, 6) - 0.5) * 0.5 - 0.42
    mask = cover > bayer(px, px) * 0.55
    save("rubble_low", quantise(np.where(mask[..., None], box(moss, px), rubble)))
    surface("rubble_kept", load_ph("old_stone_wall"), 2.0, 0.66, 0.085, 0.45, (0.02, 0.0, -0.04))
    surface("dressed", load_ph("medieval_blocks_03"), 2.0, 0.63, 0.075, 0.5, (0.02, 0.005, -0.035))
    surface("paving", load_ph("grassy_cobblestone"), 2.0, 0.47, 0.10, 0.85, (-0.035, 0.03, -0.03))
    surface("rock", load_ph("mossy_rock"), 3.0, 0.44, 0.10, 0.8, (0.0, 0.01, -0.02))
    # Ground and growth.
    surface("mossground", load_ph("forrest_ground_01"), 2.0, 0.34, 0.07, 1.25, (-0.045, 0.035, -0.06))
    surface("earth", load_ph("forest_ground_04"), 3.0, 0.36, 0.07, 0.9, (0.03, 0.0, -0.04))
    surface("canopy", load_acg("Moss003"), 2.0, 0.27, 0.075, 0.9, (-0.03, 0.02, -0.05))
    surface("mosscap", load_acg("Moss002"), 2.0, 0.31, 0.075, 0.9, (-0.03, 0.02, -0.05))
    # Wood.
    surface("bark", load_ph("bark_brown_02"), 1.0, 0.31, 0.08, 0.8, (0.01, 0.0, -0.02))
    surface("timber", load_ph("weathered_brown_planks"), 2.0, 0.37, 0.075, 0.9, (0.04, 0.0, -0.05))
    water("water")
    flame("flame")
    # Cut-outs from photographed leaves.
    broad = sprites("LeafSet024") + sprites("LeafSet004")
    leaf_cluster("leafcard", broad, 21, count=95)
    leaf_cluster("leafcard2", broad, 22, count=80, size=(38, 62))
    ivy = sprites("LeafSet017")
    climbing("ivy", ivy, 31)
    climbing("ivy2", ivy, 33, count=100)
    climbing("mosshang", ivy + broad, 32, hang=True, count=100)
    blades = upright(sprites("Foliage001", min_area=12))
    fan("grass", blades, 41, 32, 13, (18, 30), 38, gain=(0.7, 1.1), sat=0.9, tint=(-0.02, 0.0, -0.04))
    fronds = upright(sprites("LeafSet026"))
    fan("fern", fronds, 42, 64, 15, (26, 44), 66, gain=(0.6, 0.95), sat=0.8, tint=(-0.03, 0.01, -0.04))
    pads("lily", sprites("LeafSet009"), 51)
    moss_blob("mossblob", box(moss, 64), 61)
    earth = grade(load_ph("forest_ground_04"), 0.36, 0.07, 0.9, (0.03, 0.0, -0.04))
    moss_blob("earthblob", crisp(box(earth, 64)), 62)
    print("textures written to", OUT)


if __name__ == "__main__":
    main()
