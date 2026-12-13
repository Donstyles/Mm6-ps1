## Party movement story 014, ADVISORY (GDD `design/gdd/party-movement-and-camera.md` AC-39a;
## TR-movement-018; ADR-0013 Decisions 4 (Movement's row), 7 and 10): Movement's own `w4_bodies`
## step in AC-39's set-up, the party walking forward on open level ground at 60 frames a second with
## `crowd` stand-in creatures within 10 m, timed by `FrameTimer` through `MovementRig`'s stepped
## `FrameLoop`. The first `warm_up_frames` are not kept. The world is `FakeWorldQuery`, not a
## physics space, so the figure is Movement's and the walker's arithmetic, not the engine's casts.
##
## Prints one `PERF movement_step:` line: the mean against the proposed 0.5 ms, written "container"
## and "ADVISORY: awaiting the reference machine". Exits 0 whatever the time; 1 only when a timed
## step logged a fault, since then the figure measures nothing.
##
## Not in `tests/run.sh` (ADR-0013 Decision 10); `tests/perf/run_perf.sh` (the measuring epic's)
## will call it. Until then run it by hand:
##   godot --headless --fixed-fps 60 --path . -s tests/perf/movement_step_perf.gd
extends SceneTree

const BUDGET_PATH: String = "res://tests/perf/movement_step_budget.json"
const MOVEMENT_STEP: String = "Movement.step"
const FORWARD: Vector2 = Vector2(0.0, -1.0)
## The stand-ins' size and places (rows either side of the walk, as the work-count suite's).
const CROWD_RADIUS: float = 0.375
const CROWD_HEIGHT: float = 2.0
const CROWD_ASIDE_FIRST: float = 1.5
const CROWD_ASIDE_GAP: float = 1.5
const CROWD_COLUMNS: int = 5
const CROWD_ROW_FIRST: float = 2.0
const CROWD_ROW_GAP: float = 2.0


func _initialize() -> void:
	var budget: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(BUDGET_PATH))
	var limit_ms: float = float(budget["movement_ms_per_step"])
	var crowd: int = int(budget["crowd"])
	var warm_up: int = int(budget["warm_up_frames"])
	var timed: int = int(budget["timed_frames"])
	var frame_time: float = float(budget["frame_time"])

	var rig: MovementRig = MovementRig.new(MovementTestPlace.flat())
	for number: int in crowd:
		var side: float = 1.0 if number % 2 == 0 else -1.0
		var aside: float = CROWD_ASIDE_FIRST + CROWD_ASIDE_GAP * float((number / 2) % CROWD_COLUMNS)
		var along: float = CROWD_ROW_FIRST - CROWD_ROW_GAP * float(number / (2 * CROWD_COLUMNS))
		rig.add_creature(number + 1, Vector3(side * aside, 0.0, along), CROWD_RADIUS, CROWD_HEIGHT)
	var timer: FrameTimer = FrameTimer.new()
	var loop: FrameLoop = rig.use_loop(timer)
	var labels: PackedStringArray = loop.step_labels()
	timer.set_step_labels(labels)
	timer.set_enabled(true)
	var slot: int = -1
	for index: int in labels.size():
		if labels[index] == MOVEMENT_STEP:
			slot = index
	rig.input.set_move(FORWARD)

	var steps_usec: PackedInt64Array = PackedInt64Array()
	var total_usec: int = 0
	for frame: int in warm_up + timed:
		rig.world.clear_log()
		rig.loop_frame(frame_time)
		if frame < warm_up or slot < 0:
			continue
		timer.last_frame_steps_usec(steps_usec)
		total_usec += steps_usec[slot]

	var measured: bool = slot >= 0 and rig.faults() == 0
	var mean_ms: float = float(total_usec) / float(timed) / 1000.0
	print("PERF movement_step: mean %.4f ms a step over %d steps, %d creatures near (proposed %.2f ms): %s; container; ADVISORY: awaiting the reference machine"
			% [mean_ms, timed, crowd, limit_ms,
			("UNDER" if mean_ms < limit_ms else "OVER") if measured else "NOT MEASURED"])
	rig.teardown()
	quit(0 if measured else 1)
