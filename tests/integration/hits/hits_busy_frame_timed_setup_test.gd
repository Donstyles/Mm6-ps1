## Hits story 035 (TR-hits-019; GDD AC-47a, ADVISORY; ADR-0013 Decisions 3, 4 row 5 and 10): the
## frame `tests/perf/hits/hits_busy_frame_time_perf.gd` times is AC-47's frame, over real engine
## rays. These tests count work and never read or assert a time; `FrameTimer` is not used here
## (ADR-0013 Decision 10: "the blocking suites assert work, never time"). The time itself is the
## perf script's, outside `tests/run.sh`.
##
## The frame is `HitsBusyFrame`, story 034's busiest frame, built here in `HitsTestPlace` so its
## sight and path rays are the engine's (`PhysicsWorldQuery`), as a timing must be, and over the
## quiet doubles (`QuietReceivers`, `QuietPartyStats`), so the time is Hits' and not the recording
## doubles' string work; one test shows the quiet doubles harm exactly as the recording ones. The
## perf script runs the frame many times on one rig, so the repeat is checked too: each sample asks
## the same rays and harms the same receivers, and nobody is put down.
extends "res://tests/support/test_case.gd"

## The perf script and its budget file.
const PERF_SCRIPT: String = "res://tests/perf/hits/hits_busy_frame_time_perf.gd"
const BUDGET_PATH: String = "res://tests/perf/hits/hits_busy_frame_budget.json"
## ADR-0013 Decision 4 row 5, the Hits row the budget file must carry (the boundary is the point).
const HITS_ROW_MS: float = 0.5
## ADR-0013 Decision 8: a named worst frame may take up to 4 times its row.
const NAMED_WORST_FACTOR: float = 4.0
## Samples run back to back in the repeat test.
const SAMPLES: int = 3

var _frame: HitsBusyFrame


func before_each() -> void:
	super()
	_frame = HitsBusyFrame.new(true, true)


func after_each() -> void:
	_frame.free_all()
	_frame = null
	super()


func _assert_the_busiest(what: String, nodes_added: int) -> void:
	assert_eq(_frame.rig.faults().size(), 0, "%s: every strike and shot was taken" % what)
	assert_eq(_frame.sight_rays(), HitsBusyFrame.STRIKES * HitsBusyFrame.RECEIVERS,
			"%s: one engine sight ray for each strike and receiver" % what)
	assert_eq(_frame.path_tests(), HitsBusyFrame.SHOTS, "%s: one engine path ray for each shot" % what)
	assert_eq(_frame.harms(), HitsBusyFrame.STRIKES * _frame.most(),
			"%s: nothing in the place blocks a sight ray, so each strike harms the most it may" % what)
	assert_eq(nodes_added, 0, "%s: no node added to the tree" % what)
	assert_true(_frame.is_the_busiest(), "%s: the frame says it was AC-47's" % what)


# ---- The timed frame is AC-47's, on the engine's rays ----

func test_the_timed_frame_in_the_test_place_asks_512_engine_sight_rays_and_64_path_rays() -> void:
	_frame.build_loop(null)
	_frame.prepare_sample()
	var nodes_added: int = _frame.run_frame(scene_root.get_tree())
	_assert_the_busiest("one sample", nodes_added)


func test_samples_run_back_to_back_each_do_the_same_work_and_put_nobody_down() -> void:
	_frame.build_loop(null)
	for sample: int in SAMPLES:
		_frame.prepare_sample()
		var nodes_added: int = _frame.run_frame(scene_root.get_tree())
		_assert_the_busiest("sample %d" % sample, nodes_added)
		assert_eq(_frame.downs(), 0, "sample %d: nobody went down" % sample)


func test_a_frame_with_one_strike_short_is_not_the_busiest() -> void:
	_frame.build_loop(null)
	_frame.prepare_sample()
	_frame.strikes_for_frame.pop_back()
	_frame.run_frame(null)
	assert_false(_frame.is_the_busiest(), "31 strikes is not AC-47's frame")


