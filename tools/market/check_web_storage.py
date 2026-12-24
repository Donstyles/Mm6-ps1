"""Exercise the actual watch format across five reloads in a disposable Chromium profile.

Requires the Godot Web template, Python Playwright and either Chromium on PATH or
Playwright's installed Chromium. Builds only the storage portion of the chapter.
"""
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
import shutil
import tempfile
from threading import Thread

from playwright.sync_api import sync_playwright

from build import ROOT, godot, shared_runtime


def stage_project(stage: Path):
    # No player directories, normal save files or production Web origins are used.
    shared_runtime(stage, storage_only=True)
    chapter = stage / "src/market"
    chapter.mkdir(parents=True)
    for name in ("record.gd", "tables.gd", "rite.gd", "checkpoint.gd", "company.gd", "goods.gd", "goods.json", "acts.json",
                 "options.gd", "settings.json", "conditions.gd", "conditions.json"):
        shutil.copy2(ROOT / "src/market" / name, chapter / name)
    party = stage / "assets/data/party"
    party.mkdir(parents=True)
    for name in ("party_first_party.json", "party_callings.json"):
        shutil.copy2(ROOT / "assets/data/party" / name, party / name)
    (stage / "project.godot").write_text('''config_version=5
[application]
config/name="Ward Storage Test"
run/main_scene="res://main.tscn"
[display]
window/size/viewport_width=320
window/size/viewport_height=180
[rendering]
renderer/rendering_method="gl_compatibility"
''')
    (stage / "export_presets.cfg").write_text('''[preset.0]
name="web"
platform="Web"
runnable=true
export_filter="all_resources"
include_filter="*.json"
exclude_filter=""
script_export_mode=2
[preset.0.options]
variant/thread_support=false
''')
    (stage / "main.tscn").write_text('''[gd_scene format=3]
[ext_resource type="Script" path="res://main.gd" id="1"]
[node name="WardTest" type="Node"]
script = ExtResource("1")
''')
    (stage / "main.gd").write_text('''extends Node
const Rite = preload("res://src/market/rite.gd")
const Options = preload("res://src/market/options.gd")
func _ready() -> void:
	var prefs := Options.new()
	var r := Rite.new()
	print("persistent ",OS.is_userfs_persistent())
	if not r.resume():
		prefs.value.mouse_y = 1
		prefs.value.look_dead = 23
		prefs.value.volume = 55
		prefs.value.map_size = 1
		prefs.value.guide = 1
		print("settings ",prefs.save_file())
		r.accept()
		r.kindle(0)
		print("written ",r.save_progress())
		r.kindle(1)
		print("replacement ",r.save_progress())
	elif r.recovered:
		print("restored ",r.fires)
		r.formed = true
		r.at_weir = true
		r.nets = 1
		print("rescue ",r.save_progress())
	elif r.at_weir:
		print("one net ",r.nets)
		r.at_weir = false
		r.nets = 3
		r.company.bag.grant("silk")
		r.kindle(1)
		r.kindle(2)
		r.ring()
		r.visited_lift = true
		r.company.bag.grant("pit")
		r.company.bag.grant("stoneleaf")
		r.company.bag.grant("Glassreed")
		r.company.bag.grant("fieldbook")
		r.company.bag.grant("ford")
		r.company.bag.grant("shell")
		r.company.strike(9,"poisoned")
		r.company.bag.counts.mantle = 1
		r.company.bag.wear("mantle",0)
		r.company.bag.forge("mantle",false,false)
		r.company.swap(0,2)
		r.seals = 3
		r.company.bag.grant("west")
		r.company.bag.grant("east")
		r.underground = true
		r.unsealed = true
		print("open ",r.save_progress())
	elif r.welcomed:
		print("brew ",r.company.bag.power("tea")==60 and r.company.bag.remedies().size()==3)
		print("order ",r.company.names[2]=="Aldith" and r.company.callings[2]=="warden" and r.company.bag.worn[2]=="mantle" and r.company.defense(2)==11)
		print("preferences ",prefs.value.mouse_y==1 and prefs.value.look_dead==23 and prefs.value.volume==55 and prefs.value.map_size==1 and prefs.value.guide==1)
		print("home ",r.completed and r.unsealed and not r.underground and r.nets==3 and "silk" in r.company.bag.claimed)
	elif r.unsealed:
		print("crossing ",r.underground and not r.completed)
		print("ford ","ford" in r.company.bag.claimed and r.company.strength(3)==3)
		print("quarry ","fieldbook" in r.company.bag.claimed and r.company.bag.remedies()==PackedStringArray(["poison"]) and not r.company.afflicted() and "pit" in r.company.bag.claimed and "stoneleaf" in r.company.bag.claimed)
		r.company.bag.grant("Sunlace")
		r.company.bag.grant("Starbells")
		r.company.bag.grant("kettle")
		r.underground = false
		r.completed = true
		r.welcomed = true
		print("return ",r.save_progress())
	else:
		print("loaded ",r.fires)
		var bad := ConfigFile.new()
		bad.set_value("ward","version",1)
		print("damage ",bad.save(Rite.SAVE))
	print("checkpoint complete")
''')


def exercise(url: str):
    with sync_playwright() as pw:
        browser = pw.chromium.launch(executable_path=shutil.which("chromium"),
                                     args=["--enable-unsafe-swiftshader", "--use-angle=swiftshader"])
        page = browser.new_page(viewport={"width": 320, "height": 180})
        messages = []
        page.on("console", lambda event: messages.append(event.text))
        for expected in [("settings 0", "written 0", "replacement 0"), ("loaded 3", "damage 0"),
                         ("restored 1", "rescue 0"), ("one net 1", "open 0"),
                         ("crossing true", "quarry true", "ford true", "return 0"),
                         ("home true", "order true", "preferences true", "brew true")]:
            messages.clear()
            with page.expect_console_message(predicate=lambda m: m.text == "checkpoint complete",
                                             timeout=45000):
                page.goto(url)
            for line in ("persistent true", *expected):
                if line not in messages:
                    raise RuntimeError(f"Missing {line!r} in browser output {messages}")
            # Godot batches filesystem synchronization to IndexedDB.
            page.wait_for_timeout(3300)
        browser.close()
    print("PASS Chromium restored formation and forged armor in the new order")
    print("PASS Chromium retained input, sound and exploration preferences independently of the watch")
    print("PASS Chromium restored the previous watch after a damaged save")
    print("PASS Chromium retained the open ford and river shell bonus")
    print("PASS Chromium retained the herb book, then all three remedies and stronger tea")
    print("PASS Chromium kept the Glassreed cure and quarry rewards and cleared temporary poison")
    print("PASS Chromium kept the freed young, Silkward, open Heart and homecoming across reloads")


def main():
    with tempfile.TemporaryDirectory() as tmp:
        stage = Path(tmp) / "project"
        stage_project(stage)
        site = Path(tmp) / "site"
        site.mkdir()
        godot(stage, "--import")
        godot(stage, "--export-release", "web", str(site / "index.html"))
        handler = partial(SimpleHTTPRequestHandler, directory=site)
        with ThreadingHTTPServer(("127.0.0.1", 0), handler) as server:
            Thread(target=server.serve_forever, daemon=True).start()
            try:
                exercise(f"http://127.0.0.1:{server.server_port}/")
            finally:
                server.shutdown()


if __name__ == "__main__":
    main()
