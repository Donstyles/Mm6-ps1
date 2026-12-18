"""Draw the ground tiles of the place pipeline's blended terrain (place pipeline story 029, lead ruling 1).

All are original procedural images made here from wrapped lattice noise, wrapped cell patterns and
fixed lists, with no source image and no chance: the same bytes on every run. Each is 64 px, RGB,
small, soft and muted, and the same at its left and right and top and bottom edges, so it repeats
without a seam. `tools/place/data/place_ground_look.json` names one a ground kind.

  assets/art/world/tiles/ground_grass.png      short mixed grass, mottled.
  assets/art/world/tiles/ground_dirt_road.png  trodden earth with a few pale stones.
  assets/art/world/tiles/ground_flagstone.png  irregular grey flags with dark joints.
  assets/art/world/tiles/ground_mud.png        wet dark mud with paler pools (the beds under water).
  assets/art/world/tiles/ground_rock.png       grey rock, banded, with soft dark seams and a little lichen.
  assets/art/world/tiles/ground_stone.png      worn dressed stone, pale and even.
  assets/art/world/tiles/ground_earth.png      bare brown earth, crumbly.
  assets/art/world/tiles/ground_wood.png       weathered planks along x.
  assets/art/world/tiles/water.png             still water under an overcast sky: muted blue-grey
                                               (mean about 62, 78, 80) with soft lighter streaks
                                               along x (place pipeline story 027's fix, rulings 3
                                               and 11; `PlaceBuilder.water`'s tile).

Usage: python3 tools/art/ground_tiles.py [tiles_dir]   (default assets/art/world/tiles)
"""

import math
import sys
from pathlib import Path

from PIL import Image

SIZE = 64


def lattice(ix: int, iy: int, seed: int) -> float:
    """A fixed value from 0 to 1 for a lattice point: an integer hash, the same on every run."""
    h = (ix * 374761393 + iy * 668265263 + seed * 2147483647) & 0xFFFFFFFF
    h = ((h ^ (h >> 13)) * 1274126177) & 0xFFFFFFFF
    h ^= h >> 16
    return (h & 0xFFFF) / 65535.0


def ease(t: float) -> float:
    return t * t * (3.0 - 2.0 * t)


def noise(u: float, v: float, cells: int, seed: int) -> float:
    """Smooth noise from 0 to 1 at (u, v) in 0 to 1, wrapped every `cells` lattice cells."""
    x = u * cells
    y = v * cells
    ix = math.floor(x)
    iy = math.floor(y)
    fx = ease(x - ix)
    fy = ease(y - iy)
    a = lattice(ix % cells, iy % cells, seed)
    b = lattice((ix + 1) % cells, iy % cells, seed)
    c = lattice(ix % cells, (iy + 1) % cells, seed)
    d = lattice((ix + 1) % cells, (iy + 1) % cells, seed)
    return (a + (b - a) * fx) * (1.0 - fy) + (c + (d - c) * fx) * fy


def cloud(u: float, v: float, cells: int, octaves: int, seed: int) -> float:
    """Octaves of `noise`, each twice as fine and half as strong, from 0 to 1."""
    total = 0.0
    weight = 0.0
    amp = 1.0
    for o in range(octaves):
        total += noise(u, v, cells << o, seed + o * 17) * amp
        weight += amp
        amp *= 0.5
    return total / weight


def wrapped(d: float) -> float:
    """The shorter way round between two coordinates in 0 to 1."""
    d = abs(d) % 1.0
    return min(d, 1.0 - d)


def cells_at(u: float, v: float, count: int, seed: int):
    """The nearest and second nearest of `count` x `count` jittered points, wrapped: (d1, d2, id)."""
    best = (9.0, 9.0, 0)
    gx = math.floor(u * count)
    gy = math.floor(v * count)
    for oy in (-1, 0, 1):
        for ox in (-1, 0, 1):
            cx = (gx + ox) % count
            cy = (gy + oy) % count
            px = (cx + 0.15 + 0.7 * lattice(cx, cy, seed)) / count
            py = (cy + 0.15 + 0.7 * lattice(cx, cy, seed + 5)) / count
            d = math.hypot(wrapped(u - px), wrapped(v - py)) * count
            if d < best[0]:
                best = (d, best[0], cx + cy * count)
            elif d < best[1]:
                best = (best[0], d, best[2])
    return best


def mix(a, b, t: float):
    t = min(max(t, 0.0), 1.0)
    return tuple(a[k] + (b[k] - a[k]) * t for k in range(3))


def grass(u: float, v: float):
    big = cloud(u, v, 3, 3, 11)
    fine = cloud(u, v, 16, 2, 23)
    blade = noise(u * 1.0, v, 32, 31)
    c = mix((62.0, 84.0, 48.0), (88.0, 104.0, 58.0), big * 1.3 - 0.15)
    c = mix(c, (104.0, 110.0, 66.0), max(fine - 0.55, 0.0) * 1.6)
    return mix(c, (46.0, 66.0, 40.0), max(0.42 - blade, 0.0) * 1.5)


def dirt_road(u: float, v: float):
    big = cloud(u, v, 3, 3, 41)
    fine = cloud(u, v, 12, 3, 47)
    c = mix((98.0, 80.0, 60.0), (128.0, 108.0, 82.0), big * 1.2 - 0.1)
    c = mix(c, (84.0, 68.0, 52.0), max(0.45 - fine, 0.0) * 2.2)
    d1, _d2, cell = cells_at(u, v, 7, 53)
    if cell % 3 == 0 and d1 < 0.2:
        c = mix(c, (150.0, 142.0, 126.0), (0.2 - d1) * 7.0)
    return c


