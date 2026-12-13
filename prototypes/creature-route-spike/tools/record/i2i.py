# PROTOTYPE - NOT FOR PRODUCTION
# Record of the script that ran route A's paid step from this session's scratch folder (paths are that session's; kept for the settings).
import sys
sys.path.insert(0, "/home/user/Mm6-ps1/prototypes/creature-route-spike/tools")
import meshy
model, label, ref, promptf, mode = sys.argv[1:6]
p = {"ai_model": model, "prompt": open(promptf).read().strip(), "reference_image_urls": [meshy.data_uri(ref)]}
if mode == "multi":
    p["generate_multi_view"] = True
else:
    p["aspect_ratio"] = mode
t = meshy.run("image-to-image", p, "/tmp/claude-0/s/486740622801/scratchpad/creature/log/tasks.jsonl", label)
for i, u in enumerate(t["image_urls"]):
    meshy.download(u, "/tmp/claude-0/s/486740622801/scratchpad/creature/dl/%s_%d" % (label, i), "image.png")
