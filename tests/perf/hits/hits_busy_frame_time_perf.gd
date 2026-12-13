## Hits story 035, ADVISORY (GDD AC-47a; TR-hits-019; ADR-0013 Decisions 3, 4 row 5, 7, 8 (a), 10
## and 11): Hits' own work in AC-47's busiest frame (16 receivers, 32 bursts each over all 16,
## 64 shots in flight), timed by `FrameTimer` around the frame's strikes, `step_shots` and
## `charge_landings`. The frame is `HitsBusyFrame`, story 034's, built in `HitsTestPlace` so every
## sight and path ray is the engine's, over `QuietReceivers` and `QuietPartyStats` so the recording
## doubles' string work is not counted as Hits'. Each sample is readied outside the frame (old shots spent,
## health given back, 64 shots loosed, 32 bursts queued); the first `warm_up_frames` are not kept.
##
## Prints one `PERF hits_busy_frame:` line (`HitsCostReport`): mean, median, p95 and worst, the mean
## against the proposed 0.5 ms and the worst against the named worst frame's allowance, written
## "container" and "ADVISORY: awaiting the reference machine". Exits 0 whatever the time; 1 only
## when a timed frame was not AC-47's frame (a fault, a sight ray, harm or path ray short), since
## then the figure measures nothing.
##
## Not in `tests/run.sh` (ADR-0013 Decision 10); `tests/perf/run_perf.sh` (the measuring epic's)
## will call it. Until then run it by hand:
##   godot --headless --fixed-fps 60 --path . -s tests/perf/hits/hits_busy_frame_time_perf.gd
extends SceneTree

const BUDGET_PATH: String = "res://tests/perf/hits/hits_busy_frame_budget.json"


func _initialize() -> void:
	var budget: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(BUDGET_PATH))
	var row_ms: float = float(budget["hits_ms_per_frame"])
	var worst_factor: float = float(budget["named_worst_frame_factor"])
	var warm_up: int = int(budget["warm_up_frames"])
	var timed: int = int(budget["timed_frames"])

	var frame: HitsBusyFrame = HitsBusyFrame.new(true, true)
	var timer: FrameTimer = FrameTimer.new()
	frame.build_loop(timer)
	var slots: PackedInt32Array = frame.hits_step_slots()
	var steps_usec: PackedInt64Array = PackedInt64Array()
	var samples: PackedInt64Array = PackedInt64Array()
	var every_frame_busiest: bool = true
	for sample: int in warm_up + timed:
		frame.prepare_sample()
		frame.run_frame(null)
		if not frame.is_the_busiest():
			every_frame_busiest = false
		if sample < warm_up:
			continue
		timer.last_frame_steps_usec(steps_usec)
		var hits_usec: int = 0
		for slot: int in slots:
			hits_usec += steps_usec[slot]
		samples.append(hits_usec)

	var report: HitsCostReport = HitsCostReport.from_usec(samples, row_ms, worst_factor,
			every_frame_busiest)
	print(report.line())
	frame.free_all()
	quit(report.exit_code())
