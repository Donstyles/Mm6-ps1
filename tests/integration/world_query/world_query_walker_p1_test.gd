## World queries story 025: ADR-0010 probe P1 on a real space (Validation 2). The party's
## `CylinderWalker` over `PhysicsWorldQuery` on a `ScratchSpace` (Jolt, trimesh bodies, back faces
## on), scenes from `WalkerScenes`, at every step length 1/240 to 0.2 s: 0.4 m stairs at 7 and
## 9 m/s, ramps at 40 and 45 degrees, a 50 degree slide, a wall at 30 degrees, an inner corner,
## a thin wall at 17 m/s; amendment 3's two rest-info stops (the floor within `rest_margin` of the
## lifted bottom, a part still overlapped, slid the clear wall's distance since story 026b); under
## a roof the engine's query count equals the walker's every step (story 026b's motion-only up
## cast); and every scene run twice with identical logs. Each run frees its space.
extends "res://tests/support/test_case.gd"

const RUN_TIME: float = 2.0
## Validation 2's end agreements: walls and stairs 1 mm (the corner and wall criterion 0.2 mm),
## ramps and slides 0.1 m.
const STAIRS_AGREE: float = 0.001
const RAMP_AGREE: float = 0.1
const WALL_AGREE: float = 0.0002
## The party's radius, and how close to its wall-touching place a stopped body is held (the
## radius off the face plus at most a few skins).
const RADIUS: float = WalkerBodies.RADIUS
const AT_WALL: float = 0.003
## The 45 degree ramp: stopped at most this short of its foot.
const SHORT_OF_FOOT: float = 0.1
## The thin wall: speed and the step length the criterion names.
const TUNNEL_SPEED: float = 17.0
## The wall at 30 degrees and the corner: speed and directions (P1's).
const WALK_SPEED: float = 5.0
const WALL_30: Vector3 = Vector3(1.0, 0.0, 0.577350269)
const CORNER_WAY: Vector3 = Vector3(1.0, 0.0, 0.6)
## Amendment 3: the lift a roof cuts to, and the crate's face overlapping a body at z 0 by 0.01 m.
const ROOF_LIFT: float = 0.01
const CRATE_FACE: float = -(WalkerBodies.RADIUS - 0.01)
const REST_RUN_TIME: float = 1.0
## The slide along a wall covers the motion's along-wall part to within this, m.
const SLIDE_TOLERANCE: float = 0.01


# --- AC 1: stairs and ramps --------------------------------------------------------------------

func test_stairs_at_7_and_9_m_s_go_up_and_down_with_no_undone_piece_or_fall_going_up() -> void:
	for speed: float in [7.0, 9.0]:
		var ends: PackedVector3Array = PackedVector3Array()
		for dt: float in WalkerScenes.STEP_LENGTHS:
			var run: WalkerScenes.Run = WalkerScenes.run(WalkerScenes.Scene.STAIRS, 0.0,
					Vector3.ZERO, Vector3(speed, 0.0, 0.0), RUN_TIME, dt)
			var label: String = "%.0f m/s, dt %.4f" % [speed, dt]
			assert_eq(run.undone, 0, "%s: no undone piece" % label)
			var up_falls: int = 0
			for at: Vector3 in run.left_ground_at:
				if at.x < WalkerScenes.STAIRS_TOP_FROM:
					up_falls += 1
			assert_eq(up_falls, 0, "%s: no LEFT_GROUND going up" % label)
			assert_almost_eq(run.end.x, speed * RUN_TIME, STAIRS_AGREE, "%s: walked the whole way" % label)
			assert_almost_eq(run.end.y, 0.0, STAIRS_AGREE, "%s: down on the floor past the stairs" % label)
			ends.append(run.end)
		var spread: float = WalkerScenes.spread(ends)
		print("P1 stairs %.0f m/s: end spread %.6f m" % [speed, spread])
		assert_le(spread, STAIRS_AGREE, "%.0f m/s: the ends agree within 0.001 m" % speed)


