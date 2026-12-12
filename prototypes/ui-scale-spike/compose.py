# PROTOTYPE - NOT FOR PRODUCTION
# UI scale spike: stacks the corner crops of several ways into a few small kept pictures.
# Usage: python3 -I compose.py <crisp out dir> <dest dir>
import os
import sys
from PIL import Image, ImageDraw

SRC, DST = sys.argv[1], sys.argv[2]
os.makedirs(DST, exist_ok=True)
WAYS = [("d", "d: kit multiplies, rounds (native)"), ("a1", "a: content_scale_factor"),
        ("b", "b: CanvasLayer scale"), ("b_ovr", "e: layer scale + oversampling_override"),
        ("b_msdf", "b with an MSDF font"), ("a1_snap", "a + 2D transform/vertex snap")]


def stack(win, s, name, ways, crop=None, zoom=1):
    tiles = []
    for w, label in ways:
        p = os.path.join(SRC, "%s_%dx%d_s%s.png" % (w, win[0], win[1], s))
        im = Image.open(p).convert("RGB")
        if crop:
            im = im.crop(crop)
        if zoom != 1:
            im = im.resize((im.width * zoom, im.height * zoom), Image.NEAREST)
        tiles.append((label, im))
    W = max(t[1].width for t in tiles)
    H = sum(t[1].height + 14 for t in tiles)
    out = Image.new("RGB", (W, H), (30, 30, 30))
    d = ImageDraw.Draw(out)
    y = 0
    for label, im in tiles:
        d.text((2, y + 1), label, fill=(255, 255, 255))
        out.paste(im, (0, y + 14))
        y += im.height + 14
    out.save(os.path.join(DST, name))
    print(name, out.size, os.path.getsize(os.path.join(DST, name)))


stack((1920, 1080), "1.25", "01_corner_1920x1080_s1.25.png", WAYS)
stack((3840, 2160), "2.0", "02_corner_3840x2160_s2.0.png", WAYS[:4])
stack((1920, 1080), "1.25", "03_text_x4_1920x1080_s1.25.png", WAYS[:4], crop=(10, 10, 130, 34), zoom=4)
stack((1920, 1080), "1.25", "04_lines_x4_1920x1080_s1.25.png", [WAYS[0], WAYS[1], WAYS[5]], crop=(12, 58, 162, 98), zoom=4)
