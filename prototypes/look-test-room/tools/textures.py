#!/usr/bin/env python3
# PROTOTYPE - NOT FOR PRODUCTION
# Turns photo-sourced CC0 maps (Poly Haven, ambientCG) into the look test's textures.
# Second pass, after the owner's word of 2026-12-08 ("textures are mushy rather than
# pixelated"): small photo tiles kept in full colour and meant to be read with linear
# filtering, cut-outs with soft coverage, a photographed sky. No palette cut, no hard edges.
# Fifth pass, after the owner's words of 2026-12-12 ("a vague comic like feel"; "the flat
# bottom ivy decal doesnt work when its not touching the ground"): surfaces keep the grit of
# the photograph and lose colour and light; leaves are large enough to be seen as leaves and
# come in more than one colour; ivy grows along stems, with clumps that are ragged all round.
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
HAZE_FAR = np.array([0.830, 0.845, 0.790])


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


def shrink(a, px, how=Image.BOX):
    """Scale an image down to px by px: area-averaged, or with `how` to keep more edge."""
    im = Image.fromarray((np.clip(a, 0, 1) * 255).astype(np.uint8))
    return np.asarray(im.resize((px, px), how), float) / 255.0


def detail(a, radius=1.1, amount=0.8):
    """Put back the fine contrast that scaling down averages away: the grit of a photograph.
    The blur wraps, so a tile still meets itself without a seam."""
    pad = int(radius * 4) + 1
    wide = np.pad(np.clip(a, 0, 1), ((pad, pad), (pad, pad), (0, 0)), mode="wrap")
    im = Image.fromarray((wide * 255).astype(np.uint8))
    soft = np.asarray(im.filter(ImageFilter.GaussianBlur(radius)), float)[pad:-pad, pad:-pad] / 255.0
    return np.clip(a + (a - soft) * amount, 0.0, 1.0)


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


