## World queries story 026: ADR-0010 probes P3 and P4 on a real space (Validations 3 and 4). The
## party's `CylinderWalker` over `PhysicsWorldQuery` on a `ScratchSpace`, scenes from
## `WalkerScenes`, at every step length 1/240 to 0.2 s: walking across, along and diagonally through
## the corner where four floor chunks meet never undoes a piece or leaves the ground; a 5 m and a
## 20 m ledge walked off land once with formula 5's height and speed, and the runs end within
## 0.055 m from 1/240 to 1/30 s and 0.18 m with 0.1 and 0.2 s; a 0.3 m gap is ground by the gap
## rule, a 0.5 m gap is crossed with every landing under 0.01 m high, and a 1.0 m gap between
## closed slabs is crossed with one fall and one landing; and every scene run twice gives identical
## logs. Each run frees its space. Figures as the lead's rulings of 2026-12-14 (story 026).
extends "res://tests/support/test_case.gd"

## P3: the walks take this long (a whole number of steps at every step length), at these speeds.
const SEAM_TIME: float = 1.6
const SEAM_SPEEDS: Array[float] = [5.0, 9.0]
## P4: walked off and across at this speed.
const WALK_SPEED: float = 5.0
## Validation 4: formula 5's landing height and speed, and how close the walker must be.
const HEIGHT_TOLERANCE: float = 0.001
const SPEED_TOLERANCE: float = 0.01
const LEDGE_5_SPEED: float = 14.832
const LEDGE_20_SPEED: float = 29.665
## Validation 4: the runs' ends agree within these across 1/240 to 1/30 s (0.055 m by the lead's
## ruling 1 of 2026-12-14; the probe's 0.054 was measured at 1/144 s), and across all six.
const FINE_AGREE: float = 0.055
const ALL_AGREE: float = 0.18
## How long each ledge run lasts (time to fall and walk on), s.
const LEDGE_5_TIME: float = 2.0
const LEDGE_20_TIME: float = 3.0
## How many of `WalkerScenes.STEP_LENGTHS` are the fine ones (1/240 to 1/30 s).
const FINE_STEPS: int = 4
## P4's gaps and the run across them.
const GAP_TIME: float = 2.0
const TOLERANCE: float = 0.001
## The lead's ruling 2: a 0.5 m gap's landings (gap rule and lip carry) are each under this high.
const LEVEL_LANDING: float = 0.01


# --- AC 1: P3, chunk seams -------------------------------------------------------------------------

func test_walking_across_along_and_through_the_corner_of_four_chunks_never_undoes_a_piece_or_falls() -> void:
	var names: PackedStringArray = ["across x 20", "along z 0", "along x 20", "through the corner"]
	var starts: PackedVector3Array = [Vector3(10.0, 0.0, -5.0), Vector3(0.0, 0.0, 0.0),
			Vector3(WalkerScenes.CHUNK_X, 0.0, -8.0), Vector3(16.0, 0.0, -4.0)]
	var ways: PackedVector3Array = [Vector3(1, 0, 0), Vector3(1, 0, 0), Vector3(0, 0, 1),
			Vector3(1, 0, 1).normalized()]
	for walk: int in names.size():
		for speed: float in SEAM_SPEEDS:
			for dt: float in WalkerScenes.STEP_LENGTHS:
				var run: WalkerScenes.Run = WalkerScenes.run(WalkerScenes.Scene.CHUNK_SEAMS, 0.0,
						starts[walk], ways[walk] * speed, SEAM_TIME, dt)
				var label: String = "%s at %.0f m/s, dt %.4f" % [names[walk], speed, dt]
				assert_eq(run.undone, 0, "%s: no piece undone in any step" % label)
				assert_eq(run.left_ground_at.size(), 0, "%s: no LEFT_GROUND" % label)
				var walked: Vector3 = starts[walk] + ways[walk] * speed * SEAM_TIME
				assert_true(run.end.distance_to(walked) <= TOLERANCE,
						"%s: walked the whole way, ended at %s" % [label, run.end])
	var corner: WalkerScenes.Run = WalkerScenes.run(WalkerScenes.Scene.CHUNK_SEAMS, 0.0, starts[3],
			ways[3] * WALK_SPEED, SEAM_TIME, WalkerScenes.STEP_LENGTHS[0])
	assert_true(corner.end.x > WalkerScenes.CHUNK_X and corner.end.z > 0.0,
			"set-up: the diagonal passes the corner into the far chunk")


