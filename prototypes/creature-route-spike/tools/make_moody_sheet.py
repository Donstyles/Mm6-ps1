# PROTOTYPE - NOT FOR PRODUCTION
# The moody skin pass's owner picture: a row per strength (A light, B middle, C heavy), each with the
# plain 960 x 540 render at 2 m under the torch and at 8 m in the sun (with a 3x nearest-neighbour
# inset of the creature), a big letter on the left.
# Usage: python3 tools/make_moody_sheet.py <dir holding c2_moody_a, _b, _c skincheck folders> <out jpg>
import sys

from PIL import Image, ImageDraw, ImageFont

root, out = sys.argv[1:3]
W, H, LET, BAR = 960, 540, 140, 40
S = Image.new("RGB", (LET + W * 2, BAR + H * 3), (18, 18, 18))


def font(sz):
    try:
        return ImageFont.truetype("DejaVuSans-Bold.ttf", sz)
    except OSError:
        return ImageFont.load_default()


d = ImageDraw.Draw(S)
d.text((LET + 16, 8), "2 m, torch, corridor", fill=(255, 255, 255), font=font(22))
d.text((LET + W + 16, 8), "8 m, sun, court (inset 3x)", fill=(255, 255, 255), font=font(22))
INSET = (390, 235, 550, 300)
for r, k in enumerate("abc"):
    folder = "%s/c2_moody_%s" % (root, k)
    near = Image.open(folder + "/skin_1_side_2m_torch.png").convert("RGB")
    far = Image.open(folder + "/skin_2_side_8m_sun.png").convert("RGB")
    z = far.crop(INSET)
    z = z.resize((z.width * 3, z.height * 3), Image.NEAREST)
    far.paste(z, (W - z.width - 8, 40))
    ImageDraw.Draw(far).rectangle([W - z.width - 9, 39, W - 8, 40 + z.height], outline=(255, 255, 255))
    y = BAR + r * H
    S.paste(near, (LET, y))
    S.paste(far, (LET + W, y))
    d.text((30, y + H // 2 - 70), k.upper(), fill=(255, 255, 255), font=font(120))
S.save(out, quality=90)
print(out, S.size)
