"""Draw the growth card's tile (place pipeline story 048, lead ruling 3).

An original procedural image made here from sums of waves and fixed lists, with no source image
and no chance: the same bytes on every run. 128 px, RGBA, its alpha 0 or 255 (the card is cut out
at a threshold); the top row of the image is the top of its card.

  assets/art/world/foliage/growth_climb.png  growth climbing a wall: thin stems rising from the
      foot under small dark leaves, thick at the foot and thinning to a ragged upper edge.

Usage: python3 tools/art/growth_tiles.py [out_dir]
   (default assets/art/world/foliage)
"""

import math
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from cover_tiles import TAU, cover, draw, tooth  # noqa: E402

LEAF = (58.0, 84.0, 50.0)
STEM = (62.0, 58.0, 40.0)
# Each stem: foot u, the share of the crown's height it climbs.
STEMS = [(-0.84, 0.90), (-0.55, 0.62), (-0.24, 1.00), (0.08, 0.72), (0.38, 0.95), (0.66, 0.58), (0.88, 0.82)]
LEAF_COLUMNS = 7.0
LEAF_ROWS = 9.0


def growth_climb(u: float, v: float):
    h = 1.0 - v
    crown = min(0.50 + 0.46 * tooth(u * 2.3 + 0.4), 0.97)
    if h > crown:
        return None
    cu = (u + 1.0) * 0.5 * LEAF_COLUMNS + 0.35 * math.sin(TAU * h * 3.0)
    ch = h * LEAF_ROWS + 0.5 * (math.floor(cu) % 2)
    iu = math.floor(cu)
    ih = math.floor(ch)
    fu = cu - iu - 0.5
    fh = ch - ih - 0.5
    wobble = math.sin(iu * 12.9898 + ih * 78.233)
    reach = 0.44 + 0.12 * wobble
    thin = 1.0 - 0.7 * (h / crown)
    present = 0.5 + 0.5 * math.sin(iu * 3.7 + ih * 5.3 + 1.1) < thin + 0.12
    # A leaf: wide low, drawn to a point at its top.
    leaf = present and abs(fu) < reach * (0.5 - fh) * 1.6 and abs(fh) < 0.5 * (0.7 + 0.3 * reach)
    if leaf:
        k = 0.78 + 0.3 * (0.5 + 0.5 * wobble) - 0.25 * abs(fu)
        return tuple(c * k for c in LEAF)
    for foot, share in STEMS:
        if h < share * crown and abs(u - foot - 0.07 * math.sin(TAU * (h * 2.0 + foot))) < 0.02:
            return STEM
    return None


def main() -> int:
    out = Path(sys.argv[1]) if len(sys.argv) > 1 else Path("assets/art/world/foliage")
    image = draw(growth_climb)
    image.save(out / "growth_climb.png")
    sys.stdout.write("growth_climb cover %.4f\n" % cover(image))
    return 0


if __name__ == "__main__":
    sys.exit(main())
