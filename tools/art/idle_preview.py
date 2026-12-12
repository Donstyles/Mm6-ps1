"""Draw a moving preview of the four plates' pictures idling, as the HUD's rule 11a times them.

Each hero's resting picture is shown at twice the size it has on a 1080p screen, in a
row. Each plate blinks and glances by its own seeded sequence (the HUD's formula 10):
a blink held for `idle_blink_time` after a gap between `idle_blink_gap_min` and
`idle_blink_gap_max`; a glance left, a glance right or a slight shift held for
`idle_glance_time` after a gap between `idle_glance_gap_min` and
`idle_glance_gap_max`; a blink that falls due inside a glance shows when the glance
ends. It is a picture for judging the idle faces by eye; the game draws its plates
itself, and its generator need not give this same sequence.

Run it from anywhere, with paths as arguments:

    python3 -I tools/art/idle_preview.py \\
        design/art/reference/generated \\
        design/art/reference/generated/portrait-crops.json \\
        design/art/reference/generated/sheets/idle-preview.gif

Design: design/gdd/hud.md, rule 11a and formula 10 (idle faces; ruling R82).
"""

import json
import random
import sys
from pathlib import Path

from PIL import Image

from portrait_sheet import GAP, GROUND, SCALE_1080P, cut

ZOOM = 2
LOOP_MS = 40000
# The HUD's starting values, in milliseconds (design/gdd/hud.md, Tuning Knobs).
BLINK_MS = 120
BLINK_GAP_MS = (3000, 7000)
GLANCE_MS = 900
GLANCE_GAP_MS = (8000, 20000)
GLANCES = ("rest_left", "rest_right", "rest_shift")
STEP_MS = 20  # a GIF counts in hundredths of a second, and browsers slow a frame shorter than this


def idle_gap(generator: random.Random, bounds: tuple) -> int:
    """Return one gap by formula 10, rounded to what a GIF can time."""
    gap = bounds[0] + generator.random() * (bounds[1] - bounds[0])
    return int(round(gap / STEP_MS)) * STEP_MS


def sequence(slot: int, have: set) -> list:
    """Return one plate's (start, end, face) spans over the loop, from a generator seeded with its slot."""
    generator = random.Random(slot)
    next_blink = idle_gap(generator, BLINK_GAP_MS)
    next_glance = idle_gap(generator, GLANCE_GAP_MS)
    spans = []
    busy_until = 0
    while min(next_blink, next_glance) < LOOP_MS:
        if next_glance <= next_blink:
            face = GLANCES[int(3 * generator.random())]
            start = max(next_glance, busy_until)
            if face in have:
                spans.append((start, start + GLANCE_MS, face))
            busy_until = start + GLANCE_MS
            next_glance = busy_until + idle_gap(generator, GLANCE_GAP_MS)
        else:
            start = max(next_blink, busy_until)
            if "rest_blink" in have:
                spans.append((start, start + BLINK_MS, "rest_blink"))
            busy_until = start + BLINK_MS
            next_blink = busy_until + idle_gap(generator, BLINK_GAP_MS)
    return [span for span in spans if span[1] <= LOOP_MS]


def face_at(spans: list, moment: int) -> str:
    """Return the face a plate shows at a moment of the loop."""
    for start, end, face in spans:
        if start <= moment < end:
            return face
    return "rest"


def main(argv: list) -> int:
    if len(argv) != 4:
        print(__doc__)
        return 2
    folder, crops_path, out_path = Path(argv[1]), Path(argv[2]), Path(argv[3])
    crops = json.loads(crops_path.read_text(encoding="utf-8"))
    plate = tuple(crops["plate"])
    cell_w = plate[0] * SCALE_1080P * ZOOM
    cell_h = plate[1] * SCALE_1080P * ZOOM
    heroes = list(crops["heroes"].items())
    idle = crops.get("idle", [])

    pieces, plans = {}, []
    for slot, (hero, cuts) in enumerate(heroes, start=1):
        have = set()
        for face in ["rest"] + idle:
            source = folder / f"{hero}-{face}.webp"
            if source.exists():
                picture = Image.open(source).convert("RGB")
                piece = cut(picture, *cuts["rest"], plate)
                pieces[(hero, face)] = piece.resize((cell_w, cell_h), Image.LANCZOS)
                have.add(face)
        plans.append(sequence(slot, have))
        shown = [face for _, _, face in plans[-1]]
        print(hero[3:], {face: shown.count(face) for face in sorted(set(shown))})

    def row(faces: tuple) -> Image.Image:
        out = Image.new("RGB", (GAP + len(heroes) * (cell_w + GAP), cell_h + 2 * GAP), GROUND)
        for index, ((hero, _), face) in enumerate(zip(heroes, faces)):
            out.paste(pieces[(hero, face)], (GAP + index * (cell_w + GAP), GAP))
        return out

    moments = sorted({0, LOOP_MS} | {edge for plan in plans for start, end, _ in plan for edge in (start, end)})
    states, times = [], []
    for start, end in zip(moments, moments[1:]):
        states.append(tuple(face_at(plan, start) for plan in plans))
        times.append(end - start)

    # One palette for every frame, so that nothing but the faces' changed places differs between frames.
    samples = [row(tuple("rest" for _ in heroes))]
    for face in idle:
        samples.append(row(tuple(face if (hero, face) in pieces else "rest" for hero, _ in heroes)))
    strip = Image.new("RGB", (samples[0].width, samples[0].height * len(samples)))
    for index, sample in enumerate(samples):
        strip.paste(sample, (0, sample.height * index))
    palette = strip.quantize(colors=256, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE)
    drawn = {}
    for state in set(states):
        drawn[state] = row(state).quantize(palette=palette, dither=Image.Dither.NONE)
    frames = [drawn[state] for state in states]
    out_path.parent.mkdir(parents=True, exist_ok=True)
    frames[0].save(out_path, save_all=True, append_images=frames[1:], duration=times, loop=0)
    print(out_path.name, frames[0].size, f"{len(frames)} frames", f"{out_path.stat().st_size // 1024} KB")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
