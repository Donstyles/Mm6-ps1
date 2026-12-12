"""Cut the generated hero portraits to the plate's picture and lay them out on a sheet.

Reads the cuts from a JSON file (centre x, top, bottom for each face of each hero)
and writes two sheets: one at the size a plate's picture has on a 1080p screen, and
one three times larger for judging the cuts. It changes no source picture.
Pictures listed under "shared" in the cuts file (one picture for every hero) get a
row of their own. Idle variants listed under "idle" follow the faces in each row and
take the resting picture's cut, since each is the resting picture with the eyes changed.

Run it from anywhere, with paths as arguments:

    python3 -I tools/art/portrait_sheet.py \
        design/art/reference/generated \
        design/art/reference/generated/portrait-crops.json \
        design/art/reference/generated/sheets

Design: design/gdd/hud.md (the plate's picture is 38 by 47 at the reference size).
"""

import json
import sys
from pathlib import Path

from PIL import Image, ImageDraw

# The HUD is laid out at 640 by 360 and drawn at whole multiples; 1080p is times 3.
SCALE_1080P = 3
GAP = 6
LABEL = 14
GROUND = (24, 22, 18)
INK = (214, 204, 178)


def cut(picture: Image.Image, centre_x: int, top: int, bottom: int, plate: tuple) -> Image.Image:
    """Return the plate-shaped cut of a picture, held inside the picture's own edges."""
    height = bottom - top
    width = round(height * plate[0] / plate[1])
    left = centre_x - width // 2
    left = max(0, min(left, picture.width - width))
    top = max(0, min(top, picture.height - height))
    return picture.crop((left, top, left + width, top + height))


def sheet(folder: Path, crops: dict, zoom: int) -> Image.Image:
    """Lay every hero's faces out in rows, each cut drawn at zoom times the 1080p size."""
    plate = tuple(crops["plate"])
    idle = crops.get("idle", [])
    faces = crops["faces"] + idle
    heroes = crops["heroes"]
    shared = crops.get("shared", {})
    cell_w = plate[0] * SCALE_1080P * zoom
    cell_h = plate[1] * SCALE_1080P * zoom
    width = GAP + len(faces) * (cell_w + GAP)
    rows = len(heroes) + (1 if shared else 0)
    height = GAP + rows * (cell_h + LABEL + GAP)
    out = Image.new("RGB", (width, height), GROUND)
    draw = ImageDraw.Draw(out)
    for row, (hero, cuts) in enumerate(heroes.items()):
        y = GAP + row * (cell_h + LABEL + GAP)
        for column, face in enumerate(faces):
            x = GAP + column * (cell_w + GAP)
            source = folder / f"{hero}-{face}.webp"
            box = cuts.get("rest") if face in idle else cuts.get(face)
            if box is None or not source.exists():
                draw.rectangle((x, y, x + cell_w - 1, y + cell_h - 1), outline=INK)
                draw.text((x + 4, y + 4), "missing", fill=INK)
            else:
                picture = Image.open(source).convert("RGB")
                piece = cut(picture, *box, plate)
                out.paste(piece.resize((cell_w, cell_h), Image.LANCZOS), (x, y))
            draw.text((x, y + cell_h + 1), f"{hero[3:]} {face}", fill=INK)
    y = GAP + len(heroes) * (cell_h + LABEL + GAP)
    for column, (name, box) in enumerate(shared.items()):
        x = GAP + column * (cell_w + GAP)
        picture = Image.open(folder / f"{name}.webp").convert("RGB")
        out.paste(cut(picture, *box, plate).resize((cell_w, cell_h), Image.LANCZOS), (x, y))
        draw.text((x, y + cell_h + 1), name[3:], fill=INK)
    return out


def main(argv: list) -> int:
    if len(argv) != 4:
        print(__doc__)
        return 2
    folder, crops_path, out_dir = Path(argv[1]), Path(argv[2]), Path(argv[3])
    crops = json.loads(crops_path.read_text(encoding="utf-8"))
    out_dir.mkdir(parents=True, exist_ok=True)
    for name, zoom in (("portraits-plate-size-1080p.png", 1), ("portraits-three-times.jpg", 3)):
        picture = sheet(folder, crops, zoom)
        if name.endswith(".jpg"):
            picture.save(out_dir / name, quality=88)
        else:
            picture.save(out_dir / name)
        print(name, picture.size)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
