## Frame-loop story 040, ADVISORY (GDD AC-34; ADR-0013 Decisions 3, 4 row 2, 7 and 10): Game flow's
## own work per frame over 1,000 frames at 1/60 s with a mode change every tenth frame, timed by
## `FrameTimer`. Prints the mean and whether it is under the proposed budget, and exits 0 either
## way: the container's CPU is not the reference machine and a proposed time never blocks.
##
## Game flow's work is the sum of its steps (`apply_pending`, `step_loading`, `count_stage`) plus
## the rest of F0 (the deferred drain and the F1 clock call, which is not a step and is reported
## by the F0 phase). It is not in `tests/run.sh`; `tests/perf/run_perf.sh` (the measuring epic's)
## will call it. Until then run it by hand:
##   godot --headless --path . -s tests/perf/flow_cost_perf.gd
extends SceneTree

const BUDGET_PATH: String = "res://tests/perf/flow_cost_budget.json"
const FLOW_STEPS: Array[String] = [".apply_pending", ".step_loading", ".count_stage"]


func _init() -> void:
	var budget: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(BUDGET_PATH))
	var frames: int = int(budget["frames"])
	var change_every: int = int(budget["change_every"])
	var frame_time: float = float(budget["frame_time"])
	var limit_ms: float = float(budget["game_flow_ms_per_frame"])

	var logger: Log = Log.new(RecordingLogSink.new())
	var view: ClockView = ClockView.new()
	var deferrer: Deferrer = Deferrer.new(1000, logger)
	var modes: Array[ModeRow] = [FlowFactory.row(&"exploring",
			{"entered_from": [&"launch"] as Array[StringName]}), FlowFactory.row(&"conversation")]
	var flow: GameFlow = GameFlow.new(modes, FlowFactory.tuning(), ClockWriter.new(view), view,
			RecordingAppExit.new(), deferrer, logger)
	var timer: FrameTimer = FrameTimer.new()
	var loop: FrameLoop = FrameLoop.new()
	loop.setup(deferrer, flow.clock_source(), view, logger, false, timer)
	loop.add_step(&"f0_modes", flow.apply_pending)
	loop.add_step(&"f0_modes", flow.step_loading)
	loop.add_step(&"f4_stage", flow.count_stage)
	var labels: PackedStringArray = loop.step_labels()
	timer.set_step_labels(labels)
	timer.set_enabled(true)
	var flow_slots: Array[int] = []
	for i: int in labels.size():
		for suffix: String in FLOW_STEPS:
			if labels[i].ends_with(suffix):
				flow_slots.append(i)
	var owner: ModeAsker = ModeAsker.new(&"perf")
	var no_tasks: Array[LoadingTask] = []
	flow.start(&"exploring", no_tasks, &"")
	loop.run_frames(1, frame_time)

	var steps_usec: PackedInt64Array = PackedInt64Array()
	var phases_usec: PackedInt64Array = PackedInt64Array()
	var total_usec: int = 0
	var entering: bool = true
	for frame: int in range(2, frames + 1):
		loop.run_frames(1, frame_time)
		timer.last_frame_steps_usec(steps_usec)
		timer.last_frame_phases_usec(phases_usec)
		var f0_steps: int = 0
		for slot: int in flow_slots:
			total_usec += steps_usec[slot]
			if labels[slot].ends_with(".apply_pending") or labels[slot].ends_with(".step_loading"):
				f0_steps += steps_usec[slot]
		total_usec += maxi(0, phases_usec[0] - f0_steps)
		if (frame % change_every) == change_every - 1:
			if entering:
				flow.request(&"conversation", owner)
			else:
				flow.leave(&"conversation", owner)
			entering = not entering

	var mean_ms: float = float(total_usec) / float(frames - 1) / 1000.0
	print("PERF flow_cost: Game flow mean %.4f ms a frame over %d frames (proposed budget %.2f ms): %s"
			% [mean_ms, frames - 1, limit_ms, "UNDER" if mean_ms < limit_ms else "OVER (advisory)"])
	loop.free()
	quit(0)
