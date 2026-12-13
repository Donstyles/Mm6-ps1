# PROTOTYPE - NOT FOR PRODUCTION
# The fit pass's pictures, from frames rendered by fit.tscn (960 x 540, the game's own size):
#   detail <dir>                 shots/detail_C1_C2_C3.jpg   columns C1 C2 C3, rows the three set-ups
#   strip <dir>                  shots/C_fit_walk_strip.jpg  8 walk frames side on (strip_side_0..7.png)
#   owner <detail dir> <variant> <walk.png> <warn.png> <bite.png>
#                                shots/for_owner_detail_and_pose.jpg
# Usage: python3 tools/make_fit_sheets.py <job> ...
import json
import os
import sys

from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
SPIKE = os.path.dirname(HERE)
SHOTS = os.path.join(SPIKE, "shots")
FONT = "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"
BOLD = "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"
BG = (24, 24, 24)
INK = (235, 235, 235)
SOFT = (175, 175, 175)
GOLD = (255, 220, 140)
VARIANTS = [("c1", "C1"), ("c2", "C2"), ("c3", "C3")]


def figures():
    p = os.path.join(SPIKE, "data", "fit_figures.json")
    return json.load(open(p))["figures"] if os.path.exists(p) else {}


def inset(im, box, scale, at, base):
    """Pastes a magnified crop (smooth, as the game scales up) into base at at, with a thin frame."""
    c = im.crop(box)
    c = c.resize((int(c.width * scale), int(c.height * scale)), Image.BILINEAR)
    d = ImageDraw.Draw(base)
    d.rectangle([at[0] - 2, at[1] - 2, at[0] + c.width + 1, at[1] + c.height + 1], outline=(230, 230, 230), width=2)
    base.paste(c, at)


def detail(src):
    fig = figures()
    cw, ch, lw, hh = 720, 405, 250, 86
    rows = [("1_side_2m_torch", "Side on, 2 m,", "under the torch"),
            ("2_threequarter_4m_sun", "Three-quarter, 4 m,", "in the sun"),
            ("3_court_8m", "8 m, in the court,", "walking (box: 2x)")]
    f_big = ImageFont.truetype(BOLD, 30)
    f_mid = ImageFont.truetype(BOLD, 20)
    f_small = ImageFont.truetype(FONT, 17)
    sheet = Image.new("RGB", (lw + 3 * cw, hh + 3 * ch), BG)
    d = ImageDraw.Draw(sheet)
    for c, (v, tag) in enumerate(VARIANTS):
        f = fig.get(v, {})
        d.text((lw + c * cw + 14, 10), tag, fill=GOLD, font=f_big)
        d.text((lw + c * cw + 14, 48), "%s triangles, %s px texture" % (format(f.get("triangles", 0), ","), f.get("texture", "?")),
               fill=INK, font=f_small)
    for r, (name, l1, l2) in enumerate(rows):
        y = hh + r * ch
        d.text((16, y + 24), l1, fill=INK, font=f_mid)
        d.text((16, y + 50), l2, fill=INK, font=f_mid)
        for c, (v, tag) in enumerate(VARIANTS):
            im = Image.open(os.path.join(src, "%s_%s.png" % (v, name))).convert("RGB")
            cell = im.resize((cw - 4, ch - 4), Image.LANCZOS)
            if name == "3_court_8m":
                # the creature stands near the middle; show it 2 times at the game's own pixels
                inset(im, (360, 235, 600, 325), 2.0, (cw - 4 - 490, ch - 4 - 190), cell)
            sheet.paste(cell, (lw + c * cw + 2, y + 2))
    d.text((16, hh + 3 * ch - 112), "Same model, same", fill=SOFT, font=f_small)
    d.text((16, hh + 3 * ch - 90), "light; only the", fill=SOFT, font=f_small)
    d.text((16, hh + 3 * ch - 68), "triangles and the", fill=SOFT, font=f_small)
    d.text((16, hh + 3 * ch - 46), "texture size differ.", fill=SOFT, font=f_small)
    out = os.path.join(SHOTS, "detail_C1_C2_C3.jpg")
    sheet.save(out, quality=88)
    print(out, sheet.size, os.path.getsize(out))


