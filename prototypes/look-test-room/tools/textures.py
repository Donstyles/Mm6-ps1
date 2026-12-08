#!/usr/bin/env python3
# PROTOTYPE - NOT FOR PRODUCTION
# Turns photo-sourced CC0 maps (Poly Haven, ambientCG) into the look test's textures.
# Second pass, after the owner's word of 2026-12-08 ("textures are mushy rather than
# pixelated"): small photo tiles kept in full colour and meant to be read with linear
# filtering, cut-outs with soft coverage, a photographed sky. No palette cut, no hard edges.
# Sources are listed in ../textures/SOURCES.md and are not kept in the repository.
# Usage: python3 textures.py <sources directory> <output directory>
#   <sources directory>/ph/<asset>.jpg                    Poly Haven 1k diffuse maps
#   <sources directory>/acg/<Asset>_1K-JPG_Color.jpg      ambientCG colour maps
#   <sources directory>/acg/<Asset>_1K-JPG_Opacity.jpg    ambientCG opacity maps
#   <sources directory>/sky/<asset>.jpg                   Poly Haven tonemapped sky panorama
import os
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

Image.MAX_IMAGE_PIXELS = None
SRC = sys.argv[1]
OUT = sys.argv[2]
os.makedirs(OUT, exist_ok=True)
LUMA = np.array([0.299, 0.587, 0.114])
RNG = np.random.default_rng(11)
HAZE_FAR = np.array([0.847, 0.910, 0.878])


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


def shrink(a, px):
    """Area-average an image down to px by px."""
    im = Image.fromarray((np.clip(a, 0, 1) * 255).astype(np.uint8))
    return np.asarray(im.resize((px, px), Image.BOX), float) / 255.0


def even(a, cells=3, amount=0.8):
    """Take out the slow light-and-dark drift of a photo so its repeats show less."""
    px = a.shape[0]
    small = shrink(a, cells * 2)
    im = Image.fromarray((small * 255).astype(np.uint8)).resize((px, px), Image.BICUBIC)
    slow = np.asarray(im, float) / 255.0
    return np.clip(a - (slow - slow.mean((0, 1))) * amount, 0.0, 1.0)


def save(name, rgb, alpha=None):
    rgb = np.clip(rgb, 0, 1)
    path = os.path.join(OUT, name + ".png")
    if alpha is None:
        Image.fromarray((rgb * 255 + 0.5).astype(np.uint8), "RGB").save(path, optimize=True)
        return
    out = np.dstack([rgb, np.clip(alpha, 0, 1)])
    Image.fromarray((out * 255 + 0.5).astype(np.uint8), "RGBA").save(path, optimize=True)


def surface(name, src, px, mean, std, sat=1.0, tint=(0, 0, 0), flatten=0.8):
    """A tiling surface, px texels square. How many metres it covers is set in main.gd."""
    a = shrink(even(grade(src, mean, std, sat, tint), amount=flatten), px)
    save(name, a)
    return a


# --- cut-outs built from photographed leaves -------------------------------------------

def sprites(asset, min_area=40):
    """Split an atlas into its separate leaves (RGBA images), using the opacity map."""
    col = load_acg(asset)
    op = load_acg(asset, opacity=True)
    # Pull the edge in a little so no background colour rides along on a leaf's rim.
    hard = Image.fromarray(((op > 0.6) * 255).astype(np.uint8)).filter(ImageFilter.MinFilter(5))
    op = np.asarray(hard.filter(ImageFilter.GaussianBlur(1.0)), float) / 255.0
    small = np.asarray(hard.resize((128, 128), Image.BOX)) > 60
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


def recolour(sprite, target, gain=1.0, keep=0.3):
    """Bring a leaf to a wanted green while keeping its veins and blotches."""
    a = np.asarray(sprite, float) / 255.0
    rgb = a[..., :3]
    lum = rgb @ LUMA
    solid = a[..., 3] > 0.5
    mean_lum = lum[solid].mean() if solid.any() else 0.5
    shade = (lum / max(mean_lum, 1e-3))[..., None]
    mean_rgb = rgb[solid].mean(0) if solid.any() else np.array(target)
    own = rgb * (np.array(target) @ LUMA) / max(mean_rgb @ LUMA, 1e-3)
    out = np.clip((np.array(target) * shade * (1 - keep) + own * keep) * gain, 0, 1)
    return Image.fromarray((np.dstack([out, a[..., 3]]) * 255).astype(np.uint8), "RGBA")


