## Place pipeline story 016: `tools/bake_all.gd` bakes every place one process each and kills one
## past its limit, and the layout root's **Bake this place** runs the same process and reloads a
## preview that is never saved (ADR-0001 Decisions 2 and 4; Implementation Guidelines).
##
## Every bake here is a real engine process started as the owner starts it, on the fixture places
## `tests/fixtures/places/fixture_small/` (bakes in about 2 s) and `fixture_stuck/` (its script
## sleeps 20 s, standing in for a hung headless bake). Output goes under the runner's throwaway
## `user://` and is removed after each test. A killed process is checked gone through `/proc` on
## Linux (measured on 4.7.2: `OS.kill` also reaps the child, so the engine no longer knows its id).
extends "res://tests/support/test_case.gd"

const FIXTURES: String = "res://tests/fixtures/places"
const SMALL: String = "fixture_small"
const STUCK: String = "fixture_stuck"
const OUT_ROOT: String = "user://place_bake_commands_test"
## Seconds `bake_all.gd` gives each bake here: far over the small place's 2 s, far under the stuck
## place's 20 s sleep.
const BAKE_ALL_LIMIT: String = "10"
## Seconds the outer `timeout` gives a whole `bake_all.gd` run.
const OUTER_LIMIT: String = "120"
## Milliseconds a test waits on the layout root's bake before giving up.
const ROOT_WAIT_MSEC: int = 60000


func _init() -> void:
	frame_limit = 6000


func after_each() -> void:
	_remove(OUT_ROOT)


# --- bake_all.gd ----------------------------------------------------------------------------------

func test_bake_all_bakes_the_good_place_kills_the_stuck_one_and_exits_nonzero_naming_it() -> void:
	var run: Dictionary = _bake_all(["--places", "%s,%s" % [SMALL, STUCK], "--limit", BAKE_ALL_LIMIT])

	var lines: Array[String] = run["lines"]
	var text: String = "\n".join(lines)
	assert_ne(run["code"], 0, "a nonzero exit:\n" + text)
	assert_true(FileAccess.file_exists(OUT_ROOT + "/" + SMALL + "/manifest.res"), "the good place is baked:\n" + text)
	assert_false(FileAccess.file_exists(OUT_ROOT + "/" + STUCK + "/manifest.res"), "the stuck place wrote no manifest")
	var killed: int = _index_containing(lines, "'%s' killed" % STUCK)
	assert_true(killed >= 0, "the stuck place is named as killed:\n" + text)
	var ok: int = _index_containing(lines, "'%s' baked" % SMALL)
	assert_true(ok >= 0, "the good place is named as baked:\n" + text)
	var last: int = _index_containing(lines, "bake_all: 1 of 2 places failed: %s" % STUCK)
	assert_true(last > killed and last > ok, "the summary names the stuck place last:\n" + text)
	if killed >= 0:
		var pid: int = _pid_in(lines[killed])
		assert_true(pid > 0, "the killed line gives the process: " + lines[killed])
		assert_false(_alive(pid), "process %d is not running after bake_all.gd ended" % pid)


func test_bake_all_with_only_good_places_exits_0_and_bakes_each() -> void:
	var run: Dictionary = _bake_all(["--places", SMALL, "--limit", BAKE_ALL_LIMIT])

	var lines: Array[String] = run["lines"]
	assert_eq(run["code"], 0, "exit 0:\n" + "\n".join(lines))
	assert_true(FileAccess.file_exists(OUT_ROOT + "/" + SMALL + "/manifest.res"), "the place is baked")
	assert_true(lines.has("bake_all: 1 of 1 places baked"), "the summary:\n" + "\n".join(lines))
	assert_true(lines.has("Result: OK"), "the place's own report is printed through")


