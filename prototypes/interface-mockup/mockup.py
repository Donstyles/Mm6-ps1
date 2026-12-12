# PROTOTYPE - NOT FOR PRODUCTION
# Interface mock-up, second version, for design/gdd/interface-foundation.md (system 29).
#
# The pieces a hero has are kept clear of the reference game's own (art bible, Section 9, "Avoid,
# by name"): no oval portrait in a gold rim, no small round gem, no pair of thin upright bars.
#
# The first version drew flat pixel plates with unsmoothed lettering. The owner's verdict on
# 2026-12-12: "i dont like the UI. its not beaitiful and diagetic. doesnt fit the game world.
# font too pixelated. not the style i was going for."
#
# This version builds every piece as a made thing of the game's world: an oak rail with brass
# fittings, portraits in brass frames, glass vials, vellum sheets, a leather-bound book. The
# materials are CC0 photographs, shaped and lit by this script; the lettering is smooth and
# drawn at the size it is shown. It is a picture for judging the look. It is not the game's
# interface code and nothing here is meant to be kept.
#
# Usage:
#   python3 -I mockup.py --fonts <dir> --materials <dir> --portraits <dir> \
#       --shots <look-test shots dir> --out <dir>
# What each folder must hold is listed in README.md.
import argparse
import os

import numpy as np
from PIL import Image, ImageDraw, ImageFont

W, H = 1920, 1080
SS = 3                                   # shapes are drawn this much larger and scaled down
LIGHT = (-0.55, -0.83)                   # the one light on every piece: from the upper left
LUMA = np.array([0.299, 0.587, 0.114])
RNG = np.random.default_rng(29)

# Inks and tones, as display values (the art bible's interface names, aged).
INK = (0.17, 0.115, 0.075)
FADED = (0.42, 0.34, 0.25)                # what cannot be used
NOTE = (0.30, 0.225, 0.155)               # notes and reasons: thinner ink, but ink to be read
MADDER = (0.56, 0.13, 0.10)
WOAD = (0.13, 0.33, 0.56)
AMBER = (0.95, 0.62, 0.16)
VELLUM = (0.86, 0.79, 0.63)

ARGS = None
_fonts = {}
_mats = {}


# ---------------------------------------------------------------- arrays

def box(a, r, axis):
    if r < 1:
        return a
    pad = [(0, 0)] * a.ndim
    pad[axis] = (r + 1, r)
    c = np.cumsum(np.pad(a, pad, mode="edge"), axis=axis)
    n = a.shape[axis]
    return (np.take(c, np.arange(2 * r + 1, 2 * r + 1 + n), axis=axis) - np.take(c, np.arange(n), axis=axis)) / (2 * r + 1)


def blur(a, r):
    """Close to a Gaussian blur of radius r, on floats: three box blurs each way."""
    r = int(round(r * 0.8))
    for _ in range(3):
        a = box(box(a, r, 0), r, 1)
    return a