def paste(canvas, sprite, anchor, angle_deg, length, base_anchor=False):
    """Paste a leaf, its long side scaled to `length` canvas pixels. With base_anchor the
    leaf's lower end sits on the anchor; otherwise its centre does."""
    w, h = sprite.size
    k = length / max(w, h)
    s = sprite.resize((max(1, int(w * k)), max(1, int(h * k))), Image.LANCZOS)
    s = s.rotate(angle_deg, resample=Image.BICUBIC, expand=True)
    cx, cy = anchor
    if base_anchor:
        r = np.radians(angle_deg)
        half = (h * k) / 2.0
        cx -= np.sin(r) * half
        cy -= np.cos(r) * half
    x0, y0 = int(round(cx - s.size[0] / 2)), int(round(cy - s.size[1] / 2))
    left, top = max(0, -x0), max(0, -y0)
    right, bottom = min(s.size[0], canvas.size[0] - x0), min(s.size[1], canvas.size[1] - y0)
    if right > left and bottom > top:
        canvas.alpha_composite(s.crop((left, top, right, bottom)), (x0 + left, y0 + top))


def bleed(rgb, al, rounds=40):
    """Carry leaf colour out into the empty texels, so linear filtering finds no dark rim."""
    known = al > 0.04
    out = rgb * known[..., None]
    for _ in range(rounds):
        if known.all():
            break
        acc = np.zeros_like(out)
        cnt = np.zeros(al.shape)
        for dy in (-1, 0, 1):
            for dx in (-1, 0, 1):
                acc += np.roll(np.roll(out, dy, 0), dx, 1)
                cnt += np.roll(np.roll(known, dy, 0), dx, 1)
        new = (~known) & (cnt > 0)
        out[new] = acc[new] / cnt[new][..., None]
        known = known | new
    if known.any() and not known.all():
        out[~known] = out[known].mean(0)
    return out


def cutout(name, canvas, px):
    """Premultiplied area-average down to px. Coverage stays soft; the shader cuts at one half
    of the filtered value, which rounds every leaf edge instead of stepping it."""
    a = np.asarray(canvas, float) / 255.0
    f = a.shape[0] // px
    rgb = a[..., :3] * a[..., 3:4]
    rgb = rgb.reshape(px, f, px, f, 3).mean((1, 3))
    al = a[..., 3].reshape(px, f, px, f).mean((1, 3))
    rgb = rgb / np.maximum(al[..., None], 1e-4)
    save(name, bleed(rgb, al), al)


def small(sprite_list, longest=56):
    """Leaves cut down once, so pasting hundreds of them stays quick."""
    out = []
    for sp in sprite_list:
        k = longest / max(sp.size)
        out.append(sp.resize((max(2, int(sp.size[0] * k)), max(2, int(sp.size[1] * k))), Image.LANCZOS) if k < 1 else sp)
    return out


def leaf_cluster(name, leaves, seed, count, size, target, px=256, f=2, twigs=7, open_at=0.3, reach_r=0.37):
    """A spray of many small leaves on a few twigs: a mass with light clumps, dark hollows
    and a broken edge, not a handful of leaves you can count."""
    rng = np.random.default_rng(seed)
    leaves = small(leaves)
    n = px * f
    canvas = Image.new("RGBA", (n, n), (0, 0, 0, 0))
    draw = ImageDraw.Draw(canvas)
    yy, xx = np.mgrid[0:n, 0:n]
    ang = np.arctan2(yy - n / 2, xx - n / 2)
    edge = n * (reach_r + 0.06 * np.sin(ang * 3 + rng.uniform(0, 6)) + 0.045 * np.sin(ang * 5 + rng.uniform(0, 6)))
    gaps = 0.6 * tile_noise(n, 5, rng) + 0.4 * tile_noise(n, 13, rng)
    clump = tile_noise(n, 6, rng)
    ends = []
    for _ in range(twigs):
        a0 = rng.uniform(0, 2 * np.pi)
        x, y = n / 2 + rng.uniform(-0.06, 0.06) * n, n / 2 + rng.uniform(-0.06, 0.06) * n
        width = 3.4
        for step in range(26):
            a0 += rng.uniform(-0.28, 0.28)
            nx, ny = x + np.cos(a0) * n * 0.016, y + np.sin(a0) * n * 0.016
            draw.line([(x, y), (nx, ny)], fill=(52, 46, 36, 255), width=max(1, int(width)))
            x, y = nx, ny
            width *= 0.94
            if step > 6:
                ends.append((x, y))
    placed = 0
    tries = 0
    while placed < count and tries < count * 40:
        tries += 1
        if ends and rng.random() < 0.55:
            ex, ey = ends[rng.integers(len(ends))]
            x, y = ex + rng.normal(0, n * 0.05), ey + rng.normal(0, n * 0.05)
        else:
            x, y = rng.uniform(0.06 * n, 0.94 * n, 2)
        if not (0.05 * n < x < 0.95 * n and 0.05 * n < y < 0.95 * n):
            continue
        reach = np.hypot(x - n / 2, y - n / 2) / edge[int(y), int(x)]
        if reach > 1.0 + rng.uniform(0.0, 0.16) or gaps[int(y), int(x)] < open_at:
            continue
        depth = placed / count                       # back leaves dark, front leaves light
        up = (n / 2 - y) / n                         # the top of the spray catches more light
        gain = (0.42 + 0.5 * depth + 0.28 * up) * (0.72 + 0.56 * clump[int(y), int(x)]) + rng.uniform(-0.13, 0.13)
        hue = np.array(target) + rng.uniform(-1, 1) * np.array([0.035, 0.02, 0.015])
        if depth > 0.5 and rng.random() < 0.16:      # a leaf turned to the sun
            gain *= 1.3
            hue = hue + np.array([0.05, 0.03, -0.02])
        leaf = recolour(leaves[rng.integers(len(leaves))], hue, max(gain, 0.22))
        paste(canvas, leaf, (x, y), rng.uniform(0, 360), rng.uniform(*size) * f / 2.0)
        placed += 1
    cutout(name, canvas, px)


