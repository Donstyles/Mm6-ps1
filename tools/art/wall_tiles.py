"""Draw the wall and roof tiles of the walled town (place pipeline story 095, lead ruling 3).

All are original procedural images made here, in `ground_tiles.py`'s way: wrapped lattice noise,
wrapped cell patterns and fixed lists, with no source image and no chance, so every run writes the
same bytes. Each is 128 px, RGB, muted, and the same at its left and right and top and bottom
edges, so it repeats without a seam. A builder's triangle with no texture coordinates of its own
takes world metres as its coordinates, so each tile spans one metre of face.

  assets/art/world/tiles/wall_rubble.png     coursed rubble: four courses of grey and buff stones of
                                             varied length, each lit at its top edge and shaded at
                                             its foot, in deep brown-grey mortar joints.
  assets/art/world/tiles/plaster_lime.png    pale lime plaster, mottled, with damp blooms, hairline
                                             cracks and patches fallen to the stones beneath.
  assets/art/world/tiles/plaster_ochre.png   the same plaster washed a faded ochre.
  assets/art/world/tiles/plaster_dun.png     the same plaster weathered to a grey dun.
  assets/art/world/tiles/roof_slab.png       stone roof slabs, dark and irregular, with lichen.

Usage: python3 tools/art/wall_tiles.py [tiles_dir]   (default assets/art/world/tiles)
"""

import math
import sys
from pathlib import Path

from PIL import Image

from ground_tiles import cells_at, cloud, lattice, mix

SIZE = 128

# The rubble's course heights over one metre, top to bottom (they sum to 1), and stones a course.
COURSES = (0.27, 0.22, 0.29, 0.22)
STONES = (4, 5, 3, 5)
MORTAR = (84.0, 78.0, 68.0)
JOINT = 0.014


def _stone_at(u: float, v: float):
    """The rubble stone under (u, v): (its id, distance to its nearest joint, height in its course)."""
    top = 0.0
    for row, height in enumerate(COURSES):
        if v < top + height or row == len(COURSES) - 1:
            count = STONES[row]
            shift = lattice(row, 3, 71)
            # Each course's joints at fixed, uneven places, wrapped across the tile.
            edges = []
            for k in range(count):
                edges.append(((k + 0.25 + 0.5 * lattice(row, k, 72)) / count + shift) % 1.0)
            edges.sort()
            near = 1.0
            index = 0
            for k, e in enumerate(edges):
                d = abs(u - e)
                near = min(near, d, 1.0 - d)
                if u >= e:
                    index = k + 1
            index %= count
            fall = (v - top) / height
            stone = row * 8 + index
            # Each stone sits its own way in its course, so the bed joints wander and thicken.
            up = v - top - 0.012 * lattice(stone, 4, 73)
            down = top + height - v - 0.012 * lattice(stone, 5, 73)
            bed = min(up, down)
            if near < 0.05 and bed < 0.05:
                # Rounded corners: the stones are dressed roughly, not sawn.
                near = 0.05 - math.hypot(0.05 - near, 0.05 - bed)
            else:
                near = min(near, bed)
            return stone, near, fall
        top += height
    return 0, 1.0, 0.5


def wall_rubble(u: float, v: float):
    stone, near, fall = _stone_at(u, v)
    if near < JOINT:
        grit = cloud(u, v, 16, 2, 74)
        return mix(MORTAR, (104.0, 98.0, 86.0), grit * 0.7)
    tone = lattice(stone, 1, 75)
    face = mix((134.0, 132.0, 124.0), (160.0, 146.0, 118.0), tone)
    face = mix(face, (104.0, 104.0, 98.0), lattice(stone, 2, 76) * 0.6)
    grain = cloud(u, v, 12, 3, 77)
    face = tuple(c * (0.84 + 0.3 * grain) for c in face)
    # The stone bulges: lit at its top edge, darker toward its foot and at its ends.
    edge = min(1.0, (near - JOINT) / 0.05)
    light = 1.08 - 0.26 * fall
    face = tuple(c * light * (0.72 + 0.28 * edge) for c in face)
    stain = cloud(u, v, 4, 2, 78)
    return mix(face, (70.0, 76.0, 58.0), max(0.0, stain - 0.62) * 1.4)


def _plaster(base, u: float, v: float):
    mottle = cloud(u, v, 6, 4, 81)
    c = tuple(k * (0.86 + 0.24 * mottle) for k in base)
    # Damp blooms, grey-green.
    bloom = cloud(u, v, 3, 3, 82)
    c = mix(c, (112.0, 112.0, 96.0), max(0.0, bloom - 0.58) * 1.2)
    # Patches fallen to the rubble beneath.
    fallen = cloud(u, v, 4, 3, 83)
    if fallen > 0.74:
        return mix(c, wall_rubble(u, v), min(1.0, (fallen - 0.74) / 0.02))
    # Hairline cracks along the cell edges.
    d1, d2, _ = cells_at(u, v, 5, 84)
    if d2 - d1 < 0.03 and cloud(u, v, 8, 1, 85) > 0.58:
        c = tuple(k * 0.82 for k in c)
    return c


def plaster_lime(u: float, v: float):
    return _plaster((190.0, 184.0, 166.0), u, v)


def plaster_ochre(u: float, v: float):
    return _plaster((178.0, 150.0, 104.0), u, v)


def plaster_dun(u: float, v: float):
    return _plaster((150.0, 144.0, 130.0), u, v)


def roof_slab(u: float, v: float):
    d1, d2, cell = cells_at(u, v, 5, 91)
    if d2 - d1 < 0.07:
        return (36.0, 34.0, 32.0)
    tone = lattice(cell, 0, 92)
    c = mix((70.0, 70.0, 72.0), (92.0, 88.0, 80.0), tone)
    c = tuple(k * (0.85 + 0.3 * cloud(u, v, 10, 3, 93)) for k in c)
    c = tuple(k * (0.75 + 0.25 * min(1.0, (d2 - d1) / 0.25)) for k in c)
    lichen = cloud(u, v, 6, 3, 94)
    return mix(c, (118.0, 116.0, 70.0), max(0.0, lichen - 0.64) * 2.0)


TILES = (
    ("wall_rubble", wall_rubble),
    ("plaster_lime", plaster_lime),
    ("plaster_ochre", plaster_ochre),
    ("plaster_dun", plaster_dun),
    ("roof_slab", roof_slab),
)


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