def strip(src):
    f_mid = ImageFont.truetype(BOLD, 18)
    box = (210, 150, 750, 390)
    cw, ch = box[2] - box[0], box[3] - box[1]
    hh = 40
    sheet = Image.new("RGB", (4 * cw, hh + 2 * (ch + 30)), BG)
    d = ImageDraw.Draw(sheet)
    d.text((12, 10), "Walk, side on, one full step cycle in 8 frames (0.09 s apart); feet stay planted while down", fill=INK, font=f_mid)
    for k in range(8):
        im = Image.open(os.path.join(src, "strip_side_%d.png" % k)).convert("RGB").crop(box)
        x = (k % 4) * cw
        y = hh + (k // 4) * (ch + 30)
        d.text((x + 10, y + 4), "%d" % (k + 1), fill=GOLD, font=f_mid)
        sheet.paste(im, (x, y + 28))
    out = os.path.join(SHOTS, "C_fit_walk_strip.jpg")
    sheet.save(out, quality=88)
    print(out, sheet.size, os.path.getsize(out))


def owner(src, best, walk, warn, bite):
    f_big = ImageFont.truetype(BOLD, 44)
    f_mid = ImageFont.truetype(BOLD, 22)
    f_small = ImageFont.truetype(FONT, 18)
    cw, ch = 620, 349
    gap = 12
    top_h = 70
    sheet = Image.new("RGB", (3 * cw + 4 * gap, top_h + ch + 70 + ch + 50), BG)
    d = ImageDraw.Draw(sheet)
    d.text((gap, 18), "Detail: pick 1, 2 or 3 (side on, 2 m, under the torch)", fill=INK, font=f_mid)
    fig = figures()
    for c, (v, tag) in enumerate(VARIANTS):
        im = Image.open(os.path.join(src, "%s_1_side_2m_torch.png" % v)).convert("RGB").crop((240, 135, 800, 450))
        im = im.resize((cw, ch), Image.LANCZOS)
        x = gap + c * (cw + gap)
        sheet.paste(im, (x, top_h))
        d.rectangle([x + 8, top_h + 8, x + 64, top_h + 64], fill=(0, 0, 0))
        d.text((x + 22, top_h + 10), "%d" % (c + 1), fill=GOLD, font=f_big)
        f = fig.get(v, {})
        d.text((x + 76, top_h + 18), "%s triangles" % format(f.get("triangles", 0), ","), fill=INK, font=f_small)
    y2 = top_h + ch + 20
    best_n = [v for v, _ in VARIANTS].index(best) + 1
    d.text((gap, y2 + 6), "Movement, shown on %d: walking, warning move (held), bite" % best_n, fill=INK, font=f_mid)
    y2 += 50
    for c, (p, lab) in enumerate(((walk, "walking"), (warn, "warning move, held"), (bite, "bite, jaw snapping shut"))):
        im = Image.open(p).convert("RGB")
        w, h = im.size
        im = im.crop((int(w * 0.16), int(h * 0.16), int(w * 0.84), int(h * 0.84))).resize((cw, ch), Image.LANCZOS)
        x = gap + c * (cw + gap)
        sheet.paste(im, (x, y2))
        d.text((x + 4, y2 + ch + 8), lab, fill=INK, font=f_small)
    out = os.path.join(SHOTS, "for_owner_detail_and_pose.jpg")
    sheet.save(out, quality=88)
    print(out, sheet.size, os.path.getsize(out))


if __name__ == "__main__":
    job = sys.argv[1]
    if job == "detail":
        detail(sys.argv[2])
    elif job == "strip":
        strip(sys.argv[2])
    elif job == "owner":
        owner(sys.argv[2], sys.argv[3], sys.argv[4], sys.argv[5], sys.argv[6])
