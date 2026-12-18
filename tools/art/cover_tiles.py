"""Draw the stand-in tiles of the place kit's ground cover (place pipeline story 034 ruling 4).

All are original procedural images made here from sums of waves and fixed lists, with no source
image and no chance: the same bytes on every run. Each is 128 px, RGBA. The four card tiles have an
alpha of 0 or 255 (the cards are cut out at a threshold) and the top row of an image is the top of
its card; the two surface tiles are opaque and repeat.

  assets/art/world/foliage/grass_blades.png  a clump of grass: blades of several heights leaning
      out from a narrow foot.
  assets/art/world/foliage/flower_heads.png  a low patch of flowers: thin stems and a few leaves
      under small muted heads, pale yellow and dull violet.
  assets/art/world/foliage/reeds.png         a stand of reeds: tall thin stems, some with a dark
      seed head, and narrow leaves.
  assets/art/world/foliage/bush_leaves.png   a bush's leaves: a ragged cushion of small leaves
      with gaps.
  assets/art/world/foliage/bush_mound.png    the bush's solid mound under its cards: the leaf
      colour in a soft mottle, opaque.
  assets/art/world/foliage/pad_top.png       a lily pad's top: flat mottled green with faint
      veins, opaque.

The script prints each card tile's cover, the share of its pixels that are opaque: the `tile_cover`
figures of `tools/place/data/place_kit_cover_knobs.json`, which `kit_ground_cover_test.gd` holds to
the images.

Usage: python3 tools/art/cover_tiles.py [out_dir]
   (default assets/art/world/foliage)
"""

import math
import sys
from pathlib import Path

from PIL import Image

SIZE = 128
TAU = math.tau
GRASS = (92.0, 114.0, 64.0)
GRASS_DRY = (124.0, 126.0, 72.0)
STEM = (86.0, 106.0, 62.0)
PALE_YELLOW = (222.0, 206.0, 122.0)
DULL_VIOLET = (156.0, 124.0, 180.0)
REED = (112.0, 116.0, 70.0)
REED_HEAD = (74.0, 54.0, 40.0)
BUSH = (72.0, 96.0, 56.0)
MOUND = (66.0, 88.0, 52.0)
PAD = (92.0, 118.0, 72.0)
# A cut pixel keeps a colour near the tiles', so a filtered edge has no dark rim.
CUT = (84, 104, 60, 0)
# Each blade: foot (u from -1 to 1), lean at the tip (u), height (share of the card), half width at
# the foot (u), and whether it is a dry blade.
GRASS_BLADES = [(-0.30, -0.52, 0.72, 0.075, 0), (-0.22, -0.20, 0.95, 0.07, 0), (-0.12, 0.10, 0.84, 0.08, 1),
                (-0.04, -0.34, 0.60, 0.07, 0), (0.03, 0.02, 1.00, 0.075, 0), (0.10, 0.36, 0.78, 0.08, 0),
                (0.18, 0.62, 0.64, 0.07, 1), (0.26, 0.22, 0.90, 0.07, 0), (-0.36, -0.74, 0.46, 0.065, 0),
                (0.34, 0.80, 0.50, 0.065, 0), (0.0, -0.12, 0.70, 0.09, 0), (-0.16, -0.60, 0.40, 0.06, 1),
                (0.14, 0.50, 0.42, 0.06, 0)]
# Each flower: foot u, tip u, height, head radius (u), colour (0 yellow, 1 violet).
FLOWERS = [(-0.62, -0.74, 0.62, 0.085, 0), (-0.34, -0.30, 0.90, 0.09, 1), (-0.08, -0.12, 0.70, 0.08, 0),
           (0.16, 0.26, 0.94, 0.09, 0), (0.40, 0.46, 0.66, 0.085, 1), (0.66, 0.80, 0.80, 0.08, 0),
           (-0.84, -0.90, 0.40, 0.07, 1), (0.02, 0.56, 0.44, 0.07, 1)]
FLOWER_LEAVES = [(-0.70, -0.94, 0.34, 0.06, 0), (-0.40, -0.56, 0.42, 0.065, 0), (-0.10, 0.10, 0.36, 0.06, 0),
                 (0.22, 0.04, 0.46, 0.065, 0), (0.50, 0.70, 0.38, 0.06, 0), (0.74, 0.94, 0.30, 0.055, 0),
                 (-0.24, -0.02, 0.28, 0.055, 0), (0.36, 0.30, 0.30, 0.055, 0)]
# Each reed: foot u, lean, height, half width, head (0 none, 1 a seed head under the tip).
REEDS = [(-0.66, -0.80, 0.82, 0.05, 0), (-0.48, -0.44, 0.97, 0.045, 1), (-0.30, -0.40, 0.74, 0.05, 0),
         (-0.14, -0.10, 1.00, 0.045, 1), (0.04, 0.16, 0.86, 0.05, 0), (0.22, 0.20, 0.95, 0.045, 1),
         (0.40, 0.56, 0.78, 0.05, 0), (0.58, 0.62, 0.92, 0.045, 0), (0.74, 0.90, 0.66, 0.05, 0),
         (-0.80, -0.96, 0.56, 0.05, 0), (-0.02, -0.30, 0.58, 0.055, 0), (0.30, 0.70, 0.52, 0.055, 0)]
REED_HEAD_LENGTH = 0.13
REED_HEAD_HALF = 0.055