def surface(name, src, px, mean, std, sat=1.0, tint=(0, 0, 0), flatten=0.6, grit=0.8, grain=None, grain_gain=0.0, lift=0.0):
    """A tiling surface, px texels square. How many metres it covers is set in main.gd.
    Graded last, so `mean` and `std` are what the finished tile has. `grain` is a second
    photograph whose fine light and dark is laid over a source that has none of its own.
    `lift` raises the darkest texels by that share: joints that go to black round every stone
    draw the stones in outline."""
    a = detail(shrink(even(src, amount=flatten), px, Image.LANCZOS), amount=grit)
    if grain is not None:
        g = shrink(grain, px, Image.LANCZOS) @ LUMA
        pad = 8
        wide = np.pad(g, pad, mode="wrap")
        slow = np.asarray(Image.fromarray((wide * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(2.0)), float)[pad:-pad, pad:-pad] / 255.0
        a = np.clip(a + ((g - slow) * grain_gain)[..., None], 0.0, 1.0)
    a = grade(a, mean, std, sat, tint)
    if lift > 0.0:
        under = np.minimum(a @ LUMA - (mean - 1.2 * std), 0.0)
        a = np.clip(a - (under * lift)[..., None], 0.0, 1.0)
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


def pick(rng, colours):
    """One colour for one leaf. `colours` is a single rgb, or a list of (weight, rgb) to draw
    from, so a spray holds fresh, tired, yellowed and dead leaves and not one green."""
    if not isinstance(colours[0], (tuple, list)):
        rgb = np.array(colours, float)
    else:
        w = np.array([c[0] for c in colours], float)
        rgb = np.array(colours[rng.choice(len(colours), p=w / w.sum())][1], float)
    return rgb + rng.uniform(-1, 1) * np.array([0.03, 0.02, 0.012])


def recolour(sprite, target, gain=1.0, keep=0.7):
    """Bring a leaf to a wanted colour. Its light and dark stay as photographed, and so does
    `keep` of where its colour strays from its own average: veins, blotches, a browned edge."""
    a = np.asarray(sprite, float) / 255.0
    rgb = a[..., :3]
    lum = rgb @ LUMA
    solid = a[..., 3] > 0.5
    mean_lum = lum[solid].mean() if solid.any() else 0.5
    shade = (lum / max(mean_lum, 1e-3))[..., None]
    mean_rgb = rgb[solid].mean(0) if solid.any() else np.array(target)
    stray = (rgb - mean_rgb * shade) * (np.array(target) @ LUMA) / max(mean_lum, 1e-3)
    out = np.clip((np.array(target) * shade + stray * keep) * gain, 0, 1)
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


def lit_leaf(sprite, side, strength=0.22):
    """A photographed leaf lies flat under even light. On a twig one half of the blade is
    brighter than the other across the midrib and the base sits in more shade than the tip.
    The sprite stands tip up; `side` is -1 or 1."""
    a = np.asarray(sprite, float) / 255.0
    h, w = a.shape[:2]
    x = (np.arange(w) - (w - 1) / 2.0) / (w / 2.0)
    y = np.arange(h)[:, None] / max(h - 1.0, 1.0)
    across = 1.0 + strength * side * np.tanh(x * 3.0)[None, :]
    rib = 1.0 - 0.25 * np.exp(-(x * 9.0) ** 2)[None, :]
    along = 1.08 - 0.22 * y
    a[..., :3] = np.clip(a[..., :3] * (across * rib * along)[..., None], 0, 1)
    return Image.fromarray((a * 255).astype(np.uint8), "RGBA")


def heading_deg(heading):
    """The turn `paste` needs so a tip-up sprite points along `heading` (radians, y down)."""
    return float(np.degrees(np.arctan2(-np.cos(heading), -np.sin(heading))))


def small(sprite_list, longest=72):
    """Leaves cut down once, so pasting hundreds of them stays quick."""
    out = []
    for sp in sprite_list:
        k = longest / max(sp.size)
        out.append(sp.resize((max(2, int(sp.size[0] * k)), max(2, int(sp.size[1] * k))), Image.LANCZOS) if k < 1 else sp)
    return out


def leaf_cluster(name, leaves, seed, colours, px=256, f=2, size=(26, 44), boughs=6, fill=130, fill_r=0.25, reach=0.44):
    """A spray as a tree carries it: boughs that fork into twigs, each twig set with leaves to
    left and right, their tips pointing out and forward, over a dark inside of leaves in
    shade. The leaves are large enough to be seen as leaves, each has a light and a dark half,
    and the outline is leaf tips and gaps, not a rounded edge. `size` is a leaf's length on a
    512 canvas; no leaf reaches the border."""
    rng = np.random.default_rng(seed)
    leaves = small(upright(leaves))
    n = px * f
    k = f / 2.0
    m = int(size[1] * k * 0.62) + 5
    canvas = Image.new("RGBA", (n, n), (0, 0, 0, 0))
    draw = ImageDraw.Draw(canvas)
    clump = tile_noise(n, 6, rng)
    todo = []                                        # gain, x, y, turn in degrees, length, at its base?

    def inside(x, y):
        return m < x < n - m and m < y < n - m

    # The dark inside: leaves in shade behind the twigs.
    for _ in range(fill):
        r = n * fill_r * np.sqrt(rng.random()) * rng.uniform(0.7, 1.15)
        a0 = rng.uniform(0, 2 * np.pi)
        x, y = n / 2 + np.cos(a0) * r, n / 2 + np.sin(a0) * r
        if inside(x, y):
            todo.append((rng.uniform(0.16, 0.36), x, y, rng.uniform(0, 360), rng.uniform(*size) * k, False))

    def twig(x, y, heading, length, width, forks):
        steps = max(3, int(length / (5 * k)))
        gap = rng.uniform(0.0, 1.0)                  # how far along to the next leaf, in leaf spacings
        side = 1.0 if rng.random() < 0.5 else -1.0
        for i in range(steps):
            t = i / steps
            heading += rng.normal(0, 0.08)
            nx, ny = x + np.cos(heading) * 5 * k, y + np.sin(heading) * 5 * k
            if not inside(nx, ny):
                break
            draw.line([(x, y), (nx, ny)], fill=(44, 38, 30, 255), width=max(1, int(round(width * (1 - 0.7 * t)))))
            x, y = nx, ny
            long = rng.uniform(*size) * k * (1.0 - 0.25 * t)
            gap += 5 * k / (long * 0.36)
            if gap >= 1.0 and i > 1:
                gap -= 1.0
                side = -side
                out = np.hypot(x - n / 2, y - n / 2) / (n * reach)
                up = (n / 2 - y) / n
                gain = (0.5 + 0.42 * out + 0.26 * up) * (0.72 + 0.56 * clump[int(y), int(x)]) + rng.uniform(-0.16, 0.16)
                todo.append((gain, x, y, heading_deg(heading + side * rng.uniform(0.45, 1.05)), long, True))
            if forks > 0 and i > 2 and rng.random() < 0.16:
                turn = (1.0 if rng.random() < 0.5 else -1.0) * rng.uniform(0.5, 0.95)
                twig(x, y, heading + turn, length * (1 - t) * rng.uniform(0.45, 0.8), width * 0.6, forks - 1)
        # The leaf at the twig's end points the way the twig went.
        if inside(x, y):
            todo.append((rng.uniform(0.7, 1.05), x, y, heading_deg(heading + rng.normal(0, 0.2)), rng.uniform(*size) * k * 0.85, True))

    for b in range(boughs):
        a0 = 2 * np.pi * b / boughs + rng.uniform(-0.4, 0.4)
        twig(n / 2 + rng.uniform(-0.05, 0.05) * n, n / 2 + rng.uniform(-0.05, 0.05) * n, a0, n * rng.uniform(0.27, reach), 3.6 * k, 2)
    # Dark leaves first, light ones over them, with enough disorder that it is not a rule.
    todo.sort(key=lambda item: item[0] + rng.uniform(-0.12, 0.12))
    for gain, x, y, turn, long, at_base in todo:
        hue = pick(rng, colours)
        if gain > 0.85 and rng.random() < 0.3:       # a leaf turned to the sun
            gain *= 1.2
            hue = hue + np.array([0.05, 0.03, -0.02])
        leaf = lit_leaf(leaves[rng.integers(len(leaves))], 1.0 if rng.random() < 0.5 else -1.0)
        paste(canvas, recolour(leaf, hue, max(gain, 0.16)), (x, y), turn, long, base_anchor=at_base)
    cutout(name, canvas, px)


def vine(name, leaves, seed, colours, rooted=True, hang=False, px=256, f=2, count=520, size=(20, 34), stems=8):
    """Ivy as it grows: stems that wander and fork, leaves crowding the old wood and thinning
    to single leaves at the tips. `rooted`: the stems come up out of the lower edge, for a
    clump that stands on the ground and nowhere else. Otherwise the clump is ragged on every
    side and no leaf reaches the border, so it can lie anywhere on a wall and over its
    neighbours. `hang`: turned over, for growth that spills from a wall top; ragged all round
    as well, because its upper edge shows against the sky."""
    rng = np.random.default_rng(seed)
    n = px * f
    k = f / 2.0
    m = int(size[1] * k * 0.62) + 5
    canvas = Image.new("RGBA", (n, n), (0, 0, 0, 0))
    draw = ImageDraw.Draw(canvas)
    leaves = small(leaves)
    clump = tile_noise(n, 7, rng)
    on_ground = rooted and not hang
    floor = n - 2 if on_ground else n - m
    pull = 0.05 if rooted else 0.02                  # how strongly a stem turns back upward
    spots = []                                       # x, y, how old the wood is here: 1 old, 0 tip

    def grow(x, y, heading, length, width, forks):
        steps = max(2, int(length / (4 * k)))
        for i in range(steps):
            t = i / steps
            heading += rng.normal(0, 0.2) + (-np.pi / 2 - heading) * pull
            nx, ny = x + np.cos(heading) * 4 * k, y + np.sin(heading) * 4 * k
            if not (m < nx < n - m and m < ny <= floor):
                break
            draw.line([(x, y), (nx, ny)], fill=(58, 50, 36, 255), width=max(1, int(round(width * (1 - 0.6 * t)))))
            x, y = nx, ny
            spots.append((x, y, 1.0 - t))
            if forks > 0 and rng.random() < 0.09:
                turn = (1.0 if rng.random() < 0.5 else -1.0) * rng.uniform(0.5, 1.3)
                grow(x, y, heading + turn, length * (1 - t) * rng.uniform(0.45, 0.85), width * 0.7, forks - 1)

    for _ in range(stems):
        if rooted:
            grow(rng.uniform(0.16, 0.84) * n, float(floor), -np.pi / 2 + rng.normal(0, 0.4), rng.uniform(0.3, 0.92) * n, 3.0 * k, 2)
        else:
            grow(rng.uniform(0.34, 0.66) * n, rng.uniform(0.38, 0.70) * n, -np.pi / 2 + rng.uniform(-np.pi, np.pi), rng.uniform(0.16, 0.42) * n, 2.6 * k, 2)
    weight = np.array([sp[2] for sp in spots]) ** 1.5 + 0.08
    picks = rng.choice(len(spots), size=count * 4, p=weight / weight.sum())
    low = n - 4 if on_ground else n - m
    placed = 0
    for j in picks:
        sx, sy, age = spots[j]
        spread = n * (0.008 + 0.04 * age)
        x, y = sx + rng.normal(0, spread), sy + rng.normal(0, spread)
        if not (m < x < n - m and m < y < low):
            continue
        gain = (0.4 + 0.55 * placed / count) * (0.7 + 0.6 * clump[int(y), int(x)]) + rng.uniform(-0.12, 0.12)
        leaf = lit_leaf(leaves[rng.integers(len(leaves))], 1.0 if rng.random() < 0.5 else -1.0, 0.14)
        leaf = recolour(leaf, pick(rng, colours), max(gain, 0.2))
        # The atlas holds each leaf tip up; on a wall the tips hang.
        paste(canvas, leaf, (x, y), rng.uniform(110, 250), rng.uniform(*size) * k * (0.75 + 0.25 * age))
        placed += 1
        if placed >= count:
            break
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
        blade = recolour(blades[rng.integers(len(blades))], pick(rng, target), rng.uniform(*gain))
        if thin < 1.0:
            blade = blade.resize((max(2, int(blade.size[0] * thin)), blade.size[1]), Image.LANCZOS)
        anchor = (n / 2 + rng.uniform(-0.16, 0.16) * n, n - 2)
        paste(canvas, blade, anchor, -angles[i], rng.uniform(*length) * n, base_anchor=True)
    # Blades darken toward the root, where they stand in each other's shade.
    a = np.asarray(canvas, float) / 255.0
    ramp = root_dark + (1 - root_dark) * np.clip((n - np.arange(n)[:, None]) / (n * 0.55), 0, 1)
    a[..., :3] *= ramp[..., None]
    cutout(name, Image.fromarray((a * 255).astype(np.uint8), "RGBA"), px)


def bracken(name, leaves, seed, colours, px=256, f=2, fronds=9):
    """Fern as it stands in a wood: fronds that rise from one root and arch over, each a rib
    set with leaflets to left and right that shorten toward its tip. (The fourth pass fanned
    out whole broad leaves, which read as flat green blades.)"""
    rng = np.random.default_rng(seed)
    n = px * f
    canvas = Image.new("RGBA", (n, n), (0, 0, 0, 0))
    draw = ImageDraw.Draw(canvas)
    # Leaflets: pointed leaves made narrow.
    narrow = [sp.resize((max(2, int(sp.size[0] * 0.5)), sp.size[1]), Image.LANCZOS) for sp in small(upright(leaves))]
    leans = np.linspace(-1.05, 1.05, fronds) + rng.uniform(-0.12, 0.12, fronds)
    for lean in leans[np.argsort(-np.abs(leans))]:  # outer fronds first, upright ones on top
        heading = -np.pi / 2 + lean
        x, y = n / 2 + rng.uniform(-0.05, 0.05) * n, n - 3.0
        steps = int(n * rng.uniform(0.6, 0.9) * (1 - 0.22 * abs(lean)) / 6)
        droop = np.sign(lean) * rng.uniform(0.012, 0.03)
        bright = rng.uniform(0.7, 1.1)
        hue = pick(rng, colours)
        todo = []
        for i in range(steps):
            t = i / steps
            heading += droop + rng.normal(0, 0.012)
            nx, ny = x + np.cos(heading) * 6, y + np.sin(heading) * 6
            if not (6 < nx < n - 6 and 6 < ny < n):
                break
            draw.line([(x, y), (nx, ny)], fill=(58, 60, 34, 255), width=max(1, int(round(4 * (1 - t)))))
            x, y = nx, ny
            if t > 0.12 and i % 2 == 0:
                grown = min(1.0, (t - 0.12) / 0.2)
                long = n * 0.15 * (1 - t) ** 0.8 * (0.5 + 0.5 * grown) + 5
                for side in (-1.0, 1.0):
                    todo.append((x, y, heading_deg(heading + side * rng.uniform(1.0, 1.3)), long, bright * (0.72 + 0.4 * t) * rng.uniform(0.82, 1.18)))
        for lx, ly, turn, long, gain in todo:
            leaf = lit_leaf(narrow[rng.integers(len(narrow))], 1.0 if rng.random() < 0.5 else -1.0)
            paste(canvas, recolour(leaf, hue + rng.uniform(-0.015, 0.015, 3), gain), (lx, ly), turn, long, base_anchor=True)
    # Fronds darken toward the root, where they stand in each other's shade.
    a = np.asarray(canvas, float) / 255.0
    ramp = 0.6 + 0.4 * np.clip((n - np.arange(n)[:, None]) / (n * 0.5), 0, 1)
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
        leaf = recolour(leaves[rng.integers(len(leaves))], pick(rng, target), rng.uniform(0.8, 1.1))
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


def fall(name, w=128, h=256):
    """Falling water for a blended sheet: white threads of several widths that run down the
    tile, thick in places and broken in others. It repeats both ways; coverage is in the alpha.
    (Sixth pass.)"""
    rng = np.random.default_rng(29)
    cover = np.zeros((h, w))
    for cells, tall, gain in [(16, 4, 0.55), (32, 8, 0.4), (64, 16, 0.25)]:
        g = rng.random((tall, cells))
        ux = np.arange(w) * cells / w
        uy = np.arange(h) * tall / h
        x0 = np.floor(ux).astype(int) % cells
        x1 = (x0 + 1) % cells
        y0 = np.floor(uy).astype(int) % tall
        y1 = (y0 + 1) % tall
        fx = (ux - np.floor(ux))[None, :]
        fy = (uy - np.floor(uy))[:, None]
        fx = fx * fx * (3 - 2 * fx)
        fy = fy * fy * (3 - 2 * fy)
        cover += gain * ((g[np.ix_(y0, x0)] * (1 - fx) + g[np.ix_(y0, x1)] * fx) * (1 - fy)
                         + (g[np.ix_(y1, x0)] * (1 - fx) + g[np.ix_(y1, x1)] * fx) * fy)
    cover = np.clip((cover - 0.42) * 2.6, 0.0, 1.0)
    white = np.array([0.90, 0.92, 0.89])
    grey = np.array([0.66, 0.71, 0.69])
    rgb = grey[None, None, :] + (white - grey)[None, None, :] * cover[..., None]
    save(name, rgb, cover)


def water(name, src, px=128):
    """Still green water: the slow mottling of a photographed rock face, laid over one teal."""
    lum = shrink(src, px) @ LUMA
    im = Image.fromarray((lum * 255).astype(np.uint8))
    soft = np.asarray(im.filter(ImageFilter.GaussianBlur(3.0)), float) / 255.0
    soft = (soft - soft.mean()) / (soft.std() + 1e-6)
    fine = (lum - np.asarray(im.filter(ImageFilter.GaussianBlur(1.2)), float) / 255.0) * 2.0
    base = np.array([0.20, 0.27, 0.22])
    rgb = base[None, None, :] + soft[..., None] * np.array([0.035, 0.045, 0.04]) + fine[..., None] * 0.35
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
    a = lum[..., None] + (a - lum[..., None]) * 0.30              # a pale sky, most of its blue gone
    a = (a - 0.5) * 0.80 + 0.58                                   # lifted and flattened a little
    a = a + np.array([0.012, 0.012, -0.022])                      # leaned toward warm grey
    v = np.arange(h)[:, None, None] / (h - 1.0)                   # 0 at the zenith, 1 at the horizon
    low = np.clip((v - 0.62) / 0.38, 0, 1) ** 1.5
    a = a * (1 - low) + HAZE_FAR[None, None, :] * low
    Image.fromarray((np.clip(a, 0, 1) * 255 + 0.5).astype(np.uint8), "RGB").save(os.path.join(OUT, name + ".jpg"), quality=88)


# Leaf colours, as display values. Fifth pass: olive and tired greens, some yellowed, a few
# dead; nothing here is the clean green of a drawing.
CROWN = [(5, (0.24, 0.31, 0.13)), (3, (0.31, 0.35, 0.14)), (2, (0.17, 0.24, 0.11)), (1.6, (0.41, 0.39, 0.15)),
         (0.8, (0.43, 0.31, 0.13)), (0.4, (0.33, 0.23, 0.12))]
IVY = [(5, (0.15, 0.23, 0.11)), (3, (0.21, 0.29, 0.13)), (1.2, (0.28, 0.32, 0.15)), (0.6, (0.33, 0.24, 0.13))]
GRASS = [(5, (0.29, 0.35, 0.15)), (3, (0.36, 0.38, 0.17)), (1.5, (0.45, 0.41, 0.21)), (1, (0.21, 0.28, 0.12))]
FERN = [(5, (0.21, 0.30, 0.12)), (2, (0.29, 0.33, 0.14)), (1, (0.38, 0.31, 0.14))]


def main():
    # Stone. Brightness targets sit under the art bible's Lichen grey and Mortar ceilings.
    surface("rubble", load_ph("castle_wall_slates"), 512, 0.45, 0.115, 0.45, (0.008, 0.006, -0.02))
    surface("rubble_kept", load_ph("old_stone_wall"), 256, 0.58, 0.095, 0.4, (0.015, 0.0, -0.03))
    surface("dressed", load_ph("medieval_blocks_03"), 256, 0.47, 0.09, 0.4, (0.008, 0.004, -0.02))
    surface("paving", load_ph("grassy_cobblestone"), 512, 0.40, 0.092, 0.4, (0.0, 0.004, -0.015), lift=0.55)
    surface("rock", load_ph("mossy_rock"), 512, 0.38, 0.105, 0.45, (0.004, 0.006, -0.02))
    # Sixth pass: a bedded cliff face for the gorge. The photograph is of orange sediment;
    # most of its colour is taken out, so it sits with the lichen-grey stone of the walls.
    surface("cliff", load_ph("cliff_side"), 512, 0.455, 0.115, 0.3, (0.012, 0.006, -0.02), flatten=0.75)
    # Ground and growth.
    litter = load_ph("leafy_grass")
    surface("moss", load_acg("Moss002"), 256, 0.215, 0.08, 0.3, (0.018, 0.008, -0.035), flatten=0.4, grit=1.1, grain=litter, grain_gain=0.6)
    surface("grassground", load_ph("leafy_grass"), 512, 0.31, 0.085, 0.55, (0.0, 0.008, -0.03))
    surface("earth", load_ph("forest_ground_04"), 512, 0.30, 0.085, 0.5, (0.012, 0.0, -0.012))
    surface("canopy", load_acg("Moss004"), 128, 0.21, 0.07, 0.3, (0.014, 0.008, -0.035), flatten=0.3, grit=1.1, grain=litter, grain_gain=0.6)
    # Wood and cloth.
    surface("bark", load_ph("bark_brown_02"), 256, 0.215, 0.12, 0.5, (0.01, 0.0, -0.015))
    surface("timber", load_ph("old_planks_02"), 256, 0.31, 0.09, 0.55, (0.02, 0.0, -0.03))
    surface("cloth", load_ph("forest_ground_04"), 64, 0.36, 0.045, 0.45, (0.06, -0.01, -0.06))
    water("water", load_ph("rock_face"))
    fall("fall")
    flame("flame")
    glow("glow")
    sky("sky", "farm_field_puresky")
    # Cut-outs from photographed leaves: oak and a pointed, toothed leaf. (The round leaves of
    # the fourth pass read as coins at this size.)
    crown = sprites("LeafSet016") + sprites("LeafSet014")
    leaf_cluster("leafcard", crown, 21, CROWN)
    leaf_cluster("leafcard2", crown, 22, CROWN, boughs=5, fill=110, size=(28, 48))
    leaf_cluster("leafmass", crown, 23, CROWN, boughs=8, fill=260, fill_r=0.31)
    ivy = sprites("LeafSet017")
    vine("ivy", ivy, 31, IVY, count=560)
    vine("ivy2", ivy, 33, IVY, count=440, stems=6)
    vine("ivyfree", ivy, 35, IVY, rooted=False, count=430, stems=10)
    vine("ivyfree2", ivy, 36, IVY, rooted=False, count=340, stems=8)
    vine("ivyfree3", ivy, 37, IVY, rooted=False, count=260, stems=6)
    vine("mosshang", ivy + sprites("LeafSet004"), 32, IVY, hang=True, count=430, stems=9)
    blades = upright(sprites("Foliage001", min_area=12))
    fan("grass", blades, 41, 128, 40, (0.4, 0.92), 44, GRASS, thin=0.5, root_dark=0.7)
    bracken("fern", sprites("LeafSet014"), 42, FERN)
    pads("lily", sprites("LeafSet009"), 51, (0.30, 0.38, 0.17))
    print("textures written to", OUT)


if __name__ == "__main__":
    main()
