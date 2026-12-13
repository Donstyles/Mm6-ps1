## Title-screen story 005 (TR-title-005; ADR-0004 Decision 8 and its amendment 2026-12-13 (A)): the
## real game on the title in a child engine process (`title_quit_probe.tscn`); focus moved to
## "quit" and one press of Enter sent through the engine's input path. The confirm cue is asked for
## once, `closing_began` is heard in that frame, no frame runs after it, teardown ran once, the
## process exits with code 0, and no fault or engine error is logged.
extends "res://tests/support/test_case.gd"

const _PROBE: String = "res://tests/integration/title/title_quit_probe.tscn"


func _value(lines: Array[String], prefix: String) -> int:
	var at: int = ProbeRun.index_of(lines, prefix)
	return int(lines[at].substr(prefix.length())) if at >= 0 else -1


func test_quit_on_the_title_closes_the_game_after_that_frame_with_code_zero() -> void:
	var result: Dictionary = ProbeRun.run(_PROBE)
	var lines: Array[String] = result["lines"]
	var report: String = "\n".join(lines)

	assert_eq(result["code"], 0, report)
	assert_true(lines.has("PROBE top=title"), "the game was on the title")
	assert_true(lines.has("PROBE focus=quit"), "focus was on quit")
	var closing: int = _value(lines, "PROBE closing_began frame=")
	assert_ge(closing, 0, "closing_began was heard: " + report)
	var last_frame: int = -1
	var teardowns: int = 0
	for line: String in lines:
		if line.begins_with("PROBE frame="):
			last_frame = int(line.substr("PROBE frame=".length()))
		if line.begins_with("PROBE teardown"):
			teardowns += 1
		assert_false(line.begins_with("ERROR:"), line)
		assert_false(line.contains("[FAULT]"), line)
		assert_false(line.contains("ObjectDB instances were leaked"), line)
	assert_eq(last_frame, closing, "no frame runs after the closing one")
	assert_eq(_value(lines, "PROBE teardown frame="), closing, "teardown ran in the closing frame")
	assert_eq(teardowns, 1, "teardown ran once")
	assert_eq(ProbeRun.index_of(lines, "PROBE gave_up"), -1, "the press closed the game")


func test_the_title_act_calls_game_quit_once_for_quit_and_never_for_an_unavailable_entry() -> void:
	var root: TitleScreen = TitleOwner.SCENE.instantiate() as TitleScreen
	var quit: RecordingGameQuit = RecordingGameQuit.new()
	root.setup(KitParts.new(), quit)

	assert_true(root._act(&"confirm", Screens.find_piece(root, &"load"), null))
	assert_eq(quit.calls, 0, "an Unavailable entry asks nothing")
	assert_false(root._act(&"back", Screens.find_piece(root, &"quit"), null), "back is the kit's")
	assert_eq(quit.calls, 0)
	assert_true(root._act(&"confirm", Screens.find_piece(root, &"quit"), null))
	assert_eq(quit.calls, 1, "quit asks Game flow to close once")
	root.free()


func test_stage_12_registers_input_read_input_before_the_kit_step_in_f2_input() -> void:
	var source: String = FileAccess.get_file_as_string("res://src/app/boot_stages.gd")
	var read_at: int = source.find("loop.add_step(&\"f2_input\", services.input.read_input)")
	var kit_at: int = source.find("loop.add_step(&\"f2_input\", services.kit.step_interface)")
	assert_ge(read_at, 0, "Input's read_input is registered at stage 12")
	assert_true(read_at < kit_at, "read_input comes before the kit's step")
