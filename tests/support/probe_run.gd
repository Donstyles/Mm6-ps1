## Runs a probe scene in a second engine process and returns what it printed and how it ended
## (technical director's ruling, 2026-12-13: `quit()` is watched from outside, with no test hook in
## App). The child inherits the runner's throwaway `user://` through the environment.
class_name ProbeRun
extends RefCounted

## Seconds the child may run before `timeout` kills it (exit code 124).
const LIMIT_SECONDS: String = "60"


## Runs `scene` headless at a fixed 60 fps; returns `{"code": int, "lines": Array[String]}` with
## stdout and stderr merged, one entry per line.
static func run(scene: String) -> Dictionary:
	var out: Array = []
	var args: Array[String] = [LIMIT_SECONDS, OS.get_executable_path(), "--headless", "--fixed-fps", "60",
			"--path", ProjectSettings.globalize_path("res://"), scene]
	var code: int = OS.execute("timeout", args, out, true)
	var lines: Array[String] = []
	for chunk: Variant in out:
		for line: String in String(chunk).split("\n"):
			lines.append(line.strip_edges(false, true))
	return {"code": code, "lines": lines}


## Runs `scene` windowed under `xvfb-run` at a fixed 60 fps with the dummy audio driver, so it is
## drawn by the project's renderer (Compatibility on the container's llvmpipe; period rendering
## story 005: the headless renderer compiles no shader). Returns what `run` returns. Needs
## `xvfb-run` on the PATH; without it the run fails, it is never skipped.
static func run_windowed(scene: String) -> Dictionary:
	var out: Array = []
	var args: Array[String] = ["-a", "timeout", LIMIT_SECONDS, OS.get_executable_path(), "--audio-driver", "Dummy",
			"--fixed-fps", "60", "--path", ProjectSettings.globalize_path("res://"), scene]
	var code: int = OS.execute("xvfb-run", args, out, true)
	var lines: Array[String] = []
	for chunk: Variant in out:
		for line: String in String(chunk).split("\n"):
			lines.append(line.strip_edges(false, true))
	return {"code": code, "lines": lines}


## The index of the first line that begins with `prefix`, or -1.
static func index_of(lines: Array[String], prefix: String) -> int:
	for i: int in lines.size():
		if lines[i].begins_with(prefix):
			return i
	return -1
