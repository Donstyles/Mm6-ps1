# PROTOTYPE - NOT FOR PRODUCTION
# Writes the four stills of each route as JPEGs into shots/ and builds the comparison sheet
# shots/compare_A_B_old.jpg: rows old, A, B, C; columns the four set-ups.
# Usage: python3 tools/make_sheet.py <scratch dir holding render_a, render_b, render_c>
import os
import sys
from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
SPIKE = os.path.dirname(HERE)
OLD = os.path.join(SPIKE, "..", "owners-look-spike", "shots")
scratch = sys.argv[1]
names = ["1_side_on_2m_torch_corridor", "2_three_quarter_4m_sun_court",
         "3_warning_move_2_5m_corridor", "4_walk_8m_court"]
old = ["04_side_on_at_its_nearest_under_the_torch_after_the_first_strike.jpg",
       "01_warning_move_in_sun_with_its_shadow.jpg",
       "02_warning_move_under_the_torch_in_the_corridor.jpg",
       "03_kindle_light_on_the_corridor_at_7_5m.jpg"]
cols = ["Side on, 2 m, under the torch", "Three-quarter, 4 m, in the sun",
        "Warning move, 2.5 m, corridor", "Walking, 8 m, in the court"]
rows = [("OLD", "Turned down by the owner", "look test, nearest set-ups"),
        ("A", "Faithful 3D model", "15,000 triangles, 1024 px texture"),
        ("B", "Pre-rendered sprites of A", "8 directions, 576 x 288 px frames"),
        ("C", "3D from owner's pictures", "15,000 triangles, 1024 px texture")]
cw, ch, lw, hh = 640, 360, 310, 50
font = "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"
bold = "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"
f_big = ImageFont.truetype(bold, 40)
f_mid = ImageFont.truetype(bold, 19)
f_small = ImageFont.truetype(font, 16)
sheet = Image.new("RGB", (lw + 4 * cw, hh + 4 * ch), (24, 24, 24))
d = ImageDraw.Draw(sheet)
for c, t in enumerate(cols):
    d.text((lw + c * cw + 12, 14), t, fill=(235, 235, 235), font=f_mid)
for r, (tag, line1, line2) in enumerate(rows):
    y = hh + r * ch
    d.text((16, y + 20), tag, fill=(255, 220, 140), font=f_big)
    d.text((16, y + 80), line1, fill=(235, 235, 235), font=f_mid)
    d.text((16, y + 108), line2, fill=(190, 190, 190), font=f_small)
    for c in range(4):
        if tag == "OLD":
            p = os.path.join(OLD, old[c])
        else:
            low = tag.lower()
            p = os.path.join(scratch, "render_" + low, "%s_%s.png" % (tag, names[c]))
            Image.open(p).convert("RGB").save(os.path.join(SPIKE, "shots", "%s_%s.jpg" % (tag, names[c])), quality=88)
        im = Image.open(p).convert("RGB").resize((cw - 4, ch - 4), Image.LANCZOS)
        sheet.paste(im, (lw + c * cw + 2, y + 2))
d.text((16, hh + 4 * ch - 60), "Old row: the look test had no", fill=(150, 150, 150), font=f_small)
d.text((16, hh + 4 * ch - 40), "8 m walk; its 7.5 m shot is shown.", fill=(150, 150, 150), font=f_small)
out = os.path.join(SPIKE, "shots", "compare_A_B_old.jpg")
sheet.save(out, quality=88)
print(out, sheet.size, os.path.getsize(out))
