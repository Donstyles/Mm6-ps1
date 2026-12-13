# PROTOTYPE - NOT FOR PRODUCTION
# The texture pass's owner picture: old skin (left) against the repainted skin (right), at 2 m under
# the torch (top) and 8 m in the sun (bottom), each a plain 960 x 540 render; the 8 m shots carry a
# 3x nearest-neighbour inset so the creature's pixels can be seen.
# Usage: python3 tools/make_texture_sheet.py <old skincheck dir> <new skincheck dir> <out jpg>
import sys

from PIL import Image, ImageDraw, ImageFont

old, new, out = sys.argv[1:4]
W, H, BAR = 960, 540, 40
S = Image.new("RGB", (W * 2, BAR + H * 2), (20, 20, 20))
try:
    font = ImageFont.truetype("DejaVuSans.ttf", 22)
except OSError:
    font = ImageFont.load_default()
d = ImageDraw.Draw(S)
d.text((16, 8), "OLD skin (fit pass, 256 px photo bake)", fill=(255, 255, 255), font=font)
d.text((W + 16, 8), "NEW skin (painted shapes, 512 px)", fill=(255, 255, 255), font=font)
rows = [("skin_1_side_2m_torch", "2 m, torch, corridor", None),
        ("skin_2_side_8m_sun", "8 m, sun, court (inset 3x)", (390, 235, 550, 300))]
for r, (name, label, inset) in enumerate(rows):
    for c, folder in enumerate((old, new)):
        im = Image.open("%s/%s.png" % (folder, name)).convert("RGB")
        if inset:
            z = im.crop(inset)
            z = z.resize((z.width * 3, z.height * 3), Image.NEAREST)
            im.paste(z, (W - z.width - 8, 40))       # top right, clear of the creature itself
            ImageDraw.Draw(im).rectangle([W - z.width - 9, 39, W - 8, 40 + z.height], outline=(255, 255, 255))
        ImageDraw.Draw(im).text((12, 10), label, fill=(255, 255, 160), font=font)
        S.paste(im, (c * W, BAR + r * H))
S.save(out, quality=90)
print(out, S.size)
