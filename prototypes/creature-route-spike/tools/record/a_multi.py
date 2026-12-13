# PROTOTYPE - NOT FOR PRODUCTION
# Record of the script that ran route A's paid step from this session's scratch folder (paths are that session's; kept for the settings).
import sys, json
sys.path.insert(0, "/home/user/Mm6-ps1/prototypes/creature-route-spike/tools")
import meshy
D = "/tmp/claude-0/s/486740622801/scratchpad/creature/dl/"
imgs = [D + "A4_mv_nbp_1/image.png", D + "A1_side_nbp_0/image.png", D + "A4_mv_nbp_2/image.png"]
p = {"image_urls": [meshy.data_uri(i) for i in imgs], "ai_model": "meshy-7.5", "should_remesh": True,
     "topology": "triangle", "target_polycount": 15000, "should_texture": True, "texture_model": "meshy-7",
     "texture_resolution": "2k", "enable_pbr": False, "target_formats": ["glb"], "multi_view_thumbnails": True}
t = meshy.run("multi-image-to-3d", p, "/tmp/claude-0/s/486740622801/scratchpad/creature/log/tasks.jsonl", "A5_multi_3d", every=10)
json.dump(t, open("/tmp/claude-0/s/486740622801/scratchpad/creature/log/A5_task.json", "w"), indent=1)
meshy.download(t["model_urls"]["glb"], D + "A5_glb", "model.glb")
meshy.download(t["thumbnail_url"], D + "A5_thumb", "thumb.png")
