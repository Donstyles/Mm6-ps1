# PROTOTYPE - NOT FOR PRODUCTION
# Interface mock-up for design/gdd/interface-foundation.md (system 29).
#
# Draws the kit on a hard-edged layer of 640 by 360 interface units and lays it,
# at three screen pixels to a unit, over look-test views of 1920 by 1080. It is a
# picture for judging the look. It is not the game's interface code and nothing
# here is meant to be kept.
#
# Usage:
#   python3 -I mockup.py --fonts <dir> --shots <look-test shots dir> --out <dir>
#
# <dir> for --fonts holds the three stand-in faces, one folder each:
#   lugrasimo/font.ttf (hand face), almendra_b/font.ttf (title face),
#   lunasima/font.ttf (reading face). See README.md.
import argparse
import os

from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageFont

# The interface palette (art bible, Section 4).
INK = (0x20, 0x18, 0x10)
PARCH = (0xF0, 0xE0, 0xC0)
OAK = (0x68, 0x48, 0x28)
BRASS = (0xD8, 0xA8, 0x30)
MADDER = (0xB0, 0x30, 0x28)
WOAD = (0x28, 0x68, 0xA8)
ASH = (0x88, 0x80, 0x78)

W, H, SCALE = 640, 360, 3
EDGE = 8  # edge_margin


# ---------------------------------------------------------------- lettering

class Face:
    """One bitmap voice: a stand-in font drawn with no smoothing at a fixed size."""

    def __init__(self, path, cap, pitch, double=False, track=0, whole=False):
        self.cap, self.pitch, self.k = cap, pitch, (2 if double else 1)
        self.track, self._advs, self.whole = track, {}, whole
        target = cap // self.k
        font = None
        for size in range(5, 90):
            font = ImageFont.truetype(path, size)
            box = font.getbbox("H")
            if box[3] - box[1] >= target:
                break
        self.font = font
        self.top = font.getbbox("H")[1]
        asc, desc = font.getmetrics()
        self.box_h = asc + desc + 6

    def _adv(self, ch):
        if ch not in self._advs:
            self._advs[ch] = int(round(self.font.getlength(ch))) + self.track
        return self._advs[ch]

    def _advances(self, text):
        # Whole-unit advances, with the one pair a bitmap face would tuck by hand.
        out = []
        for i, ch in enumerate(text):
            a = self._adv(ch)
            if ch in "TYVWFP" and i + 1 < len(text) and text[i + 1] in "acegmnopqrsuvwxyz.,":
                a -= 1
            out.append(a)
        return out

    def width(self, text):
        if self.whole:
            return int(round(self.font.getlength(text))) * self.k
        return sum(self._advances(text)) * self.k

    def _mask(self, text):
        # One glyph at a time on whole units: a bitmap face has no fractions.
        w = self.width(text) // self.k + 16
        m = Image.new("1", (w, self.box_h), 0)
        d = ImageDraw.Draw(m)
        d.fontmode = "1"
        if self.whole:
            d.text((6, 0), text, font=self.font, fill=1)
        else:
            cx = 6
            for ch, a in zip(text, self._advances(text)):
                d.text((cx, 0), ch, font=self.font, fill=1)
                cx += a
        box = m.getbbox()
        left = box[0] if box else 6
        if self.k > 1:
            m = m.resize((w * self.k, self.box_h * self.k), Image.NEAREST)
        return m, left * self.k

    def draw(self, img, x, y, text, fill, shadow=None):
        """Draws text with its ink starting at x and the top of its capitals at y."""
        m, left = self._mask(text)
        ox, oy = x - left, y - self.top * self.k
        if shadow is not None:
            img.paste(shadow, (ox + 1, oy + 1), m)
        img.paste(fill, (ox, oy), m)
        return self.width(text)

    def wrap(self, text, width):
        lines = []
        for para in text.split("\n"):
            cur = ""
            for word in para.split(" "):
                trial = (cur + " " + word).strip()
                if self.width(trial) <= width:
                    cur = trial
                else:
                    lines.append(cur)
                    cur = word
            lines.append(cur)
        return lines

    def block(self, img, x, y, text, width, fill, shadow=None):
        """Draws a wrapped text block, set left. Returns the y under it."""
        for line in self.wrap(text, width):
            if line:
                self.draw(img, x, y, line, fill, shadow)
            y += self.pitch
        return y