func test_a_40_degree_ramp_is_walked_to_its_top() -> void:
	var top: float = WalkerScenes.ramp_top(40.0)
	var ends: PackedVector3Array = PackedVector3Array()
	for dt: float in WalkerScenes.STEP_LENGTHS:
		var run: WalkerScenes.Run = WalkerScenes.run(WalkerScenes.Scene.RAMP, 40.0, Vector3.ZERO,
				Vector3(WALK_SPEED, 0.0, 0.0), RUN_TIME, dt)
		assert_eq(run.undone, 0, "dt %.4f: no undone piece" % dt)
		assert_eq(run.left_ground_at.size(), 0, "dt %.4f: never left the ground" % dt)
		assert_almost_eq(run.end.y, top, STAIRS_AGREE, "dt %.4f: on the top" % dt)
		assert_true(run.end.x > WalkerScenes.RAMP_TO, "dt %.4f: past the ramp, x %f" % [dt, run.end.x])
		assert_eq(run.where, CylinderWalker.Where.ON_GROUND)
		ends.append(run.end)
	var spread: float = WalkerScenes.spread(ends)
	print("P1 ramp 40: end spread %.6f m" % spread)
	assert_le(spread, RAMP_AGREE, "the ends agree within 0.1 m")


func test_a_45_degree_ramp_stops_the_body_at_most_0_1_m_short_of_its_foot() -> void:
	var ends: PackedVector3Array = PackedVector3Array()
	for dt: float in WalkerScenes.STEP_LENGTHS:
		var run: WalkerScenes.Run = WalkerScenes.run(WalkerScenes.Scene.RAMP, 45.0, Vector3.ZERO,
				Vector3(WALK_SPEED, 0.0, 0.0), RUN_TIME, dt)
		assert_ge(run.end.x, WalkerScenes.RAMP_FROM - SHORT_OF_FOOT,
				"dt %.4f: at most 0.1 m short of the foot, x %f" % [dt, run.end.x])
		assert_le(run.end.y, STAIRS_AGREE, "dt %.4f: not climbed, y %f" % [dt, run.end.y])
		assert_true(run.undone > 0, "dt %.4f: the ramp is a wall" % dt)
		ends.append(run.end)
	var spread: float = WalkerScenes.spread(ends)
	print("P1 ramp 45: end spread %.6f m" % spread)
	assert_le(spread, RAMP_AGREE, "the ends agree within 0.1 m")


func test_a_50_degree_slope_from_its_top_edge_is_slid_down_and_the_ends_agree() -> void:
	var ends: PackedVector3Array = PackedVector3Array()
	for dt: float in WalkerScenes.STEP_LENGTHS:
		var run: WalkerScenes.Run = WalkerScenes.run(WalkerScenes.Scene.SLIDE_50, 0.0,
				Vector3(-1.0, WalkerScenes.SLIDE_TOP, 0.0), Vector3(2.0, 0.0, 0.0), RUN_TIME, dt)
		assert_true(run.slid, "dt %.4f: Sliding on the slope" % dt)
		assert_almost_eq(run.end.y, 0.0, STAIRS_AGREE, "dt %.4f: down on the floor" % dt)
		ends.append(run.end)
	var spread: float = WalkerScenes.spread(ends)
	print("P1 slide 50: end spread %.6f m" % spread)
	assert_le(spread, RAMP_AGREE, "the ends agree within 0.1 m")


# --- AC 2: walls -------------------------------------------------------------------------------