func test_bake_all_naming_a_place_with_no_layout_exits_nonzero_naming_it_and_bakes_nothing() -> void:
	var run: Dictionary = _bake_all(["--places", "%s,no_such_place" % SMALL])

	var lines: Array[String] = run["lines"]
	assert_ne(run["code"], 0, "a nonzero exit")
	assert_true(_index_containing(lines, "'no_such_place'") >= 0, "the place is named:\n" + "\n".join(lines))
	assert_false(DirAccess.dir_exists_absolute(OUT_ROOT + "/" + SMALL), "nothing is baked")


func test_bake_all_with_a_bad_option_exits_nonzero_naming_it() -> void:
	var run: Dictionary = _bake_all(["--limit", "-3"])

	var lines: Array[String] = run["lines"]
	assert_ne(run["code"], 0, "a nonzero exit")
	assert_true(_index_containing(lines, "--limit") >= 0, "the option is named:\n" + "\n".join(lines))


# --- PlaceBakeRun ---------------------------------------------------------------------------------

func test_a_run_past_its_limit_is_killed_and_no_process_is_left() -> void:
	var run: PlaceBakeRun = PlaceBakeRun.new(STUCK, FIXTURES + "/" + STUCK, OUT_ROOT + "/" + STUCK, 5.0)

	assert_true(run.start(0), "the process starts")
	var pid: int = run.pid
	var before: PlaceBakeRun.State = run.poll(4999)
	var after: PlaceBakeRun.State = run.poll(5000)

	assert_eq(before, PlaceBakeRun.State.RUNNING, "still running 1 ms under its limit")
	assert_eq(after, PlaceBakeRun.State.KILLED, "killed at its limit")
	assert_false(_alive(pid), "process %d is gone" % pid)
	assert_true(run.describe(5000).contains("'%s' killed" % STUCK), "named: " + run.describe(5000))
	assert_true(run.describe(5000).contains("process %d" % pid), "with its process: " + run.describe(5000))


func test_a_run_that_fails_gives_its_exit_code_and_one_that_bakes_passes() -> void:
	var bad: PlaceBakeRun = PlaceBakeRun.new(SMALL, FIXTURES + "/no_such_folder", OUT_ROOT + "/bad", 60.0)
	var good: PlaceBakeRun = PlaceBakeRun.new(SMALL, FIXTURES + "/" + SMALL, OUT_ROOT + "/good", 60.0)

	var began: int = Time.get_ticks_msec()
	assert_true(bad.start(0) and good.start(0), "both start")
	var bad_state: PlaceBakeRun.State = _finish(bad, began)
	var good_state: PlaceBakeRun.State = _finish(good, began)

	assert_eq(bad_state, PlaceBakeRun.State.FAILED, "the bake with no sources fails")
	assert_eq(bad.exit_code, 1, "with bake_place.gd's exit code")
	assert_true(bad.describe(0).contains("exit 1"), "named: " + bad.describe(0))
	assert_eq(good_state, PlaceBakeRun.State.PASSED, "the small place bakes: exit %d" % good.exit_code)
	assert_true(FileAccess.file_exists(OUT_ROOT + "/good/manifest.res"), "into its out folder")


func test_a_run_stopped_while_running_is_killed() -> void:
	var run: PlaceBakeRun = PlaceBakeRun.new(STUCK, FIXTURES + "/" + STUCK, OUT_ROOT + "/" + STUCK, 60.0)
	assert_true(run.start(0), "the process starts")
	var pid: int = run.pid

	run.stop()

	assert_eq(run.state, PlaceBakeRun.State.KILLED, "stopped")
	assert_false(_alive(pid), "process %d is gone" % pid)


func test_the_run_arguments_are_bake_place_under_jolt_rules_with_the_place_and_folders() -> void:
	var run: PlaceBakeRun = PlaceBakeRun.new(SMALL, "res://a", "user://b", 1.0)
	var bare: PlaceBakeRun = PlaceBakeRun.new(SMALL, "", "", 1.0)

	var args: PackedStringArray = run.arguments()

	assert_eq(args.slice(0, 3), PackedStringArray(["--headless", "--fixed-fps", "60"]), "headless at 60 fps")
	assert_true(args.has("res://tools/bake_place.gd"), "the one bake command")
	var after: PackedStringArray = args.slice(args.find("--") + 1)
	assert_eq(after, PackedStringArray(["--place", SMALL, "--source-dir", "res://a", "--out", "user://b"]), "the bake's options")
	var bare_after: PackedStringArray = bare.arguments().slice(bare.arguments().find("--") + 1)
	assert_eq(bare_after, PackedStringArray(["--place", SMALL]), "the default folders when none are given")


