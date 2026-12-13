## Hits story 011 (TR-hits-017): Hits keeps time on Game flow's world clock only, so a search of
## its code finds no other reading of time (GDD rule 27; AC-45; ADR-0004 Decision 2 and Guideline
## 2; ADR-0013 Decision 7; ADR-0018 Decision 1's "a step reads the world step once and passes `dt`
## down").
##
## Reads every `.gd` under `src/gameplay/hits/` as text and fails on each forbidden pattern,
## naming the file and the line. A text check: a match in a comment or a string fails too, and the
## line is rewritten (as `tools/ci/spine_check.sh`). Each pattern is first planted in a fixture
## string to show the check sees it.
extends "res://tests/support/test_case.gd"

## The folder searched (the Hits module, ADR-0018 Key Interfaces).
const HITS_ROOT: String = "res://src/gameplay/hits"
## The fixture file name the planted lines are reported under.
const FIXTURE_FILE: String = "planted.gd"

## Every reading of time but the world clock: the pattern, and what it reads. The engine's clocks
## (ADR-0004 Decision 6: `delta` is the only machine time, and FrameLoop alone has it), the frame
## counters, the time scale (Decision 7), `FrameTimer` (ADR-0013 Decision 7: no play module holds
## it), engine timers, a node's own `_process` delta, and `ClockView`'s other clocks: the stage
## and interface clocks are not the world clock (ADR-0004 Decision 5).
const BANNED: Array[Array] = [
	["(?<![A-Za-z0-9_])Time\\.", "the engine's Time singleton"],
	["\\bOS\\.get_(ticks|unix_time|system_time)", "the operating system's clock"],
	["\\bget_process_delta_time\\b", "the process delta"],
	["\\bget_physics_process_delta_time\\b", "the physics delta"],
	["\\bEngine\\.(get_frames_drawn|get_process_frames|get_physics_frames|get_frames_per_second)",
		"the engine's frame counters"],
	["\\btime_scale\\b", "the engine's time scale"],
	["\\bFrameTimer\\b", "FrameTimer, the measuring clock"],
	["\\bfunc\\s+_(physics_)?process\\s*\\(", "a node's own frame delta"],
	["\\b(create_timer|SceneTreeTimer|Timer)\\b", "an engine timer"],
	["\\b(interface_step|interface_time|stage_step|stage_time)\\b", "a clock other than the world's"],
]

## One planted line per entry of `BANNED`, in the same order.
const PLANTED: PackedStringArray = [
	"\tvar now: int = Time.get_ticks_msec()",
	"\tvar now: int = OS.get_ticks_msec()",
	"\tvar dt: float = get_process_delta_time()",
	"\tvar dt: float = get_physics_process_delta_time()",
	"\tvar frame: int = Engine.get_frames_drawn()",
	"\tEngine.time_scale = 0.5",
	"\tvar timer: FrameTimer = null",
	"func _process(delta: float) -> void:",
	"\tawait get_tree().create_timer(1.0).timeout",
	"\tvar dt: float = clocks.interface_step()",
]

## Lines that read the world clock only, which the check must pass.
const WORLD_CLOCK_LINES: PackedStringArray = [
	"func step_shots(clocks: ClockView) -> void:",
	"\tvar dt: float = clocks.world_step()",
	"\tvar now: float = _clocks.world_time()",
	"\tvar frame: int = _clocks.frame_index()",
	"\tif not clocks.world_running():",
	"\t# Formula 6 reads the last stagger time on the world clock.",
]


## Every banned reading in `text`, one line each: `file:line: what it reads: the line`.
static func banned_readings(file: String, text: String) -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	var lines: PackedStringArray = text.split("\n")
	for entry: Array in BANNED:
		var pattern: RegEx = RegEx.create_from_string(entry[0])
		for at: int in lines.size():
			if pattern.search(lines[at]) != null:
				found.append("%s:%d: %s: %s" % [file, at + 1, entry[1], lines[at].strip_edges()])
	return found


## Every `.gd` file under `root`, in sorted order, searched recursively.
static func gd_files(root: String) -> PackedStringArray:
	var files: PackedStringArray = PackedStringArray()
	var dir: DirAccess = DirAccess.open(root)
	if dir == null:
		return files
	var names: PackedStringArray = dir.get_files()
	names.sort()
	for name: String in names:
		if name.ends_with(".gd"):
			files.append(root.path_join(name))
	var folders: PackedStringArray = dir.get_directories()
	folders.sort()
	for folder: String in folders:
		files.append_array(gd_files(root.path_join(folder)))
	return files


func test_the_check_has_one_planted_line_for_each_banned_reading() -> void:
	assert_eq(PLANTED.size(), BANNED.size())


func test_each_planted_reading_is_found_once_with_file_and_line() -> void:
	for index: int in PLANTED.size():
		var text: String = "extends RefCounted\n%s\n" % PLANTED[index]

		var found: PackedStringArray = banned_readings(FIXTURE_FILE, text)

		assert_eq(found.size(), 1, "planted %d (%s): %s" % [index, PLANTED[index], found])
		if found.size() == 1:
			assert_true(found[0].begins_with("%s:2: %s" % [FIXTURE_FILE, BANNED[index][1]]), found[0])


func test_a_planted_reading_in_a_comment_is_found_too() -> void:
	var text: String = "extends RefCounted\n\n## Reads Time.get_ticks_usec() for the account.\n"

	var found: PackedStringArray = banned_readings(FIXTURE_FILE, text)

	assert_eq(found.size(), 1, str(found))


func test_world_clock_reads_pass() -> void:
	var text: String = "\n".join(WORLD_CLOCK_LINES)

	var found: PackedStringArray = banned_readings(FIXTURE_FILE, text)

	assert_eq(found.size(), 0, str(found))


func test_the_search_covers_every_hits_script() -> void:
	var files: PackedStringArray = gd_files(HITS_ROOT)

	assert_true(files.has(HITS_ROOT.path_join("hits.gd")), str(files))
	assert_true(files.has(HITS_ROOT.path_join("hits_rules.gd")), str(files))
	assert_true(files.has(HITS_ROOT.path_join("hits_store.gd")), str(files))


func test_ac45_hits_code_reads_no_time_but_the_world_clock() -> void:
	var found: PackedStringArray = PackedStringArray()

	for path: String in gd_files(HITS_ROOT):
		found.append_array(banned_readings(path, FileAccess.get_file_as_string(path)))

	assert_eq(found.size(), 0, "\n".join(found))
