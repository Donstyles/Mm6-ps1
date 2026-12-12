"""Draw a short moving preview of the four plates' pictures idling.

Each hero's resting picture is shown at twice the size it has on a 1080p screen, in
a row, and each glances once in the loop, at its own moment, for the time the HUD
gives a glance. It is a picture for judging the idle faces by eye; the game draws
its plates itself.

Run it from anywhere, with paths as arguments:

    python3 -I tools/art/idle_preview.py \\
        design/art/reference/generated \\
        design/art/reference/generated/portrait-crops.json \\
        rest_right \\
        design/art/reference/generated/sheets/idle-preview.gif

Design: design/gdd/hud.md, rule 11a (idle faces; ruling R82).
"""

import json
import sys
from pathlib import Path

from PIL import Image

from portrait_sheet import GAP, GROUND, SCALE_1080P, cut

ZOOM = 2
LOOP_MS = 12800          # the whole loop
HOLD_MS = 900            # `idle_glance_time`, the HUD's starting value
FIRST_MS = 1400          # when the first plate glances
STEP_MS = 3000           # the next plate glances this much later


def row(folder: Path, crops: dict, variant: str, glancing: int) -> Image.Image:
    """Return the row of four pictures, with the hero at index `glancing` showing the variant."""
    plate = tuple(crops["plate"])
    cell_w = plate[0] * SCALE_1080P * ZOOM
    cell_h = plate[1] * SCALE_1080P * ZOOM
    heroes = crops["heroes"]
    out = Image.new("RGB", (GAP + len(heroes) * (cell_w + GAP), cell_h + 2 * GAP), GROUND)
    for index, (hero, cuts) in enumerate(heroes.items()):
        face = variant if index == glancing else "rest"
        picture = Image.open(folder / f"{hero}-{face}.webp").convert("RGB")
        piece = cut(picture, *cuts["rest"], plate)
        out.paste(piece.resize((cell_w, cell_h), Image.LANCZOS), (GAP + index * (cell_w + GAP), GAP))
    return out


def main(argv: list) -> int:
    if len(argv) != 5:
        print(__doc__)
        return 2
    folder, crops_path, variant, out_path = Path(argv[1]), Path(argv[2]), argv[3], Path(argv[4])
    crops = json.loads(crops_path.read_text(encoding="utf-8"))
    count = len(crops["heroes"])
    still = row(folder, crops, variant, -1)
    frames, times = [], []
    clock = 0
    for index in range(count):
        start = FIRST_MS + index * STEP_MS
        frames.append(still)
        times.append(start - clock)
        frames.append(row(folder, crops, variant, index))
        times.append(HOLD_MS)
        clock = start + HOLD_MS
    frames.append(still)
    times.append(LOOP_MS - clock)
    # One palette for every frame, so that nothing but the eyes changes between frames.
    strip = Image.new("RGB", (still.width, still.height * (count + 1)))
    strip.paste(still, (0, 0))
    for index in range(count):
        strip.paste(row(folder, crops, variant, index), (0, still.height * (index + 1)))
    palette = strip.quantize(colors=256, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE)
    drawn = [frame.quantize(palette=palette, dither=Image.Dither.NONE) for frame in frames]
    out_path.parent.mkdir(parents=True, exist_ok=True)
    drawn[0].save(out_path, save_all=True, append_images=drawn[1:], duration=times, loop=0)
    print(out_path.name, still.size, f"{len(drawn)} frames", f"{out_path.stat().st_size // 1024} KB")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