def flagstone(u: float, v: float):
    d1, d2, cell = cells_at(u, v, 4, 61)
    shade = lattice(cell, 3, 67)
    c = mix((112.0, 110.0, 104.0), (138.0, 134.0, 124.0), shade)
    c = mix(c, (98.0, 100.0, 96.0), cloud(u, v, 8, 3, 71) * 0.6)
    joint = d2 - d1
    return mix((52.0, 50.0, 46.0), c, joint * 7.0)


def mud(u: float, v: float):
    big = cloud(u, v, 3, 3, 91)
    fine = cloud(u, v, 10, 2, 97)
    c = mix((54.0, 44.0, 36.0), (74.0, 62.0, 50.0), big)
    c = mix(c, (92.0, 86.0, 78.0), max(big - 0.62, 0.0) * 2.4)
    return mix(c, (42.0, 34.0, 30.0), max(0.4 - fine, 0.0) * 1.8)


def rock(u: float, v: float):
    band = cloud(u, v * 1.0, 4, 3, 101)
    grain = cloud(u, v, 16, 2, 103)
    c = mix((92.0, 92.0, 90.0), (128.0, 126.0, 120.0), band * 1.3 - 0.15)
    c = mix(c, (110.0, 104.0, 94.0), grain * 0.5)
    # Soft dark seams where the broad noise dips, never a regular joint:
    # a cell pattern here reads as paving on a cliff.
    seam = cloud(u, v, 6, 3, 107)
    c = mix(c, (64.0, 64.0, 66.0), max(0.36 - seam, 0.0) * 3.0)
    return mix(c, (84.0, 92.0, 74.0), max(cloud(u, v, 5, 2, 109) - 0.66, 0.0) * 1.5)


def stone(u: float, v: float):
    c = mix((134.0, 130.0, 120.0), (156.0, 152.0, 140.0), cloud(u, v, 4, 3, 111))
    return mix(c, (116.0, 114.0, 108.0), max(0.42 - cloud(u, v, 14, 2, 113), 0.0) * 1.6)


def earth(u: float, v: float):
    c = mix((80.0, 62.0, 46.0), (104.0, 82.0, 60.0), cloud(u, v, 4, 3, 121))
    d1, _d2, _cell = cells_at(u, v, 9, 127)
    return mix(c, (66.0, 52.0, 40.0), max(0.3 - d1, 0.0) * 2.4)


def weathered_timber(u: float, v: float):
    # Sawn wood left out for years: grey-brown, grain along u, no plank joints.
    grain = noise(u * 1.0, v, 24, 151) * 0.6 + noise(u, v, 6, 157) * 0.4
    c = mix((84.0, 76.0, 66.0), (118.0, 110.0, 98.0), grain)
    return mix(c, (60.0, 54.0, 48.0), max(0.3 - cloud(u, v, 8, 2, 163), 0.0) * 2.0)


def wood(u: float, v: float):
    plank = math.floor(v * 4.0)
    shade = lattice(plank, 1, 131)
    grain = noise(u, v, 4, 137) * 0.5 + noise(u * 1.0, v, 32, 139) * 0.5
    c = mix((96.0, 78.0, 58.0), (122.0, 102.0, 78.0), shade * 0.6 + grain * 0.5)
    edge = min(v * 4.0 - plank, plank + 1.0 - v * 4.0)
    return mix((50.0, 40.0, 32.0), c, edge * 10.0 + 0.2)


def streak(u: float, v: float, across: int, along: int, seed: int) -> float:
    """Smooth noise from 0 to 1, `along` lattice cells down v and `across` along u: long in u."""
    x = u * across
    y = v * along
    ix = math.floor(x)
    iy = math.floor(y)
    fx = ease(x - ix)
    fy = ease(y - iy)
    a = lattice(ix % across, iy % along, seed)
    b = lattice((ix + 1) % across, iy % along, seed)
    c = lattice(ix % across, (iy + 1) % along, seed)
    d = lattice((ix + 1) % across, (iy + 1) % along, seed)
    return (a + (b - a) * fx) * (1.0 - fy) + (c + (d - c) * fx) * fy


def water(u: float, v: float):
    big = cloud(u, v, 3, 2, 131)
    lines = 0.6 * streak(u, v, 2, 9, 137) + 0.4 * streak(u, v, 3, 17, 139)
    c = mix((52.0, 68.0, 70.0), (66.0, 82.0, 84.0), big)
    return mix(c, (100.0, 116.0, 118.0), max(lines - 0.5, 0.0) * 1.5)


TILES = [("ground_grass", grass), ("ground_dirt_road", dirt_road), ("ground_flagstone", flagstone),
         ("ground_mud", mud), ("ground_rock", rock), ("ground_stone", stone),
         ("ground_earth", earth), ("ground_wood", wood), ("water", water),
         ("weathered_timber", weathered_timber)]


def draw(paint) -> Image.Image:
    image = Image.new("RGB", (SIZE, SIZE))
    for y in range(SIZE):
        for x in range(SIZE):
            c = paint((x + 0.5) / SIZE, (y + 0.5) / SIZE)
            image.putpixel((x, y), tuple(int(round(min(max(k, 0.0), 255.0))) for k in c))
    return image


def main() -> None:
    tiles_dir = Path(sys.argv[1]) if len(sys.argv) > 1 else Path("assets/art/world/tiles")
    tiles_dir.mkdir(parents=True, exist_ok=True)
    for name, paint in TILES:
        draw(paint).save(tiles_dir / (name + ".png"))
        sys.stdout.write("%s.png\n" % name)


if __name__ == "__main__":
    main()