def noise(w, h, cell, rng=RNG):
    """Smooth noise, 0 to 1."""
    small = rng.random((max(2, h // cell + 2), max(2, w // cell + 2)))
    im = Image.fromarray((small * 255).astype(np.uint8)).resize((w, h), Image.BICUBIC)
    return np.asarray(im, float) / 255.0


def shape(w, h, draw_fn):
    """An anti-aliased mask, 0 to 1. draw_fn(draw, scale) draws in white at scale."""
    im = Image.new("L", (w * SS, h * SS), 0)
    draw_fn(ImageDraw.Draw(im), SS)
    return np.asarray(im.resize((w, h), Image.LANCZOS), float) / 255.0


def rrect(w, h, r):
    return shape(w, h, lambda d, s: d.rounded_rectangle([0, 0, w * s - 1, h * s - 1], r * s, fill=255))


def oval(w, h):
    return shape(w, h, lambda d, s: d.ellipse([0, 0, w * s - 1, h * s - 1], fill=255))


def bevel(m, width, depth):
    """A height map for a raised shape: it rises from the edge over `width` pixels, rounded."""
    b = np.clip((blur(m, width * 0.5) - 0.5) * 2.0, 0.0, 1.0)
    return np.sin(b * np.pi / 2) * depth * m


def lit(rgb, height, strength=1.0, spec=0.0, floor=0.25):
    """Shade a material by its height map under the one light."""
    gy, gx = np.gradient(height)
    d = -(gx * LIGHT[0] + gy * LIGHT[1]) * strength
    out = rgb * np.clip(1.0 + d, floor, 2.2)[..., None]
    if spec > 0.0:
        out = out + (np.clip(d, 0.0, 1.5) ** 2)[..., None] * spec
    return np.clip(out, 0.0, 1.0)


def grade(a, mean=None, sat=1.0, tint=(1.0, 1.0, 1.0), contrast=1.0):
    lum = a @ LUMA
    m = lum.mean()
    new = (lum - m) * contrast + (m if mean is None else mean)
    return np.clip((new[..., None] + (a - lum[..., None]) * sat) * np.array(tint), 0.0, 1.0)


# ---------------------------------------------------------------- materials and lettering

def material(name):
    if name not in _mats:
        path = os.path.join(ARGS.materials, name + ".jpg")
        _mats[name] = np.asarray(Image.open(path).convert("RGB"), float) / 255.0
    return _mats[name]


def patch(name, w, h, ox=0, oy=0, turn=False):
    """A w by h piece of a tiling photograph. turn: with its grain turned a quarter."""
    a = material(name)
    if turn:
        a = np.rot90(a)
    ys = (np.arange(h) + oy) % a.shape[0]
    xs = (np.arange(w) + ox) % a.shape[1]
    return a[np.ix_(ys, xs)]


def oak(w, h, ox=0, oy=0, turn=False):
    return grade(patch("wood_table_worn", w, h, ox, oy, turn), mean=0.20, sat=0.8, contrast=1.15, tint=(1.0, 0.96, 0.9))


def brass(w, h, ox=0, oy=0, dark=1.0, worn=1.0):
    """Old brass: a deep yellow, gone brown in patches where no hand rubs it. worn: how far
    gone; a piece that is handled or lettered is kept brighter, so that its letters read."""
    ox, oy = int(ox), int(oy)
    a = grade(patch("Metal007", w, h, ox, oy), mean=0.40 * dark, sat=0.9, contrast=1.1 + 0.4 * worn, tint=(1.0, 0.84, 0.50))
    rng = np.random.default_rng(abs(ox * 7919 + oy * 104729 + w * 31 + h))
    tarnish = np.clip((noise(w, h, 22, rng) - 0.42) * 2.2, 0.0, 1.0) * 0.40 * worn
    return a * (1.0 - tarnish[..., None] * np.array([0.85, 1.0, 1.3]))


def iron(w, h, ox=0, oy=0):
    return grade(patch("rusty_metal_02", w, h, ox, oy), mean=0.15, sat=0.35, contrast=0.6)


def leather(w, h, ox=0, oy=0, name="Leather014", mean=0.17):
    return grade(patch(name, w, h, ox, oy), mean=mean, sat=0.8, contrast=1.2)


def font(name, size):
    key = (name, size)
    if key not in _fonts:
        _fonts[key] = ImageFont.truetype(os.path.join(ARGS.fonts, name, "font.ttf"), size)
    return _fonts[key]


# The three voices. Stand-in faces; see README.md.
def title_face(size=52):
    return font("eaglelake", size)


def hand_face(size=38):
    return font("quintessential", size)


def read_face(size=28):
    return font("imfell", size)


def note_face(size=27):
    return font("imfell_it", size)


def caps_face(size=20):
    return font("imfell_sc", size)


def glyph_face(size=22):
    return font("cinzel", size)


def text_mask(txt, f):
    """The lettering as a mask, and where its left end and baseline sit inside it."""
    l, t, r, b = f.getbbox(txt, anchor="ls")
    pad = 3
    im = Image.new("L", (r - l + 2 * pad, b - t + 2 * pad), 0)
    ImageDraw.Draw(im).text((pad - l, pad - t), txt, font=f, fill=255, anchor="ls")
    return np.asarray(im, float) / 255.0, pad - l, pad - t


def text_width(txt, f):
    return f.getlength(txt)


# ---------------------------------------------------------------- the picture being built

class Picture:
    def __init__(self, rgb):
        self.a = np.array(rgb, float)

    def put(self, rgb, alpha, x, y):
        """Lay a piece down. rgb is a colour or an image; alpha a mask of the same size."""
        x, y = int(round(x)), int(round(y))
        h, w = alpha.shape
        x0, y0, x1, y1 = max(x, 0), max(y, 0), min(x + w, self.a.shape[1]), min(y + h, self.a.shape[0])
        if x1 <= x0 or y1 <= y0:
            return
        al = alpha[y0 - y:y1 - y, x0 - x:x1 - x, None]
        src = np.asarray(rgb, float)
        if src.ndim == 3:
            src = src[y0 - y:y1 - y, x0 - x:x1 - x]
        self.a[y0:y1, x0:x1] = self.a[y0:y1, x0:x1] * (1 - al) + src * al

    def shadow(self, alpha, x, y, dx=5, dy=8, soft=8, dark=0.6):
        """The shadow a piece throws on what lies under it."""
        pad = int(soft * 3) + max(abs(dx), abs(dy))
        m = blur(np.pad(alpha, pad), soft) * dark
        self.put((0.03, 0.02, 0.01), m, x - pad + dx, y - pad + dy)

    def write(self, x, y, txt, f, colour=INK, alpha=0.92, align="l", uneven=0.15):
        """Lettering in ink. (x, y) is the left end of the baseline, or its middle or right end."""
        m, ox, oy = text_mask(txt, f)
        if align == "c":
            x -= text_width(txt, f) / 2
        elif align == "r":
            x -= text_width(txt, f)
        if uneven > 0.0:                              # a pen does not lay ink down evenly
            m = m * (1.0 - uneven + uneven * noise(m.shape[1], m.shape[0], 5))
        self.put(colour, m * alpha, x - ox, y - oy)
        return text_width(txt, f)

    def engrave(self, x, y, txt, f, align="c", dark=(0.14, 0.09, 0.03), light=(1.0, 0.93, 0.68)):
        """Lettering cut into metal: dark in the cut, a bright lip on the side away from the light."""
        m, ox, oy = text_mask(txt, f)
        if align == "c":
            x -= text_width(txt, f) / 2
        m = np.clip(blur(m, 0.7) * 1.9, 0.0, 1.0)      # a graver cuts wider than a pen writes
        self.put(light, m * 0.38, x - ox + 1, y - oy + 1)
        self.put(dark, m * 0.95, x - ox, y - oy)

    def block(self, x, y, txt, f, width, colour=INK, lead=1.3, indent=0, indent_lines=1):
        """A paragraph set left, its first lines indented. Returns the baseline under its last line."""
        words = txt.split()
        line, n = "", 0
        step = int(f.size * lead)
        for w_ in words:
            ind = indent if n < indent_lines else 0
            trial = (line + " " + w_).strip()
            if text_width(trial, f) > width - ind and line:
                self.write(x + ind, y, line, f, colour)
                y += step
                n += 1
                line = w_
            else:
                line = trial
        if line:
            self.write(x + (indent if n < indent_lines else 0), y, line, f, colour)
            y += step
        return y

    def save(self, path, quality=92):
        im = Image.fromarray((np.clip(self.a, 0, 1) * 255 + 0.5).astype(np.uint8), "RGB")
        if path.endswith(".png"):
            im.save(path, optimize=True)
        else:
            im.save(path, quality=quality)
        print("saved", path)


# ---------------------------------------------------------------- made things

def vellum(w, h, seed, worn=1.0, ragged=True):
    """A sheet of vellum: creased, mottled, browned toward its edge. Returns rgb, alpha.
    ragged: cut by hand, as a loose sheet is; a bound page is cut straight."""
    rng = np.random.default_rng(seed)
    crease = patch("Paper003", w, h, int(rng.integers(900)), int(rng.integers(900))) @ LUMA
    crease = (crease - blur(crease, 6)) * 1.6
    fibre = patch("Paper002", w, h, int(rng.integers(900)), int(rng.integers(900))) @ LUMA
    fibre = (fibre - blur(fibre, 2)) * 1.4
    mott = (noise(w, h, 90, rng) - 0.5) * 0.10 + (noise(w, h, 24, rng) - 0.5) * 0.05
    warm = (noise(w, h, 140, rng) - 0.5) * 0.05
    rgb = np.array(VELLUM)[None, None, :] * (1.0 + (mott + crease + fibre)[..., None])
    rgb = rgb + warm[..., None] * np.array([0.6, 0.0, -0.8])
    yy, xx = np.mgrid[0:h, 0:w]
    d = np.minimum(np.minimum(xx, w - 1 - xx), np.minimum(yy, h - 1 - yy)).astype(float)
    browned = (np.exp(-d / 14.0) * 0.22 + np.exp(-d / 60.0) * 0.10) * worn
    rgb = rgb * (1.0 - browned[..., None] * np.array([0.8, 1.0, 1.3]))
    # A few stains.
    for _ in range(int(3 * worn)):
        cx, cy, r = rng.uniform(0, w), rng.uniform(0, h), rng.uniform(20, 70)
        ring = np.exp(-((np.hypot(xx - cx, yy - cy) - r) / 5.0) ** 2) * 0.05 + (np.hypot(xx - cx, yy - cy) < r) * 0.025
        rgb = rgb * (1.0 - ring[..., None] * np.array([0.7, 1.0, 1.4]))
    if not ragged:
        return np.clip(rgb, 0, 1), rrect(w, h, 3)
    # The edge: cut by hand, never straight.
    inset = np.clip((d - 1.5) / 3.0, 0.0, 1.0)
    ragged = inset + (noise(w, h, 7, rng) - 0.5) * 0.9 * (d < 8)
    alpha = np.clip(blur((ragged > 0.5).astype(float), 1.0) * 1.3 - 0.15, 0.0, 1.0)
    return np.clip(rgb, 0, 1), alpha


def nail(pic, cx, cy, r=6, metal="iron"):
    m = oval(2 * r, 2 * r)
    yy, xx = np.mgrid[0:2 * r, 0:2 * r]
    dome = np.sqrt(np.clip(1.0 - ((xx - r + 0.5) ** 2 + (yy - r + 0.5) ** 2) / (r * r), 0, 1)) * r * 0.9
    base = iron(2 * r, 2 * r, cx, cy) if metal == "iron" else brass(2 * r, 2 * r, cx, cy)
    pic.shadow(m, cx - r, cy - r, 2, 3, 2, 0.6)
    pic.put(lit(base, dome, 0.9, 0.25), m, cx - r, cy - r)


def plank(pic, x, y, w, h, r=6, depth=5.0, edge=7, ox=0, oy=0, turn=False, shadow=True, tone=1.0):
    """An oak board with a worked edge."""
    m = rrect(w, h, r)
    if shadow:
        pic.shadow(m, x, y, 6, 10, 10, 0.6)
    pic.put(lit(oak(w, h, ox, oy, turn) * tone, bevel(m, edge, depth), 0.9), m, x, y)
    return m


def plate(pic, x, y, w, h, r=4, depth=3.0, edge=4, dark=1.0, shadow=True, worn=1.0):
    """A piece of sheet brass."""
    m = rrect(w, h, r)
    if shadow:
        pic.shadow(m, x, y, 2, 4, 3, 0.55)
    pic.put(lit(brass(w, h, x, y, dark, worn), bevel(m, edge, depth), 1.0, 0.18), m, x, y)
    return m


def _key_face(glyph, size):
    return glyph_face(int(size * 0.55)) if len(glyph) == 1 else caps_face(int(size * 0.56))


def keycap_width(glyph, size):
    return max(size, int(text_width(glyph, _key_face(glyph, size))) + 18)


def keycap(pic, x, y, glyph, size=38):
    """A key picture: a small cast brass tile with the key's mark cut into it. Returns its width."""
    f = _key_face(glyph, size)
    w = keycap_width(glyph, size)
    plate(pic, x, y, w, size, r=6, depth=4.0, edge=5, dark=1.4, worn=0.2)
    pic.engrave(x + w / 2, y + size * 0.5 + f.size * 0.36, glyph, f)
    return w


def stud(pic, x, y, glyph, size=40):
    """A controller button's picture: a round brass stud, where a key is a square tile."""
    m = oval(size, size)
    pic.shadow(m, x, y, 2, 4, 3, 0.55)
    pic.put(lit(brass(size, size, x, y, 1.4, 0.2), bevel(m, 7, 5.0), 1.0, 0.25), m, x, y)
    f = glyph_face(int(size * 0.5))
    pic.engrave(x + size / 2, y + size * 0.5 + f.size * 0.36, glyph, f)
    return size


def prompts_width(items, f, cap=40):
    return sum(keycap_width(g, cap) + 12 + text_width(words, f) + 36 for g, words in items) - 36


def prompts(pic, x, y, items, f=None, cap=40, colour=INK):
    """A row of prompts: each a key picture and what the key does. y is the top of the keys."""
    f = f or hand_face(32)
    for glyph, words in items:
        x += keycap(pic, x, y, glyph, cap) + 12
        x += pic.write(x, y + cap * 0.74, words, f, colour) + 36


def tag(pic, cx, y, items, seed=5):
    """Prompts out in the world: a strip of vellum carrying key pictures and what the keys do."""
    f = hand_face(34)
    w = int(prompts_width(items, f) + 44)
    h = 58
    rgb, al = vellum(w, h, seed, worn=0.7)
    x = int(cx - w / 2)
    pic.shadow(al, x, y, 4, 6, 6, 0.55)
    pic.put(rgb, al, x, y)
    prompts(pic, x + 20, y + 9, items, f)
    return w


def ribbon(pic, cx, y, words, seed=9):
    """A message: a narrow band of vellum with swallow-tailed ends."""
    f = note_face(30)
    w = int(text_width(words, f) + 120)
    h = 52
    rgb, al = vellum(w, h, seed, worn=0.8)
    notch = shape(w, h, lambda d, s: d.polygon([(0, 0), (w * s, 0), ((w - 20) * s, h * s / 2), (w * s, h * s), (0, h * s), (20 * s, h * s / 2)], fill=255))
    al = al * notch
    x = int(cx - w / 2)
    pic.shadow(al, x, y, 4, 6, 6, 0.5)
    pic.put(rgb, al, x, y)
    pic.write(cx, y + 35, words, f, align="c")


def cut_rect(w, h, c):
    """A rectangle with its four corners cut off."""
    return shape(w, h, lambda d, s: d.polygon([(c * s, 0), ((w - c) * s, 0), (w * s, c * s), (w * s, (h - c) * s), ((w - c) * s, h * s), (c * s, h * s), (0, (h - c) * s), (0, c * s)], fill=255))


def portrait(pic, cx, cy, who, w=100, h=124, t=13, up=False, fallen=False):
    """A painted likeness: a small panel in a dark oak frame with cut corners. The art bible
    (Section 9) rules out an oval in a gold rim, which is the reference game's own."""
    box_ = PORTRAITS[who]
    src = Image.open(os.path.join(ARGS.portraits, box_[0] + ".jpg")).convert("RGB")
    sw, sh = src.size
    crop = src.crop((int(box_[1] * sw), int(box_[2] * sh), int(box_[3] * sw), int(box_[4] * sh))).resize((w, h), Image.LANCZOS)
    paint = np.asarray(crop, float) / 255.0
    paint = grade(paint, sat=0.9, contrast=1.05, tint=(1.0, 0.95, 0.84))          # under old varnish
    yy, xx = np.mgrid[0:h, 0:w]
    rho = np.hypot((xx - w / 2 + 0.5) / (w / 2), (yy - h / 2 + 0.5) / (h / 2))
    paint = paint * (1.0 - 0.35 * np.clip(rho - 0.75, 0, 1))[..., None]
    # The frame shades the painting along its top and its left.
    paint = paint * (1.0 - 0.55 * np.exp(-yy / 5.0) - 0.4 * np.exp(-xx / 5.0)).clip(0.2, 1.0)[..., None]
    if fallen:
        paint = grade(paint, sat=0.1) * 0.45
    fw, fh = w + 2 * t, h + 2 * t
    outer, inner = cut_rect(fw, fh, 10), np.pad(cut_rect(w, h, 4), t)
    ring = np.clip(outer - inner, 0, 1)
    x, y = cx - fw // 2, cy - fh // 2
    wood = oak(fw, fh, int(cx), int(cy)) * (0.80 if up else 0.60)
    pic.shadow(outer, x, y, 5, 8, 7, 0.65)
    pic.put(paint, cut_rect(w, h, 4), cx - w // 2, cy - h // 2)
    pic.put(lit(wood, bevel(ring, 5, 6.0), 1.0, 0.04), ring, x, y)
    # A slip of pale wood between the frame and the painting.
    slip = np.clip(np.pad(cut_rect(w + 6, h + 6, 6), t - 3) - inner, 0, 1)
    pale = np.array([0.66, 0.54, 0.36]) * (1.1 if up else 0.9)
    pic.put(lit(pale[None, None, :] * np.ones((fh, fw, 1)), bevel(slip, 1, 1.5), 1.0), slip, x, y)
    for nx, ny in ((x + 9, y + 9), (x + fw - 9, y + 9), (x + 9, y + fh - 9), (x + fw - 9, y + fh - 9)):
        nail(pic, nx, ny, 3)
    if fallen:                                         # a band of black cloth across the frame
        bm = shape(fw, fh, lambda d, s: d.polygon([(0.0, 0.82 * fh * s), (0.12 * fw * s, 0.95 * fh * s), (fw * s, 0.18 * fh * s), (0.88 * fw * s, 0.05 * fh * s)], fill=255))
        cloth = np.array([0.075, 0.07, 0.075])[None, None, :] * (0.75 + 0.6 * noise(fw, fh, 3))[..., None]
        pic.shadow(bm, x, y, 2, 3, 2, 0.5)
        pic.put(cloth, bm, x, y)


def vial_flat(pic, x, y, level, colour, kind="blood", w=112, h=18):
    """A glass tube lying flat in brass caps, filling from the left. Blood has round caps and a
    drop cut in the first one; mana has pointed caps and a star. The art bible rules out a pair
    of thin upright bars beside a portrait."""
    cap = 22
    gx, gw, gh = x + cap - 4, w - 2 * cap + 8, h - 4
    glass = rrect(gw, gh, gh // 3)
    yy = (np.arange(gh) + 0.5) / gh
    round_ = np.sin(yy * np.pi) ** 0.6                           # a tube is brightest along its middle
    xx = np.arange(gw)[None, :]
    edge = 4 + level * (gw - 8)
    full = (xx <= edge).astype(float) * np.ones((gh, 1)) * (level > 0.01)
    body = np.array(colour)[None, None, :] * (0.35 + 0.85 * round_)[:, None, None] * np.ones((1, gw, 1))
    empty = np.array([0.10, 0.11, 0.10])[None, None, :] * (0.5 + 0.9 * round_)[:, None, None] * np.ones((1, gw, 1))
    rgb = body * full[..., None] + empty * (1 - full[..., None])
    streak = np.exp(-((yy - 0.3) / 0.09) ** 2)[:, None] * np.ones((1, gw))
    rgb = rgb + streak[..., None] * 0.26                                         # light along the glass
    al = glass * (0.94 * full + 0.72 * (1 - full))
    pic.shadow(glass, gx, y + 2, 3, 4, 3, 0.5)
    pic.put(np.clip(rgb, 0, 1), al, gx, y + 2)
    ch = h + 4
    for side in (0, 1):
        px = x if side == 0 else x + w - cap
        if kind == "blood":
            m = rrect(cap, ch, 7)
        else:
            m = shape(cap, ch, lambda d, s: d.polygon([(6 * s, 0), ((cap - 6) * s, 0), (cap * s, ch * s / 2), ((cap - 6) * s, ch * s), (6 * s, ch * s), (0, ch * s / 2)], fill=255))
        pic.shadow(m, px, y - 2, 2, 3, 2, 0.5)
        pic.put(lit(brass(cap, ch, px, y, 1.35, 0.25), bevel(m, 3, 3.0), 1.0, 0.2), m, px, y - 2)
    if kind == "blood":
        sign = shape(cap, ch, lambda d, s: (d.ellipse([7 * s, 9 * s, 15 * s, 17 * s], fill=255), d.polygon([(11 * s, 3 * s), (14.5 * s, 11 * s), (7.5 * s, 11 * s)], fill=255)))
    else:
        sign = shape(cap, ch, lambda d, s: d.polygon([(11 * s, 3 * s), (13 * s, 9 * s), (18 * s, 11 * s), (13 * s, 13 * s), (11 * s, 19 * s), (9 * s, 13 * s), (4 * s, 11 * s), (9 * s, 9 * s)], fill=255))
    pic.put((1.0, 0.93, 0.68), sign * 0.38, x + 1, y - 1)
    pic.put((0.14, 0.09, 0.03), sign * 0.95, x, y - 2)


def tally(pic, cx, cy, state, r=40):
    """The action-state shape: a brass lozenge in a seat cut into the board. After the likeness
    it is the largest thing a hero has, and its outline changes: solid when ready, filling from
    the foot while winding up, an empty seat when spent, a piece broken out of it when harmed.
    The art bible rules out a small round gem that changes colour."""
    n = 2 * r + 8
    c = n / 2

    def loz(rr):
        return shape(n, n, lambda d, s: d.polygon([(c * s, (c - rr) * s), ((c + rr) * s, c * s), (c * s, (c + rr) * s), ((c - rr) * s, c * s)], fill=255))
    seat, inner = loz(r), loz(r - 5)
    x, y = cx - n // 2, cy - n // 2
    pic.shadow(seat, x, y, 2, 4, 3, 0.5)
    pic.put((0.30, 0.06, 0.05) if state == "harmed" else (0.055, 0.04, 0.03), inner * 0.94, x, y)
    pic.put(lit(brass(n, n, cx, cy, 0.9), bevel(seat, 3, 3.0), 1.0, 0.2), np.clip(seat - inner, 0, 1), x, y)
    if state == "spent":
        return
    piece = loz(r - 8)
    if state == "winding":                                  # four tenths wound, from the foot up
        yy = np.arange(n)[:, None]
        piece = piece * np.clip(yy - (c + (r - 8) * 0.2) + 0.5, 0, 1)
    if state == "harmed":
        rr = r - 8
        mx, my, k = c + rr / 2, c - rr / 2, 0.7071
        bite = shape(n, n, lambda d, s: d.polygon([((mx + k * rr * 0.34 + 3) * s, (my + k * rr * 0.34 - 3) * s), ((mx - k * rr * 0.30 + 3) * s, (my - k * rr * 0.30 - 3) * s), ((mx - rr * 0.36) * s, (my + rr * 0.30) * s)], fill=255))
        piece = piece * (1 - bite)
    pic.shadow(piece, x, y, 1, 3, 2, 0.5)
    pic.put(lit(brass(n, n, cx + 3, cy + 5, 1.4, 0.2), bevel(piece, 6, 6.0), 1.0, 0.3), piece, x, y)
    if state == "harmed":
        rr = r - 8
        crack = shape(n, n, lambda d, s: d.line([((c + rr * 0.14) * s, (c - rr * 0.2) * s), ((c - rr * 0.08) * s, (c + rr * 0.12) * s), ((c + rr * 0.06) * s, (c + rr * 0.5) * s)], fill=255, width=int(1.6 * s), joint="curve"))
        pic.put((0.10, 0.04, 0.02), crack * piece * 0.9, x, y)


def pointer(pic, cx, y, w=26, h=20):
    """Who is up: a brass drop hanging point down over that hero's frame."""
    m = shape(w, h, lambda d, s: d.polygon([(0, 0), (w * s, 0), (w * s / 2, h * s)], fill=255))
    pic.shadow(m, cx - w // 2, y, 2, 4, 3, 0.6)
    pic.put(lit(brass(w, h, cx, y, 1.3), bevel(m, 5, 5.0), 1.0, 0.35), m, cx - w // 2, y)


def hand(pic, x, cy, w=24, h=20):
    """Where focus is: the same brass drop, laid on its side and pointing at the words."""
    m = shape(w, h, lambda d, s: d.polygon([(0, 0), (w * s, h * s / 2), (0, h * s)], fill=255))
    y = int(cy - h / 2)
    pic.shadow(m, x, y, 2, 4, 3, 0.55)
    pic.put(lit(brass(w, h, x, y, 1.3), bevel(m, 5, 5.0), 1.0, 0.35), m, x, y)


def wax(pic, cx, cy, r=9, seed=3):
    """What is chosen: a drop of red wax beside the words."""
    n = 2 * r + 6
    rng = np.random.default_rng(seed)
    yy, xx = np.mgrid[0:n, 0:n]
    rho = np.hypot(xx - n / 2 + 0.5, yy - n / 2 + 0.5) + (noise(n, n, 5, rng) - 0.5) * 4.0
    m = np.clip(r - rho + 0.5, 0, 1)
    dome = np.sqrt(np.clip(1.0 - (rho / r) ** 2, 0, 1)) * r * 0.7
    rgb = np.array(MADDER)[None, None, :] * np.ones((n, n, 1)) * 1.15
    pic.shadow(m, cx - n // 2, cy - n // 2, 1, 2, 2, 0.5)
    pic.put(lit(rgb, dome, 0.8, 0.35), m, cx - n // 2, cy - n // 2)


def stroke(pic, x, y, w, colour=MADDER, weight=2.2):
    """One pull of the pen: a little bowed, and running dry toward both ends."""
    w = int(w)
    hgt = 14

    def draw(d, s):
        pts = [(i * w * s / 24, (hgt / 2 + np.sin(i / 24 * np.pi) * 1.8) * s) for i in range(25)]
        d.line(pts, fill=255, width=max(1, int(weight * s)), joint="curve")
    taper = np.sin(np.linspace(0.0, np.pi, w)) ** 0.3
    pic.put(colour, shape(w, hgt, draw) * taper[None, :] * 0.85, x, y - hgt // 2)


def rule(pic, x, y, w, colour=FADED):
    """A ruled line with a lozenge at its middle."""
    w = int(w)

    def draw(d, s):
        d.line([0, 6 * s, w * s, 6 * s], fill=255, width=int(1.5 * s))
        c = w * s / 2
        d.polygon([(c - 8 * s, 6 * s), (c, 1 * s), (c + 8 * s, 6 * s), (c, 11 * s)], fill=255)
    taper = np.clip(np.sin(np.linspace(0.0, np.pi, w)) * 5.0, 0.0, 1.0)
    pic.put(colour, shape(w, 12, draw) * taper[None, :] * 0.8, x, y - 6)


def title(pic, x, y, txt, size=56, align="l"):
    """The title voice: the first letter in madder, as a scribe would start a page."""
    f = title_face(size)
    if align == "c":
        x -= text_width(txt, f) / 2
    pic.write(x, y, txt[0], f, MADDER)
    pic.write(x + text_width(txt, f) - text_width(txt[1:], f), y, txt[1:], f)


def choice(pic, x, y, txt, state="rest", f=None, note=None):
    """One line that can be chosen, in the look of its state. y is the baseline.
    rest: ink. focus: the brass hand, madder ink and a stroke under the words. pressed: the hand
    driven up against the words and the stroke heavy. chosen: a drop of wax. unavailable: faded
    and struck through, and it still takes the hand."""
    f = f or hand_face(38)
    tw = text_width(txt, f)
    mid = y - f.size * 0.27
    if state in ("focus", "pressed"):
        hand(pic, x - (38 if state == "focus" else 30), mid)
        pic.write(x, y, txt, f, MADDER)
        stroke(pic, x, y + 10, tw, MADDER, 2.0 if state == "focus" else 4.2)
    elif state in ("unavail", "unavail_focus"):
        if state == "unavail_focus":
            hand(pic, x - 38, mid)
        pic.write(x, y, txt, f, FADED, alpha=0.8)
        stroke(pic, x - 6, mid + 2, tw + 12, FADED, 1.8)
    elif state == "chosen":
        wax(pic, int(x - 24), int(mid))
        pic.write(x, y, txt, f)
    else:
        pic.write(x, y, txt, f)
    if note:
        pic.write(x + tw + 20, y, note, note_face(27), NOTE)
    return tw


def sheet(pic, x, y, w, h, seed, worn=1.0, pins=False):
    """A loose sheet of vellum laid on what is under it."""
    rgb, al = vellum(w, h, seed, worn)
    pic.shadow(al, x, y, 5, 8, 8, 0.55)
    pic.put(rgb, al, x, y)
    if pins:
        for px, py in ((x + 18, y + 18), (x + w - 18, y + 18), (x + 18, y + h - 18), (x + w - 18, y + h - 18)):
            nail(pic, px, py, 5, "brass")


def corner(pic, x, y, size, fx, fy):
    """A brass corner piece nailed over the corner of a board, holding what lies on it."""
    m = shape(size, size, lambda d, s: d.polygon([(0, 0), (size * s, 0), (size * s, size * s * 0.3), (size * s * 0.3, size * s), (0, size * s)], fill=255))
    if fx:
        m = m[:, ::-1]
    if fy:
        m = m[::-1, :]
    pic.shadow(m, x, y, 2, 4, 3, 0.55)
    pic.put(lit(brass(size, size, x, y, 0.95), bevel(m, 5, 4.0), 1.0, 0.2), m, x, y)
    nail(pic, int(x + size * (0.68 if fx else 0.32)), int(y + size * (0.68 if fy else 0.32)), 4)


def toggle(pic, x, y, on):
    """A setting that is on or off: a brass bolt in a slot. Shot across and showing red when on."""
    w, h = 88, 34
    plate(pic, x, y, w, h, r=8)
    slot = np.pad(rrect(w - 20, 12, 6), ((11, 11), (10, 10)))
    pic.put((0.05, 0.035, 0.02), slot * 0.9, x, y)
    if on:
        red = slot.copy()
        red[:, w - 26:] = 0.0
        pic.put(MADDER, red * 0.95, x, y)
    nail(pic, x + (w - 22 if on else 22), y + h // 2, 12, "brass")


def stepper(pic, x, y, value, w=280):
    """A setting with a few named values: a strip of vellum between two brass arrow tiles."""
    cap = 44
    rgb, al = vellum(w - 2 * cap + 16, cap - 6, 37, worn=0.6)
    pic.shadow(al, x + cap - 8, y + 3, 2, 4, 4, 0.5)
    pic.put(rgb, al, x + cap - 8, y + 3)
    pic.write(x + w / 2, y + 31, value, hand_face(30), align="c")
    for side in (0, 1):
        px = x + side * (w - cap)
        plate(pic, px, y, cap, cap, r=6, depth=4.0, edge=5, dark=1.4, worn=0.2)
        pts = [(15, 22), (29, 12), (29, 32)] if side == 0 else [(29, 22), (15, 12), (15, 32)]
        arrow = shape(cap, cap, lambda d, s: d.polygon([(a * s, b * s) for a, b in pts], fill=255))
        pic.put((1.0, 0.93, 0.68), arrow * 0.38, px + 1, y + 1)
        pic.put((0.14, 0.09, 0.03), arrow * 0.95, px, y)


def slider(pic, x, y, share, w=320):
    """A setting along a range: a brass knob on a notched rod."""
    plate(pic, x, y + 12, w, 10, r=5, depth=2.5, edge=3, dark=0.8)
    notch = shape(w, 10, lambda d, s: [d.line([(k * w / 10) * s, 2 * s, (k * w / 10) * s, 8 * s], fill=255, width=int(1.5 * s)) for k in range(1, 10)])
    pic.put((0.10, 0.06, 0.02), notch * 0.8, x, y + 12)
    nail(pic, x + int(share * w), y + 17, 14, "brass")


def field(pic, x, y, txt, w=340):
    """Where words are typed: a strip of vellum with a ruled line and the pen's place marked."""
    rgb, al = vellum(w, 60, 33, worn=0.6)
    pic.shadow(al, x, y, 3, 5, 5, 0.5)
    pic.put(rgb, al, x, y)
    f = hand_face(34)
    tw = pic.write(x + 22, y + 40, txt, f)
    stroke(pic, x + 16, y + 50, w - 32, FADED, 1.2)
    pic.put(MADDER, np.ones((34, 3)) * 0.9, x + 22 + tw + 4, y + 12)


# Stand-in portraits: file, then the head's box as shares of the picture (left, top, right, bottom).
PORTRAITS = {
    "Aldith": ("110869", 0.15, 0.05, 0.71, 0.56),
    "Corm": ("59960", 0.20, 0.03, 0.84, 0.66),
    "Wenna": ("110872", 0.12, 0.05, 0.72, 0.65),
    "Tobin": ("59891", 0.25, 0.22, 0.69, 0.61),
}
# name, blood share, mana share or None, action state
PARTY = [("Aldith", 1.0, None, "ready"), ("Corm", 0.65, None, "winding"), ("Wenna", 1.0, None, "spent"), ("Tobin", 0.61, 0.6, "harmed")]


def station(pic, sx, y0, i, up):
    """One hero's place: a framed likeness with the name under it, the action shape, and under
    that the blood and, where the hero has any, the mana, lying flat."""
    who, health, mana, state = PARTY[i]
    cx, cy = sx + 72, y0 - 2
    portrait(pic, cx, cy, who, up=(i == up))
    if i == up:
        pointer(pic, cx, cy - 75 - 26)
    nameplate(pic, cx, y0 + 84, who, up=(i == up), w=126)
    tally(pic, sx + 202, y0 - 4, state)
    vial_flat(pic, sx + 146, y0 + 60, health, MADDER, "blood")
    if mana is not None:
        vial_flat(pic, sx + 146, y0 + 92, mana, WOAD, "mana")


def board(pic, x0, y0, w, hh, ox):
    """An oak board along the foot of the view, with a bead and a groove along its top edge."""
    m = shape(w, hh, lambda d, s: d.rounded_rectangle([0, 0, w * s - 1, (hh + 30) * s], 10 * s, fill=255))
    pic.shadow(m, x0, y0, 0, -4, 14, 0.6)
    yy = np.arange(hh)[:, None]
    height = bevel(m, 8, 6.0) + np.exp(-((yy - 15) / 4.5) ** 2) * 3.5 - np.exp(-((yy - 26) / 2.0) ** 2) * 3.0
    wood = oak(w, hh, ox, 300) * (1.0 - 0.3 * np.clip((yy - 36) / hh, 0, 1))[..., None]
    pic.put(lit(wood, height, 0.9), m, x0, y0)


def rail(pic, up=0, keys=True):
    """The party rail: one oak board bound in brass at both ends, carrying the four heroes."""
    station_w, strap = 276, 104
    w, h = 4 * station_w + 2 * strap, 146
    x0, y0 = (W - w) // 2, H - h
    hh = h + 14
    board(pic, x0, y0, w, hh, 40)
    for side in (0, 1):
        sx = x0 if side == 0 else x0 + w - strap
        sm = rrect(strap, hh, 5)
        pic.shadow(sm, sx, y0, 3 if side == 0 else -3, 2, 4, 0.5)
        pic.put(lit(brass(strap, hh, sx, y0, 1.05, 0.6), bevel(sm, 6, 4.0), 1.0, 0.2), sm, sx, y0)
        for ny in (y0 + 14, y0 + h - 14):
            for nx in (sx + 13, sx + strap - 13):
                nail(pic, nx, ny, 5)
    if keys:
        for side, glyph, word in ((0, "J", "Journal"), (1, "C", "Camp")):
            sx = x0 if side == 0 else x0 + w - strap
            keycap(pic, sx + (strap - 44) // 2, y0 + 30, glyph, 44)
            plate(pic, sx + 5, y0 + 88, strap - 10, 32, r=4, depth=2.5, edge=3, dark=1.3, worn=0.25)
            pic.engrave(sx + strap / 2, y0 + 111, word, caps_face(24))
    for i in range(4):
        station(pic, x0 + strap + i * station_w, y0, i, up)


def plaques(pic, up=0):
    """The same four places with no rail: each hero on a board of their own, the world showing
    between them, and the two keys on vellum tags in the corners."""
    pitch, w, h = 344, 270, 146
    x0, y0 = (W - (3 * pitch + w)) // 2, H - h
    for i in range(4):
        board(pic, x0 + i * pitch, y0, w, h + 14, 40 + i * 300)
        for nx in (x0 + i * pitch + 12, x0 + i * pitch + w - 12):
            nail(pic, nx, y0 + 40, 5)
        station(pic, x0 + i * pitch + 1, y0, i, up)
    tag(pic, 122, H - 74, [("J", "Journal")], seed=11)
    tag(pic, W - 110, H - 74, [("C", "Camp")], seed=12)


def nameplate(pic, cx, y, who, up=False, w=136, h=32):
    plate(pic, cx - w // 2, y, w, h, r=4, depth=3.0, edge=4, dark=1.45 if up else 1.25, worn=0.25)
    pic.engrave(cx, y + 23, who, caps_face(24))


def turned(rgb, alpha, deg):
    """A piece turned a little, as a thing laid down by hand is. Returns rgb, alpha."""
    a = np.dstack([np.clip(rgb, 0, 1), np.clip(alpha, 0, 1)[..., None]])
    im = Image.fromarray((a * 255 + 0.5).astype(np.uint8), "RGBA").rotate(deg, Image.BICUBIC, expand=True)
    out = np.asarray(im, float) / 255.0
    return out[..., :3], out[..., 3]


def _hand(pts, rng, amp=0.6, step=3.0):
    """The same path as a pen draws it: never quite straight."""
    ph = rng.uniform(0, 6.28, 2)
    out, run = [], 0.0
    for k in range(len(pts) - 1):
        (x0, y0), (x1, y1) = pts[k], pts[k + 1]
        ln = max(float(np.hypot(x1 - x0, y1 - y0)), 1e-6)
        nx, ny = -(y1 - y0) / ln, (x1 - x0) / ln
        n = max(int(ln / step), 1)
        for i in range(n + (1 if k == len(pts) - 2 else 0)):
            t = i / n
            s = run + ln * t
            off = amp * (np.sin(s * 0.21 + ph[0]) * 0.6 + np.sin(s * 0.57 + ph[1]) * 0.4)
            out.append((x0 + (x1 - x0) * t + nx * off, y0 + (y1 - y0) * t + ny * off))
        run += ln
    return out


def _beside(pts, dist):
    """A path running beside another, `dist` to its left."""
    p = np.array(pts, float)
    t = np.gradient(p, axis=0)
    t /= np.maximum(np.hypot(t[:, 0], t[:, 1]), 1e-6)[:, None]
    return [(x - ty * dist, y + tx * dist) for (x, y), (tx, ty) in zip(p, t)]


# The court and what lies round it, in units of a 192-unit sheet, north up.
_WALLS = [[(84, 115.6), (46, 118), (50, 52), (104, 48)], [(120, 46.6), (128, 46), (132, 112), (100, 114.5)]]
_ROAD = [(92, 117), (93, 132), (100, 148), (112, 162), (118, 190)]
_PATH = [(112, 46), (118, 34), (132, 24), (150, 17), (176, 4)]
_STREAM = [(190, 92), (174, 110), (169, 132), (157, 150), (151, 170), (141, 192)]
_ROSE = (34, 157, 19)
_PARTY = (98, 102, -33.0)                 # where the party stands and the way it faces, degrees from north


def map_sheet(n=192, seed=61):
    """The map: a sheet of vellum drawn on in ink, with washes. Our own court, its road and its
    stream, seen from above with north up. North is a rose drawn on the sheet, not a dial.
    Returns rgb, alpha."""
    rng = np.random.default_rng(seed)
    f = n / 192.0
    rgb, alpha = vellum(n, n, seed, worn=0.45, ragged=False)
    sheet = Picture(rgb)
    walls = [_hand(w, rng, 0.45) for w in _WALLS]
    road = _hand(_ROAD, rng, 0.9)
    path = _hand(_PATH, rng, 0.8, 2.0)
    stream = _hand(_STREAM, rng, 1.6)
    rx, ry, rr = _ROSE

    def far(x, y, pts, dist):
        p = np.array(pts, float)
        return np.hypot(p[:, 0] - x, p[:, 1] - y).min() > dist

    # Woodland: many small trees standing in clumps, with clearings, kept off everything else drawn.
    grove = noise(192, 192, 34, rng)
    trees = []
    for _ in range(2600):
        x, y = rng.uniform(13, 179), rng.uniform(13, 176)
        if 36 < x < 142 and 36 < y < 128:                       # the court and the ground under its walls
            continue
        if x > 138 and y < 74 or np.hypot(x - rx, y - ry + 6) < rr + 13:   # the rising ground; the rose
            continue
        if grove[int(y), int(x)] < 0.47:
            continue
        if not (far(x, y, road, 7) and far(x, y, path, 6) and far(x, y, stream, 8)):
            continue
        if all(np.hypot(x - tx, y - ty) > 5.4 for tx, ty, _ in trees):
            trees.append((x, y, rng.uniform(2.3, 3.3)))
    trees.sort(key=lambda t: t[1])

    def line(d, s, pts, width, fill=255):
        d.line([(x * f * s, y * f * s) for x, y in pts], fill=fill, width=max(int(round(width * f * s)), 1), joint="curve")

    def disc(d, s, x, y, r, fill=255, outline=None, width=1.0):
        d.ellipse([(x - r) * f * s, (y - r) * f * s, (x + r) * f * s, (y + r) * f * s], fill=fill, outline=outline,
                  width=max(int(round(width * f * s)), 1))

    def poly(d, s, pts, fill=255, outline=None):
        d.polygon([(x * f * s, y * f * s) for x, y in pts], fill=fill, outline=outline)

    def point(ang, r):                     # a place on the rose, `ang` degrees clockwise from north
        a = np.radians(ang)
        return rx + np.sin(a) * r, ry - np.cos(a) * r

    def ink(d, s):
        # Rising ground to the north-east: rows of short strokes that run downhill.
        for cx0, cy0, cx1, cy1, k in ((143, 30, 181, 70, 13), (150, 23, 185, 58, 12), (160, 18, 186, 42, 9)):
            for i in range(k):
                t = i / (k - 1)
                x, y = cx0 + (cx1 - cx0) * t, cy0 + (cy1 - cy0) * t + np.sin(t * 3.1) * 4
                ln = rng.uniform(3.2, 5.4)
                line(d, s, [(x, y), (x - ln * 0.72, y + ln * 0.68)], 0.65)
        # The stream's banks.
        for side in (2.3, -2.3):
            line(d, s, _beside(stream, side), 0.8)
        # The road: two ruts. The path through the breach: a broken line.
        for side in (2.2, -2.2):
            line(d, s, _beside(road, side), 1.0)
        for i in range(0, len(path) - 3, 5):
            line(d, s, path[i:i + 4], 1.1)
        # Trees, the nearer drawn over the further; each rim is heavier on the side away from the light.
        for x, y, r in trees:
            line(d, s, [(x, y + r * 0.7), (x, y + r * 1.75)], 0.9)
            line(d, s, [(x + 0.3, y + r * 1.75), (x + r * 0.9, y + r * 1.6)], 0.6)
            disc(d, s, x, y, r + 0.35)
            disc(d, s, x - r * 0.13, y - r * 0.13, r - 0.5, fill=0)
        # The walls: two lines with the stone between them left bare.
        for w in walls:
            line(d, s, w, 4.4)
        for w in walls:
            line(d, s, w, 1.7, fill=0)
        for x, y in (walls[0][0], walls[1][-1], walls[0][-1], walls[1][0]):
            poly(d, s, [(x - 2.6, y - 2.6), (x + 2.6, y - 2.6), (x + 2.6, y + 2.6), (x - 2.6, y + 2.6)])
        for x, y, r in ((108, 49.5, 1.3), (113, 45.5, 1.0), (116, 50, 0.9)):               # the fallen stones
            disc(d, s, x, y, r)
        # The stair against the west wall, the well, the trough, the fire.
        for y in (78, 81, 84, 87, 90):
            line(d, s, [(52.5, y), (61, y - 0.4)], 0.9)
        line(d, s, [(61, 76.5), (61, 91)], 0.9)
        disc(d, s, 86, 87, 5.2, fill=None, outline=255, width=1.5)
        disc(d, s, 86, 87, 1.6)
        line(d, s, _hand([(108, 84), (122, 83.5), (122.5, 94), (108.5, 94.5), (108, 84)], rng, 0.3), 1.2)
        for a in (0, 60, 120):
            ca, sa = np.cos(np.radians(a)) * 2.8, np.sin(np.radians(a)) * 2.8
            line(d, s, [(64 - ca, 101 - sa), (64 + ca, 101 + sa)], 0.9)
        # The rose: four long points and four short over a ring, half of each point inked.
        disc(d, s, rx, ry, rr * 0.66, fill=None, outline=255, width=0.8)
        disc(d, s, rx, ry, rr * 0.74, fill=None, outline=255, width=0.5)
        for k in range(4):
            a = 45 + k * 90
            kite = [point(a, rr * 0.62), point(a + 90, rr * 0.15), (rx, ry), point(a - 90, rr * 0.15)]
            poly(d, s, kite, fill=0)
            poly(d, s, kite[:3])
            line(d, s, kite + kite[:1], 0.6)
        for k in range(4):
            a = k * 90
            kite = [point(a, rr), point(a + 90, rr * 0.2), (rx, ry), point(a - 90, rr * 0.2)]
            poly(d, s, kite, fill=0)
            if k:
                poly(d, s, kite[:3])
            line(d, s, kite + kite[:1], 0.8)

    def edge(d, s):
        for inset, width in ((7.0, 1.4), (9.6, 0.7)):
            d.rectangle([inset * f * s, inset * f * s, (192 - inset) * f * s, (192 - inset) * f * s], outline=255,
                        width=max(int(round(width * f * s)), 1))

    def within(d, s):
        d.rectangle([10.4 * f * s, 10.4 * f * s, (192 - 10.4) * f * s, (192 - 10.4) * f * s], fill=255)

    inside = shape(n, n, within)
    yy, xx = np.mgrid[0:n, 0:n]
    # Ink is darkest where the party has walked and thins toward what it has only seen.
    near = np.clip(1.25 - np.hypot(xx - _PARTY[0] * f, yy - _PARTY[1] * f) / (150.0 * f), 0.5, 1.0)
    pen = 0.78 + 0.22 * noise(n, n, 4, rng)

    def wash(colour, fn, strength, soft=1.2):
        m = shape(n, n, fn) * inside
        rim = np.clip(m - blur(m, 2.0), 0, 1) * 0.6          # a wash dries darker at its edge
        sheet.put(colour, np.clip(blur(m, soft) * strength + rim * strength, 0, 1), 0, 0)

    court = [_WALLS[0][1], _WALLS[0][2], _WALLS[1][1], _WALLS[1][2]]
    wash((0.50, 0.40, 0.27), lambda d, s: poly(d, s, court), 0.16, 2.0)
    wash((0.27, 0.34, 0.18), lambda d, s: [disc(d, s, x, y, r * 1.25) for x, y, r in trees], 0.42)
    wash((0.20, 0.37, 0.46), lambda d, s: (line(d, s, stream, 4.6), poly(d, s, [(108, 84), (122, 83.5), (122.5, 94), (108.5, 94.5)])), 0.50)
    sheet.put(INK, shape(n, n, ink) * inside * near * pen * 0.9, 0, 0)
    sheet.put(INK, shape(n, n, edge) * pen * 0.8, 0, 0)
    # The north point of the rose, in madder, and its letter.
    north = shape(n, n, lambda d, s: poly(d, s, [point(0, rr), (rx, ry), point(-90, rr * 0.2)]))
    sheet.put(MADDER, north * 0.9, 0, 0)
    sheet.write(rx * f, (ry - rr - 3.0) * f, "N", caps_face(max(int(16 * f), 8)), alpha=0.9, align="c")
    sheet.write(89 * f, 68 * f, "Well Court", note_face(max(int(15 * f), 8)), alpha=0.85, align="c")
    # The party: an arrowhead in madder, edged in ink, pointing the way it faces.
    px, py, face = _PARTY
    a = np.radians(face)
    fx, fy, sx_, sy_ = np.sin(a), -np.cos(a), np.cos(a), np.sin(a)

    def head(grow):
        tip, back, wing, notch = 8.0 + grow, 5.5 + grow, 5.0 + grow, 2.2
        return [(px + fx * tip, py + fy * tip), (px - fx * back + sx_ * wing, py - fy * back + sy_ * wing),
                (px - fx * notch, py - fy * notch), (px - fx * back - sx_ * wing, py - fy * back - sy_ * wing)]

    sheet.put(INK, shape(n, n, lambda d, s: poly(d, s, head(1.1))) * 0.9, 0, 0)
    sheet.put(MADDER, shape(n, n, lambda d, s: poly(d, s, head(0.0))), 0, 0)
    # Two folds, where the sheet has been carried.
    fold = np.exp(-((xx - n * 0.5) / 1.1) ** 2) * 0.07 + np.exp(-((yy - n * 0.52) / 1.1) ** 2) * 0.06
    sheet.a = sheet.a * (1.0 - fold[..., None]) + (np.exp(-((xx - n * 0.5 - 2) / 1.3) ** 2) * 0.03)[..., None]
    return np.clip(sheet.a, 0, 1), alpha


def map_board(pic, x, y, size=216, board=True):
    """The map in its corner: the sheet nailed to an oak board of the same make as the heroes'
    boards. board=False: the sheet alone, held by two brass tacks."""
    n = size - 22 if board else size - 8
    rgb, alpha = map_sheet(n)
    rgb, alpha = turned(rgb, alpha, -1.6 if board else 1.2)
    off = (size - alpha.shape[0]) // 2
    if board:
        plank(pic, x, y, size, size, r=7, depth=7.0, edge=9, ox=700, oy=260, tone=0.9)
        pic.shadow(alpha, x + off, y + off, 2, 3, 3, 0.55)
    else:
        pic.shadow(alpha, x + off, y + off, 5, 8, 8, 0.6)
    pic.put(rgb, alpha, x + off, y + off)
    pins = ((14, 14), (n - 14, 12), (16, n - 13), (n - 13, n - 15)) if board else ((16, 13), (n - 15, 15))
    for nx, ny in pins:
        nail(pic, x + off + nx, y + off + ny, 4, "iron" if board else "brass")


# ---------------------------------------------------------------- the pictures

def backdrop(name):
    im = Image.open(os.path.join(ARGS.shots, name)).convert("RGB").resize((W, H), Image.LANCZOS)
    return Picture(np.asarray(im, float) / 255.0)


def hud():
    pic = backdrop("2_court.jpg")
    rail(pic, up=0)
    map_board(pic, W - 24 - 216, 24)
    ribbon(pic, W // 2, 34, "The rope is frayed, but it holds.")
    tag(pic, W // 2, 770, [("E", "Draw water")])
    pic.save(os.path.join(ARGS.out, "1_hud_exploring.jpg"))


def hud_plaques():
    pic = backdrop("2_court.jpg")
    plaques(pic, up=0)
    map_board(pic, W - 24 - 216, 24)
    ribbon(pic, W // 2, 34, "The rope is frayed, but it holds.")
    tag(pic, W // 2, 770, [("E", "Draw water")])
    pic.save(os.path.join(ARGS.out, "1b_hud_plaques.jpg"))


CAMP = [("Rest until dawn", "focus", None), ("Rest one hour", "rest", None),
        ("Keep watch in turns", "rest", None), ("Mend gear", "unavail", "Nothing in the packs needs mending."),
        ("Break camp", "rest", None)]


def panel():
    """A panel: an oak board with a sheet held under brass corners, the world still showing."""
    pic = backdrop("3_camp.jpg")
    rail(pic, up=0, keys=False)
    x, y, w, h = 1210, 56, 640, 770
    plank(pic, x, y, w, h, r=10, depth=7.0, edge=10, ox=300, oy=80, turn=True)
    sx, sy, sw, sh = x + 34, y + 34, w - 68, h - 68
    sheet(pic, sx, sy, sw, sh, 17)
    for fx in (0, 1):
        for fy in (0, 1):
            corner(pic, x + 8 + (w - 16 - 70) * fx, y + 8 + (h - 16 - 70) * fy, 70, fx, fy)
    lx = sx + 56
    title(pic, lx, sy + 112, "Make camp", 58)
    rule(pic, sx + 44, sy + 144, sw - 88)
    pic.block(lx, sy + 196, "Dusk. The fire is lit, and there is food for three nights.", note_face(27), sw - 112, NOTE)
    yy = sy + 300
    for txt, state, why in CAMP:
        choice(pic, lx + 34, yy, txt, state)
        if why:
            pic.write(lx + 34, yy + 35, why, note_face(27), NOTE)
            yy += 30
        yy += 60
    rule(pic, sx + 44, sy + sh - 104, sw - 88)
    items = [("Enter", "Choose"), ("Esc", "Back")]
    prompts(pic, sx + (sw - prompts_width(items, hand_face(32))) / 2, sy + sh - 82, items)
    pic.save(os.path.join(ARGS.out, "2_panel_camp.jpg"))


ERRANDS = [("The ferryman's oar", "focus", None), ("A letter for Harrow Mill", "rest", None),
           ("Lamp oil for the chapel", "rest", None), ("The tithe barn ledger", "rest", None),
           ("Wolves on the drove road", "rest", None),
           ("A debt in Cold Ashby", "unavail", "Not before you have met the reeve."),
           ("The bell without a tongue", "rest", None), ("Salt for the winter", "rest", None),
           ("The surveyor's stakes", "rest", None)]
ENTRY = ["Old Tam at the marsh crossing will not put out until his steering oar is found. He swears "
         "it lay on the bank at dusk and was gone by first light.",
         "The reeds below the crossing are trampled flat, and something heavy was dragged toward "
         "the sluice.",
         "Tam offers passage for four, and his thanks."]


def table():
    """An oak table top, seen from above, darker toward its edges."""
    a = grade(patch("wood_table_worn", W, H, 0, 0), mean=0.115, sat=0.75, contrast=1.1, tint=(1.0, 0.95, 0.88))
    yy, xx = np.mgrid[0:H, 0:W]
    v = np.hypot((xx - W / 2) / (W / 2), (yy - H / 2) / (H / 2))
    return Picture(a * (1.0 - 0.5 * np.clip(v - 0.45, 0, 1))[..., None])


def _mark(pic, x, y, done):
    """The mark before a step: a ring to be done, a tick through the ring when it is."""
    def draw(d, s):
        d.ellipse([3 * s, 3 * s, 19 * s, 19 * s], outline=255, width=int(1.8 * s))
        if done:
            d.line([(6 * s, 11 * s), (10 * s, 17 * s), (22 * s, 1 * s)], fill=255, width=int(2.6 * s), joint="curve")
    pic.put(MADDER if done else INK, shape(24, 22, draw) * 0.9, x, y - 18)


def book():
    """A sheet: nothing of the world shows. The journal is a bound book lying open on a table."""
    pic = table()
    bx, by, bw, bh = 150, 26, 1620, 944
    cover = rrect(bw, bh, 14)
    pic.shadow(cover, bx, by, 10, 16, 18, 0.75)
    pic.put(lit(leather(bw, bh, 0, 0, "Leather014", 0.115), bevel(cover, 8, 5.0), 1.0, 0.05), cover, bx, by)
    inset = 26
    px, py, pw, ph = bx + inset, by + inset - 6, (bw - 2 * inset) // 2, bh - 2 * inset
    # Leaves stick up from behind the open pages: the book's other parts, by name.
    tabs = ["Errands", "Folk", "Places", "Lore"]

    def tab(i, front):
        tw, th = 150, 58
        tx, ty = px + pw + 84 + i * 166, py - 34
        rgb, _ = vellum(tw, th, 80 + i, worn=0.5, ragged=False)
        m = shape(tw, th, lambda d, s: d.rounded_rectangle([0, 0, tw * s - 1, (th + 20) * s], 9 * s, fill=255))
        if not front:
            pic.shadow(m, tx, ty, 2, 2, 3, 0.4)
        pic.put(rgb * (1.0 if front else 0.80), m, tx, ty)
        pic.write(tx + tw / 2, ty + 27, tabs[i], caps_face(22), MADDER if front else FADED, align="c")
    for i in (3, 2, 1):
        tab(i, False)
    # The edges of the leaves under the open pages.
    for k in range(5, 0, -1):
        tone = np.array([0.66, 0.59, 0.45]) if k % 2 else np.array([0.46, 0.40, 0.29])
        pic.put(tone, rrect(2 * pw + 6 * k, ph, 3), px - 3 * k, py + 2 * k)
    xs = np.arange(pw)
    for side in (0, 1):
        rgb, al = vellum(pw, ph, 71 + side, worn=0.45, ragged=False)
        d = (pw - 1 - xs) if side == 0 else xs                       # how far from the gutter
        curve = 1.0 - 0.55 * np.exp(-d / 24.0) - 0.12 * np.exp(-d / 110.0) + 0.05 * np.exp(-((d - 180) / 90.0) ** 2)
        pic.put(np.clip(rgb * curve[None, :, None], 0, 1), al, px + side * pw, py)
    tab(0, True)
    # The marker: a ribbon down the gutter, its tail out over the foot of the book.
    gx = px + pw
    rib = shape(60, ph + 96, lambda d, s: d.polygon([(22 * s, 0), (36 * s, 0), (36 * s, (ph - 40) * s), (50 * s, (ph + 96) * s), (42 * s, (ph + 82) * s), (34 * s, (ph + 94) * s), (22 * s, (ph - 40) * s)], fill=255))
    silk = np.array(MADDER)[None, None, :] * (0.55 + 0.5 * np.linspace(0, 1, ph + 96) ** 3)[:, None, None] * np.ones((1, 60, 1))
    pic.shadow(rib, gx - 29, py, 3, 3, 3, 0.5)
    pic.put(lit(np.clip(silk, 0, 1), bevel(rib, 4, 2.0), 1.0, 0.1), rib, gx - 29, py)

    # The left page: what there is to do.
    lx, lw = px + 84, pw - 84 - 70
    title(pic, lx, py + 116, "Errands", 54)
    rule(pic, lx, py + 148, lw)
    y = py + 222
    f = hand_face(35)
    for txt, state, why in ERRANDS:
        choice(pic, lx + 40, y, txt, state, f)
        if why:
            pic.write(lx + 40, y + 33, why, note_face(27), NOTE)
            y += 30
        y += 64
    pic.write(px + pw / 2, py + ph - 30, "xiv", note_face(22), FADED, align="c")

    # The right page: the errand the hand is on.
    rx, rw = px + pw + 76, pw - 76 - 78
    title(pic, rx, py + 116, "The Ferryman's Oar", 46)
    rule(pic, rx, py + 148, rw)
    f = read_face(28)
    step = int(f.size * 1.3)
    y = py + 214
    drop = title_face(80)
    pic.write(rx - 2, y + step + 2, ENTRY[0][0], drop, MADDER)
    y = pic.block(rx, y, ENTRY[0][1:], f, rw, indent=int(text_width(ENTRY[0][0], drop)) + 8, indent_lines=2) + 12
    for para in ENTRY[1:]:
        y = pic.block(rx, y, para, f, rw, indent=36) + 12
    y += 30
    pic.write(rx, y, "What is to be done", caps_face(25), FADED)
    stroke(pic, rx, y + 12, text_width("What is to be done", caps_face(25)), FADED, 1.2)
    y += 64
    _mark(pic, rx + 4, y, True)
    pic.write(rx + 44, y, "Ask at the sluice house", hand_face(33), FADED)
    y += 54
    _mark(pic, rx + 4, y, False)
    pic.write(rx + 44, y, "Search the reed beds", hand_face(33))
    pic.write(rx, py + ph - 86, "Told at the marsh crossing on the third day out.", note_face(27), NOTE)
    pic.write(px + pw + pw / 2, py + ph - 30, "xv", note_face(22), FADED, align="c")
    tag(pic, 520, 1012, [("F", "Follow this errand"), ("Tab", "Next part"), ("Esc", "Close the book")], seed=6)
    pic.save(os.path.join(ARGS.out, "3_book_journal.jpg"))


def kit():
    """The kit laid out on one sheet: every piece, in each of its states."""
    pic = table()
    sheet(pic, 34, 28, W - 68, H - 56, 91, worn=0.8, pins=True)
    head, lab = caps_face(27), note_face(23)

    def heading(x, y, txt):
        pic.write(x, y, txt, head, MADDER)
        stroke(pic, x, y + 13, text_width(txt, head), MADDER, 1.3)

    def label(x, y, txt, align="l"):
        pic.write(x, y, txt, lab, FADED, align=align)

    # The voices.
    heading(96, 112, "The voices")
    title(pic, 96, 196, "The Folded Kingdom", 54)
    label(880, 196, "the title voice", "r")
    pic.write(96, 258, "Rest until dawn", hand_face(38))
    label(880, 258, "the hand: choices and prompts", "r")
    sample = "The reeds below the crossing are trampled flat."
    for y, size, words, name in ((306, 28, sample, "reading, Standard"), (358, 42, "The reeds are trampled flat.", "reading, Large"), (424, 56, "The reeds are flat.", "reading, Largest")):
        pic.write(96, y, words, read_face(size))
        label(880, y, name, "r")
    pic.write(96, 474, "Told at the marsh crossing on the third day out.", note_face(27), NOTE)
    label(880, 474, "a note", "r")
    nameplate(pic, 164, 496, "Aldith")
    label(880, 520, "cut in brass", "r")

    # A choice in each state.
    heading(1010, 112, "A choice, in each of its states")
    rows = [("Keep watch in turns", "rest", "at rest"), ("Rest until dawn", "focus", "with focus"),
            ("Rest until dawn", "pressed", "pressed"), ("Keep watch in turns", "chosen", "chosen"),
            ("Mend gear", "unavail", "unavailable"), ("Mend gear", "unavail_focus", "unavailable, with focus")]
    for i, (txt, state, name) in enumerate(rows):
        choice(pic, 1060, 190 + i * 62, txt, state)
        label(1824, 190 + i * 62, name, "r")

    # The heroes' pieces.
    heading(96, 600, "A hero's pieces")
    for cx, who, name, up, fallen in ((170, "Corm", "at rest", False, False), (330, "Aldith", "up", True, False), (490, "Wenna", "fallen", False, True)):
        portrait(pic, cx, 742, who, up=up, fallen=fallen)
        if up:
            pointer(pic, cx, 742 - 75 - 26)
        label(cx, 856, name, "c")
    for i, (level, colour, kind) in enumerate(((1.0, MADDER, "blood"), (0.6, MADDER, "blood"), (0.22, MADDER, "blood"), (0.0, MADDER, "blood"), (0.6, WOAD, "mana"))):
        vial_flat(pic, 630, 668 + i * 32 + (8 if i == 4 else 0), level, colour, kind)
    label(686, 856, "blood, full to empty; mana", "c")
    for i, state in enumerate(("ready", "winding", "spent", "harmed")):
        tally(pic, 834 + i * 104, 736, state)
        label(834 + i * 104, 812, state, "c")
    label(990, 856, "the action shape", "c")

    # Keys and buttons.
    heading(1330, 600, "Keys and buttons")
    x = 1336
    for g in ("E", "Enter", "Esc", "Shift", "Tab"):
        x += keycap(pic, x, 640, g, 44) + 12
    label(1824, 672, "keyboard", "r")
    x = 1336
    for g in ("LMB", "RMB", "Wheel"):
        x += keycap(pic, x, 706, g, 44) + 12
    label(1824, 738, "mouse", "r")
    x = 1336
    for g in ("A", "B", "X", "Y"):
        x += stud(pic, x, 772, g, 44) + 12
    for g in ("LB", "RT"):
        x += keycap(pic, x, 772, g, 44) + 12
    label(1824, 804, "controller", "r")

    # Settings pieces.
    heading(96, 930, "Settings")
    toggle(pic, 300, 906, False)
    toggle(pic, 410, 906, True)
    label(399, 976, "off, on", "c")
    stepper(pic, 590, 900, "Large")
    label(730, 976, "one of a few", "c")
    slider(pic, 960, 906, 0.6)
    label(1120, 976, "along a range", "c")
    field(pic, 1380, 892, "Aldith")
    label(1550, 976, "typed words", "c")
    pic.save(os.path.join(ARGS.out, "4_kit_sheet.jpg"))


def main():
    global ARGS
    ap = argparse.ArgumentParser()
    ap.add_argument("--fonts", required=True)
    ap.add_argument("--materials", required=True)
    ap.add_argument("--portraits", required=True)
    ap.add_argument("--shots", required=True)
    ap.add_argument("--out", required=True)
    ap.add_argument("--only", default="")
    ARGS = ap.parse_args()
    os.makedirs(ARGS.out, exist_ok=True)
    todo = {"hud": hud, "plaques": hud_plaques, "panel": panel, "book": book, "kit": kit}
    for name, fn in todo.items():
        if not ARGS.only or ARGS.only == name:
            fn()


if __name__ == "__main__":
    main()