# --- AC 2: P4, falls -------------------------------------------------------------------------------

func test_a_5_m_ledge_walked_off_lands_once_at_5_m_and_14_832_m_s_and_the_runs_end_within_0_055_and_0_18_m() -> void:
	_ledge(5.0, LEDGE_5_SPEED, LEDGE_5_TIME)


func test_a_20_m_ledge_walked_off_lands_once_at_20_m_and_29_665_m_s_and_the_runs_end_within_0_055_and_0_18_m() -> void:
	_ledge(20.0, LEDGE_20_SPEED, LEDGE_20_TIME)


# --- AC 3: P4, gaps --------------------------------------------------------------------------------

func test_a_0_3_m_gap_is_walked_over_on_the_ground() -> void:
	for dt: float in WalkerScenes.STEP_LENGTHS:
		var run: WalkerScenes.Run = _gap(0.3, dt)
		assert_eq(run.left_ground_at.size(), 0, "dt %.4f: no LEFT_GROUND over 0.3 m" % dt)
		assert_eq(run.landed_heights.size(), 0, "dt %.4f: no landing" % dt)
		assert_eq(run.undone, 0, "dt %.4f: no piece undone" % dt)
		assert_almost_eq(run.end.x, WALK_SPEED * GAP_TIME, TOLERANCE, "dt %.4f: walked the whole way" % dt)
		assert_almost_eq(run.end.y, 0.0, TOLERANCE, "dt %.4f: on the slabs" % dt)


func test_a_0_5_m_gap_is_crossed_onto_the_far_slab_with_every_landing_under_0_01_m() -> void:
	for dt: float in WalkerScenes.STEP_LENGTHS:
		var run: WalkerScenes.Run = _gap(0.5, dt)
		var label: String = "0.5 m, dt %.4f" % dt
		print("P4 gap %s: end %s, %d LEFT_GROUND, %d LANDED %s" % [label, run.end,
				run.left_ground_at.size(), run.landed_heights.size(), run.landed_heights])
		assert_true(run.left_ground_at.size() >= 1, "%s: the body left the ground over the gap" % label)
		assert_true(run.landed_heights.size() >= 1, "%s: and landed" % label)
		for height: float in run.landed_heights:
			assert_true(height < LEVEL_LANDING, "%s: every LANDED under 0.01 m high, was %.6f" % [label, height])
		assert_true(run.end.x > WalkerScenes.GAP_EDGE + 0.5, "%s: the far side reached" % label)
		assert_almost_eq(run.end.y, 0.0, TOLERANCE, "%s: on the far slab, not in the gap" % label)


func test_a_1_0_m_gap_between_closed_slabs_is_crossed_with_one_fall_and_one_landing() -> void:
	for dt: float in WalkerScenes.STEP_LENGTHS:
		var run: WalkerScenes.Run = _gap(1.0, dt)
		var label: String = "1.0 m, dt %.4f" % dt
		print("P4 gap %s: end %s, %d LEFT_GROUND, %d LANDED %s" % [label, run.end,
				run.left_ground_at.size(), run.landed_heights.size(), run.landed_heights])
		assert_eq(run.left_ground_at.size(), 1, "%s: one LEFT_GROUND" % label)
		assert_eq(run.landed_heights.size(), 1, "%s: one LANDED" % label)
		assert_eq(run.undone, 0, "%s: no piece undone" % label)
		assert_true(run.end.x > WalkerScenes.GAP_EDGE + 1.0, "%s: the far side reached" % label)
		assert_almost_eq(run.end.y, 0.0, TOLERANCE, "%s: on the far slab, not in the gap" % label)


# --- AC 4: twice, identical ------------------------------------------------------------------------

