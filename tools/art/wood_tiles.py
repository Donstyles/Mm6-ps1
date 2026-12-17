"""Draw the stand-in card tiles of the place kit's firs, pines and bare trees (place pipeline story 033 ruling 2).

All are original procedural images made here from sums of waves and fixed lists, with no source
image and no chance: the same bytes on every run. Each is 128 px, RGBA, its alpha 0 or 255 (the
cards are cut out at a threshold). The top row of an image is the top of its card.

  assets/art/world/foliage/fir_bough.png   one tier of a fir: a skirt of needles, narrow at the
      trunk above and wide below, its lower edge ragged.
  assets/art/world/foliage/pine_clump.png  a pine's needle clump: a flat cushion, ragged all round.
  assets/art/world/foliage/fir_far.png     a whole fir for a far card: a trunk's foot under tiers.
  assets/art/world/foliage/pine_far.png    a whole pine for a far card: a bare trunk under a top
      cluster of cushions.
  assets/art/world/foliage/bare_far.png    a whole bare tree for a far card: a trunk forking four
      times into thin branches, no leaf.

The script prints each tile's cover, the share of its pixels that are opaque: the `*_cover` figures
of `tools/place/data/place_kit_tree_knobs.json`, which `kit_conifers_test.gd` holds to the images.

It also draws assets/art/world/tiles/dirt_path.png (story 033 ruling 12): trodden earth for the
ground of a dirt road, dark and opaque, the same at its left and right and top and bottom edges so
it repeats without a seam.

Usage: python3 tools/art/wood_tiles.py [out_dir] [tiles_dir]
   (defaults assets/art/world/foliage and assets/art/world/tiles)
"""

import math
import sys
from pathlib import Path

from PIL import Image, ImageDraw

SIZE = 128
TAU = math.tau
FIR_GREEN = (38.0, 58.0, 47.0)
PINE_GREEN = (50.0, 70.0, 46.0)
FAR_FIR = (44.0, 60.0, 54.0)
FAR_PINE = (54.0, 68.0, 54.0)
BARK = (58.0, 46.0, 38.0)
BARE = (46.0, 39.0, 35.0)
DIRT = (74.0, 60.0, 46.0)
# The far fir's tiers and where its skirt ends, as a share of the card's height from the top.
FAR_FIR_TIERS = 7
FAR_FIR_SKIRT = 0.84
# The far pine's cushions: middle u (-1 to 1), middle v, half width, half height.
PINE_CUSHIONS = [(0.0, 0.07, 0.42, 0.055), (-0.38, 0.15, 0.5, 0.06), (0.36, 0.2, 0.55, 0.06),
                 (-0.1, 0.26, 0.4, 0.05), (0.42, 0.31, 0.3, 0.04), (-0.5, 0.3, 0.26, 0.035)]
PINE_BARE_TO = 0.3
# The far bare tree: forks, the turn of each fork's two arms in degrees, each arm's length as a
# share of its parent's, and the trunk's and the thinnest twig's width in pixels.
BARE_LEVELS = 5
BARE_TURNS = [(-34.0, 27.0), (-22.0, 38.0), (-41.0, 19.0), (-27.0, 31.0), (-36.0, 24.0), (-18.0, 43.0)]
BARE_SHRINK = 0.7
BARE_TRUNK_PX = 5.0
BARE_TWIG_PX = 1.2
BARE_TRUNK_SHARE = 0.36


def tooth(t: float) -> float:
    """A ragged edge from 0 to 1 along `t` (in teeth), the same on every run."""
    return 0.5 + 0.3 * math.sin(TAU * t) + 0.2 * math.sin(TAU * (2.7 * t + 0.31))


def shade(u: float, v: float) -> float:
    return 1.0 + 0.16 * math.sin(TAU * (9 * u + 3 * v)) + 0.1 * math.sin(TAU * (4 * v - 13 * u)) \
        + 0.08 * math.sin(TAU * 23 * u)


def fir_bough(u: float, v: float):
    half = (0.1 + 0.9 * v ** 0.85) * (0.86 + 0.14 * tooth(11 * v))
    low = 1.0 - 0.2 * tooth(7 * u + 0.4) - 0.12 * abs(u)
    if abs(u) < half and v < low:
        return FIR_GREEN
    return None


def pine_clump(u: float, v: float):
    y = (v - 0.5) * 2.0
    angle = math.atan2(y, u)
    edge = 0.72 + 0.26 * tooth(angle / TAU * 13)
    if (u * u + y * y * 1.7) ** 0.5 < edge:
        return PINE_GREEN
    return None


