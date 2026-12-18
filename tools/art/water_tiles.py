"""Draw the waterfall's tiles (place pipeline story 030, lead ruling 5).

Both are original procedural images made here from the wrapped lattice noise of `ground_tiles.py`,
with no source image and no chance: the same bytes on every run. Both are RGBA, drawn by
`spatial_env_fall.gdshader`, whose tile carries its own cover in alpha.

  assets/art/world/tiles/fall.png  64 x 128 px. Falling water: vertical white streaks on blue-grey,
                                   broken along their length so a scroll down the sheet shows, the
                                   cover stronger in the streaks. The same at its left and right and
                                   top and bottom edges, so it repeats without a seam
                                   (`PlaceKitWaterfall`'s sheet, strands and run-in).
  assets/art/world/tiles/mist.png  64 x 64 px. A soft pale puff for the mist card at a fall's foot:
                                   its cover falls to nothing at every edge, so the card has no
                                   outline. Not a repeating tile: the card's texture runs 0 to 1.

Usage: python3 tools/art/water_tiles.py [tiles_dir]   (default assets/art/world/tiles)
"""

import math
import sys
from pathlib import Path

from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parent))
from ground_tiles import cloud, ease, mix, streak  # noqa: E402

FALL_SIZE = (64, 128)
MIST_SIZE = (64, 64)


def fall(u: float, v: float):
    """Colour and cover (0 to 1) of the fall tile at (u, v) in 0 to 1."""
    # Threads long down v: `streak` is long along its first coordinate, so v goes first.
    threads = 0.55 * streak(v, u, 2, 11, 211) + 0.45 * streak(v, u, 3, 23, 223)
    # Clots and gaps along the fall, so the sheet is seen to move when it scrolls.
    clots = cloud(u, v, 5, 2, 227)
    gaps = streak(v, u, 6, 7, 229)
    white = min(max((threads - 0.36) * 3.6, 0.0), 1.0) * (0.6 + 0.4 * clots)
    white = min(max(white + (clots - 0.45) * 0.6, 0.0), 1.0)
    c = mix((132.0, 160.0, 176.0), (178.0, 200.0, 210.0), gaps)
    c = mix(c, (250.0, 253.0, 254.0), white)
    cover = 0.5 + 0.2 * gaps + 0.5 * white
    return c, min(max(cover, 0.0), 1.0)


def mist(u: float, v: float):
    """Colour and cover of the mist puff: thickest low in its middle, nothing at its edges."""
    billow = cloud(u, v, 4, 3, 241)
    side = ease(min(max(1.0 - abs(u - 0.5) * 2.0, 0.0), 1.0))
    # v runs down the card: the puff thins upward over most of it and at its very foot.
    up = ease(min(max(v / 0.75, 0.0), 1.0))
    foot = ease(min(max((1.0 - v) / 0.18, 0.0), 1.0))
    cover = side * up * foot * (0.55 + 0.75 * billow)
    edge = min(u, 1.0 - u, v, 1.0 - v) * 16.0
    cover *= min(max(edge, 0.0), 1.0)
    c = mix((226.0, 234.0, 240.0), (252.0, 254.0, 255.0), billow)
    return c, min(max(cover, 0.0), 1.0)


TILES = [("fall", fall, FALL_SIZE), ("mist", mist, MIST_SIZE)]


def draw(paint, size) -> Image.Image:
    image = Image.new("RGBA", size)
    for y in range(size[1]):
        for x in range(size[0]):
            c, cover = paint((x + 0.5) / size[0], (y + 0.5) / size[1])
            rgb = tuple(int(round(min(max(k, 0.0), 255.0))) for k in c)
            image.putpixel((x, y), rgb + (int(round(cover * 255.0)),))
    return image


def main() -> None:
    tiles_dir = Path(sys.argv[1]) if len(sys.argv) > 1 else Path("assets/art/world/tiles")
    tiles_dir.mkdir(parents=True, exist_ok=True)
    for name, paint, size in TILES:
        draw(paint, size).save(tiles_dir / (name + ".png"))
        sys.stdout.write("%s.png\n" % name)


if __name__ == "__main__":
    main()