HAND = TITLE = READ = READ_L = READ_XL = None


def load_faces(fonts):
    global HAND, TITLE, READ, READ_L, READ_XL
    HAND = Face(os.path.join(fonts, "lugrasimo", "font.ttf"), 12, 17)
    TITLE = Face(os.path.join(fonts, "almendra_b", "font.ttf"), 16, 24, whole=True)
    READ = Face(os.path.join(fonts, "lunasima", "font.ttf"), 7, 11)
    READ_L = Face(os.path.join(fonts, "lunasima", "font.ttf"), 10, 16)
    READ_XL = Face(os.path.join(fonts, "lunasima", "font.ttf"), 14, 22, double=True)


# ---------------------------------------------------------------- shapes

def cham(x, y, w, h, c):
    x2, y2 = x + w - 1, y + h - 1
    return [(x + c, y), (x2 - c, y), (x2, y + c), (x2, y2 - c),
            (x2 - c, y2), (x + c, y2), (x, y2 - c), (x, y + c)]


def erode(mask, n=1):
    return mask.filter(ImageFilter.MinFilter(2 * n + 1))


def outline(mask, n=1):
    # MinFilter treats the border as its own value, so pad before eroding.
    w, h = mask.size
    pad = Image.new("L", (w + 2 * n, h + 2 * n), 0)
    pad.paste(mask, (n, n))
    inner = erode(pad, n).crop((n, n, n + w, n + h))
    return ImageChops.subtract(mask, inner)


def poly_mask(size, polys=(), ellipses=(), rects=()):
    m = Image.new("L", size, 0)
    d = ImageDraw.Draw(m)
    for p in polys:
        d.polygon(p, fill=255)
    for e in ellipses:
        d.ellipse(e, fill=255)
    for r in rects:
        d.rectangle(r, fill=255)
    return m


def mark(img, x, y, rows, fill):
    for j, row in enumerate(rows):
        for i, ch in enumerate(row):
            if ch == "#":
                img.putpixel((x + i, y + j), fill)


DIAMOND = ["...#...", "..###..", ".#####.", "#######", ".#####.", "..###..", "...#..."]
DIAMOND_H = ["...#...", "..#.#..", ".#...#.", "#.....#", ".#...#.", "..#.#..", "...#..."]
BARRED = [".#####.", "#....##", "#...#.#", "#..#..#", "#.#...#", "##....#", ".#####."]
ICON_VITAL = ["...#...", "..###..", "..###..", ".#####.", "#######", "#######", ".#####."]
ICON_MAGIC = ["...#...", "...#...", "..###..", "#######", "..###..", "...#...", "...#..."]
PENNANT = ["#######", "######.", "#####..", "######.", "#######", "#......", "#......"]
DOT = [".###.", "#####", "#####", "#####", ".###."]
DOT_H = [".###.", "#...#", "#...#", "#...#", ".###."]
MARK_BOOK = ["####.####", "####.####", "####.####", "####.####", "####.####", "####.####",
             "####.####", ".###.###.", "....#...."]
MARK_FIRE = ["....#....", "...##....", "...###...", "..#####..", ".#######.", ".###.###.",
             "..##.##..", ".........", "#########"]


# ---------------------------------------------------------------- kit pieces

def plate(d, x, y, w, h, ground=INK, c=3, rim=None, rim_w=3):
    """An opaque ground with an Ink keyline; with rim, a cut moulding in that tone."""
    d.polygon(cham(x, y, w, h, c), fill=INK)
    if rim is None:
        d.polygon(cham(x + 1, y + 1, w - 2, h - 2, c), fill=ground)
        return
    d.polygon(cham(x + 1, y + 1, w - 2, h - 2, c), fill=rim)
    i = 1 + rim_w
    d.polygon(cham(x + i, y + i, w - 2 * i, h - 2 * i, c), fill=INK)
    d.polygon(cham(x + i + 1, y + i + 1, w - 2 * i - 2, h - 2 * i - 2, c), fill=ground)


