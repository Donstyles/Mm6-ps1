"""Draw the painted overcast skies of the place pipeline's haze presets (place pipeline story 037, lead ruling 4).

One picture a preset of `tools/place/data/place_haze_presets.json`, named by its `sky_texture`:
256 by 128 px, RGB, left to right once round the compass (the left and right edges meet), the top
row the zenith and the bottom row the horizon, as `spatial_env_sky.gdshader` reads it. Each is an
even climb from the preset's `sky_horizon` colour at the bottom to its `sky_zenith` at the top,
under heavy soft cloud bands that lie along the horizon: darker bellies and paler tops, widest and
strongest in the middle heights, fading to nothing at the bottom row (so the sky meets the haze's
far colour there) and at the top row (where the picture pinches to a point). Muted: a band moves a
channel by at most BAND_DEPTH of the way to black or to the horizon colour.

All are original procedural images made here from wrapped lattice noise and the presets' colours,
with no source image and no chance: the same bytes on every run.

Usage: python3 tools/art/sky_tiles.py [sky_dir] [presets_json]
       (defaults assets/art/world/sky and tools/place/data/place_haze_presets.json)
"""

import json
import math
import sys
from pathlib import Path

from PIL import Image

WIDTH = 256
HEIGHT = 128
# How far a cloud's belly sinks toward black and its top lifts toward the horizon colour, 0 to 1.
BAND_DEPTH = 0.22
# The share of the height, from each end, over which the bands fade in.
FADE_BOTTOM = 0.3
FADE_TOP = 0.18
# The noise's octaves: lattice cells round the compass, cells up the sky, weight.
OCTAVES = ((4, 5, 0.5), (8, 9, 0.3), (16, 18, 0.2))


def lattice(ix: int, iy: int, seed: int) -> float:
    """A fixed value from 0 to 1 for a lattice point: an integer hash, the same on every run."""
    h = (ix * 374761393 + iy * 668265263 + seed * 2147483647) & 0xFFFFFFFF
    h = ((h ^ (h >> 13)) * 1274126177) & 0xFFFFFFFF
    h ^= h >> 16
    return (h & 0xFFFF) / 65535.0


def smooth(t: float) -> float:
    """The smoothstep of t from 0 to 1."""
    t = min(max(t, 0.0), 1.0)
    return t * t * (3.0 - 2.0 * t)


def noise(u: float, v: float, cells_x: int, cells_y: int, seed: int) -> float:
    """Smooth lattice noise from 0 to 1 at (u, v), each from 0 to 1, wrapped in u."""
    x = u * cells_x
    y = v * cells_y
    ix = math.floor(x)
    iy = math.floor(y)
    fx = smooth(x - ix)
    fy = smooth(y - iy)
    a = lattice(ix % cells_x, iy, seed)
    b = lattice((ix + 1) % cells_x, iy, seed)
    c = lattice(ix % cells_x, iy + 1, seed)
    d = lattice((ix + 1) % cells_x, iy + 1, seed)
    return (a + (b - a) * fx) * (1.0 - fy) + (c + (d - c) * fx) * fy


def cloud(u: float, v: float, seed: int) -> float:
    """The cloud bands at (u, v): from -1 (a dark belly) to 1 (a pale top), long along u."""
    total = 0.0
    for index, (cells_x, cells_y, weight) in enumerate(OCTAVES):
        total += weight * noise(u, v, cells_x, cells_y, seed + index * 17)
    return min(max((total - 0.5) * 3.0, -1.0), 1.0)


def name_seed(name: str) -> int:
    """A fixed seed from a preset's name (a sum of its letters, not Python's salted hash)."""
    return sum((index + 1) * ord(letter) for index, letter in enumerate(name)) % 9973


def draw(name: str, horizon: list, zenith: list) -> Image.Image:
    """The painted sky of one preset."""
    image = Image.new("RGB", (WIDTH, HEIGHT))
    pixels = image.load()
    seed = name_seed(name)
    for py in range(HEIGHT):
        v = py / (HEIGHT - 1)  # 0 at the zenith, 1 at the horizon
        climb = smooth(1.0 - v)
        fade = smooth((1.0 - v) / FADE_BOTTOM) * smooth(v / FADE_TOP)
        for px in range(WIDTH):
            band = cloud(px / WIDTH, v, seed) * fade * BAND_DEPTH
            out = []
            for channel in range(3):
                base = horizon[channel] + (zenith[channel] - horizon[channel]) * climb
                if band < 0.0:
                    value = base * (1.0 + band)
                else:
                    value = base + (horizon[channel] - base) * band
                out.append(int(round(min(max(value, 0.0), 1.0) * 255.0)))
            pixels[px, py] = tuple(out)
    return image


def main() -> None:
    sky_dir = Path(sys.argv[1]) if len(sys.argv) > 1 else Path("assets/art/world/sky")
    presets_path = Path(sys.argv[2]) if len(sys.argv) > 2 else Path("tools/place/data/place_haze_presets.json")
    presets = json.loads(presets_path.read_text())["presets"]
    sky_dir.mkdir(parents=True, exist_ok=True)
    for name in sorted(presets):
        row = presets[name]
        draw(name, row["sky_horizon"], row["sky_zenith"]).save(sky_dir / (row["sky_texture"] + ".png"))


if __name__ == "__main__":
    main()
