## Sound teardown (ADR-0012 Decision 15; title story 005): a voice that began in the frame the game
## closes leaves no object behind at exit. A child engine process runs the real game, asks for a
## cue, tears everything down in that frame and quits; the engine's exit report must name no leak.
extends "res://tests/support/test_case.gd"

const _PROBE: String = "res://tests/integration/sound/sound_teardown_probe.tscn"


func test_a_sound_playing_when_sound_is_torn_down_leaves_no_object_at_exit() -> void:
	var result: Dictionary = ProbeRun.run(_PROBE)
	var lines: Array[String] = result["lines"]
	var report: String = "\n".join(lines)

	assert_eq(result["code"], 0, report)
	assert_true(lines.has("PROBE asked refused=false"), "the cue was accepted: " + report)
	for line: String in lines:
		assert_false(line.contains("ObjectDB instances were leaked"), report)
		assert_false(line.contains("still in use at exit"), report)
