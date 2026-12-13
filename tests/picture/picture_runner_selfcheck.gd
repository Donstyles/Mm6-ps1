## The picture runner's own failure paths (period rendering story 013's Test Evidence), which a
## passing run cannot show. Runs `tests/picture/run_picture.gd` in child engine processes under
## the same display and checks each exit code and line:
##  1. the kept views pass (exit 0);
##  2. the planted change (the corridor's patch moved by 20 in 255 over just over 1% of the
##     picture) fails, naming the view, on the share over 12 with the mean still under 2 (exit 1);
##  3. a view with no kept picture is NOT RUN (exit 2);
##  4. a run with no renderer (headless) is NOT RUN (exit 2);
##  5. `--keep` with no reason is refused and writes nothing (exit 1);
##  6. `--keep` with a reason writes the picture and a log line with the view and the reason, and
##     the view then passes against it (exit 0).
## Every folder it writes is under the throwaway `user://`. Run:
## `bash tests/picture/run_picture.sh picture_runner_selfcheck`.
extends SceneTree

const RUNNER: String = "res://tests/picture/run_picture.gd"
const PLANTED_VIEWS: String = "res://tests/fixtures/render/picture_planted/"
const STAND_IN_KEPT: String = "res://tests/picture/kept/stand_in_corridor.png"
const LIMIT_SECONDS: String = "120"
const PLANTED_SHARE_FLOOR: float = 0.01
const REASON: String = "selfcheck keeps the planted view"

var _checks: int = 0
var _failures: Array[String] = []


func _initialize() -> void:
	var work: String = ProjectSettings.globalize_path("user://picture_selfcheck")
	var planted_kept: String = _fresh(work.path_join("planted_kept"))
	var empty_kept: String = _fresh(work.path_join("empty_kept"))
	var keep_kept: String = _fresh(work.path_join("keep_kept"))
	DirAccess.copy_absolute(ProjectSettings.globalize_path(STAND_IN_KEPT), planted_kept.path_join("planted.png"))

	var run: Dictionary = _child([], [])
	_case("the kept views pass", run, 0, "PICTURE PASS view stand_in_corridor")

	run = _child([], ["--views", PLANTED_VIEWS, "--kept", planted_kept])
	_case("the planted change fails, naming the view", run, 1, "PICTURE FAIL view planted")
	var figures: Dictionary = _figures(run["lines"], "planted")
	_expect(figures.get("share_over", 0.0) >= PLANTED_SHARE_FLOOR,
			"the planted patch covers at least 1%% of the picture (share over 12: %.4f)" % figures.get("share_over", 0.0))
	_expect(figures.get("mean", 99.0) < PictureMeasure.MEAN_LIMIT,
			"the planted change passes the mean (%.3f), so the share over 12 is what caught it" % figures.get("mean", 99.0))

	run = _child([], ["--views", PLANTED_VIEWS, "--kept", empty_kept])
	_case("a view with no kept picture is NOT RUN", run, 2, "PICTURE NOT RUN view planted: no kept picture")

	run = _child(["--headless"], [])
	_case("a run with no renderer is NOT RUN", run, 2, "PICTURE NOT RUN view stand_in_corridor")

	run = _child([], ["--views", PLANTED_VIEWS, "--kept", keep_kept, "--keep", "planted"])
	_case("--keep with no reason is refused", run, 1, "PICTURE RUN FAILED: --keep planted needs --reason")
	_expect(not FileAccess.file_exists(keep_kept.path_join("planted.png")), "a refused keep writes no picture")

	run = _child([], ["--views", PLANTED_VIEWS, "--kept", keep_kept, "--keep", "planted", "--reason", REASON])
	_case("--keep with a reason keeps the view", run, 0, "PICTURE KEPT view planted")
	var log_text: String = FileAccess.get_file_as_string(keep_kept.path_join("REPLACED.md"))
	_expect(log_text.contains("`planted`: %s" % REASON), "the log names the view and the reason")
	run = _child([], ["--views", PLANTED_VIEWS, "--kept", keep_kept])
	_case("the view passes against the picture just kept", run, 0, "PICTURE PASS view planted")

	if _failures.is_empty():
		print("PICTURE PASS picture_runner_selfcheck: %d checks" % _checks)
		quit(0)
	else:
		print("PICTURE FAIL picture_runner_selfcheck: %d of %d checks failed" % [_failures.size(), _checks])
		quit(1)


func _expect(ok: bool, message: String) -> void:
	_checks += 1
	print(("PICTURE ok   " if ok else "PICTURE FAIL ") + message)
	if not ok:
		_failures.append(message)


# Checks one child run's exit code and that a line begins with `prefix`; prints the line seen,
# or every line the child printed when the check fails.
func _case(name: String, run: Dictionary, code: int, prefix: String) -> void:
	var at: int = ProbeRun.index_of(run["lines"], prefix)
	var ok: bool = run["code"] == code and at >= 0
	_expect(ok, "%s: exit %d (wanted %d)%s" % [name, run["code"], code, (", saw: " + run["lines"][at]) if at >= 0 else ", no line '%s'" % prefix])
	if not ok:
		for line: String in run["lines"]:
			print("  | ", line)


# The runner's `PICTURE info view <name>: mean=.. share_over=..` figures.
func _figures(lines: Array[String], view: String) -> Dictionary:
	var at: int = ProbeRun.index_of(lines, "PICTURE info view %s:" % view)
	if at < 0:
		return {}
	var found: Dictionary = {}
	for part: String in lines[at].split(" "):
		if part.contains("="):
			found[part.get_slice("=", 0)] = part.get_slice("=", 1).to_float()
	return found


func _child(engine_args: Array[String], user_args: Array[String]) -> Dictionary:
	var args: Array[String] = [LIMIT_SECONDS, OS.get_executable_path(), "--audio-driver", "Dummy", "--fixed-fps", "60"]
	args.append_array(engine_args)
	args.append_array(["--path", ProjectSettings.globalize_path("res://"), "-s", RUNNER, "--"])
	args.append_array(user_args)
	var out: Array = []
	var code: int = OS.execute("timeout", args, out, true)
	var lines: Array[String] = []
	for chunk: Variant in out:
		for line: String in String(chunk).split("\n"):
			lines.append(line.strip_edges(false, true))
	return {"code": code, "lines": lines}


# An empty folder at `path`.
func _fresh(path: String) -> String:
	DirAccess.make_dir_recursive_absolute(path)
	for file: String in DirAccess.get_files_at(path):
		DirAccess.remove_absolute(path.path_join(file))
	return path
