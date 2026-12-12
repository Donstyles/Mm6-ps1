# PROTOTYPE - NOT FOR PRODUCTION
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
rest_t = {n["name"]: n.get("translation", [0, 0, 0]) for n in rj["nodes"]}
clips = {}
for path in sys.argv[3:]:
    j, binc = glb_io.read_glb(path)
    for a in j.get("animations", []):
        tracks = {}
        length = 0.0
        for c in a["channels"]:
            node = j["nodes"][c["target"]["node"]]["name"]
            path_k = c["target"]["path"]
            s = a["samplers"][c["sampler"]]
            t = glb_io.accessor(j, binc, s["input"])[:, 0]
            v = glb_io.accessor(j, binc, s["output"])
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
