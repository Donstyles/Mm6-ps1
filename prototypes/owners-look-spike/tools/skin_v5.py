# PROTOTYPE - NOT FOR PRODUCTION
# Makes skin v5 (the art director's judgement 1, section B v5 and section E) from the present
# 128-pixel sheet, and prints each field's mean value before and after. Run from anywhere:
#   python3 prototypes/owners-look-spike/tools/skin_v5.py
# With --m it makes skin M instead (judgement 2, section 1: between v0 and v5), written as
# model/crea_needlejaw_a_128_m.png; v5 is left on disk.
# Fields are found by colour on the sheet (the model's UV islands are scattered): the teeth are the
# pale margin (x or y 120 and over, where the teeth's triangles sample); the eye is the few pale
# specks inside the sheet; the belly is the grey; the legs and dark marks are the dark olive; the
# rest is the green field. Values are display values, 0 to 1, as luma (0.299 R + 0.587 G + 0.114 B).
import os
import math
import sys
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
SRC = os.path.join(HERE, '..', 'model', 'crea_needlejaw_a_128.png')
OUT = os.path.join(HERE, '..', 'model', 'crea_needlejaw_a_128_v5.png')
GRIT = os.path.join(HERE, '..', 'textures', 'rubble.png')

GREEN_MEAN = 0.41      # the green field's mean, after
CHROMA_KEEP = 0.67     # its chroma cut by about a third
LEGS_MIN = 0.33        # the dark olive (legs, back and dark marks; the largest field): 0.30 or more asked, 0.35 for the value floor
BELLY_MEAN = 0.62      # the belly: 0.65 or under
TEETH = 0.76           # teeth: 0.78 or under, and the lightest thing
CAP = 0.80             # no texel over this
EYE = 0.07             # the eye: a dark socket
GRIT_AMP = 0.035       # low-contrast grit in the fields (+/- in value)
EDGE = 2               # texels over which the belly's edge is broken
LEGS_MEAN = None       # v5: the dark field is floored at LEGS_MIN + 0.02; M: moved to this mean instead

if '--m' in sys.argv:
    # skin M's field means (judgement 2): green 0.34, legs and back 0.27, belly 0.52, teeth 0.76,
    # eye 0.10, chroma kept 0.80. The set values below land the measured means on those (the belly's
    # broken edge and the clamps move a mean by a little).
    OUT = os.path.join(HERE, '..', 'model', 'crea_needlejaw_a_128_m.png')
    GREEN_MEAN = 0.33
    CHROMA_KEEP = 0.80
    LEGS_MEAN = 0.27
    BELLY_MEAN = 0.533
    TEETH = 0.76
    EYE = 0.082


def luma(c):
    return 0.299 * c[0] + 0.587 * c[1] + 0.114 * c[2]


def classify(px, w, h):
    cls = {}
    for y in range(h):
        for x in range(w):
            r, g, b = [v / 255.0 for v in px[x, y]]
            L = luma((r, g, b))
            sat = max(r, g, b) - min(r, g, b)
            if x >= 120 or y >= 120:
                cls[x, y] = 'teeth'
            elif L > 0.6:
                cls[x, y] = 'eye'
            elif sat < 0.07 and L > 0.33:
                cls[x, y] = 'belly'
            elif L < 0.215:
                cls[x, y] = 'dark'
            else:
                cls[x, y] = 'green'
    return cls


def set_luma(rgb, target, chroma_keep=1.0):
    L = luma(rgb)
    grey = (L, L, L)
    c = [grey[i] + (rgb[i] - grey[i]) * chroma_keep for i in range(3)]
    d = target - luma(c)
    return [min(max(v + d, 0.0), 1.0) for v in c]


def stats(img, cls):
    px = img.load()
    acc = {}
    for k, c in cls.items():
        v = luma([q / 255.0 for q in px[k]])
        a = acc.setdefault(c, [0.0, 0, 1.0, 0.0])
        a[0] += v
        a[1] += 1
        a[2] = min(a[2], v)
        a[3] = max(a[3], v)
    return {c: (a[0] / a[1], a[1], a[2], a[3]) for c, a in acc.items()}


def rnd(x, y, s):
    # a fixed hash, so the sheet is the same every run
    n = (x * 374761393 + y * 668265263 + s * 2147483647) & 0xFFFFFFFF
    n = (n ^ (n >> 13)) * 1274126177 & 0xFFFFFFFF
    return ((n ^ (n >> 16)) & 0xFFFF) / 65535.0