func test_a_wall_at_30_degrees_is_slid_along_and_the_ends_agree_within_0_2_mm() -> void:
	var velocity: Vector3 = WALL_30.normalized() * WALK_SPEED
	var ends: PackedVector3Array = PackedVector3Array()
	for dt: float in WalkerScenes.STEP_LENGTHS:
		var run: WalkerScenes.Run = WalkerScenes.run(WalkerScenes.Scene.WALL, 0.0, Vector3.ZERO,
				velocity, RUN_TIME, dt)
		assert_eq(run.undone, 0, "dt %.4f: slid, never undone" % dt)
		assert_almost_eq(run.end.x, WalkerScenes.WALL_X - RADIUS, AT_WALL, "dt %.4f: at the wall" % dt)
		assert_almost_eq(run.end.z, velocity.z * RUN_TIME, SLIDE_TOLERANCE,
				"dt %.4f: moved on along it the whole time" % dt)
		ends.append(run.end)
	var spread: float = WalkerScenes.spread(ends)
	print("P1 wall 30: end spread %.6f m" % spread)
	assert_le(spread, WALL_AGREE, "the ends agree within 0.0002 m")


func test_an_inner_corner_stops_the_body_in_it_and_the_ends_agree_within_0_2_mm() -> void:
	var ends: PackedVector3Array = PackedVector3Array()
	for dt: float in WalkerScenes.STEP_LENGTHS:
		var run: WalkerScenes.Run = WalkerScenes.run(WalkerScenes.Scene.CORNER, 0.0, Vector3.ZERO,
				CORNER_WAY.normalized() * WALK_SPEED, 3.0, dt)
		assert_almost_eq(run.end.x, WalkerScenes.WALL_X - RADIUS, AT_WALL, "dt %.4f: at the x wall" % dt)
		assert_almost_eq(run.end.z, WalkerScenes.CORNER_Z - RADIUS, AT_WALL, "dt %.4f: at the z wall" % dt)
		ends.append(run.end)
	var spread: float = WalkerScenes.spread(ends)
	print("P1 corner: end spread %.6f m" % spread)
	assert_le(spread, WALL_AGREE, "the ends agree within 0.0002 m")


func test_a_0_05_m_wall_met_at_17_m_s_is_never_tunnelled() -> void:
	for dt: float in WalkerScenes.STEP_LENGTHS:
		var run: WalkerScenes.Run = WalkerScenes.run(WalkerScenes.Scene.THIN_WALL, 0.0, Vector3.ZERO,
				Vector3(TUNNEL_SPEED, 0.0, 0.0), 1.0, dt)
		assert_le(run.end.x, WalkerScenes.WALL_X - RADIUS + AT_WALL,
				"dt %.4f: ends on the near side, x %f" % [dt, run.end.x])
		assert_almost_eq(run.end.x, WalkerScenes.WALL_X - RADIUS, AT_WALL, "dt %.4f: at the wall" % dt)


# --- AC 4: amendment 3's rest info -------------------------------------------------------------

func test_a_wall_stop_with_the_floor_within_rest_margin_still_slides_along_the_wall() -> void:
	var velocity: Vector3 = WALL_30.normalized() * WALK_SPEED
	var start: Vector3 = Vector3(4.0, 0.0, 0.0)
	var check: WalkerScenes.Runner = WalkerScenes.Runner.new(WalkerScenes.Scene.WALL_UNDER_ROOF,
			ROOF_LIFT, start)
	var skin: float = WalkerBodies.collision().skin
	var up: SweepHit = SweepHit.new()
	check.query.sweep(start + Vector3.UP * skin, Vector3.UP * WalkerBodies.STEP_HEIGHT, RADIUS,
			WalkerBodies.HEIGHT, WorldQuery.MASK_BODY, &"", up)
	var into: SweepHit = SweepHit.new()
	var lifted: Vector3 = Vector3(WalkerScenes.WALL_X - RADIUS - 0.05, skin + ROOF_LIFT, 0.0)
	check.query.sweep(lifted, Vector3(0.1, 0.0, 0.0), RADIUS, WalkerBodies.HEIGHT,
			WorldQuery.MASK_BODY, &"", into)
	check.close()
	assert_almost_eq(up.fraction * WalkerBodies.STEP_HEIGHT, ROOF_LIFT, 0.001,
			"set-up: the roof cuts the lift to 0.01 m")
	print("P1 rest info, floor in the margin: a lifted sweep into the wall stops with normal %s" % into.normal)

	for dt: float in WalkerScenes.STEP_LENGTHS:
		var run: WalkerScenes.Run = WalkerScenes.run(WalkerScenes.Scene.WALL_UNDER_ROOF, ROOF_LIFT,
				start, velocity, REST_RUN_TIME, dt)
		assert_eq(run.undone, 0, "dt %.4f: no piece undone at the wall" % dt)
		assert_almost_eq(run.end.x, WalkerScenes.WALL_X - RADIUS, AT_WALL, "dt %.4f: at the wall" % dt)
		assert_almost_eq(run.end.z, velocity.z * REST_RUN_TIME, SLIDE_TOLERANCE,
				"dt %.4f: moved on along the wall, z %f" % [dt, run.end.z])


