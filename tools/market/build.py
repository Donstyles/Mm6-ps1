"""Bake, exercise and export Lantern Ward without changing campaign settings."""
import argparse
import hashlib
import os
from pathlib import Path
import re
import shutil
import subprocess
import tempfile
import zipfile

ROOT = Path(__file__).resolve().parents[2]
GODOT = os.environ.get("GODOT", "godot")
SCENE = "src/market/market.tscn"
BAKE = "assets/baked/night_market.scn"
PLATFORMS = {
    "linux": ("Linux", "LanternWard.x86_64", "binary_format/embed_pck=true"),
    "windows": ("Windows Desktop", "LanternWard.exe",
                "binary_format/embed_pck=true\napplication/modify_resources=false"),
    "web": ("Web", "index.html",
            "variant/thread_support=false\nhtml/canvas_resize_policy=2\nhtml/focus_canvas_on_start=true"),
}


def godot(folder, *args, env=None):
    command = [GODOT, "--headless", "--path", str(folder), *args]
    if "-s" in args and "tests/market/" in " ".join(args):
        result = subprocess.run(command, cwd=folder, env=env, text=True, timeout=100,
                                stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
        print(result.stdout)
        result.check_returncode()
        suite = Path(args[args.index("-s") + 1]).stem
        marker = {"controller": "Lantern controller failures: 0",
                  "walk": "Lantern Ward failures: 0"}.get(suite, f"COMPLETE {suite}")
        lines = result.stdout.splitlines()
        if ("ERROR:" in result.stdout or marker not in lines
                or any(line.startswith("FAIL ") for line in lines)
                or not any(line.startswith("PASS ") for line in lines)):
            raise RuntimeError(f"{suite} failed or stopped before its completion marker")
    else:
        subprocess.run(command, cwd=folder, check=True, env=env)


def style_loader(page):
    # Keep the engine's compatibility messages and loading progress intact.
    css = """
#status { background:radial-gradient(ellipse at 50% 40%, #242939, #090c15) }
#status-splash { display:none }
#status::before {
    content:"Lantern Ward";
    color:#f6dfa9;
    font:small-caps clamp(28px,6vw,72px) Georgia,serif;
    letter-spacing:.06em;
    margin-bottom:2rem;
}
#status-progress { position:static; width:min(340px,70vw); height:4px; accent-color:#dbab62 }
#status-progress::-webkit-progress-bar { background:#433d37 }
#status-progress::-webkit-progress-value { background:#dbab62 }
"""
    page.write_text(page.read_text().replace("</style>", css + "</style>", 1))


def shared_runtime(stage, *, storage_only=False):
    """Include the same device and frame boundaries in portable builds as in the campaign."""
    files = [
        "audio/engine_voice_output", "audio/voice_output", "audio/voice_bus_pool",
        "core/log/log", "core/log/log_sink",
    ]
    if not storage_only:
        files += [
            "app/ward_driver", "input/input_reader", "input/input_code", "input/raw_batch",
            "input/input_host", "input/engine_input_host", "core/log/console_log_sink",
            "core/clock/clock_view", "core/clock/clock_writer", "core/frame/frame_loop",
            "core/frame/clock_source", "core/frame/deferrer", "core/frame/frame_timer",
            "core/world_query/ward_rays", "core/chance/scenery_chance", "render/ward_view",
        ]
    for name in files:
        dest = stage / "src" / (name + ".gd")
        dest.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(ROOT / "src" / (name + ".gd"), dest)
    if not storage_only:
        shutil.copy2(ROOT / "src/render/ward_view.tscn", stage / "src/render")


def export(destination, targets, *, test=False, release=False):
    # Stage only the self-contained chapter and its flattened world. No absolute
    # paths, caches, fixture directories or other prototypes in the release.
    with tempfile.TemporaryDirectory() as tmp:
        stage = Path(tmp)
        shared_runtime(stage)
        shutil.copytree(ROOT / "src/market", stage / "src/market")
        (stage / "assets/data/party").mkdir(parents=True)
        for name in ["party_first_party.json", "party_callings.json"]:
            shutil.copy2(ROOT / "assets/data/party" / name, stage / "assets/data/party" / name)
        (stage / BAKE).parent.mkdir(parents=True)
        shutil.copy2(ROOT / BAKE, stage / BAKE)
        settings = (ROOT / "project.godot").read_text()
        settings = settings.replace("src/app/app.tscn", SCENE)
        settings = settings.replace('config/name="The Folded Kingdom"',
                                    'config/name="The Folded Kingdom - Lantern Ward"')
        settings = settings.replace("[application]", """[application]
config/icon="res://src/market/art/lantern.svg"
boot_splash/show_image=false
boot_splash/bg_color=Color(0.04, 0.05, 0.08, 1)""")
        settings = settings.replace("[display]", """[display]
window/size/viewport_width=1152
window/size/viewport_height=648
window/handheld/orientation=0""")
        (stage / "project.godot").write_text(settings)
        presets = []
        for i, key in enumerate(targets):
            platform, _, options = PLATFORMS[key]
            presets.append(f'''[preset.{i}]
name="{key}"
platform="{platform}"
runnable=true
export_filter="all_resources"
include_filter="*.txt,*.json"
exclude_filter=""
script_export_mode=2
[preset.{i}.options]
{options}
''')
        (stage / "export_presets.cfg").write_text("\n".join(presets))
        godot(stage, "--import")
        export_targets(stage, destination, targets, test=test, release=release)


def export_targets(stage, destination, targets, *, test, release=False):
    # Keep exports outside the staged project so later targets never import earlier ones.
    with tempfile.TemporaryDirectory() as output:
        folders = {key: Path(output) / key for key in targets}
        for key, fresh in folders.items():
            fresh.mkdir()
            binary = PLATFORMS[key][1]
            godot(stage, "--export-release", key, str(fresh / binary))
            validate_export(fresh, key)
        if test and "web" in folders:
            walk(folders["web"] / "index.pck")
        for key, fresh in folders.items():
            publish(fresh, destination, key, release=release)


def validate_export(fresh, key):
    _, binary, _ = PLATFORMS[key]
    required = [binary]
    if key == "web":
        required += ["index.js", "index.pck", "index.wasm"]
    for name in required:
        path = fresh / name
        if not path.is_file() or not path.stat().st_size:
            raise RuntimeError(f"Godot failed to produce {name}")


def build_card(fresh, key, release):
    """Identify the delivered game even in a source archive without Git metadata."""
    instructions = {
        "windows": "Open LanternWard.exe.",
        "linux": "Run ./LanternWard.x86_64 in the extracted folder.",
        "web": "Serve this folder over HTTP as described in README.md, or use the hosted game link.",
    }
    names = ["index.pck", "index.wasm", "index.js", "index.html"] if key == "web" else [PLATFORMS[key][1]]
    digest = hashlib.sha256()
    for name in names:
        with (fresh / name).open("rb") as binary:
            for chunk in iter(lambda: binary.read(1024 * 1024), b""):
                digest.update(chunk)
    build_id = key + "-" + digest.hexdigest()[:12]
    name = "START-HERE.txt" if release else "PLAYTEST.txt"
    card = Path(__file__).with_name(name).read_text(encoding="utf-8")
    (fresh / name).write_text(card.format(build_id=build_id, launch=instructions[key]), encoding="utf-8")
    print("Release build" if release else "Playtest build", build_id)


def publish(fresh, destination, key, *, release=False):
    """Only distribute files from this export, even when reusing an output directory."""
    validate_export(fresh, key)
    if key == "web":
        style_loader(fresh / PLATFORMS[key][1])
    build_card(fresh, key, release)
    chapter = ROOT / "src/market"
    for doc in [chapter / "CREDITS.md", *sorted((chapter / "art").glob("*OFL.txt"))]:
        shutil.copy2(doc, fresh / doc.name)

    # Keep the illustrated guide usable offline after the ZIP is extracted.
    guide = (chapter / "README.md").read_text(encoding="utf-8")
    if release:
        guide = re.sub(r"^## Build from the repository\n.*?(?=^## )", "", guide, flags=re.M | re.S)
    else:
        guide = guide.replace("START-HERE.txt", "PLAYTEST.txt")
    evidence = ROOT / "production/qa/evidence/lantern-ward"
    for image in re.findall(r"\.\./\.\./production/qa/evidence/lantern-ward/([\w-]+\.jpg)", guide):
        shutil.copy2(evidence / image, fresh / image)
        guide = guide.replace(f"../../production/qa/evidence/lantern-ward/{image}", image)
    (fresh / "README.md").write_text(guide, encoding="utf-8")

    folder = destination / key
    folder.mkdir(parents=True, exist_ok=True)
    name = f"LanternWard-{key}.zip"
    files = sorted(path for path in fresh.iterdir() if path.is_file())
    # Assemble on the destination filesystem. A failed write keeps the previous ZIP intact.
    with tempfile.TemporaryDirectory(dir=destination) as tmp:
        pending = Path(tmp)
        with zipfile.ZipFile(pending / name, "w", compression=zipfile.ZIP_DEFLATED) as archive:
            for path in files:
                archive.write(path, path.name)
                shutil.copy2(path, pending / path.name)
        for path in files:
            (pending / path.name).replace(folder / path.name)
        (pending / name).replace(destination / name)


def walk(pack=None):
    # Load the shipping PCK from outside the source tree to catch missing assets.
    folder = pack.parent if pack else ROOT
    options = ["--main-pack", str(pack)] if pack else []
    with tempfile.TemporaryDirectory() as tmp:
        godot(folder, *options, "--fixed-fps", "60", "-s", str(ROOT / "tests/market/walk.gd"),
              env=dict(os.environ, XDG_DATA_HOME=tmp, WARD_TEST_DIR=tmp))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--bake", action="store_true", help="Force a fresh hill town bake")
    parser.add_argument("--test", action="store_true", help="Walk the chapter using throwaway saves")
    parser.add_argument("--export", nargs="+", choices=PLATFORMS)
    parser.add_argument("--campaign", action="store_true", help="Prepare and use the main project title for --test or --play")
    parser.add_argument("--play", action="store_true", help="Run the chapter after building")
    parser.add_argument("--release", action="store_true", help="Package player instructions in a separate release directory")
    parser.add_argument("--out", type=Path)
    args = parser.parse_args()
    if args.release and not args.export:
        parser.error("--release needs --export")
    if args.out is None:
        args.out = ROOT.parent / ("lantern-release" if args.release else "lantern-builds")
    godot(ROOT, "--import")
    if args.bake or not (ROOT / "assets/baked/hill_town/manifest.res").exists():
        godot(ROOT, "--fixed-fps", "60", "-s", "tools/bake_place.gd", "--", "--place", "hill_town")
    godot(ROOT, "-s", "tools/market/prepare.gd")
    if args.campaign and not (ROOT / "assets/baked/gate_court/manifest.res").exists():
        godot(ROOT, "--fixed-fps", "60", "-s", "tools/bake_place.gd", "--", "--place", "gate_court")
    if args.test:
        if args.campaign:
            with tempfile.TemporaryDirectory() as tmp:
                godot(ROOT, "--fixed-fps", "60", "-s", "tests/market/launch.gd",
                      env=dict(os.environ, XDG_DATA_HOME=tmp, WARD_TEST_DIR=tmp))
        godot(ROOT, "-s", "tests/market/company.gd")
        godot(ROOT, "-s", "tests/market/goods.gd")
        with tempfile.TemporaryDirectory() as tmp:
            godot(ROOT, "--fixed-fps", "60", "-s", "tests/market/controller.gd",
                  env=dict(os.environ, XDG_DATA_HOME=tmp, WARD_TEST_DIR=tmp))
        # Run in real time so the mixer advances along with the quit delay.
        for method in ("menu", "window"):
            with tempfile.TemporaryDirectory() as tmp:
                godot(ROOT, "-s", "tests/market/leave.gd", "--", method,
                      env=dict(os.environ, XDG_DATA_HOME=tmp, WARD_TEST_DIR=tmp))
        walk()
    if args.export:
        export(args.out.resolve(), args.export, test=args.test, release=args.release)
    if args.play:
        subprocess.run([GODOT, "--path", str(ROOT)] + ([] if args.campaign else [SCENE]), check=True)


if __name__ == "__main__":
    main()
