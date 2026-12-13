# PROTOTYPE - NOT FOR PRODUCTION
# The shared back half of routes A and C: from the service's textured, unrigged .glb to a rigged
# figure and its clips inside this spike.
#   1. rigs it with the service's quadruped rig by the 3D task's id (which also returns a walk).
#      Found in this spike: the same model sent as a file (model_url) came back with 67 generic
#      joints, no walk and "skeleton not recognized"; sent by task id it got the 29-joint quadruped
#      skeleton and a walk. With no task id the file is sent, turned to face +Z first (the rigger's rule),
#   3. applies library clips (3 credits each) in one task,
#   4. pulls every clip out into one JSON data file (tools/extract_clips.py),
#   5. writes the rigged figure into the spike with its texture resized to 1024 px.
# Downloads land in their own new folders under <scratch>/dl/; nothing downloaded is run.
# Usage:
#   python3 -I tools/rig_clips.py <textured.glb> <name> --scratch <dir> --model_out <glb> \
#       --clips_out <json> [--task_id <3D task id>] [--rig_task <rig id, to reuse>] [--height 0.6]
#       [--turn auto|<degrees>] [--clips 1184,1249,1196,1180]
import argparse
import json
import os
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import glb_prep  # noqa: E402
import meshy  # noqa: E402

ap = argparse.ArgumentParser()
ap.add_argument("src")
ap.add_argument("name")
ap.add_argument("--scratch", required=True)
ap.add_argument("--model_out", required=True)
ap.add_argument("--clips_out", required=True)
ap.add_argument("--height", type=float, default=0.6)
ap.add_argument("--turn", default="auto", help="degrees about up, or auto: head end found by glb_prep.facing")
ap.add_argument("--clips", default="1184,1249,1196,1180")
ap.add_argument("--tex", type=int, default=1024)
ap.add_argument("--task_id", default="", help="the 3D task to rig by id (preferred)")
ap.add_argument("--rig_task", default="", help="reuse this finished rig task")
a = ap.parse_args()

dl = os.path.join(a.scratch, "dl")
work = os.path.join(a.scratch, "work")
log = os.path.join(a.scratch, "log", "tasks.jsonl")
os.makedirs(work, exist_ok=True)
os.makedirs(os.path.dirname(log), exist_ok=True)

# 1. rig (by task id when given; else the file, turned to face +Z)
if a.rig_task:
    t = meshy._req("GET", "/v1/rigging/" + a.rig_task)
elif a.task_id:
    t = meshy.run("rigging", {"input_task_id": a.task_id, "animation_type": "quadruped", "height_meters": a.height},
                  log, a.name + "_rig", every=5)
else:
    ax, a_end, b_end = glb_prep.facing(a.src)
    if a.turn == "auto":
        import numpy as np
        # the head end carries the jaw: the end whose top is higher (the tail runs low to the ground)
        head = ax if b_end[0] >= a_end[0] else -ax
        turn = -float(np.degrees(np.arctan2(head[0], head[1])))
        turn = 0.0 if abs(turn) < 20.0 else round(turn / 90.0) * 90.0
    else:
        turn = float(a.turn)
    src = a.src
    if turn != 0.0:
        src = os.path.join(work, a.name + "_faced.glb")
        glb_prep.rotate(a.src, src, turn)
    print("turned %.0f degrees" % turn)
    t = meshy.run("rigging", {"model_url": meshy.data_uri(src), "animation_type": "quadruped", "height_meters": a.height},
                  log, a.name + "_rig", every=5)
json.dump(t, open(os.path.join(a.scratch, "log", a.name + "_rig.json"), "w"), indent=1)
r = t["result"]
rigged = meshy.download(r["rigged_character_glb_url"], os.path.join(dl, a.name + "_rigged"), "rigged.glb")
clip_files = []
ba = r.get("basic_animations") or {}
if not ba.get("walking_glb_url"):
    raise SystemExit("the rigger did not recognise a four-legged skeleton (no walk came back); see the README")
clip_files.append(meshy.download(ba["walking_glb_url"], os.path.join(dl, a.name + "_walk"), "walking.glb"))

# 3. library clips
ids = [int(x) for x in a.clips.split(",") if x.strip()]
if ids:
    ta = meshy.run("animations", {"rig_task_id": t["id"], "action_ids": ids}, log, a.name + "_clips", every=5)
    json.dump(ta, open(os.path.join(a.scratch, "log", a.name + "_clips.json"), "w"), indent=1)
    clip_files.append(meshy.download(ta["result"]["animation_glb_url"], os.path.join(dl, a.name + "_clips"), "clips.glb"))

# 4. clips to data
subprocess.check_call([sys.executable, "-I", os.path.join(HERE, "extract_clips.py"), a.clips_out, rigged] + clip_files)

# 5. the figure, texture at 1024
glb_prep.shrink(rigged, a.model_out, a.tex)
glb_prep.info(a.model_out)
print("rig task %s" % t["id"])
