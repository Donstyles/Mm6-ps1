# PROTOTYPE - NOT FOR PRODUCTION
# Makes route C's test picture: route A's source picture (a creature on plain light grey) put on a
# flat fuchsia (#FF00FF) backdrop, as the owner's pictures will arrive. The grey is found by its
# colour, grown from the picture's border, so grey inside the creature is kept.
# Usage: python3 -I tools/make_fuchsia_test.py <in.png> <out.png>
import sys

import numpy as np
from PIL import Image, ImageFilter
from scipy import ndimage

src, dst = sys.argv[1], sys.argv[2]
im = np.asarray(Image.open(src).convert("RGB")).astype(np.float32)
h, w, _ = im.shape
border = np.concatenate([im[:8].reshape(-1, 3), im[-8:].reshape(-1, 3), im[:, :8].reshape(-1, 3), im[:, -8:].reshape(-1, 3)])
bg = np.median(border, 0)
# the backdrop is a soft gradient: compare with a heavily blurred copy of the picture's border colour
sat = im.max(2) - im.min(2)
d = np.abs(im - bg).max(2)
cand = (d < 28.0) & (sat < 14.0)
lab, n = ndimage.label(cand)
edge_labels = np.unique(np.concatenate([lab[0], lab[-1], lab[:, 0], lab[:, -1]]))
mask_bg = np.isin(lab, edge_labels[edge_labels > 0])
mask_bg = ndimage.binary_opening(mask_bg, iterations=1)
a = Image.fromarray(((~mask_bg) * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(0.8))
alpha = np.asarray(a).astype(np.float32)[..., None] / 255.0
fu = np.array([255.0, 0.0, 255.0])
out = im * alpha + fu * (1.0 - alpha)
Image.fromarray(out.astype(np.uint8)).save(dst)
print("backdrop", bg.round(1).tolist(), "-> fuchsia; creature share %.1f%%" % (100.0 * float((~mask_bg).mean())), dst)