def climbing(name, leaves, seed, target, hang=False, px=256, f=2, count=900, size=(17, 28)):
    """A clump of leaves thick along one edge, thinning upward and to both sides: ivy on a
    wall, or growth hanging from a wall top. Clumps overlap on the wall; they do not tile."""
    rng = np.random.default_rng(seed)
    n = px * f
    canvas = Image.new("RGBA", (n, n), (0, 0, 0, 0))
    draw = ImageDraw.Draw(canvas)
    leaves = small(leaves)
    column = tile_noise(64, 5, rng)[0]
    clump = tile_noise(n, 7, rng)
    for _ in range(9):
        x = rng.uniform(0.2, 0.8) * n
        top = rng.uniform(0.08, 0.55) * n
        y = float(n - 1)
        while y > top:
            nx = min(max(x + rng.uniform(-3.4, 3.4), 6), n - 7)
            draw.line([(x, y), (nx, y - 4)], fill=(86, 84, 52, 255), width=2)
            x, y = nx, y - 4
    placed = 0
    while placed < count:
        x = rng.uniform(0.05, 0.95) * n
        t = rng.uniform(0, 1) ** 0.5                 # 1 = at the rooted edge
        side = np.sin(np.pi * x / n) ** 0.7          # thin toward both sides
        reach = (0.2 + 0.85 * column[int(x * 64 / n) % 64]) * side
        if (1 - t) > reach:
            continue
        y = t * (n - 20)
        gain = (0.45 + 0.5 * placed / count) * (0.72 + 0.56 * clump[int(y), int(x)]) + rng.uniform(-0.12, 0.12)
        hue = np.array(target) + rng.uniform(-1, 1) * np.array([0.03, 0.02, 0.015])
        leaf = recolour(leaves[rng.integers(len(leaves))], hue, max(gain, 0.22))
        paste(canvas, leaf, (x, y), rng.uniform(-70, 70), rng.uniform(*size) * f / 2.0)
        placed += 1
    if hang:
        canvas = canvas.transpose(Image.FLIP_TOP_BOTTOM)
    cutout(name, canvas, px)


def fan(name, blades, seed, px, count, length, spread, target, f=2, gain=(0.7, 1.15), root_dark=0.55, thin=1.0):
    """Blades or fronds fanned out from the middle of the bottom edge. length is a share of
    the card's height."""
    rng = np.random.default_rng(seed)
    n = px * f
    canvas = Image.new("RGBA", (n, n), (0, 0, 0, 0))
    angles = np.linspace(-spread, spread, count) + rng.uniform(-7, 7, count)
    order = np.argsort(-np.abs(angles))               # outer blades first, upright ones on top
    for i in order:
        hue = np.array(target) + rng.uniform(-1, 1) * np.array([0.035, 0.02, 0.015])
        blade = recolour(blades[rng.integers(len(blades))], hue, rng.uniform(*gain))
        if thin < 1.0:
            blade = blade.resize((max(2, int(blade.size[0] * thin)), blade.size[1]), Image.LANCZOS)
        anchor = (n / 2 + rng.uniform(-0.16, 0.16) * n, n - 2)
        paste(canvas, blade, anchor, -angles[i], rng.uniform(*length) * n, base_anchor=True)
    # Blades darken toward the root, where they stand in each other's shade.
    a = np.asarray(canvas, float) / 255.0
    ramp = root_dark + (1 - root_dark) * np.clip((n - np.arange(n)[:, None]) / (n * 0.55), 0, 1)
    a[..., :3] *= ramp[..., None]
    cutout(name, Image.fromarray((a * 255).astype(np.uint8), "RGBA"), px)


