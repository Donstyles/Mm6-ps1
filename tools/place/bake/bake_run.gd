## One bake of one place as its own engine process (ADR-0001 Decision 4; place pipeline story
## 016), shared by `tools/bake_all.gd` and the layout root's **Bake this place**. It starts
## `tools/bake_place.gd` headless at `--fixed-fps 60` with `OS.create_process`, reads its exit code
## when it ends, and kills it with `OS.kill` once it has run `limit_msec` (a failed headless script
## keeps the engine running, ADR-0001 Implementation Guidelines).
##
## The clock is handed in: `start(now)` and `poll(now)` take milliseconds from any one origin, so a
## test can step past the limit without waiting. A run is started once.
##
## Measured on 4.7.2 (Linux, story 016; `docs/engine-reference/godot/` does not cover these calls):
## the child inherits the caller's standard output, so the bake's report prints through;
## `OS.get_process_exit_code` gives the child's own exit code once `OS.is_process_running` is
## false; `OS.kill` reaps the child, after which both calls print an engine `ERROR:` ("does not
## exist or is not a child"), so a killed run never asks again; a missing executable still gives a
## process id, which then ends with a nonzero code.
##
## Example: `var run := PlaceBakeRun.new("gate_court", "", "", 600.0); run.start(now)`, then
## `run.poll(now)` until it is not `RUNNING`, and `run.describe(now)` for the line to show.
class_name PlaceBakeRun
extends RefCounted

## Where a run ends: not started yet, running, baked (exit 0), failed (another code), killed past
## its limit or stopped, or not started because the process could not be made.
enum State { READY, RUNNING, PASSED, FAILED, KILLED, NOT_STARTED }

## The run figures (bake-only, place pipeline ruling 15).
const KNOBS_FILE: String = "res://tools/place/data/place_run_knobs.json"
## The schema number the knobs file must carry.
const SCHEMA: int = 1
## The one bake command (ADR-0001 Decision 4).
const BAKE_SCRIPT: String = "res://tools/bake_place.gd"

## The place's name, as `--place`.
var place_name: String = ""
## The folder holding `layout.tscn`, `place.gd` and `ids.txt`; "" for the place's own folders.
var source_dir: String = ""
## Where the bake writes; "" for `assets/baked/<place>/`.
var out_dir: String = ""
## How long the process may run, in milliseconds.
var limit_msec: int = 0
## The engine to run; the running engine's own by default (the editor's, from the button).
var executable: String = ""
## The process id once started; -1 before, or when it could not be made.
var pid: int = -1
## The process's exit code once it ended by itself; -1 otherwise.
var exit_code: int = -1
## Where the run is.
var state: State = State.READY

var _started_at: int = 0
var _ended_at: int = 0


## A run of `place` reading `sources` (or the place's own folders when ""), writing to `out` (or
## `assets/baked/<place>/` when ""), stopped after `limit_seconds`.
func _init(place: String, sources: String, out: String, limit_seconds: float) -> void:
	place_name = place
	source_dir = sources
	out_dir = out
	limit_msec = int(roundf(limit_seconds * 1000.0))
	executable = OS.get_executable_path()


## The engine's arguments: headless, `--fixed-fps 60`, this project, `bake_place.gd`, then
## `--place` and, when set, `--source-dir` and `--out`.
func arguments() -> PackedStringArray:
	var args: PackedStringArray = PackedStringArray(["--headless", "--fixed-fps", "60", "--path",
			ProjectSettings.globalize_path("res://"), "-s", BAKE_SCRIPT, "--", "--place", place_name])
	if not source_dir.is_empty():
		args.append_array(PackedStringArray(["--source-dir", source_dir]))
	if not out_dir.is_empty():
		args.append_array(PackedStringArray(["--out", out_dir]))
	return args


## Starts the process at `now_msec`; returns false (state `NOT_STARTED`) when it could not be made
## or the run was already started.
func start(now_msec: int) -> bool:
	if state != State.READY:
		return false
	_started_at = now_msec
	pid = OS.create_process(executable, arguments())
	if pid <= 0:
		pid = -1
		state = State.NOT_STARTED
		_ended_at = now_msec
		return false
	state = State.RUNNING
	return true


## Checks the process at `now_msec`: records its exit code when it ended, kills it when it has run
## `limit_msec` or more. Returns the state.
func poll(now_msec: int) -> State:
	if state != State.RUNNING:
		return state
	if not OS.is_process_running(pid):
		exit_code = OS.get_process_exit_code(pid)
		state = State.PASSED if exit_code == 0 else State.FAILED
		_ended_at = now_msec
	elif now_msec - _started_at >= limit_msec:
		_kill(now_msec)
	return state


## Kills the process when it is running (state `KILLED`), at `now_msec` (the start's time when
## not given); does nothing otherwise.
func stop(now_msec: int = -1) -> void:
	if state == State.RUNNING:
		_kill(now_msec if now_msec >= 0 else _started_at)


