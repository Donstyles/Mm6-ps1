# PROTOTYPE - NOT FOR PRODUCTION
# Record of the script that ran route A's paid step from this session's scratch folder (paths are that session's; kept for the settings).
import sys, json
sys.path.insert(0, "/home/user/Mm6-ps1/prototypes/creature-route-spike/tools")
import meshy
model, label = sys.argv[1], sys.argv[2]
prompt = open(sys.argv[3]).read().strip()
aspect = sys.argv[4] if len(sys.argv) > 4 else "4:3"
t = meshy.run("text-to-image", {"ai_model": model, "prompt": prompt, "aspect_ratio": aspect},
              "/tmp/claude-0/s/486740622801/scratchpad/creature/log/tasks.jsonl", label)
for i, u in enumerate(t["image_urls"]):
    meshy.download(u, "/tmp/claude-0/s/486740622801/scratchpad/creature/dl/%s_%d" % (label, i), "image.png")
