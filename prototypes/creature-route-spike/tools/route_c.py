# PROTOTYPE - NOT FOR PRODUCTION
# Route C in one command: the owner's picture of a creature on a flat fuchsia (#FF00FF) background
# becomes a rigged figure staged in the same corridor and court as routes A and B.
#   1. keys out only the fuchsia joined to the picture's border (a flood fill, so fuchsia showing inside
#      the mouth is kept and recoloured as mouth), soft 3 px edge, magenta pulled out of the rim, crops
#   2. multi-image to 3D with two to four pictures (image to 3D with one), route A's settings (meshy-7.5, remeshed to 15,000 triangles, meshy-7
#      texture at 2k, no PBR maps)
#   3. tools/rig_clips.py: quadruped rig (by the 3D task's id) and walk, library clips, 1024 px texture
#   4. Godot renders the four stills (and with --clip the clip) under the same staging
# Usage (from the repository root; the scratch folder holds every download):
#   python3 -I prototypes/creature-route-spike/tools/route_c.py <front.png> [<side.png> ...] --scratch <dir> \
#       [--name C] [--height 0.6] [--turn auto|<deg>] [--clips 1253,1249,1196,1180] [--no_render] [--clip]
# Costs about 30 + 5 + 3 per library clip credits. Meshy credits are off limits until the owner says
# otherwise: tools/meshy.py refuses every paid task unless MESHY_OWNER_SAID_YES=1 is set.
# Downloads refuse a folder that is not empty, so give each run a new --scratch folder.
import argparse
import json
import os
import shutil
import subprocess
import sys

import numpy as np
from PIL import Image, ImageFilter

HERE = os.path.dirname(os.path.abspath(__file__))
SPIKE = os.path.dirname(HERE)
sys.path.insert(0, HERE)
import meshy  # noqa: E402

ap = argparse.ArgumentParser()
ap.add_argument("pictures", nargs="+", help="one picture, or two to four views of the same creature (the first is taken as its front)")
ap.add_argument("--scratch", required=True)
ap.add_argument("--name", default="C")
ap.add_argument("--height", type=float, default=0.6)
ap.add_argument("--turn", default="auto")
ap.add_argument("--clips", default="1184,1249,1196,1180,1182")
ap.add_argument("--faces", type=int, default=15000)
ap.add_argument("--no_render", action="store_true")
ap.add_argument("--clip", action="store_true", help="also render the 9 s clip")
ap.add_argument("--keyed_only", action="store_true", help="stop after keying (free; to check the cut-out)")
a = ap.parse_args()

name = a.name
work = os.path.join(a.scratch, "work")
dl = os.path.join(a.scratch, "dl")
os.makedirs(work, exist_ok=True)


KEY = np.array([1.0, 0.0, 1.0])
MOUTH = np.array([0.30, 0.13, 0.11])   # what fuchsia enclosed by the creature (between the teeth) becomes