def upright(sprite_list):
    """Rotate each sprite so its long side stands up."""
    return [s.rotate(90, expand=True) if s.size[0] > s.size[1] else s for s in sprite_list]


def pads(name, leaves, seed, target, px=128, f=2):
    rng = np.random.default_rng(seed)
    n = px * f
    canvas = Image.new("RGBA", (n, n), (0, 0, 0, 0))
    placed = []
    tries = 0
    while len(placed) < 11 and tries < 800:
        tries += 1
        r = rng.uniform(16, 36)
        x, y = rng.uniform(r + 4, n - r - 4, 2)
        if any(np.hypot(x - px_, y - py_) < r + pr + 5 for px_, py_, pr in placed):
            continue
        placed.append((x, y, r))
        leaf = recolour(leaves[rng.integers(len(leaves))], target, rng.uniform(0.8, 1.1))
        paste(canvas, leaf, (x, y), rng.uniform(0, 360), r * 2)
    cutout(name, canvas, px)


# --- light and water ---------------------------------------------------------------------

def flame(name, w=64, h=96):
    """A soft tongue of fire for an additive card: bright at the root, thinning as it rises."""
    rng = np.random.default_rng(7)
    yy, xx = np.mgrid[0:h, 0:w]
    t = 1.0 - yy / (h - 1.0)                                     # 0 at the root, 1 at the tip
    lean = 0.10 * np.sin(t * 5.2 + 0.6) * t + 0.05 * np.sin(t * 11.0) * t
    half = 0.36 * np.sin(np.pi * np.clip(t * 0.92 + 0.08, 0, 1)) ** 0.75 * (1.0 - 0.72 * t) + 0.02
    d = np.abs((xx - (w - 1) / 2.0) / w - lean) / half
    body = np.clip(1.0 - d, 0, 1) ** 1.35 * np.clip(1.0 - t ** 2.2, 0, 1) * np.clip(t * 9.0, 0, 1)
    flick = np.asarray(Image.fromarray((rng.random((12, 8)) * 255).astype(np.uint8)).resize((w, h), Image.BICUBIC), float) / 255.0
    body = np.clip(body * (0.8 + 0.4 * flick), 0, 1)
    hot = np.clip(body * 1.5 - 0.45, 0, 1)[..., None]
    rgb = (1 - hot) * np.array([0.93, 0.36, 0.08]) + hot * np.array([1.0, 0.86, 0.46])
    save(name, rgb, body)


def glow(name, px=64):
    yy, xx = np.mgrid[0:px, 0:px]
    r = np.hypot(xx - (px - 1) / 2.0, yy - (px - 1) / 2.0) / (px / 2.0)
    save(name, np.ones((px, px, 3)), np.clip(1.0 - r, 0, 1) ** 2.2)


def water(name, src, px=128):
    """Still green water: the slow mottling of a photographed rock face, laid over one teal."""
    lum = shrink(src, px) @ LUMA
    im = Image.fromarray((lum * 255).astype(np.uint8))
    soft = np.asarray(im.filter(ImageFilter.GaussianBlur(3.0)), float) / 255.0
    soft = (soft - soft.mean()) / (soft.std() + 1e-6)
    fine = (lum - np.asarray(im.filter(ImageFilter.GaussianBlur(1.2)), float) / 255.0) * 2.0
    base = np.array([0.26, 0.47, 0.42])
    rgb = base[None, None, :] + soft[..., None] * np.array([0.035, 0.05, 0.045]) + fine[..., None] * 0.25
    save(name, rgb)