func test_every_p3_and_p4_scene_run_twice_gives_identical_logs() -> void:
	var scenes: Array[WalkerScenes.Scene] = [WalkerScenes.Scene.CHUNK_SEAMS, WalkerScenes.Scene.CHUNK_SEAMS,
			WalkerScenes.Scene.CHUNK_SEAMS, WalkerScenes.Scene.CHUNK_SEAMS, WalkerScenes.Scene.LEDGE,
			WalkerScenes.Scene.LEDGE, WalkerScenes.Scene.GAP, WalkerScenes.Scene.GAP, WalkerScenes.Scene.GAP]
	var figures: PackedFloat64Array = [0.0, 0.0, 0.0, 0.0, 5.0, 20.0, 0.3, 0.5, 1.0]
	var starts: PackedVector3Array = [Vector3(10.0, 0.0, -5.0), Vector3(0.0, 0.0, 0.0),
			Vector3(WalkerScenes.CHUNK_X, 0.0, -8.0), Vector3(16.0, 0.0, -4.0), Vector3(-1.0, 5.0, 0.0),
			Vector3(-1.0, 20.0, 0.0), Vector3.ZERO, Vector3.ZERO, Vector3.ZERO]
	var velocities: PackedVector3Array = [Vector3(9, 0, 0), Vector3(9, 0, 0), Vector3(0, 0, 9),
			Vector3(1, 0, 1).normalized() * 9.0, Vector3(WALK_SPEED, 0, 0), Vector3(WALK_SPEED, 0, 0),
			Vector3(WALK_SPEED, 0, 0), Vector3(WALK_SPEED, 0, 0), Vector3(WALK_SPEED, 0, 0)]
	var times: PackedFloat64Array = [SEAM_TIME, SEAM_TIME, SEAM_TIME, SEAM_TIME, LEDGE_5_TIME,
			LEDGE_20_TIME, GAP_TIME, GAP_TIME, GAP_TIME]
	var names: PackedStringArray = ["seams across", "seams along z 0", "seams along x 20",
			"seams corner", "ledge 5", "ledge 20", "gap 0.3", "gap 0.5", "gap 1.0"]
	for index: int in scenes.size():
		for dt: float in WalkerScenes.STEP_LENGTHS:
			var first: WalkerScenes.Run = WalkerScenes.run(scenes[index], figures[index], starts[index],
					velocities[index], times[index], dt)
			var second: WalkerScenes.Run = WalkerScenes.run(scenes[index], figures[index], starts[index],
					velocities[index], times[index], dt)
			assert_true(first.text() == second.text(),
					"%s, dt %.4f: the two logs are identical byte for byte" % [names[index], dt])
			assert_eq(first.steps, roundi(times[index] / dt), "%s: every step logged" % names[index])
			print("P3/P4 %s dt %.4f queries: %s" % [names[index], dt, first.queries_line()])


# Walks off a ledge `height` high at every step length: one LANDED a run with formula 5's height
# and speed; the runs' ends (the same walk on after the landing) agree as Validation 4 says.
func _ledge(height: float, speed: float, time: float) -> void:
	var ends: PackedVector3Array = PackedVector3Array()
	var fine: PackedVector3Array = PackedVector3Array()
	for index: int in WalkerScenes.STEP_LENGTHS.size():
		var dt: float = WalkerScenes.STEP_LENGTHS[index]
		var run: WalkerScenes.Run = WalkerScenes.run(WalkerScenes.Scene.LEDGE, height,
				Vector3(-1.0, height, 0.0), Vector3(WALK_SPEED, 0.0, 0.0), time, dt)
		assert_eq(run.landed_heights.size(), 1, "dt %.4f: one LANDED" % dt)
		if run.landed_heights.size() == 1:
			assert_almost_eq(run.landed_heights[0], height, HEIGHT_TOLERANCE, "dt %.4f: height" % dt)
			assert_almost_eq(run.landed_speeds[0], speed, SPEED_TOLERANCE, "dt %.4f: speed" % dt)
			print("P4 ledge %.0f m dt %.4f: landed height %.6f speed %.6f, end %s" % [height, dt,
					run.landed_heights[0], run.landed_speeds[0], run.end])
		assert_almost_eq(run.end.y, 0.0, TOLERANCE, "dt %.4f: on the floor" % dt)
		ends.append(run.end)
		if index < FINE_STEPS:
			fine.append(run.end)
	var fine_spread: float = WalkerScenes.spread(fine)
	var all_spread: float = WalkerScenes.spread(ends)
	print("P4 ledge %.0f m: end spread %.6f m (1/240 to 1/30 s), %.6f m (all)" % [height, fine_spread,
			all_spread])
	assert_le(fine_spread, FINE_AGREE, "the ends agree within 0.055 m from 1/240 to 1/30 s")
	assert_le(all_spread, ALL_AGREE, "the ends agree within 0.18 m with 0.1 and 0.2 s")


# Walks the gap scene of `width` from x 0 at 5 m/s for `GAP_TIME` in steps of `dt`.
func _gap(width: float, dt: float) -> WalkerScenes.Run:
	return WalkerScenes.run(WalkerScenes.Scene.GAP, width, Vector3.ZERO, Vector3(WALK_SPEED, 0.0, 0.0),
			GAP_TIME, dt)
