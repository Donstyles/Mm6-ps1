"""Make an idle portrait from a resting portrait and a repainted variant of it.

A repainted variant (a glance, a blink) differs from the resting picture a little
everywhere, because the paint texture is made afresh each time. Swapping the whole
picture on a plate would make the portrait shimmer. This tool keeps the resting
picture and lays over it only the places where the variant truly differs (the
eyes), with a soft edge, so that everything else is the same pixel for pixel.

It finds those places itself. The difference between the two pictures is blurred,
so that thin scattered differences fade and a dense one stays. Places above a low
threshold are gathered into patches, and a patch is kept only if somewhere inside
it the difference is strong; so an eye is kept and a line of hood that came out a
hair different is not. What is kept is widened a little and feathered. The tool
refuses a variant of another size, and it reports how much of the picture it took,
so a variant that has moved (a large share) is noticed instead of used.

Run it from anywhere, with paths as arguments:

    python3 -I tools/art/idle_patch.py REST VARIANT OUT [--mask MASK_OUT]

Design: design/gdd/hud.md, rule 11a (idle faces; ruling R82).
"""

import argparse
import sys
from pathlib import Path

from PIL import Image, ImageChops, ImageFilter

# Shares of the picture's width, so the tool works at any picture size.
BLUR_SHARE = 0.006      # how far a difference is spread before it is judged
GROW_SHARE = 0.022      # how far a kept patch is widened past what differs
FEATHER_SHARE = 0.008   # the soft edge of a kept patch
LOW = 16                # blurred difference, 0 to 255, that joins a patch
HIGH = 30               # a patch is kept only if it reaches this somewhere
WORK_WIDTH = 160        # patches are found on a small copy this wide
SHARE_WARN = 0.06       # a variant that changes more of the picture than this has moved


def kept_patches(small: Image.Image) -> Image.Image:
    """Return a black and white picture of the patches above LOW that reach HIGH somewhere."""
    width, height = small.size
    values = small.tobytes()
    seen = bytearray(width * height)
    keep = bytearray(width * height)
    for start, value in enumerate(values):
        if value <= LOW or seen[start]:
            continue
        seen[start] = 1
        patch_cells = [start]
        strong = False
        cursor = 0
        while cursor < len(patch_cells):
            cell = patch_cells[cursor]
            cursor += 1
            if values[cell] >= HIGH:
                strong = True
            x, y = cell % width, cell // width
            for nx, ny in ((x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)):
                if 0 <= nx < width and 0 <= ny < height:
                    neighbour = ny * width + nx
                    if not seen[neighbour] and values[neighbour] > LOW:
                        seen[neighbour] = 1
                        patch_cells.append(neighbour)
        if strong:
            for cell in patch_cells:
                keep[cell] = 255
    return Image.frombytes("L", (width, height), bytes(keep))


def changed_places(rest: Image.Image, variant: Image.Image) -> Image.Image:
    """Return a soft mask, white where the variant truly differs from the resting picture."""
    width = rest.width
    difference = ImageChops.difference(rest, variant).convert("L")
    spread = difference.filter(ImageFilter.GaussianBlur(width * BLUR_SHARE))
    work_height = max(1, round(rest.height * WORK_WIDTH / width))
    small = spread.resize((WORK_WIDTH, work_height), Image.BOX)
    kept = kept_patches(small).resize(rest.size, Image.BILINEAR)
    hard = kept.point(lambda value: 255 if value > 127 else 0)
    grow = max(3, int(width * GROW_SHARE) | 1)
    wide = hard.filter(ImageFilter.MaxFilter(grow))
    return wide.filter(ImageFilter.GaussianBlur(width * FEATHER_SHARE))


def taken_share(mask: Image.Image) -> float:
    """Return the share of the picture the mask takes, counting a soft edge by its weight."""
    histogram = mask.histogram()
    total = sum(level * count for level, count in enumerate(histogram))
    return total / (255.0 * mask.width * mask.height)


def patch(rest: Image.Image, variant: Image.Image) -> tuple:
    """Return the idle picture (the resting picture with the changed places laid in) and its mask."""
    if rest.size != variant.size:
        raise ValueError(f"sizes differ: {rest.size} and {variant.size}")
    mask = changed_places(rest, variant)
    return Image.composite(variant, rest, mask), mask


def main(argv: list) -> int:
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("rest", type=Path)
    parser.add_argument("variant", type=Path)
    parser.add_argument("out", type=Path)
    parser.add_argument("--mask", type=Path, default=None)
    args = parser.parse_args(argv[1:])
    rest = Image.open(args.rest).convert("RGB")
    variant = Image.open(args.variant).convert("RGB")
    try:
        result, mask = patch(rest, variant)
    except ValueError as problem:
        print(f"{args.variant.name}: {problem}")
        return 1
    share = taken_share(mask)
    args.out.parent.mkdir(parents=True, exist_ok=True)
    result.save(args.out, quality=95)
    if args.mask is not None:
        mask.save(args.mask)
    note = "  MOVED? more than %.0f%% changed" % (SHARE_WARN * 100) if share > SHARE_WARN else ""
    print(f"{args.out.name}: {share * 100:.1f}% of the picture taken from the variant{note}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