def key_fuchsia(src, dst):
    """Keys only the backdrop: the fuchsia region connected to the picture's border (a flood fill),
    with a soft edge, the edge colours unmixed from the fuchsia. Fuchsia not connected to the border
    (seen between closed teeth) is not made see-through: it is unmixed onto a dark mouth colour.
    Pink flesh inside an open mouth is far enough from the key colour to be left alone."""
    from scipy import ndimage
    im = np.asarray(Image.open(src).convert("RGB")).astype(np.float32) / 255.0
    r, g, b = im[..., 0], im[..., 1], im[..., 2]
    # how much of the key a pixel holds: the key has red and blue at 1 and green at 0, so
    # min(r, b) - g is 1 on the backdrop, falls as the creature mixes in, and stays near 0 on pink
    # flesh (whose green is not far below its blue)
    fu = np.clip((np.minimum(r, b) - g) / 0.95, 0.0, 1.0)
    lab, n = ndimage.label(fu > 0.45)
    border = np.unique(np.concatenate([lab[0], lab[-1], lab[:, 0], lab[:, -1]]))
    bg = np.isin(lab, border[border > 0])                 # the backdrop: flood filled from the border
    band = ndimage.binary_dilation(bg, iterations=3) & ~bg
    share = 1.0 - np.clip((fu - 0.06) / 0.8, 0.0, 1.0)    # the creature's share of a mixed pixel
    alpha = np.ones_like(r)
    alpha[band] = share[band]
    alpha[bg] = 0.0
    # unmix: pixel = a * creature + (1 - a) * key, so creature = (pixel - (1 - a) * key) / a
    a3 = np.clip(share, 0.2, 1.0)[..., None]
    un = np.clip((im - (1.0 - a3) * KEY) / a3, 0.0, 1.0)
    out = np.where(band[..., None], un, im)
    # inside the creature (not the backdrop): fuchsia between closed teeth, or key colour mixed into
    # the teeth, is unmixed and laid onto a dark mouth colour, kept opaque
    inside = (fu > 0.06) & ~bg & ~band
    s3 = share[..., None]
    out = np.where(inside[..., None], s3 * un + (1.0 - s3) * MOUTH, out)
    enclosed = inside & (fu > 0.45)
    # backdrop pixels take the colour of the nearest creature pixel, so the soft edge has no fringe
    _, (iy, ix) = ndimage.distance_transform_edt(alpha < 0.5, return_indices=True)
    out = np.where((alpha < 0.5)[..., None], out[iy, ix], out)
    a8 = Image.fromarray((np.clip(alpha, 0, 1) * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(0.6))
    rgba = Image.fromarray((np.clip(out, 0, 1) * 255).astype(np.uint8)).convert("RGBA")
    rgba.putalpha(a8)
    bb = a8.point(lambda v: 255 if v > 20 else 0).getbbox()
    pad = int(0.06 * max(bb[2] - bb[0], bb[3] - bb[1]))
    bb = (max(0, bb[0] - pad), max(0, bb[1] - pad), min(rgba.width, bb[2] + pad), min(rgba.height, bb[3] + pad))
    rgba = rgba.crop(bb)
    rgba.save(dst)
    print("keyed %s -> %s, %dx%d; backdrop %.0f%%, fuchsia inside the creature recoloured: %d pixels" % (
        src, dst, rgba.width, rgba.height, 100.0 * float(bg.mean()), int(enclosed.sum())))
    return dst


keyed = [key_fuchsia(pic, os.path.join(work, "%s_keyed_%d.png" % (name, k))) for k, pic in enumerate(a.pictures)]
if a.keyed_only:
    sys.exit(0)

# 2. 3D with route A's settings: several views go to multi-image to 3D, one to image to 3D
p = {"ai_model": "meshy-7.5", "should_remesh": True, "topology": "triangle", "target_polycount": a.faces,
     "should_texture": True, "texture_model": "meshy-7", "texture_resolution": "2k", "enable_pbr": False,
     "target_formats": ["glb"]}
log = os.path.join(a.scratch, "log", "tasks.jsonl")
os.makedirs(os.path.dirname(log), exist_ok=True)
if len(keyed) > 1:
    p["image_urls"] = [meshy.data_uri(k) for k in keyed]
    t = meshy.run("multi-image-to-3d", p, log, name + "_3d", every=10)
else:
    p["image_url"] = meshy.data_uri(keyed[0])
    t = meshy.run("image-to-3d", p, log, name + "_3d", every=10)
json.dump(t, open(os.path.join(a.scratch, "log", name + "_3d.json"), "w"), indent=1)
src = meshy.download(t["model_urls"]["glb"], os.path.join(dl, name + "_3d"), "model.glb")

# 3. rig, walk, clips, into the spike
low = name.lower()
model_out = os.path.join(SPIKE, "model", "needlejaw_%s.glb" % low)
clips_out = os.path.join(SPIKE, "data", "clips_%s.json" % low)
subprocess.check_call([sys.executable, "-I", os.path.join(HERE, "rig_clips.py"), src, name, "--scratch", a.scratch,
                       "--model_out", model_out, "--clips_out", clips_out, "--height", str(a.height), "--task_id", t["id"],
                       "--turn", a.turn, "--clips", a.clips])
for k, kp in enumerate(keyed):
    shutil.copy(kp, os.path.join(SPIKE, "model", "needlejaw_%s_source_%d.png" % (low, k)))

# 4. the four stills in the same staging
if not a.no_render:
    out = os.path.join(a.scratch, "render_" + low)
    cmd = ["timeout", "1200", "xvfb-run", "-a", "-s", "-screen 0 1280x720x24", "godot", "--path", SPIKE,
           "--rendering-driver", "opengl3", "--rendering-method", "gl_compatibility", "--",
           "--route", low, "--out", out, "--shots", os.path.join(SPIKE, "shots"), "--part", "stills"]
    subprocess.check_call(cmd)
    if a.clip:
        subprocess.check_call(cmd[:-1] + ["clip"])
        subprocess.check_call(["bash", os.path.join(SPIKE, "tools", "make_mp4.sh"), out, low])
    print("stills in", os.path.join(SPIKE, "shots"))