def corner_pieces(d, x, y, w, h, c=3, s=3, fill=BRASS):
    """Metal corner pieces: a band of the trim tone along each chamfer."""
    x1, y1, x2, y2 = x + 1, y + 1, x + w - 2, y + h - 2
    d.polygon([(x1 + c, y1), (x1 + c + s, y1), (x1, y1 + c + s), (x1, y1 + c)], fill=fill)
    d.polygon([(x2 - c, y1), (x2 - c - s, y1), (x2, y1 + c + s), (x2, y1 + c)], fill=fill)
    d.polygon([(x1 + c, y2), (x1 + c + s, y2), (x1, y2 - c - s), (x1, y2 - c)], fill=fill)
    d.polygon([(x2 - c, y2), (x2 - c - s, y2), (x2, y2 - c - s), (x2, y2 - c)], fill=fill)


def studs(d, x1, x2, y, step=8, fill=BRASS):
    n = max(1, (x2 - x1) // step)
    for i in range(n + 1):
        x = x1 + i * (x2 - x1) // n
        d.rectangle((x, y, x + 1, y + 1), fill=fill)


def brackets(d, x, y, w, h, arm=6, fill=BRASS):
    """The focus sign: two corner brackets, a change of shape as well as of tone."""
    x2, y2 = x + w - 1, y + h - 1
    d.rectangle((x, y, x + arm, y + 1), fill=fill)
    d.rectangle((x, y, x + 1, y + arm), fill=fill)
    d.rectangle((x2 - arm, y2 - 1, x2, y2), fill=fill)
    d.rectangle((x2 - 1, y2 - arm, x2, y2), fill=fill)


def choice(img, d, x, y, w, text, state="rest", ground="dark", chosen=None):
    """A line of words that can be chosen, in one of the five states of rule 7."""
    if state == "pressed":
        x, y, state = x + 1, y + 1, "focus"
    focused = state in ("focus", "unavail_focus")
    unavail = state in ("unavail", "unavail_focus")
    tx, ty = x + 16, y + 3
    if ground == "dark":
        col = ASH if unavail else (BRASS if focused else PARCH)
        if focused:
            brackets(d, x, y, w, 17)
        if unavail:
            mark(img, x + 5, y + 6, BARRED, ASH)
        elif chosen is not None:
            mark(img, x + 5, y + 6, DIAMOND if chosen else DIAMOND_H, col)
        HAND.draw(img, tx, ty, text, col, INK)
    else:
        if focused:
            d.rectangle((x, y, x + w - 1, y + 16), fill=INK)
            brackets(d, x, y, w, 17)
            col = ASH if unavail else PARCH
        else:
            col = INK
        if unavail:
            mark(img, x + 5, y + 6, BARRED, col)
        elif chosen is not None:
            mark(img, x + 5, y + 6, DIAMOND if chosen else DIAMOND_H, col)
        HAND.draw(img, tx, ty, text, col)


def keycap(img, d, x, y, label):
    """A keyboard picture: a key cap carrying what the player's layout prints."""
    tw = READ_L.width(label)
    w = max(16, tw + 8)
    d.polygon(cham(x, y, w, 16, 2), fill=INK)
    d.polygon(cham(x + 1, y + 1, w - 2, 12, 2), fill=PARCH)
    READ_L.draw(img, x + (w - tw) // 2, y + 2, label, INK)
    return w


def pad_picture(img, x, y, filled, fill=PARCH):
    """Controller, by position: the four face buttons, one filled. Names no maker."""
    for name, (dx, dy) in {"n": (5, 0), "w": (0, 5), "e": (10, 5), "s": (5, 10)}.items():
        mark(img, x + dx, y + dy, DOT if name == filled else DOT_H, fill)
    return 15


def mouse_picture(img, x, y, fill=PARCH):
    body = poly_mask((12, 16), polys=[cham(0, 0, 12, 16, 3)])
    m = outline(body)
    d = ImageDraw.Draw(m)
    d.line((1, 6, 10, 6), fill=255)
    d.line((6, 1, 6, 6), fill=255)
    left = poly_mask((12, 16), rects=[(0, 0, 5, 6)])
    m = ImageChops.lighter(m, ImageChops.multiply(body, left))
    img.paste(fill, (x, y), m)
    return 12


def unbound_picture(img, x, y, fill=PARCH):
    m = outline(poly_mask((16, 16), polys=[cham(0, 0, 16, 16, 2)]))
    ImageDraw.Draw(m).line((3, 12, 12, 3), fill=255)
    img.paste(fill, (x, y), m)
    return 16


def prompt(img, d, x, y, picture, words, ground="dark", unavailable=False):
    """A button picture with a few words saying what it does. Returns its width."""
    col = (PARCH if ground == "dark" else INK)
    if unavailable:
        col = ASH if ground == "dark" else INK
        pw = unbound_picture(img, x, y, col) if picture is None else 0
        if picture is not None:
            m = outline(poly_mask((16, 16), polys=[cham(0, 0, 16, 16, 2)]))
            img.paste(col, (x, y), m)
            pw = 16
    elif picture == "mouse":
        pw = mouse_picture(img, x + 2, y, col) + 4
    elif picture in ("pad_s", "pad_e", "pad_w", "pad_n"):
        pw = pad_picture(img, x, y, picture[-1], col) + 1
    elif picture is None:
        pw = unbound_picture(img, x, y, col)
    else:
        pw = keycap(img, d, x, y, picture)
    tw = HAND.draw(img, x + pw + 4, y + 2, words, col, INK if ground == "dark" else None)
    return pw + 4 + tw


def prompt_row(img, d, x, y, items, ground="dark", gap=14):
    for it in items:
        x += prompt(img, d, x, y, it[0], it[1], ground, len(it) > 2 and it[2]) + gap
    return x


def bar(img, x, y, w, value, kind):
    """A value as a length in a Parchment trough. Each bar has its own end shape."""
    h = 7
    if kind == "vital":   # pointed end
        shape = [(0, 0), (w - 4, 0), (w - 1, 3), (w - 4, 6), (0, 6)]
        col, icon = MADDER, ICON_VITAL
    else:                 # swallow-tail end
        shape = [(0, 0), (w - 1, 0), (w - 4, 3), (w - 1, 6), (0, 6)]
        col, icon = WOAD, ICON_MAGIC
    body = poly_mask((w, h), polys=[shape])
    inner = ImageChops.subtract(body, outline(body))
    img.paste(INK, (x, y), body)
    img.paste(PARCH, (x, y), inner)
    cut = poly_mask((w, h), rects=[(0, 0, max(0, int(round((w - 2) * value))), h)])
    img.paste(col, (x, y), ImageChops.multiply(inner, cut))
    for q in (0.25, 0.5, 0.75):   # tick marks, so length is read without colour
        tx = x + 1 + int((w - 2) * q)
        img.putpixel((tx, y + 4), INK)
        img.putpixel((tx, y + 5), INK)
    return icon


ACTION = {
    "blade": dict(polys=[[(13, 0), (17, 6), (15, 17), (22, 17), (22, 20), (15, 20), (15, 25),
                          (11, 25), (11, 20), (4, 20), (4, 17), (11, 17), (9, 6)]]),
    "hammer": dict(rects=[(3, 2, 22, 11), (10, 11, 15, 25)]),
    "arrow": dict(polys=[[(13, 0), (23, 12), (16, 12), (16, 25), (10, 25), (10, 12), (3, 12)]]),
    "spark": dict(polys=[[(13, 0), (16, 10), (25, 13), (16, 16), (13, 25), (10, 16), (1, 13),
                          (10, 10)]]),
}
NOTCH = {"blade": [(26, 6), (11, 11), (26, 13)], "hammer": [(26, 3), (13, 7), (26, 9)],
         "arrow": [(26, 13), (12, 17), (26, 20)], "spark": [(26, 4), (13, 12), (20, 0)]}


def action_shape(img, x, y, kind, state, wind=0.6, fill=PARCH):
    """Ready is solid, winding up fills along one axis, spent is hollow, harmed is notched."""
    m = poly_mask((26, 26), **ACTION[kind])
    if state == "spent":
        m = outline(m)
    elif state == "winding":
        low = m.copy()
        ImageDraw.Draw(low).rectangle((0, 0, 25, int(26 * (1 - wind)) - 1), fill=0)
        m = ImageChops.lighter(outline(m), low)
    elif state == "harmed":
        ImageDraw.Draw(m).polygon(NOTCH[kind], fill=0)
    img.paste(fill, (x, y), m)


PORTRAIT = {
    "helm": dict(polys=[[(2, 31), (4, 25), (11, 22), (21, 22), (28, 25), (30, 31)],
                        [(5, 12), (27, 12), (24, 9), (8, 9)]],
                 rects=[(13, 17, 19, 23)], ellipses=[(10, 8, 22, 21), (10, 2, 22, 14)]),
    "hood": dict(polys=[[(16, 1), (23, 8), (25, 18), (29, 24), (31, 31), (1, 31), (3, 24),
                         (7, 18), (9, 8)]]),
    "knot": dict(polys=[[(6, 31), (8, 26), (13, 23), (19, 23), (24, 26), (26, 31)]],
                 rects=[(14, 18, 18, 24)], ellipses=[(10, 7, 22, 21), (13, 1, 19, 8)]),
    "brim": dict(polys=[[(1, 31), (4, 26), (11, 23), (21, 23), (28, 26), (31, 31)],
                        [(11, 11), (13, 2), (19, 2), (21, 11)],
                        [(10, 17), (22, 17), (20, 27), (16, 30), (12, 27)]],
                 ellipses=[(1, 9, 31, 14), (10, 9, 22, 21)]),
}


def portrait(img, d, x, y, kind):
    """A stand-in for a painted portrait: the outline it must read as, and no more."""
    d.rectangle((x, y, x + 33, y + 33), fill=INK)
    d.rectangle((x + 1, y + 1, x + 32, y + 32), fill=PARCH)
    m = poly_mask((32, 32), **PORTRAIT[kind])
    if kind == "hood":
        ImageDraw.Draw(m).ellipse((12, 9, 20, 20), fill=0)
        ImageDraw.Draw(m).polygon([(13, 16), (19, 16), (16, 22)], fill=0)
    img.paste(INK, (x + 1, y + 1), m)


HEROES = [("helm", "blade"), ("hood", "arrow"), ("knot", "spark"), ("brim", "hammer")]
PLATE_W, PLATE_H, PLATE_GAP = 92, 61, 2


def hero_plate(img, d, x, y, slot, vital, magic, state, wind=0.6):
    kind_p, kind_a = HEROES[slot]
    plate(d, x, y, PLATE_W, PLATE_H, ground=OAK)
    corner_pieces(d, x, y, PLATE_W, PLATE_H)
    portrait(img, d, x + 4, y + 4, kind_p)
    action_shape(img, x + 43, y + 8, kind_a, state, wind)
    keycap(img, d, x + PLATE_W - 20, y + 4, str(slot + 1))
    mark(img, x + 4, y + 41, bar(img, x + 14, y + 41, PLATE_W - 18, vital, "vital"), PARCH)
    mark(img, x + 4, y + 50, bar(img, x + 14, y + 50, PLATE_W - 18, magic, "magic"), PARCH)


def hero_row(img, d, states):
    total = 4 * PLATE_W + 3 * PLATE_GAP
    x = (W - total) // 2
    y = H - EDGE - PLATE_H
    for slot, (vital, magic, state) in enumerate(states):
        hero_plate(img, d, x + slot * (PLATE_W + PLATE_GAP), y, slot, vital, magic, state)
    return y


def oak_key(img, d, x, y, rows):
    """A key: a square, chamfered button in Oak carrying one Parchment mark."""
    d.polygon(cham(x, y, 16, 16, 2), fill=INK)
    d.polygon(cham(x + 1, y + 1, 14, 14, 2), fill=OAK)
    mark(img, x + (16 - len(rows[0])) // 2, y + (16 - len(rows)) // 2, rows, PARCH)


def map_plate(img, d):
    w = h = 76
    x, y = W - EDGE - w, EDGE
    plate(d, x, y, w, h, ground=PARCH, rim=OAK, rim_w=3)
    corner_pieces(d, x, y, w, h)
    ix, iy = x + 8, y + 8   # 60 by 60 of map
    walls = [[(4, 6), (26, 6), (26, 14)], [(34, 6), (56, 6), (56, 30), (48, 30)],
             [(4, 6), (4, 40), (16, 40)], [(24, 40), (40, 40), (40, 54), (56, 54), (56, 38)]]
    for wl in walls:
        d.line([(ix + px, iy + py) for px, py in wl], fill=INK, width=2)
    d.rectangle((ix + 30, iy + 20, ix + 34, iy + 24), outline=INK)          # the well
    d.rectangle((ix + 42, iy + 14, ix + 52, iy + 20), outline=INK)          # the pool
    for i in range(0, 20, 4):                                              # a path, dashed
        d.point((ix + 28 + (i // 4) % 2, iy + 44 + i // 2), fill=INK)
    d.polygon([(ix + 22, iy + 26), (ix + 26, iy + 36), (ix + 22, iy + 34), (ix + 18, iy + 36)],
              fill=MADDER, outline=INK)                                     # the party
    d.polygon([(ix + 30, iy - 1), (ix + 33, iy + 3), (ix + 27, iy + 3)], fill=INK)  # north
    oak_key(img, d, x + w - 34, y + h + 2, MARK_BOOK)
    oak_key(img, d, x + w - 16, y + h + 2, MARK_FIRE)


def worded_plate(img, d, cx, y, draw_fn, w, h=22):
    """A small Ink plate, centred on cx, for a prompt or a message over the world."""
    x = cx - w // 2
    plate(d, x, y, w, h, ground=INK, c=2)
    d.rectangle((x + 3, y + h - 3, x + w - 4, y + h - 3), fill=OAK)
    draw_fn(x)


# ---------------------------------------------------------------- pictures

def layer():
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    return img, ImageDraw.Draw(img)


def over(world_path, img, out_path):
    world = Image.open(world_path).convert("RGB").resize((W * SCALE, H * SCALE), Image.BILINEAR)
    big = img.resize((W * SCALE, H * SCALE), Image.NEAREST)
    world.paste(big, (0, 0), big)
    if out_path.endswith(".jpg"):
        world.save(out_path, quality=95, subsampling=0)
    else:
        world.save(out_path, optimize=True)


def flat(img, out_path):
    img.convert("RGB").resize((W * SCALE, H * SCALE), Image.NEAREST).save(out_path, optimize=True)


def picture_hud(shots, out):
    img, d = layer()
    top = hero_row(img, d, [(0.92, 0.40, "ready"), (0.70, 0.85, "winding"),
                            (0.55, 0.20, "spent"), (0.24, 0.66, "harmed")])
    map_plate(img, d)
    words = "The rope is frayed, but it holds."
    w = HAND.width(words) + 20
    worded_plate(img, d, W // 2, top - 28, lambda x: HAND.draw(img, x + 10, top - 24, words,
                                                                PARCH, INK), w)
    pw = 16 + 4 + HAND.width("Draw water") + 16
    worded_plate(img, d, W // 2, top - 58, lambda x: prompt(img, d, x + 8, top - 55, "E",
                                                            "Draw water"), pw)
    over(os.path.join(shots, "2_court.jpg"), img, os.path.join(out, "1_hud_exploring.jpg"))


def picture_panel(shots, out):
    img, d = layer()
    hero_row(img, d, [(0.92, 0.40, "ready"), (0.70, 0.85, "ready"),
                      (0.55, 0.20, "ready"), (0.24, 0.66, "ready")])
    map_plate(img, d)
    x, y, w, h = 354, 84, 236, 190
    plate(d, x, y, w, h, ground=INK, rim=OAK, rim_w=3)
    corner_pieces(d, x, y, w, h)
    ix, iy = x + 14, y + 13
    TITLE.draw(img, ix, iy, "Camp", PARCH, INK)
    studs(d, ix, x + w - 16, iy + 24)
    yy = READ.block(img, ix, iy + 32, "Dusk. The fire is lit, and there is food for three "
                    "nights.", w - 28, PARCH)
    yy += 2
    rows = [("Rest until dawn", "focus"), ("Rest one hour", "rest"),
            ("Keep watch in turns", "rest"), ("Mend gear", "unavail"), ("Break camp", "rest")]
    for text, state in rows:
        choice(img, d, ix - 6, yy, w - 16, text, state)
        yy += 17
    d.rectangle((ix, y + h - 31, x + w - 15, y + h - 31), fill=OAK)
    prompt_row(img, d, ix, y + h - 26, [("Enter", "Choose"), ("Esc", "Back")])
    over(os.path.join(shots, "3_camp.jpg"), img, os.path.join(out, "2_panel_camp.jpg"))


JOURNAL_TEXT = (
    "Old Tam at the marsh crossing will not put out until his steering oar is found. He "
    "swears it lay on the bank at dusk and was gone by first light.\n\n"
    "The reeds below the crossing are trampled flat, and something heavy was dragged "
    "toward the sluice.\n\n"
    "Tam offers passage for four, and his thanks.")


def picture_sheet(out):
    img, d = layer()
    d.rectangle((0, 0, W, H), fill=INK)
    plate(d, 6, 6, W - 12, H - 12, ground=PARCH, rim=OAK, rim_w=4, c=4)
    corner_pieces(d, 6, 6, W - 12, H - 12, c=4, s=5)
    lx, rx, mid = 28, 322, 304
    TITLE.draw(img, lx, 22, "Journal", INK)
    # tabs, across the head of the sheet
    tx = lx + 110
    tx += keycap(img, d, tx, 22, "Q") + 12
    for name, on in (("Errands", True), ("Notes", False), ("Places", False), ("People", False)):
        mark(img, tx, 27, DIAMOND if on else DIAMOND_H, INK)
        tw = HAND.draw(img, tx + 11, 24, name, INK)
        if on:
            d.rectangle((tx + 11, 40, tx + 11 + tw, 41), fill=INK)
        tx += tw + 26
    keycap(img, d, tx - 6, 22, "E")
    d.rectangle((lx, 48, W - 28, 48), fill=INK)
    for yy in range(58, H - 50, 6):                       # the stitched gutter
        d.rectangle((mid, yy, mid, yy + 2), fill=INK)
    # the list
    rows = [("The ferryman's oar", "focus", True), ("A letter for Harrow Mill", "rest", False),
            ("Lamp oil for the chapel", "rest", False), ("The tithe barn ledger", "rest", False),
            ("Wolves on the drove road", "rest", False), ("A debt in Cold Ashby", "unavail", None),
            ("The bell without a tongue", "rest", False), ("Salt for the winter", "rest", False),
            ("The surveyor's stakes", "rest", False)]
    yy = 58
    for text, state, chosen in rows:
        choice(img, d, lx - 6, yy, mid - lx - 6, text, state, "book", chosen)
        yy += 17
    mark(img, mid - 22, 58 + 2 * 17 + 5, PENNANT, INK)
    READ.block(img, lx, yy + 10, "A filled mark is the errand you follow. A barred one "
               "cannot be taken up yet, and the line below says why.", mid - lx - 16, INK)
    HAND.draw(img, lx, yy + 40, "Not before you have met the reeve.", INK)
    # the facing page
    TITLE.draw(img, rx, 60, "The Ferryman's Oar", INK)
    d.rectangle((rx, 84, W - 28, 84), fill=INK)
    yy = READ.block(img, rx, 94, JOURNAL_TEXT, W - 28 - rx, INK)
    yy += 6
    for text, done in (("Ask at the sluice house", True), ("Search the reed beds", False)):
        mark(img, rx, yy + 6, DIAMOND if done else DIAMOND_H, INK)
        HAND.draw(img, rx + 11, yy + 3, text, INK)
        yy += 17
    READ.block(img, rx, yy + 10, "Told at the marsh crossing on the third day out.",
               W - 28 - rx, INK)
    # the prompt row, at the foot of the sheet frame
    d.rectangle((lx, H - 44, W - 28, H - 44), fill=INK)
    prompt_row(img, d, lx, H - 38, [("Enter", "Follow this errand"), ("Esc", "Close"),
                                    ("F", "Set a mark")], ground="book", gap=18)
    flat(img, os.path.join(out, "3_sheet_journal.png"))


def caption(img, x, y, text):
    READ.draw(img, x, y, text, ASH)


def picture_kit(out):
    img, d = layer()
    d.rectangle((0, 0, W, H), fill=INK)
    x = 16
    caption(img, x, 10, "Title face. Capitals 16 units, lines 24 apart.")
    TITLE.draw(img, x, 22, "Saltmarsh Gate", PARCH)
    caption(img, x, 48, "Hand face. Capitals 12, lines 17 apart.")
    HAND.draw(img, x, 60, "Take the low road by the weir", PARCH)
    HAND.draw(img, x, 77, "Rest until dawn, then on", BRASS)
    sample = ("A plain iron key, cold to the hand. It fits no door you have met, and the "
              "smith at the ford would not say whose mark it bears.")
    caption(img, x, 100, "Reading face, Standard. Capitals 7, lines 11 apart.")
    y = READ.block(img, x, 111, sample, 296, PARCH)
    caption(img, x, y + 3, "Large. Capitals 10, lines 16 apart. A second drawing.")
    y = READ_L.block(img, x, y + 14, "A plain iron key, cold to the hand. It fits no door "
                     "you have met.", 296, PARCH)
    caption(img, x, y + 3, "Largest. Capitals 14, lines 22 apart. Standard, doubled.")
    y = READ_XL.block(img, x, y + 14, "A plain iron key, cold to the hand.", 296, PARCH)
    # bars and the action-state shape
    y = 252
    caption(img, x, y, "Bars and the action-state shape: ready, winding up, spent, harmed.")
    plate(d, x, y + 10, 296, 40, ground=OAK)
    mark(img, x + 6, y + 17, bar(img, x + 16, y + 17, 100, 0.7, "vital"), PARCH)
    mark(img, x + 6, y + 30, bar(img, x + 16, y + 30, 100, 0.45, "magic"), PARCH)
    for i, st in enumerate(("ready", "winding", "spent", "harmed")):
        action_shape(img, x + 134 + i * 40, y + 17, ("blade", "arrow", "spark", "hammer")[i], st)
    # prompts
    y = 308
    caption(img, x, y, "Prompts: keyboard, mouse, controller by position, not bound.")
    plate(d, x, y + 10, 296, 26, ground=INK, rim=None)
    d.rectangle((x, y + 10, x + 295, y + 10), fill=OAK)
    prompt_row(img, d, x + 6, y + 15, [("E", "Use"), ("mouse", "Strike"), ("pad_s", "Choose"),
                                       (None, "Wait")], gap=12)
    # states
    x = 336
    caption(img, x, 10, "A choice in each state, on a dark plate.")
    plate(d, x, 20, 288, 103, ground=INK, rim=OAK, rim_w=3)
    corner_pieces(d, x, 20, 288, 103)
    names = [("rest", "Rest"), ("focus", "Focused"), ("pressed", "Pressed"),
             ("unavail", "Unavailable"), ("unavail_focus", "Unavailable, with focus")]
    for i, (st, nm) in enumerate(names):
        choice(img, d, x + 10, 29 + i * 17, 150, "Break camp", st)
        READ.draw(img, x + 172, 35 + i * 17, nm, ASH)
    caption(img, x, 130, "The same, on a book ground.")
    plate(d, x, 140, 288, 103, ground=PARCH, rim=OAK, rim_w=3)
    corner_pieces(d, x, 140, 288, 103)
    for i, (st, nm) in enumerate(names):
        choice(img, d, x + 10, 149 + i * 17, 150, "Break camp", st, "book")
        READ.draw(img, x + 172, 155 + i * 17, nm, INK)
    caption(img, x, 252, "Toggle, stepper, slider.")
    plate(d, x, 262, 288, 72, ground=INK, rim=OAK, rim_w=3)
    corner_pieces(d, x, 262, 288, 72)
    choice(img, d, x + 10, 271, 268, "Plain lettering", "rest", chosen=False)
    choice(img, d, x + 10, 288, 268, "Text size", "focus")
    wl = HAND.width("Large")
    sx = x + 190
    d.polygon([(sx, 296), (sx + 5, 291), (sx + 5, 301)], fill=BRASS)
    HAND.draw(img, sx + 12, 291, "Large", BRASS, INK)
    d.polygon([(sx + 24 + wl, 296), (sx + 19 + wl, 291), (sx + 19 + wl, 301)], fill=BRASS)
    choice(img, d, x + 10, 305, 268, "Sound", "rest")
    bx = x + 150
    d.rectangle((bx, 311, bx + 110, 315), fill=PARCH, outline=INK)
    d.rectangle((bx + 1, 312, bx + 70, 314), fill=OAK)
    for i in range(0, 111, 11):
        d.point((bx + i, 317), fill=PARCH)
    d.polygon(cham(bx + 66, 307, 9, 13, 2), fill=PARCH)
    flat(img, os.path.join(out, "4_kit_sheet.png"))


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--fonts", required=True)
    ap.add_argument("--shots", required=True)
    ap.add_argument("--out", required=True)
    a = ap.parse_args()
    load_faces(a.fonts)
    os.makedirs(a.out, exist_ok=True)
    picture_hud(a.shots, a.out)
    picture_panel(a.shots, a.out)
    picture_sheet(a.out)
    picture_kit(a.out)
    print("interface mock-up: four pictures saved to", a.out)


if __name__ == "__main__":
    main()
