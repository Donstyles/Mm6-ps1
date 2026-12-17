"""Draw the two stand-in bark tiles of the place kit's trees (place pipeline story 032 ruling 14).

Both are original procedural images made here from sums of waves, with no source image and no
chance: the same bytes on every run.

  assets/art/world/tiles/birch_bark.png  128 px, 1 m. Pale bark, mean (209, 204, 189), the birch
      row's `trunk_colour` in `tools/place/data/place_kit_tree_knobs.json`, with a slow vertical
      mottle and short dark horizontal lenticels that tile on both axes.
  assets/art/world/tiles/oak_bark.png    128 px, 1 m. Dark furrowed bark, mean (61, 48, 38), the
      broadleaf row's `trunk_colour`: vertical ridges that wander a little and tile on both axes.

Usage: python3 tools/art/bark_tiles.py [out_dir]   (default assets/art/world/tiles)
"""

import math
import sys
from pathlib import Path

from PIL import Image

SIZE = 128
BIRCH_MEAN = (209.0, 204.0, 189.0)
OAK_MEAN = (61.0, 48.0, 38.0)
# Each lenticel: middle x, middle y, half length, half height, in pixels.
LENTICELS = [(14, 9, 11, 1.2), (70, 21, 16, 1.6), (112, 30, 9, 1.0), (38, 44, 13, 1.4), (92, 58, 18, 1.8),
             (8, 70, 8, 1.0), (56, 83, 12, 1.3), (118, 92, 10, 1.2), (26, 104, 15, 1.6), (80, 117, 11, 1.1)]
LENTICEL_DARK = 0.42
TAU = math.tau


def wrap(d: float) -> float:
    """The distance `d` on a tile that repeats every SIZE pixels."""
    d = abs(d) % SIZE
    return min(d, SIZE - d)


def birch_value(x: int, y: int) -> float:
    u = x / SIZE
    v = y / SIZE
    value = 1.0 + 0.035 * math.sin(TAU * (2 * u + v)) + 0.025 * math.sin(TAU * (5 * v + 0.3)) \
        + 0.015 * math.sin(TAU * (9 * u - 3 * v))
    for cx, cy, half_length, half_height in LENTICELS:
        dx = wrap(x - cx) / half_length
        dy = wrap(y - cy) / half_height
        reach = dx * dx + dy * dy
        if reach < 1.0:
            value -= LENTICEL_DARK * (1.0 - reach)
    return value


def oak_value(x: int, y: int) -> float:
    u = x / SIZE
    v = y / SIZE
    wander = 0.035 * math.sin(TAU * (2 * v + 0.2)) + 0.02 * math.sin(TAU * (5 * v))
    ridge = math.sin(TAU * 7 * (u + wander))
    furrow = max(0.0, -ridge) ** 1.5
    return 1.0 + 0.16 * max(0.0, ridge) - 0.5 * furrow + 0.05 * math.sin(TAU * (3 * u + 11 * v)) \
        + 0.04 * math.sin(TAU * (13 * v - 2 * u))


def draw(value_at, mean) -> Image.Image:
    values = [[value_at(x, y) for x in range(SIZE)] for y in range(SIZE)]
    total = sum(sum(row) for row in values) / (SIZE * SIZE)
    image = Image.new("RGB", (SIZE, SIZE))
    for y in range(SIZE):
        for x in range(SIZE):
            k = values[y][x] / total
            image.putpixel((x, y), tuple(max(0, min(255, round(c * k))) for c in mean))
    return image


def main() -> int:
    out = Path(sys.argv[1]) if len(sys.argv) > 1 else Path("assets/art/world/tiles")
    draw(birch_value, BIRCH_MEAN).save(out / "birch_bark.png")
    draw(oak_value, OAK_MEAN).save(out / "oak_bark.png")
    return 0


if __name__ == "__main__":
    sys.exit(main())
