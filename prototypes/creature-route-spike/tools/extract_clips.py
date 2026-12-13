# PROTOTYPE - NOT FOR PRODUCTION
# Copied from prototypes/figure-route-spike/tools/ for the creature route spike (this line added).
# Pulls the animation clips out of the service's .glb files into one small JSON data file, so the
# Godot side builds every clip from data and needs no downloaded file. Rotations are kept for
# every joint; a translation only where it moves more than 1 mm from the joint's rest.
# Usage: python3 -I tools/extract_clips.py <out.json> <rest.glb> <clips1.glb> [clips2.glb ...]
import json
import os
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import glb_io  # noqa: E402

out_path, rest_path = sys.argv[1], sys.argv[2]
rj, _ = glb_io.read_glb(rest_path)
rest_t = {n.get("name", ""): n.get("translation", [0, 0, 0]) for n in rj["nodes"]}


def qmul(a, b):
    x1, y1, z1, w1 = a
    x2, y2, z2, w2 = b
    return np.array([w1 * x2 + x1 * w2 + y1 * z2 - z1 * y2, w1 * y2 - x1 * z2 + y1 * w2 + z1 * x2,
                     w1 * z2 + x1 * y2 - y1 * x2 + z1 * w2, w1 * w2 - x1 * x2 - y1 * y2 - z1 * z2])


def qrot(q, v):
    p = qmul(qmul(q, np.array([v[0], v[1], v[2], 0.0])), q * np.array([-1, -1, -1, 1]))
    return p[:3]


def above_root(j):
    """The turn of the nodes above the 'root' joint (the armature): the library clips come in an
    armature turned +90 degrees about x, with the root turned back, unlike the rigged file."""
    par = {}
    for i, n in enumerate(j["nodes"]):
        for c in n.get("children", []):
            par[c] = i
    ri = [i for i, n in enumerate(j["nodes"]) if n.get("name") == "root"][0]
    q = np.array([0.0, 0.0, 0.0, 1.0])
    i = par.get(ri)
    while i is not None:
        q = qmul(np.array(j["nodes"][i].get("rotation", [0, 0, 0, 1]), float), q)
        i = par.get(i)
    return q


rest_above = above_root(rj)
clips = {}
for path in sys.argv[3:]:
    j, binc = glb_io.read_glb(path)
    # bring the root's keys into the rigged file's frame: C = rest_above^-1 * clip_above
    corr = qmul(rest_above * np.array([-1, -1, -1, 1]), above_root(j))
    fix = np.abs(corr[:3]).max() > 1e-4
    if fix:
        print("root keys turned by", np.round(corr, 4).tolist(), "into the rigged file's frame")
    for a in j.get("animations", []):
        tracks = {}
        length = 0.0
        for c in a["channels"]:
            node = j["nodes"][c["target"]["node"]].get("name", "")
            path_k = c["target"]["path"]
            s = a["samplers"][c["sampler"]]
            t = glb_io.accessor(j, binc, s["input"])[:, 0]
            v = glb_io.accessor(j, binc, s["output"])
            if fix and node == "root" and path_k == "rotation":
                v = np.array([qmul(corr, q) for q in v])
            if fix and node == "root" and path_k == "translation":
                v = np.array([qrot(corr, t) for t in v])
            length = max(length, float(t.max()))
            if path_k == "scale":
                if np.abs(v - 1).max() < 1e-3:
                    continue
            if path_k == "translation":
                if np.abs(v - np.array(rest_t.get(node, [0, 0, 0]))).max() < 1e-3:
                    continue
            tracks.setdefault(node, {})[path_k] = {"t": np.round(t, 4).tolist(), "v": np.round(v, 4).tolist()}
        clips[a["name"]] = {"length": round(length, 4), "tracks": tracks}
        print(a["name"], "length %.2f" % length, "joints", len(tracks))
json.dump({"_comment": "PROTOTYPE - NOT FOR PRODUCTION. Clips from the model service's quadruped rig, as joint rotations (x,y,z,w) and translations.", "clips": clips}, open(out_path, "w"), separators=(",", ":"))
print("wrote", out_path, os.path.getsize(out_path), "bytes")