func test_the_run_knobs_file_gives_the_limit_and_a_bad_file_is_named() -> void:
	var problems: PackedStringArray = PackedStringArray()
	var knobs: Dictionary = PlaceBakeRun.read_knobs(PlaceBakeRun.KNOBS_FILE, problems)
	var bad_problems: PackedStringArray = PackedStringArray()
	var bad: Dictionary = PlaceBakeRun.knobs_from({"schema": 1, "knobs": {"bake_limit_seconds": 0, "poll_msec": 50}}, bad_problems)

	assert_eq(problems, PackedStringArray(), "the shipped file reads")
	assert_true(float(knobs.get("bake_limit_seconds", 0.0)) >= 60.0, "a limit of a minute or more: %s" % [knobs])
	assert_true(int(knobs.get("poll_msec", 0)) > 0, "a poll interval")
	assert_true(bad.is_empty(), "a limit of 0 is refused")
	assert_true(bad_problems.size() == 1 and bad_problems[0].contains("bake_limit_seconds"), "named: %s" % bad_problems)


# --- the layout root's button ---------------------------------------------------------------------

func test_the_bake_button_starts_a_bake_and_instances_the_baked_cells_with_no_owner_and_packing_holds_none() -> void:
	var root: PlaceLayoutRoot = _root(SMALL, OUT_ROOT + "/root", 60.0)

	root.bake_action.call()
	var started: bool = root.is_baking()
	await _wait_for(root)

	assert_true(started, "the button starts a bake process")
	assert_false(root.is_baking(), "the bake ended")
	assert_true(root.last_bake.contains("'%s' baked" % SMALL), "it passed: " + root.last_bake)
	var manifest: PlaceManifest = _load(OUT_ROOT + "/root/manifest.res") as PlaceManifest
	if manifest == null:
		fail("no manifest was written")
		return
	var preview: Array[Node] = root.preview_nodes()
	assert_eq(preview.size(), manifest.cells.size() + manifest.parts.size(), "one preview node a cell and a part")
	var meshes: int = 0
	for node: Node in preview:
		assert_eq(node.get_parent(), root, "under the root")
		assert_true(node.owner == null, "with no owner: %s" % node.name)
		meshes += node.find_children("*", "MeshInstance3D", true, false).size()
	assert_true(meshes > 0, "the cells' meshes are drawn: %d" % meshes)
	var pack: PackedScene = PackedScene.new()
	assert_eq(pack.pack(root), OK, "the layout packs")
	assert_eq(pack.get_state().get_node_count(), 2, "packing holds the root and its one mark, no preview")


func test_the_bake_button_on_a_stuck_bake_kills_it_past_its_limit_and_keeps_the_preview() -> void:
	var root: PlaceLayoutRoot = _root(STUCK, OUT_ROOT + "/stuck", 1.0)
	var kept: Node3D = Node3D.new()
	root.add_preview(kept)

	root.bake_action.call()
	var pid: int = root.bake_pid()
	await _wait_for(root)

	assert_true(pid > 0, "a process was started")
	assert_false(root.is_baking(), "the bake ended")
	assert_true(root.last_bake.contains("'%s' killed" % STUCK), "named as killed: " + root.last_bake)
	assert_false(_alive(pid), "process %d is gone" % pid)
	assert_true(is_instance_valid(kept), "the old preview node is not freed")
	assert_eq(root.preview_nodes().size(), 1, "and is the one preview node")


func test_a_layout_root_freed_while_baking_kills_its_process() -> void:
	var root: PlaceLayoutRoot = _root(STUCK, OUT_ROOT + "/freed", 60.0)
	root.bake_action.call()
	var pid: int = root.bake_pid()
	assert_true(pid > 0, "a process was started")

	root.get_parent().remove_child(root)
	root.free()

	assert_false(_alive(pid), "process %d is gone" % pid)


