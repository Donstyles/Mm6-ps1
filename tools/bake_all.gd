## Bakes every place, one engine process each (ADR-0001 Decision 4; place pipeline story 016).
## From the project folder, on any operating system, with no bash:
## `godot --headless --path . -s res://tools/bake_all.gd`
##
## Each place is `tools/bake_place.gd` started by `PlaceBakeRun` with `OS.create_process`, one at a
## time in name order, its report printed through as it runs. A bake past its limit is killed with
## `OS.kill` and named (a failed headless script keeps running). The run prints one line a place
## and a summary, and exits 0 when every place baked, 1 otherwise.
##
## Options after `--`:
## - `--places-root <dir>`: a folder of place folders, each holding `layout.tscn`, `place.gd` and
##   `ids.txt` (the test fixtures). Without it the places are the folders of `assets/places/` with a
##   `layout.tscn`, each baked from its own folders (`tools/places/<name>/place.gd`).
## - `--places <a,b,...>`: only these places; a named place with no `layout.tscn` fails the run
##   before anything is baked.
## - `--out-root <dir>`: write each place to `<dir>/<name>/` in place of `assets/baked/<name>/`.
## - `--limit <seconds>`: each bake's limit, above 0; the default is `bake_limit_seconds` in
##   `tools/place/data/place_run_knobs.json`, or the place's own row of that file's `limits`.
extends SceneTree

## Where the places' layouts are when no `--places-root` is given.
const PLACES_ROOT: String = "res://assets/places"
## The options this command takes.
const OPTIONS: Array[String] = ["--places-root", "--places", "--out-root", "--limit"]


func _initialize() -> void:
	quit(_bake_all())


func _bake_all() -> int:
	var problems: PackedStringArray = PackedStringArray()
	var options: Dictionary[String, String] = _options(problems)
	var knobs: Dictionary = PlaceBakeRun.read_knobs(PlaceBakeRun.KNOBS_FILE, problems)
	var limit: float = 0.0
	if options.has("--limit"):
		var text: String = options["--limit"]
		limit = text.to_float() if text.is_valid_float() else 0.0
		if limit <= 0.0:
			problems.append("option '--limit %s' is not a number of seconds above 0" % text)
	var root: String = options.get("--places-root", PLACES_ROOT)
	var names: PackedStringArray = _places(root, options, problems)
	if problems.is_empty() and names.is_empty():
		problems.append("no place found: no folder of %s holds a layout.tscn" % root)
	if not problems.is_empty():
		for line: String in problems:
			print("bake_all: Error: %s" % line)
		print("bake_all: nothing baked")
		return 1

	var poll_msec: int = int(knobs.get("poll_msec", 100))
	var failed: PackedStringArray = PackedStringArray()
	for place: String in names:
		var sources: String = root + "/" + place if options.has("--places-root") else ""
		var out: String = options["--out-root"] + "/" + place if options.has("--out-root") else ""
		var place_limit: float = limit if options.has("--limit") else PlaceBakeRun.limit_for(knobs, place)
		var run: PlaceBakeRun = PlaceBakeRun.new(place, sources, out, place_limit)
		print("bake_all: baking '%s' (limit %.1f s)" % [place, place_limit])
		run.start(Time.get_ticks_msec())
		while run.poll(Time.get_ticks_msec()) == PlaceBakeRun.State.RUNNING:
			OS.delay_msec(poll_msec)
		print("bake_all: " + run.describe(Time.get_ticks_msec()))
		if run.state != PlaceBakeRun.State.PASSED:
			failed.append(place)
	if failed.is_empty():
		print("bake_all: %d of %d places baked" % [names.size(), names.size()])
		return 0
	print("bake_all: %d of %d places failed: %s" % [failed.size(), names.size(), ", ".join(failed)])
	return 1


# The places to bake, in name order: those named by `--places`, else every folder of `root` with a
# `layout.tscn`. A named place with no layout adds a line to `problems`.
func _places(root: String, options: Dictionary[String, String], problems: PackedStringArray) -> PackedStringArray:
	var names: PackedStringArray = PackedStringArray()
	if options.has("--places"):
		for place: String in options["--places"].split(",", false):
			var name: String = place.strip_edges()
			if not FileAccess.file_exists(_layout(root, name, options)):
				problems.append("place '%s' has no layout at %s" % [name, _layout(root, name, options)])
			elif not names.has(name):
				names.append(name)
	elif DirAccess.dir_exists_absolute(root):
		for folder: String in DirAccess.get_directories_at(root):
			if FileAccess.file_exists(_layout(root, folder, options)):
				names.append(folder)
	names.sort()
	return names


func _layout(root: String, place: String, options: Dictionary[String, String]) -> String:
	return root + "/" + place + "/layout.tscn" if options.has("--places-root") else PlaceBake.LAYOUT_PATH % place


# The options after `--`, each `--name value`; an unknown or valueless one adds a line to `problems`.
func _options(problems: PackedStringArray) -> Dictionary[String, String]:
	var out: Dictionary[String, String] = {}
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var i: int = 0
	while i < args.size():
		if not OPTIONS.has(args[i]) or i + 1 >= args.size():
			problems.append("option '%s' is unknown or has no value; options: %s" % [args[i], " ".join(OPTIONS)])
			i += 1
			continue
		out[args[i]] = args[i + 1]
		i += 2
	return out