## True while the process runs.
func is_running() -> bool:
	return state == State.RUNNING


## One line for the owner: the place, how it ended, the time taken and, for a kill, the process.
func describe(now_msec: int) -> String:
	var took: float = float((_ended_at if state != State.RUNNING else now_msec) - _started_at) / 1000.0
	match state:
		State.READY:
			return "'%s' not started" % place_name
		State.RUNNING:
			return "'%s' baking for %.1f s (process %d)" % [place_name, took, pid]
		State.PASSED:
			return "'%s' baked in %.1f s" % [place_name, took]
		State.FAILED:
			return "'%s' failed with exit %d after %.1f s; its report is above and in %s/report.txt" % [
					place_name, exit_code, took, _out_shown()]
		State.KILLED:
			return "'%s' killed after %.1f s, past its limit of %.1f s (process %d)" % [
					place_name, took, float(limit_msec) / 1000.0, pid]
	return "'%s' could not start %s" % [place_name, executable]


## Reads the run figures at `path`: `{"bake_limit_seconds": float, "poll_msec": int}` and, when the
## file has a top `limits` object (place name to seconds, story 058), `"limits"`; or an empty
## dictionary with a line in `problems` for each fault.
static func read_knobs(path: String, problems: PackedStringArray) -> Dictionary:
	if not FileAccess.file_exists(path):
		problems.append("place_run_knobs: no file at %s" % path)
		return {}
	var json: JSON = JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK:
		problems.append("place_run_knobs: %s line %d: %s" % [path, json.get_error_line(), json.get_error_message()])
		return {}
	if not json.data is Dictionary:
		problems.append("place_run_knobs: %s is not an object" % path)
		return {}
	return knobs_from(json.data as Dictionary, problems)


## The run figures from the file's top object: `schema` 1 and `knobs` holding
## `bake_limit_seconds` (above 0) and `poll_msec` (a whole number above 0), nothing else; beside
## them an optional `limits` object, each place's own limit in seconds above 0 (`limit_for`). Returns an
## empty dictionary with a line in `problems` for each fault.
static func knobs_from(top: Dictionary, problems: PackedStringArray) -> Dictionary:
	var before: int = problems.size()
	if top.get("schema") != float(SCHEMA) and top.get("schema") != SCHEMA:
		problems.append("place_run_knobs: not schema %d" % SCHEMA)
		return {}
	var row: Variant = top.get("knobs")
	if not row is Dictionary:
		problems.append("place_run_knobs: no 'knobs' object")
		return {}
	var out: Dictionary = {}
	for field: String in ["bake_limit_seconds", "poll_msec"]:
		var value: Variant = (row as Dictionary).get(field)
		if typeof(value) != TYPE_FLOAT and typeof(value) != TYPE_INT:
			problems.append("place_run_knobs: '%s' is missing or not a number" % field)
		elif float(value) <= 0.0:
			problems.append("place_run_knobs: '%s' is %s, not above 0" % [field, value])
		elif field == "poll_msec" and float(value) != floorf(float(value)):
			problems.append("place_run_knobs: 'poll_msec' is %s, not a whole number" % [value])
		else:
			out[field] = int(value) if field == "poll_msec" else float(value)
	for key: Variant in (row as Dictionary):
		if not ["bake_limit_seconds", "poll_msec"].has(str(key)):
			problems.append("place_run_knobs: '%s' is not a knob" % key)
	if top.has("limits"):
		var limits: Dictionary[String, float] = {}
		var table: Variant = top.get("limits")
		if not table is Dictionary:
			problems.append("place_run_knobs: 'limits' is not an object of place names")
		else:
			for place: Variant in (table as Dictionary):
				var seconds: Variant = (table as Dictionary)[place]
				if (typeof(seconds) != TYPE_FLOAT and typeof(seconds) != TYPE_INT) or float(seconds) <= 0.0:
					problems.append("place_run_knobs: limits '%s' is %s, not a number of seconds above 0" % [place, seconds])
				else:
					limits[str(place)] = float(seconds)
		out["limits"] = limits
	return out if problems.size() == before else {}


## The bake limit of `place` in seconds from `knobs` (as `read_knobs` gives them): the place's own
## row of the optional `limits` table (a place far larger than the rest, named with its seconds),
## else the default `bake_limit_seconds`; 0 when `knobs` holds neither.
static func limit_for(knobs: Dictionary, place: String) -> float:
	var limits: Variant = knobs.get("limits")
	if limits is Dictionary and (limits as Dictionary).has(place):
		return float((limits as Dictionary)[place])
	return float(knobs.get("bake_limit_seconds", 0.0))


func _kill(now_msec: int) -> void:
	OS.kill(pid)
	state = State.KILLED
	_ended_at = now_msec


func _out_shown() -> String:
	return out_dir if not out_dir.is_empty() else PlaceBake.OUT_PATH % place_name