func test_a_wall_stop_with_a_part_still_overlapped_slides_the_clear_walls_distance() -> void:
	var velocity: Vector3 = WALL_30.normalized() * WALK_SPEED
	var start: Vector3 = Vector3(WalkerScenes.WALL_X - RADIUS - 0.001, 0.0, 0.0)
	var check: WalkerScenes.Runner = WalkerScenes.Runner.new(WalkerScenes.Scene.WALL_BESIDE_PART,
			CRATE_FACE, start)
	var parts: Array[StringName] = []
	var overlapped: bool = check.query.overlap(start + Vector3.UP * 0.4, RADIUS, WalkerBodies.HEIGHT,
			WorldQuery.MASK_BODY, parts)
	var into: SweepHit = SweepHit.new()
	check.query.sweep(start + Vector3.UP * 0.4, Vector3(0.01, 0.0, 0.0), RADIUS,
			WalkerBodies.HEIGHT, WorldQuery.MASK_BODY, &"", into)
	check.close()
	assert_true(overlapped, "set-up: the lifted body overlaps something")
	assert_eq(parts.size(), 1, "set-up: one part")
	if parts.size() == 1:
		assert_eq(parts[0], WalkerScenes.CRATE, "set-up: the crate")
	print("P1 rest info, part overlapped: a lifted sweep into the wall names part '%s', normal %s" % [
			into.part_id, into.normal])

	# While the crate is still overlapped the rest info names it (normal +z, not against the motion),
	# not the wall. Story 026b: the walker does not turn along a contact that does not oppose the
	# motion, so the body slides the clear wall's distance (within 0.01 m).
	for dt: float in WalkerScenes.STEP_LENGTHS:
		var runner: WalkerScenes.Runner = WalkerScenes.Runner.new(WalkerScenes.Scene.WALL_BESIDE_PART,
				CRATE_FACE, start)
		var stalled: int = 0
		for index: int in roundi(REST_RUN_TIME / dt):
			var before: float = runner.state.feet.z
			runner.step(velocity, dt)
			if runner.state.feet.z <= before:
				stalled += 1
		runner.close()
		var run: WalkerScenes.Run = runner.run
		assert_eq(run.undone, 0, "dt %.4f: no piece undone at the wall" % dt)
		assert_eq(stalled, 0, "dt %.4f: every step moves on along the wall" % dt)
		assert_almost_eq(run.end.x, WalkerScenes.WALL_X - RADIUS, AT_WALL, "dt %.4f: at the wall" % dt)
		print("P1 rest info, part overlapped, dt %.4f: %d retries, %.6f m short of a clear wall's slide" % [
				dt, run.retries, velocity.z * REST_RUN_TIME - run.end.z])
		assert_almost_eq(run.end.z, velocity.z * REST_RUN_TIME, SLIDE_TOLERANCE,
				"dt %.4f: slid the clear wall's distance along it, z %f" % [dt, run.end.z])