func test_a_second_press_while_baking_starts_no_second_process() -> void:
	var root: PlaceLayoutRoot = _root(STUCK, OUT_ROOT + "/twice", 60.0)
	root.bake_action.call()
	var pid: int = root.bake_pid()

	root.bake_action.call()

	assert_eq(root.bake_pid(), pid, "the same process")
	root.cancel_bake()
	assert_false(_alive(pid), "process %d is gone after cancel" % pid)


# --- helpers --------------------------------------------------------------------------------------

## Runs `tools/bake_all.gd` on the fixture places with `extra` options and the test's out root;
## returns `{"code": int, "lines": Array[String]}`.
func _bake_all(extra: Array[String]) -> Dictionary:
	var args: Array[String] = [OUTER_LIMIT, OS.get_executable_path(), "--headless", "--path",
			ProjectSettings.globalize_path("res://"), "-s", "res://tools/bake_all.gd", "--",
			"--places-root", FIXTURES, "--out-root", OUT_ROOT]
	args.append_array(extra)
	var out: Array = []
	var code: int = OS.execute("timeout", args, out, true)
	var lines: Array[String] = []
	for chunk: Variant in out:
		for line: String in String(chunk).split("\n"):
			lines.append(line.strip_edges(false, true))
	return {"code": code, "lines": lines}


## A layout root for `place` in the tree with one owned mark, baking from the fixture's folder
## into `out` with a limit of `limit` seconds.
func _root(place: String, out: String, limit: float) -> PlaceLayoutRoot:
	var root: PlaceLayoutRoot = PlaceLayoutRoot.new()
	root.place_name = StringName(place)
	root.bake_sources = FIXTURES + "/" + place
	root.bake_out = out
	root.bake_limit_seconds = limit
	scene_root.add_child(root)
	var mark: PlaceMark = PlaceMark.new()
	mark.name = "a_mark"
	root.add_child(mark)
	mark.owner = root
	return root


## Waits, frame by frame, until `root` is no longer baking or `ROOT_WAIT_MSEC` has passed.
func _wait_for(root: PlaceLayoutRoot) -> void:
	var began: int = Time.get_ticks_msec()
	while root.is_baking() and Time.get_ticks_msec() - began < ROOT_WAIT_MSEC:
		OS.delay_msec(20)
		await frames(1)


## Polls `run`, started at 0 when the clock read `began`, until it ends (its own limit bounds it).
func _finish(run: PlaceBakeRun, began: int) -> PlaceBakeRun.State:
	var state: PlaceBakeRun.State = run.poll(Time.get_ticks_msec() - began)
	while state == PlaceBakeRun.State.RUNNING:
		OS.delay_msec(20)
		state = run.poll(Time.get_ticks_msec() - began)
	return state


## True when process `pid` is still running (Linux: its `/proc` folder). Elsewhere always false.
func _alive(pid: int) -> bool:
	if OS.get_name() != "Linux" or pid <= 0:
		return false
	return DirAccess.dir_exists_absolute("/proc/%d" % pid)


## The number after "process " in `line`, or -1.
func _pid_in(line: String) -> int:
	var at: int = line.find("process ")
	if at < 0:
		return -1
	return line.substr(at + 8).to_int()


func _load(path: String) -> Resource:
	if not FileAccess.file_exists(path):
		return null
	return ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_IGNORE)


func _index_containing(lines: Array[String], part: String) -> int:
	for i: int in lines.size():
		if lines[i].contains(part):
			return i
	return -1


## Removes the folder at `path` and everything under it, file by file.
func _remove(path: String) -> void:
	var dir: DirAccess = DirAccess.open(path)
	if dir == null:
		return
	for sub: String in dir.get_directories():
		_remove(path + "/" + sub)
	for file_name: String in dir.get_files():
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path + "/" + file_name))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