def main():
    src = Image.open(SRC).convert('RGB')
    w, h = src.size
    px = src.load()
    cls = classify(px, w, h)
    before = stats(src, cls)
    # the field means now, so each field moves by its own offset and keeps its own texture
    out = Image.new('RGB', (w, h))
    op = out.load()
    grit = Image.open(GRIT).convert('L').resize((w, h), Image.BILINEAR)
    gp = grit.load()
    gm = sum(gp[x, y] for y in range(h) for x in range(w)) / (w * h) / 255.0
    # the belly's edge broken: a belly texel within EDGE of the green takes the green's place by
    # chance (likelier at the edge), and a green texel beside the belly the belly's
    def near(x, y, want):
        best = 99
        for dy in range(-EDGE, EDGE + 1):
            for dx in range(-EDGE, EDGE + 1):
                q = (x + dx, y + dy)
                if q in cls and cls[q] == want:
                    best = min(best, max(abs(dx), abs(dy)))
        return best
    final = dict(cls)
    for (x, y), c in cls.items():
        if c == 'belly':
            n = near(x, y, 'green')
            if n <= EDGE and rnd(x, y, 1) < 0.5 * (EDGE + 1 - n) / (EDGE + 1):
                final[x, y] = 'green'
        elif c == 'green':
            n = near(x, y, 'belly')
            if n <= EDGE and rnd(x, y, 2) < 0.4 * (EDGE + 1 - n) / (EDGE + 1):
                final[x, y] = 'belly'
    for (x, y), c in final.items():
        rgb = [v / 255.0 for v in px[x, y]]
        src_c = cls[x, y]
        g = (gp[x, y] / 255.0 - gm) * 2.0 * GRIT_AMP
        if c == 'teeth':
            new = set_luma(rgb, TEETH)
        elif c == 'eye':
            new = set_luma(rgb, EYE, 0.3)
        elif c == 'belly':
            base = rgb if src_c == 'belly' else [before['belly'][0]] * 3
            new = set_luma(base, BELLY_MEAN + (luma(base) - before['belly'][0]) + g, 0.8)
        elif c == 'dark' and LEGS_MEAN is not None:
            new = set_luma(rgb, luma(rgb) + (LEGS_MEAN - before['dark'][0]) + g, 0.9)
        elif c == 'dark':
            new = set_luma(rgb, max(LEGS_MIN + 0.02, luma(rgb) + (LEGS_MIN + 0.02 - before["dark"][0])) + g, 1.0)
        else:
            base = rgb if src_c == 'green' else px[x - 1 if x > 0 else x, y]
            base = [v / 255.0 for v in base] if src_c != 'green' else base
            new = set_luma(base, GREEN_MEAN + (luma(base) - before['green'][0]) + g, CHROMA_KEEP)
        new = [min(v, CAP) for v in new]
        op[x, y] = tuple(int(round(v * 255)) for v in new)
    # the eye (final pass): a soft dark oval about 3.5 texels wide round each group of eye specks,
    # fading into the skin over about two texels, so no hard-edged square shows close up
    # (it was the specks plus a dark 3 by 3 ring)
    specks = [q for q, c in cls.items() if c == 'eye']
    groups = []
    for q in specks:
        for gr in groups:
            if any(abs(q[0] - o[0]) <= 3 and abs(q[1] - o[1]) <= 3 for o in gr):
                gr.append(q)
                break
        else:
            groups.append([q])
    for gr in groups:
        cx = sum(q[0] for q in gr) / len(gr) + 0.0
        cy = sum(q[1] for q in gr) / len(gr) + 0.0
        for ey in range(int(cy) - 4, int(cy) + 6):
            for ex in range(int(cx) - 4, int(cx) + 6):
                q = (ex, ey)
                if q not in cls or cls[q] == 'teeth':
                    continue
                d = math.hypot((ex - cx) / 1.75, (ey - cy) / 1.35)   # 3.5 by 2.7 texels across the core
                t = min(max((d - 0.55) / (1.9 - 0.55), 0.0), 1.0)
                wt = 1.0 - t * t * (3.0 - 2.0 * t)
                if wt <= 0.0:
                    continue
                r = [v / 255.0 for v in op[q]]
                if cls[q] == 'eye':
                    r = set_luma(r, 0.30, 0.3)     # the pale speck first taken to a skin-dark tone
                dark = set_luma(r, EYE, 0.3)
                mix = [dark[i] * wt + r[i] * (1.0 - wt) for i in range(3)]
                op[q] = tuple(int(round(min(max(v, 0.0), 1.0) * 255)) for v in mix)
    out.save(OUT)
    after = stats(out, cls)
    print('field      texels  before mean (min-max)    after mean (min-max)')
    for c in ['green', 'dark', 'belly', 'teeth', 'eye']:
        b = before[c]
        a = after[c]
        print('%-9s %6d   %.3f (%.3f-%.3f)      %.3f (%.3f-%.3f)' % (c, b[1], b[0], b[2], b[3], a[0], a[2], a[3]))
    allv = [luma([q / 255.0 for q in op[x, y]]) for y in range(h) for x in range(w)]
    print('whole sheet: before mean %.3f max %.3f; after mean %.3f max %.3f' % (
        sum(luma([q / 255.0 for q in px[x, y]]) for y in range(h) for x in range(w)) / (w * h),
        max(luma([q / 255.0 for q in px[x, y]]) for y in range(h) for x in range(w)),
        sum(allv) / len(allv), max(allv)))
    print('wrote', OUT)


main()