func test_a_frame_with_no_shots_in_flight_is_not_the_busiest() -> void:
	_frame.build_loop(null)
	_frame.prepare_sample()
	_frame.rig.hits._on_party_ready()
	_frame.rig.deferrer.drain()
	_frame.run_frame(null)
	assert_false(_frame.is_the_busiest(), "no shot stepped is not AC-47's frame")


func test_the_quiet_doubles_harm_the_same_receivers_by_the_same_amounts_as_the_recording_ones() -> void:
	var recording: HitsBusyFrame = HitsBusyFrame.new(true, false)
	recording.build_loop(null)
	recording.prepare_sample()
	recording.run_frame(null)
	_frame.build_loop(null)
	_frame.prepare_sample()
	_frame.run_frame(null)
	assert_true(_frame.rig.receivers is QuietReceivers, "the timed frame's router is quiet")
	assert_true(_frame.rig.stats is QuietPartyStats, "and its stats")
	assert_eq(_frame.rig.receivers.calls.size(), 0, "the quiet router records no call as text")
	var quiet_harm: Array[Array] = _frame.rig.receivers.harm_calls
	var recorded_harm: Array[Array] = recording.rig.receivers.harm_calls
	assert_eq(quiet_harm.size(), recorded_harm.size(), "as many harm calls")
	for at: int in mini(quiet_harm.size(), recorded_harm.size()):
		var same: bool = (quiet_harm[at][0] as BearerId).equals(recorded_harm[at][0]) \
				and quiet_harm[at][1] == recorded_harm[at][1] and quiet_harm[at][2] == recorded_harm[at][2]
		assert_true(same, "harm call %d: %s against %s" % [at, quiet_harm[at], recorded_harm[at]])
	recording.free_all()


# ---- What the perf script adds up ----

func test_the_hits_steps_timed_are_the_strikes_the_shots_and_the_landings_and_no_probe() -> void:
	_frame.build_loop(null)
	var labels: PackedStringArray = _frame.loop.step_labels()
	var slots: PackedInt32Array = _frame.hits_step_slots()
	var timed: PackedStringArray = PackedStringArray()
	for slot: int in slots:
		timed.append(labels[slot])
	assert_eq(timed.size(), 3, "three steps are Hits' work: %s" % ", ".join(timed))
	assert_true(timed.has("HitsBusyFrame.issue_strikes"), "the frame's strikes: %s" % ", ".join(timed))
	assert_true(timed.has("Hits.step_shots"), "the shots' step: %s" % ", ".join(timed))
	assert_true(timed.has("Hits.charge_landings"), "the landings' step: %s" % ", ".join(timed))
	assert_eq(labels.size() - timed.size(), 2, "the two ray-count probes are not timed")


# ---- The perf script loads and its budget is ADR-0013's row ----

func test_the_perf_script_compiles_and_its_budget_is_the_hits_row() -> void:
	var script: Script = load(PERF_SCRIPT)
	assert_not_null(script, "the perf script loads")
	if script != null:
		assert_true(script.can_instantiate(), "and compiles")
	var budget: Variant = JSON.parse_string(FileAccess.get_file_as_string(BUDGET_PATH))
	assert_true(budget is Dictionary, "the budget file is a JSON object")
	if not budget is Dictionary:
		return
	var row: Dictionary = budget
	assert_eq(float(row.get("hits_ms_per_frame", -1.0)), HITS_ROW_MS, "ADR-0013 row 5: Hits 0.5 ms")
	assert_eq(float(row.get("named_worst_frame_factor", -1.0)), NAMED_WORST_FACTOR,
			"ADR-0013 Decision 8: a named worst frame up to 4 times its row")
	assert_ge(float(row.get("warm_up_frames", -1.0)), 0.0, "warm-up frames are given")
	assert_ge(float(row.get("timed_frames", 0.0)), 1.0, "at least one frame is timed")