def sky(name, asset, sun_u=0.108, w=2048, h=512):
    """The upper half of a photographed sky, turned so its sun stands where the bake's sun
    stands, pulled toward the region's haze so cloud and far hills share one air."""
    im = Image.open(os.path.join(SRC, "sky", asset + ".jpg")).convert("RGB")
    im = im.crop((0, 0, im.size[0], im.size[1] // 2)).resize((w, h), Image.LANCZOS)
    a = np.asarray(im, float) / 255.0
    lum = a @ LUMA
    blurred = np.asarray(Image.fromarray((lum * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(24)), float)
    sun_col = int(np.unravel_index(blurred.argmax(), blurred.shape)[1])
    a = np.roll(a, int(round(sun_u * w)) - sun_col, axis=1)
    lum = a @ LUMA
    a = lum[..., None] + (a - lum[..., None]) * 0.62              # quieter blue
    a = (a - 0.5) * 0.86 + 0.56                                   # lifted and flattened a little
    a = a + np.array([-0.012, 0.022, -0.004])                     # leaned toward the wood's green-grey
    v = np.arange(h)[:, None, None] / (h - 1.0)                   # 0 at the zenith, 1 at the horizon
    low = np.clip((v - 0.62) / 0.38, 0, 1) ** 1.5
    a = a * (1 - low) + HAZE_FAR[None, None, :] * low
    Image.fromarray((np.clip(a, 0, 1) * 255 + 0.5).astype(np.uint8), "RGB").save(os.path.join(OUT, name + ".jpg"), quality=88)


def main():
    # Stone. Brightness targets sit under the art bible's Lichen grey and Mortar ceilings.
    surface("rubble", load_ph("castle_wall_slates"), 256, 0.50, 0.105, 0.55, (0.0, 0.012, -0.03))
    surface("rubble_kept", load_ph("old_stone_wall"), 128, 0.66, 0.08, 0.45, (0.02, 0.0, -0.04))
    surface("dressed", load_ph("medieval_blocks_03"), 128, 0.52, 0.075, 0.4, (0.008, 0.006, -0.02))
    surface("paving", load_ph("grassy_cobblestone"), 256, 0.47, 0.09, 0.8, (-0.03, 0.025, -0.03))
    surface("rock", load_ph("mossy_rock"), 256, 0.42, 0.09, 0.7, (0.0, 0.01, -0.02))
    # Ground and growth.
    surface("moss", load_acg("Moss002"), 128, 0.255, 0.065, 0.5, (0.0, 0.012, -0.045), flatten=0.4)
    surface("grassground", load_ph("forrest_ground_01"), 256, 0.33, 0.06, 0.95, (-0.03, 0.03, -0.06))
    surface("earth", load_ph("forest_ground_04"), 256, 0.33, 0.06, 0.85, (0.03, 0.0, -0.04))
    surface("canopy", load_acg("Moss004"), 128, 0.25, 0.06, 0.55, (-0.005, 0.015, -0.05), flatten=0.3)
    # Wood and cloth.
    surface("bark", load_ph("bark_brown_02"), 128, 0.27, 0.115, 0.7, (0.012, 0.0, -0.02))
    surface("timber", load_ph("weathered_brown_planks"), 128, 0.36, 0.07, 0.9, (0.04, 0.0, -0.05))
    surface("cloth", load_ph("forest_ground_04"), 64, 0.40, 0.035, 0.5, (0.07, -0.01, -0.07))
    water("water", load_ph("rock_face"))
    flame("flame")
    glow("glow")
    sky("sky", "farm_field_puresky")
    # Cut-outs from photographed leaves.
    crown = sprites("LeafSet014") + sprites("LeafSet024") + sprites("LeafSet016")
    leaf_cluster("leafcard", crown, 21, 1900, (13, 22), (0.31, 0.43, 0.17))
    leaf_cluster("leafcard2", crown, 22, 1700, (14, 24), (0.28, 0.41, 0.17))
    leaf_cluster("leafmass", crown, 23, 2300, (14, 24), (0.27, 0.39, 0.17), open_at=0.14, reach_r=0.40, twigs=4)
    ivy = sprites("LeafSet017")
    climbing("ivy", ivy, 31, (0.25, 0.38, 0.17))
    climbing("ivy2", ivy, 33, (0.27, 0.40, 0.16), count=700)
    climbing("mosshang", ivy + sprites("LeafSet004"), 32, (0.28, 0.41, 0.16), hang=True, count=700)
    blades = upright(sprites("Foliage001", min_area=12))
    fan("grass", blades, 41, 128, 40, (0.4, 0.92), 44, (0.35, 0.45, 0.19), thin=0.5, root_dark=0.74)
    fronds = upright(sprites("LeafSet026"))
    fan("fern", fronds, 42, 128, 15, (0.36, 0.56), 62, (0.26, 0.42, 0.15), gain=(0.75, 1.1))
    pads("lily", sprites("LeafSet009"), 51, (0.36, 0.50, 0.20))
    print("textures written to", OUT)


if __name__ == "__main__":
    main()