func test_under_a_roof_the_engines_query_count_equals_the_walkers_every_step() -> void:
	# Story 026b: the up cast is one engine motion cast with no rest info (`up_cast_fraction`), so
	# under a roof the engine counts what Decision 3 counts, step by step.
	var velocity: Vector3 = WALL_30.normalized() * WALK_SPEED
	for dt: float in WalkerScenes.STEP_LENGTHS:
		var run: WalkerScenes.Run = WalkerScenes.run(WalkerScenes.Scene.WALL_UNDER_ROOF, ROOF_LIFT,
				Vector3(4.0, 0.0, 0.0), velocity, REST_RUN_TIME, dt)
		print("P1 roof lift 0.01 dt %.4f queries: %s" % [dt, run.queries_line()])
		assert_eq(run.engine_differs_steps, 0, "dt %.4f: the counts differ in %d of %d steps, first step %d" % [
				dt, run.engine_differs_steps, run.steps, run.engine_differs_first])
		assert_true(run.walker_queries_sum > run.steps, "set-up: dt %.4f: queries were counted" % dt)


# --- AC 5: twice, identical ----------------------------------------------------------------------

func test_every_p1_scene_run_twice_gives_identical_logs() -> void:
	var scenes: Array[WalkerScenes.Scene] = [WalkerScenes.Scene.STAIRS, WalkerScenes.Scene.STAIRS,
			WalkerScenes.Scene.RAMP, WalkerScenes.Scene.RAMP, WalkerScenes.Scene.SLIDE_50,
			WalkerScenes.Scene.WALL, WalkerScenes.Scene.CORNER, WalkerScenes.Scene.THIN_WALL,
			WalkerScenes.Scene.WALL_UNDER_ROOF, WalkerScenes.Scene.WALL_BESIDE_PART]
	var figures: PackedFloat64Array = [0.0, 0.0, 40.0, 45.0, 0.0, 0.0, 0.0, 0.0, ROOF_LIFT, CRATE_FACE]
	var starts: PackedVector3Array = [Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, Vector3.ZERO,
			Vector3(-1.0, WalkerScenes.SLIDE_TOP, 0.0), Vector3.ZERO, Vector3.ZERO, Vector3.ZERO,
			Vector3(4.0, 0.0, 0.0), Vector3(WalkerScenes.WALL_X - RADIUS - 0.001, 0.0, 0.0)]
	var wall_way: Vector3 = WALL_30.normalized() * WALK_SPEED
	var velocities: PackedVector3Array = [Vector3(7, 0, 0), Vector3(9, 0, 0), Vector3(5, 0, 0),
			Vector3(5, 0, 0), Vector3(2, 0, 0), wall_way, CORNER_WAY.normalized() * WALK_SPEED,
			Vector3(TUNNEL_SPEED, 0, 0), wall_way, wall_way]
	var times: PackedFloat64Array = [2.0, 2.0, 2.0, 2.0, 2.0, 2.0, 3.0, 1.0, 1.0, 1.0]
	var names: PackedStringArray = ["stairs 7", "stairs 9", "ramp 40", "ramp 45", "slide 50",
			"wall 30", "corner", "thin wall", "roof lift 0.01", "part overlapped"]

	for index: int in scenes.size():
		for dt: float in WalkerScenes.STEP_LENGTHS:
			var first: WalkerScenes.Run = WalkerScenes.run(scenes[index], figures[index], starts[index],
					velocities[index], times[index], dt)
			var second: WalkerScenes.Run = WalkerScenes.run(scenes[index], figures[index], starts[index],
					velocities[index], times[index], dt)
			assert_true(first.text() == second.text(),
					"%s, dt %.4f: the two logs are identical byte for byte" % [names[index], dt])
			assert_eq(first.steps, roundi(times[index] / dt), "%s: every step logged" % names[index])
			print("P1 %s dt %.4f queries: %s" % [names[index], dt, first.queries_line()])
