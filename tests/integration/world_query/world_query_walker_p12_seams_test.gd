## World queries story 025: ADR-0010 probe P12 on a real space (Validation 2). A one-face wall of
## coplanar 0.5 m quads (a seam every 0.5 m) slid along at 30 degrees by the party's
## `CylinderWalker` over `PhysicsWorldQuery` on a `ScratchSpace`, from 10 start places at 6 step
## lengths: no run ends more than 0.5 m short of the same run along the wall made of one quad. The
## end spread per start and the seam retries taken are printed. A second wall 0.0015 m behind the
## body at a seam stops the retry (its back-off cast is not clear); when no step at the wall takes a
## retry, 0 retries are asserted and printed (ADR-0010 amendment seventh). Every run is made twice with
## identical logs. Each run frees its space.
extends "res://tests/support/test_case.gd"

## P12's run: 10 starts 0.05 m apart along the wall, 4 s at 5 m/s, 30 degrees off the wall.
const STARTS: int = 10
const START_STEP: float = 0.05
const START_X: float = 4.0
const RUN_TIME: float = 4.0
const SPEED: float = 5.0
const WAY: Vector3 = Vector3(1.0, 0.0, 1.7320508)
## Validation 2: no run ends more than this short of the unseamed end, m.
const SHORT_MAX: float = 0.5
## The second wall's gap behind the body (inside `ray_recast_offset`, 0.002 m).
const BEHIND: float = 0.0015
const RADIUS: float = WalkerBodies.RADIUS
## A step whose start is this close to the wall's touching place is at the wall.
const AT_WALL: float = 0.01


func test_a_seamed_wall_slid_along_from_10_starts_at_6_step_lengths_never_ends_over_0_5_m_short() -> void:
	var velocity: Vector3 = WAY.normalized() * SPEED
	var over: int = 0
	var runs: int = 0
	var retries: int = 0
	var worst: float = 0.0
	for k: int in STARTS:
		var start: Vector3 = Vector3(START_X, 0.0, START_STEP * k)
		var ends: PackedVector3Array = PackedVector3Array()
		var start_worst: float = 0.0
		var start_retries: int = 0
		for dt: float in WalkerScenes.STEP_LENGTHS:
			var seamed: WalkerScenes.Run = WalkerScenes.run(WalkerScenes.Scene.SEAMED_WALL, 0.0, start,
					velocity, RUN_TIME, dt)
			var unseamed: WalkerScenes.Run = WalkerScenes.run(WalkerScenes.Scene.UNSEAMED_WALL, 0.0,
					start, velocity, RUN_TIME, dt)
			var short: float = unseamed.end.z - seamed.end.z
			runs += 1
			if short > SHORT_MAX:
				over += 1
			start_worst = maxf(start_worst, short)
			start_retries += seamed.retries
			ends.append(seamed.end)
		retries += start_retries
		worst = maxf(worst, start_worst)
		print("P12 start z %.2f: end spread %.6f m across step lengths, worst short %.6f m, %d retries" % [
				start.z, WalkerScenes.spread(ends), start_worst, start_retries])
	print("P12: %d runs, %d ending over 0.5 m short, worst short %.6f m, %d retries taken" % [
			runs, over, worst, retries])
	assert_eq(runs, STARTS * WalkerScenes.STEP_LENGTHS.size(), "60 runs")
	assert_eq(over, 0, "0 of the 60 runs end more than 0.5 m short of the unseamed end")


