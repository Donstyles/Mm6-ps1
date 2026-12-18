## Bakes one place (ADR-0001 Decisions 4, 6, 7 and 14). From the project folder:
## `godot --headless --fixed-fps 60 --path . -s res://tools/bake_place.gd -- --place <name>`
##
## Options after `--`:
## - `--place <name>` (required): the place's name.
## - `--source-dir <dir>`: read `layout.tscn`, `place.gd` and `ids.txt` from one folder, in place
##   of `assets/places/<name>/` and `tools/places/<name>/place.gd` (the test fixtures use it).
## - `--script <path>`: the place script, in place of the default or the folder's.
## - `--out <dir>`: where to write, in place of `assets/baked/<name>/`. The light cache
##   (`PlaceLightCache.FILE_NAME`, story 080) is read from and written to the same folder, so a
##   second bake there reuses the light and both sun splits when their inputs are unchanged.
## - `--ground-kinds <path>`: the ground kinds file, in place of `world_ground_kinds.json`.
## - `--haze-preset <name>`: the haze preset of `place_haze_presets.json`, in place of the layout
##   root's `haze_preset` (place pipeline story 037: one place shot under each preset).
##
## Everything runs in the first `_process` call, so the bake's own bodies are added while the tree
## runs (spike Q6): the engine checks and the known ray first, then the steps. It prints the
## report and exits 0, or 1 on any error, naming the cause.
extends SceneTree

var _started: bool = false


func _process(delta: float) -> bool:
	if _started:
		return false
	_started = true
	quit(_bake(delta))
	return false


func _bake(first_delta: float) -> int:
	var context: BakeContext = BakeContext.new()
	var report: BakeReport = context.report
	report.physics_engine = BakePhysics.engine_name()
	var options: Dictionary[String, String] = _options(report)
	var place: String = options.get("--place", "")
	report.place_name = place
	if place.is_empty():
		report.fail("no --place <name> given")
	for line: String in BakePhysics.setup_faults(first_delta):
		report.fail("engine: %s" % line)
	if report.failed():
		print(report.text())
		return 1
	var known: String = BakePhysics.check_known_ray(root.get_world_3d().space)
	if not known.is_empty():
		report.fail("engine: %s" % known)

	context.space = root.get_world_3d().space
	var sources: String = options.get("--source-dir", "")
	context.place_name = place
	context.haze_preset_override = options.get("--haze-preset", "")
	context.layout_path = sources + "/layout.tscn" if not sources.is_empty() else PlaceBake.LAYOUT_PATH % place
	context.ids_path = sources + "/ids.txt" if not sources.is_empty() else PlaceBake.IDS_PATH % place
	context.script_path = sources + "/place.gd" if not sources.is_empty() else PlaceBake.SCRIPT_PATH % place
	context.script_path = options.get("--script", context.script_path)
	report.source_paths = PackedStringArray([context.layout_path, context.script_path, context.ids_path])
	for path: String in report.source_paths:
		report.source_hashes.append(FileAccess.get_sha256(path) if FileAccess.file_exists(path) else "(missing)")

	var problems: PackedStringArray = PackedStringArray()
	context.ground_kinds = PlaceBake.read_ground_kinds(options.get("--ground-kinds", PlaceBake.GROUND_KINDS_PATH), problems)
	context.bake_knobs = PlaceBakeKnobs.read_file(PlaceBakeKnobs.FILE, problems)
	context.builder_knobs = PlaceBuilderKnobs.read_file(PlaceBuilderKnobs.FILE, problems)
	context.light_knobs = PlaceLightKnobs.read_file(PlaceLightKnobs.FILE, problems)
	context.report_knobs = PlaceReportKnobs.read_files(PlaceReportKnobs.FILE, PlaceReportKnobs.ACTIVITY_FILE, problems)
	PlaceBake.read_render_figures(PlaceBake.RENDER_KNOBS_PATH, context, problems)
	for line: String in problems:
		report.fail(line)
	var out_dir: String = options.get("--out", PlaceBake.OUT_PATH % place)
	context.light_cache = PlaceLightCache.open(out_dir.path_join(PlaceLightCache.FILE_NAME))
	if not report.failed():
		PlaceBake.run(context, PlaceBake.steps())
	for line: String in PlaceBake.write_outputs(context, out_dir):
		report.fail("output: %s" % line)
	print(report.text())
	return 1 if report.failed() else 0


# The options after `--`, each `--name value`; an unknown or valueless one fails the bake.
func _options(report: BakeReport) -> Dictionary[String, String]:
	var known: Array[String] = ["--place", "--source-dir", "--script", "--out", "--ground-kinds", "--haze-preset"]
	var out: Dictionary[String, String] = {}
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var i: int = 0
	while i < args.size():
		if not known.has(args[i]) or i + 1 >= args.size():
			report.fail("option '%s' is unknown or has no value; options: %s" % [args[i], " ".join(known)])
			i += 1
			continue
		out[args[i]] = args[i + 1]
		i += 2
	return out