def tooth(t: float) -> float:
    """A ragged edge from 0 to 1 along `t` (in teeth), the same on every run."""
    return 0.5 + 0.3 * math.sin(TAU * t) + 0.2 * math.sin(TAU * (2.7 * t + 0.31))


def shade(u: float, v: float) -> float:
    return 1.0 + 0.14 * math.sin(TAU * (7 * u + 3 * v)) + 0.09 * math.sin(TAU * (5 * v - 11 * u)) \
        + 0.07 * math.sin(TAU * 19 * u)


def blade(u: float, h: float, row, taper: float = 0.8):
    """Whether (u, h) lies on the blade `row`, h the height from the card's foot (0 to 1)."""
    foot, tip, height, half, _ = row
    if h > height:
        return False
    along = h / height
    middle = foot + (tip - foot) * along * along
    return abs(u - middle) < half * (1.0 - along) ** taper + 0.012


def grass_blades(u: float, v: float):
    h = 1.0 - v
    for row in GRASS_BLADES:
        if blade(u, h, row):
            base = GRASS_DRY if row[4] else GRASS
            k = 0.72 + 0.4 * h
            return tuple(c * k for c in base)
    return None


def flower_heads(u: float, v: float):
    h = 1.0 - v
    for foot, tip, height, radius, colour in FLOWERS:
        du = u - tip
        dh = (h - (height - radius * 0.5)) * 2.0
        if du * du + dh * dh < radius * radius * (0.8 + 0.3 * tooth(5 * math.atan2(dh, du) / TAU)):
            return DULL_VIOLET if colour else PALE_YELLOW
    for foot, tip, height, radius, colour in FLOWERS:
        if blade(u, h, (foot, tip, height - radius * 0.5, 0.022, 0), 0.2):
            return STEM
    for row in FLOWER_LEAVES:
        if blade(u, h, row):
            return tuple(c * (0.75 + 0.5 * h) for c in GRASS)
    return None


def reeds(u: float, v: float):
    h = 1.0 - v
    for foot, tip, height, half, head in REEDS:
        if not head:
            continue
        top = height - 0.03
        along = (top - REED_HEAD_LENGTH * 0.5) / height
        middle = foot + (tip - foot) * along * along
        dh = (h - (top - REED_HEAD_LENGTH * 0.5)) / (REED_HEAD_LENGTH * 0.5)
        du = (u - middle) / REED_HEAD_HALF
        if du * du + dh * dh < 1.0:
            return REED_HEAD
    for row in REEDS:
        if blade(u, h, row, 0.45):
            k = 0.7 + 0.4 * h
            return tuple(c * k for c in REED)
    return None


def bush_leaves(u: float, v: float):
    y = (v - 0.52) * 2.0
    angle = math.atan2(y, u)
    edge = 0.74 + 0.24 * tooth(angle / TAU * 17)
    if (u * u + y * y * 1.25) ** 0.5 >= edge:
        return None
    gap = math.sin(TAU * (3.1 * u + 1.7 * v)) * math.sin(TAU * (2.3 * v - 2.9 * u + 0.2)) \
        + 0.5 * math.sin(TAU * (7.3 * u + 6.1 * v))
    if gap > 0.92:
        return None
    k = 0.8 + 0.3 * (1.0 - v) + 0.12 * math.sin(TAU * (6.0 * u - 5.0 * v))
    return tuple(c * k for c in BUSH)


def bush_mound(u: float, v: float):
    k = 0.9 + 0.14 * math.sin(TAU * (3 * u + 2 * v)) * math.sin(TAU * (2 * v - 1.5 * u))
    return tuple(c * k for c in MOUND)


def pad_top(u: float, v: float):
    vein = abs(math.sin(TAU * (2.0 * u + 1.0 * v))) ** 12 + abs(math.sin(TAU * (1.0 * u - 2.0 * v))) ** 12
    k = 0.96 + 0.08 * math.sin(TAU * (1.5 * u + 1 * v)) - 0.12 * min(vein, 1.0)
    return tuple(c * k for c in PAD)


def draw(colour_at, shaded: bool = True) -> Image.Image:
    image = Image.new("RGBA", (SIZE, SIZE), CUT)
    for y in range(SIZE):
        for x in range(SIZE):
            u = (x + 0.5) / SIZE * 2.0 - 1.0
            v = (y + 0.5) / SIZE
            colour = colour_at(u, v)
            if colour is None:
                continue
            k = shade(u, v) if shaded else 1.0
            image.putpixel((x, y), tuple(max(0, min(255, round(c * k))) for c in colour) + (255,))
    return image


def cover(image: Image.Image) -> float:
    alpha = image.getchannel("A").tobytes()
    return sum(1 for value in alpha if value >= 128) / (SIZE * SIZE)


def main() -> int:
    out = Path(sys.argv[1]) if len(sys.argv) > 1 else Path("assets/art/world/foliage")
    tiles = {"grass_blades": draw(grass_blades), "flower_heads": draw(flower_heads), "reeds": draw(reeds),
             "bush_leaves": draw(bush_leaves), "bush_mound": draw(bush_mound, False), "pad_top": draw(pad_top, False)}
    for name, image in tiles.items():
        image.save(out / (name + ".png"))
        sys.stdout.write("%s cover %.4f\n" % (name, cover(image)))
    return 0


if __name__ == "__main__":
    sys.exit(main())