func test_a_second_wall_0_0015_m_behind_the_body_at_a_seam_takes_no_retry() -> void:
	var velocity: Vector3 = WAY.normalized() * SPEED
	# Find the first step at the wall (over the starts, then the step lengths, in order) that takes
	# a seam retry on the seamed wall alone.
	var found: bool = false
	var feet: Vector3 = Vector3.ZERO
	var found_dt: float = 0.0
	for k: int in STARTS:
		for dt: float in WalkerScenes.STEP_LENGTHS:
			var finder: WalkerScenes.Runner = WalkerScenes.Runner.new(WalkerScenes.Scene.SEAMED_WALL,
					0.0, Vector3(START_X, 0.0, START_STEP * k))
			for index: int in roundi(RUN_TIME / dt):
				var before: Vector3 = finder.state.feet
				finder.step(velocity, dt)
				if finder.walker.seam_retries_last_step > 0 \
						and before.x > WalkerScenes.WALL_X - RADIUS - AT_WALL:
					feet = before
					found_dt = dt
					found = true
					break
			finder.close()
			if found:
				break
		if found:
			break
	if not found:
		# ADR-0010 amendment 2026-12-14 (seventh), "What the tests must now pin": when no step at the
		# wall takes a retry under the stop rule, P12 asserts and prints 0 retries, and the block is
		# pinned on the fake alone (`world_query_walker_slide_test`'s second wall inside the
		# back-off). Since world queries story 036's case 4 (a rest point read over a skin off is
		# taken as touching) no step here ends touching the wall, so none takes a retry; before it,
		# one at 1/240 s did, from feet 2 micrometres off the wall.
		var retries: int = 0
		for k: int in STARTS:
			for dt: float in WalkerScenes.STEP_LENGTHS:
				retries += WalkerScenes.run(WalkerScenes.Scene.SEAMED_WALL, 0.0,
						Vector3(START_X, 0.0, START_STEP * k), velocity, RUN_TIME, dt).retries
		print("P12 behind: %d seam retries on the seamed wall alone over %d starts at %d step lengths; the block is pinned on the fake" % [
				retries, STARTS, WalkerScenes.STEP_LENGTHS.size()])
		assert_eq(retries, 0, "no step at the wall took a retry, so no retry is taken anywhere on the seamed wall")
		return

	var control: WalkerScenes.Runner = WalkerScenes.Runner.new(WalkerScenes.Scene.SEAMED_WALL, 0.0, feet)
	control.step(velocity, found_dt)
	var control_retries: int = control.walker.seam_retries_last_step
	control.close()
	var behind_x: float = feet.x - RADIUS - BEHIND
	var backed: WalkerScenes.Runner = WalkerScenes.Runner.new(WalkerScenes.Scene.SEAMED_WALL, behind_x, feet)
	backed.step(velocity, found_dt)
	var backed_retries: int = backed.walker.seam_retries_last_step
	var backed_end: Vector3 = backed.state.feet
	backed.close()

	print("P12 behind: dt %.4f from feet (%.6f, %.6f, %.6f), %d retries alone, %d with a wall 0.0015 m behind (x %.6f)" % [
			found_dt, feet.x, feet.y, feet.z, control_retries, backed_retries, behind_x])
	assert_true(control_retries > 0, "set-up: from that place the step takes a retry with no wall behind")
	assert_eq(backed_retries, 0, "with a wall 0.0015 m behind, no retry is taken there")
	assert_ge(backed_end.x - RADIUS, behind_x, "the body never goes into the wall behind it")


func test_every_seamed_wall_run_made_twice_gives_identical_logs() -> void:
	var velocity: Vector3 = WAY.normalized() * SPEED
	for k: int in STARTS:
		var start: Vector3 = Vector3(START_X, 0.0, START_STEP * k)
		for dt: float in WalkerScenes.STEP_LENGTHS:
			var first: WalkerScenes.Run = WalkerScenes.run(WalkerScenes.Scene.SEAMED_WALL, 0.0, start,
					velocity, RUN_TIME, dt)
			var second: WalkerScenes.Run = WalkerScenes.run(WalkerScenes.Scene.SEAMED_WALL, 0.0, start,
					velocity, RUN_TIME, dt)
			assert_true(first.text() == second.text(),
					"start z %.2f, dt %.4f: the two logs are identical byte for byte" % [start.z, dt])
			assert_eq(first.steps, roundi(RUN_TIME / dt), "every step logged")
			if k == 0:
				print("P12 start z 0.00 dt %.4f queries: %s" % [dt, first.queries_line()])