def fir_far(u: float, v: float):
    if v < FAR_FIR_SKIRT:
        up = v / FAR_FIR_SKIRT
        step = up * FAR_FIR_TIERS
        within = step - math.floor(step)
        half = 0.96 * up ** 0.9 * (0.66 + 0.34 * within) * (0.9 + 0.1 * tooth(31 * v + 3 * u))
        if abs(u) < max(half, 0.02):
            return FAR_FIR
    if v >= FAR_FIR_SKIRT and abs(u) < 0.05:
        return BARK
    return None


def pine_far(u: float, v: float):
    for cu, cv, half_w, half_h in PINE_CUSHIONS:
        du = (u - cu) / half_w
        dv = (v - cv) / half_h
        angle = math.atan2(dv, du)
        if (du * du + dv * dv) ** 0.5 < 0.78 + 0.22 * tooth(angle / TAU * 9 + cu):
            return FAR_PINE
    lean = 0.06 * math.sin(TAU * 0.4 * v)
    if v > 0.08 and abs(u - lean) < 0.03 + 0.03 * v:
        return BARK
    return None


def draw(colour_at) -> Image.Image:
    image = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    for y in range(SIZE):
        for x in range(SIZE):
            u = (x + 0.5) / SIZE * 2.0 - 1.0
            v = (y + 0.5) / SIZE
            colour = colour_at(u, v)
            if colour is None:
                # A cut pixel keeps a colour near the tile's, so a filtered edge has no dark rim.
                image.putpixel((x, y), (44, 52, 44, 0))
                continue
            k = shade(u, v)
            image.putpixel((x, y), tuple(max(0, min(255, round(c * k))) for c in colour) + (255,))
    return image


def bare_far() -> Image.Image:
    mask = Image.new("L", (SIZE, SIZE), 0)
    pen = ImageDraw.Draw(mask)

    def limb(x: float, y: float, angle: float, length: float, level: int, turn: int) -> None:
        width = BARE_TRUNK_PX + (BARE_TWIG_PX - BARE_TRUNK_PX) * level / (BARE_LEVELS - 1)
        bend = angle + (4.0 if turn % 2 else -4.0)
        mx = x + math.sin(math.radians(bend)) * length * 0.5
        my = y - math.cos(math.radians(bend)) * length * 0.5
        ex = x + math.sin(math.radians(angle)) * length
        ey = y - math.cos(math.radians(angle)) * length
        pen.line([(x, y), (mx, my), (ex, ey)], fill=255, width=max(1, round(width)))
        if level + 1 >= BARE_LEVELS:
            return
        left, right = BARE_TURNS[(turn + level) % len(BARE_TURNS)]
        limb(ex, ey, angle + left, length * BARE_SHRINK, level + 1, turn * 2 + 1)
        limb(ex, ey, angle + right, length * BARE_SHRINK, level + 1, turn * 2 + 2)

    limb(SIZE * 0.5, SIZE, 0.0, SIZE * BARE_TRUNK_SHARE, 0, 0)
    image = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    for y in range(SIZE):
        for x in range(SIZE):
            if mask.getpixel((x, y)) >= 128:
                k = shade(x / SIZE, y / SIZE)
                image.putpixel((x, y), tuple(max(0, min(255, round(c * k))) for c in BARE) + (255,))
            else:
                image.putpixel((x, y), (44, 40, 36, 0))
    return image


def dirt_path() -> Image.Image:
    """Trodden earth: whole waves across the tile both ways, so its edges meet themselves."""
    image = Image.new("RGB", (SIZE, SIZE))
    for y in range(SIZE):
        for x in range(SIZE):
            u = x / SIZE
            v = y / SIZE
            k = 1.0 + 0.1 * math.sin(TAU * (3 * u + 2 * v)) + 0.08 * math.sin(TAU * (7 * v - 5 * u)) \
                + 0.07 * math.sin(TAU * (13 * u + 11 * v)) + 0.05 * math.sin(TAU * (29 * u - 17 * v))
            image.putpixel((x, y), tuple(max(0, min(255, round(c * k))) for c in DIRT))
    return image


def cover(image: Image.Image) -> float:
    alpha = image.getchannel("A").tobytes()
    return sum(1 for value in alpha if value >= 128) / (SIZE * SIZE)


def main() -> int:
    out = Path(sys.argv[1]) if len(sys.argv) > 1 else Path("assets/art/world/foliage")
    tiles = {"fir_bough": draw(fir_bough), "pine_clump": draw(pine_clump), "fir_far": draw(fir_far),
             "pine_far": draw(pine_far), "bare_far": bare_far()}
    for name, image in tiles.items():
        image.save(out / (name + ".png"))
        sys.stdout.write("%s cover %.4f\n" % (name, cover(image)))
    tiles_dir = Path(sys.argv[2]) if len(sys.argv) > 2 else Path("assets/art/world/tiles")
    dirt_path().save(tiles_dir / "dirt_path.png")
    return 0


if __name__ == "__main__":
    sys.exit(main())
