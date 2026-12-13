## Title-screen story 005, ADR-0004 amendment 2026-12-13 (A), Validation 8a: `GameFlow.game_quit()`
## returns the one adapter made in `_init`; its `quit_game()` is Game flow's (`closing_began` once,
## `exit_after_frame` once, never twice); with Game flow gone it logs one fault and does nothing else.
extends "res://tests/support/test_case.gd"


## Counts `closing_began`.
class ClosingCounter:
	extends RefCounted

	var heard: int = 0

	func on_closing_began() -> void:
		heard += 1


var _sink: RecordingLogSink = null
var _exit: RecordingAppExit = null


func _make_flow() -> GameFlow:
	_sink = RecordingLogSink.new()
	_exit = RecordingAppExit.new()
	var logger: Log = Log.new(_sink)
	var view: ClockView = ClockView.new()
	var rows: Array[ModeRow] = [FlowFactory.row(&"exploring")]
	return GameFlow.new(rows, FlowFactory.tuning(), ClockWriter.new(view), view, _exit,
			Deferrer.new(1000, logger), logger)


func test_game_quit_returns_the_same_adapter_twice() -> void:
	var flow: GameFlow = _make_flow()
	var first: GameQuit = flow.game_quit()

	assert_not_null(first)
	assert_true(flow.game_quit() == first, "the same object")
	flow.teardown()


func test_game_quit_emits_closing_began_once_and_asks_one_exit_even_when_called_twice() -> void:
	var flow: GameFlow = _make_flow()
	var counter: ClosingCounter = ClosingCounter.new()
	flow.closing_began.connect(counter.on_closing_began)

	flow.game_quit().quit_game()
	flow.game_quit().quit_game()

	assert_eq(counter.heard, 1)
	assert_eq(_exit.exit_wishes, 1)
	assert_true(flow.is_closing())
	assert_eq(_sink.fault_count(), 0)
	flow.teardown()


func test_game_quit_with_game_flow_gone_logs_one_fault_and_nothing_else() -> void:
	var flow: GameFlow = _make_flow()
	var quit: GameQuit = flow.game_quit()
	flow.teardown()
	flow = null

	quit.quit_game()

	assert_eq(_sink.fault_count(), 1)
	assert_eq(_exit.exit_wishes, 0)
