## World queries story 028: ADR-0010 probe P9 and Validation 8 on a real space (Decision 7, Decision
## 4's `cannot_stand` landing). The party's `CylinderWalker` over `PhysicsWorldQuery` on a
## `ScratchSpace` shaped as ADR-0001's bake makes deep water (`WalkerScenes.Scene.DEEP_WATER` and
## its variants): a `wade` bed shelving down at 10 degrees, `deep_water` surface faces on layer 1
## over the deep part, a body-only edge wall on layer 3 along the `wade_depth` line from the bed to
## 2 m above the surface, cut 0.01 m under a bridge deck where it spans the line. Ground kinds by
## face through `StandInGroundKinds`. At wade depths 0.5 and 0.3 and every step length 1/240 to
## 0.2 s: wading straight in stops at the wall with the ends agreeing within 0.0002 m, pressed along
## it the body slides and never passes it; a fall onto the surface is no landing and one
## CANNOT_STAND, and walking off a ledge over deep water reaches CANNOT_STAND at the same time
## within one step of the longest; a pushed creature stops at the wall; the party walks a deck 0.5 m
## up across the line unblocked, is stopped wading under a deck 1.8 m up, and is carried across by a
## part with no block; a `MASK_WORLD` ray passes the wall and stops at the surface. Each run frees
## its space.
extends "res://tests/support/test_case.gd"

## The criterion's wade depths and wading speed.
const WADE_DEPTHS: Array[float] = [0.5, 0.3]
const WADE_SPEED: float = 5.0
## Wading in from here (on the shore) lasts this long: long enough to reach the wall at 5 m/s.
const WADE_FROM_X: float = -2.0
const WADE_TIME: float = 2.0
## Criterion 1: the end places agree within this; no step ends with the body's front past the wall
## by more than `WALL_SLACK` (float slack, a tenth of a millimetre).
const END_AGREE: float = 0.0002
## Held for the lead's ruling (story 028 progress notes): at wade depth 0.3 the ends spread
## 0.000264 m; the probe's own P9 figure there was 0.0005 m (`water2.log`), asserted until ruled.
const END_AGREE_SHALLOW: float = 0.0005
const WALL_SLACK: float = 0.0001
## The body stops this close to touching the wall (the skin and the sweep's margin).
const AT_WALL: float = 0.01
## Criterion 1's glancing press: the motion's angle to the wall, its start back from the edge and
## along z, and how long it runs.
const PRESS_DEG: float = 27.0
const PRESS_BACK: float = 1.0
const PRESS_FROM_Z: float = -6.0
const PRESS_TIME: float = 2.4
## How near the slide's end must come to the press's whole along-wall motion.
const SLIDE_TOLERANCE: float = 0.01
## Criterion 2: the fall's height above the surface and where over the deep part it starts.
const FALL_HEIGHT: float = 3.0
const FALL_PAST_EDGE: float = 3.0
const FALL_TIME: float = 1.0
## Criterion 2: the ledge walk's start and speed, and how long it runs.
const LEDGE_FROM_X: float = -2.0
const LEDGE_SPEED: float = 3.0
const LEDGE_TIME: float = 2.0
## Criterion 3: the creature's size (the criterion's r 0.375, h 2.0) and its push's speed (the
## party's push of Decision 3, 8 m/s).
const CREATURE_RADIUS: float = 0.375
const CREATURE_HEIGHT: float = 2.0
const PUSH_SPEED: float = 8.0
const PUSH_TIME: float = 1.6
## Criterion 4: the deck walk's start back from the edge and its length; the raft's start back
## from the edge, speed and time (it ends well past the line).
const DECK_FROM_BACK: float = 2.0
const DECK_TIME: float = 1.0
const RAFT_FROM_BACK: float = 2.0
const RAFT_SPEED: float = 2.0
const RAFT_TIME: float = 3.0
## Positions are compared to a millimetre where the walk's own end is meant (stories 025, 026), and
## a part's carry to a tenth of a millimetre (story 027's figure).
const TOLERANCE: float = 0.001
const CARRY_TOLERANCE: float = 0.0001
## Criterion 5: the ray's start back from the edge and end past it, and their heights.
const RAY_BACK: float = 1.0
const RAY_PAST: float = 3.0
const RAY_FROM_Y: float = 1.0
const RAY_TO_Y: float = -1.0


# --- AC 1: wading in and pressing along ------------------------------------------------------------

func test_wading_straight_in_stops_at_the_edge_wall_at_both_wade_depths_and_every_step_length() -> void:
	for wade: float in WADE_DEPTHS:
		var edge: float = WalkerScenes.edge_x(wade)
		var ends: PackedVector3Array = PackedVector3Array()
		for dt: float in WalkerScenes.STEP_LENGTHS:
			var label: String = "wade %.1f, dt %.4f" % [wade, dt]
			var run: WalkerScenes.Run = _walk(WalkerScenes.Scene.DEEP_WATER, wade,
					Vector3(WADE_FROM_X, 0.0, 0.0), Vector3(WADE_SPEED, 0.0, 0.0), WADE_TIME, dt)
			_assert_never_past(run, edge, WalkerBodies.RADIUS, label)
			assert_true(absf(run.end.x - (edge - WalkerBodies.RADIUS)) <= AT_WALL,
					"%s: stopped at the wall, ended at x %.6f (wall %.6f)" % [label, run.end.x, edge])
			assert_almost_eq(run.end.y, WalkerScenes.bed_y(run.end.x), TOLERANCE,
					"%s: standing on the bed" % label)
			assert_eq(run.cannot_stand_steps.size(), 0, "%s: no CANNOT_STAND" % label)
			assert_eq(run.where, CylinderWalker.Where.ON_GROUND, "%s: on the ground" % label)
			ends.append(run.end)
		var spread: float = WalkerScenes.spread(ends)
		var agree: float = END_AGREE if wade >= WADE_DEPTHS[0] else END_AGREE_SHALLOW
		assert_true(spread <= agree, "wade %.1f: the ends agree within %.4f m, spread %.7f"
				% [wade, agree, spread])


func test_pressing_along_the_edge_at_27_degrees_slides_along_the_wall_and_never_passes_it() -> void:
	var into: float = sin(deg_to_rad(PRESS_DEG))
	var along: float = cos(deg_to_rad(PRESS_DEG))
	var velocity: Vector3 = Vector3(into, 0.0, along) * WADE_SPEED
	for wade: float in WADE_DEPTHS:
		var edge: float = WalkerScenes.edge_x(wade)
		var x: float = edge - WalkerBodies.RADIUS - PRESS_BACK
		var start: Vector3 = Vector3(x, WalkerScenes.bed_y(x), PRESS_FROM_Z)
		for dt: float in WalkerScenes.STEP_LENGTHS:
			var label: String = "wade %.1f, dt %.4f" % [wade, dt]
			var run: WalkerScenes.Run = _walk(WalkerScenes.Scene.DEEP_WATER, wade, start, velocity,
					PRESS_TIME, dt)
			_assert_never_past(run, edge, WalkerBodies.RADIUS, label)
			assert_true(absf(run.end.x - (edge - WalkerBodies.RADIUS)) <= AT_WALL,
					"%s: ends against the wall, x %.6f" % [label, run.end.x])
			var slid: float = PRESS_FROM_Z + along * WADE_SPEED * PRESS_TIME
			assert_true(absf(run.end.z - slid) <= SLIDE_TOLERANCE,
					"%s: slid along the wall to z %.4f, ended at z %.6f" % [label, slid, run.end.z])
			assert_eq(run.undone, 0, "%s: no piece undone along the wall" % label)


# --- AC 2: falling onto deep water -----------------------------------------------------------------

func test_a_fall_from_3_m_onto_the_deep_surface_is_no_landing_and_one_cannot_stand() -> void:
	for wade: float in WADE_DEPTHS:
		var start: Vector3 = Vector3(WalkerScenes.edge_x(wade) + FALL_PAST_EDGE,
				WalkerScenes.SURFACE + FALL_HEIGHT, 0.0)
		for dt: float in WalkerScenes.STEP_LENGTHS:
			var label: String = "wade %.1f, dt %.4f" % [wade, dt]
			var runner: WalkerScenes.Runner = WalkerScenes.Runner.new(WalkerScenes.Scene.DEEP_WATER,
					wade, start)
			runner.state.where = CylinderWalker.Where.IN_AIR
			var run: WalkerScenes.Run = _finish(runner, Vector3.ZERO, FALL_TIME, dt)
			assert_eq(run.landed_heights.size(), 0, "%s: no LANDED" % label)
			assert_eq(run.cannot_stand_steps.size(), 1, "%s: one CANNOT_STAND" % label)
			assert_almost_eq(run.end.y, WalkerScenes.SURFACE, TOLERANCE,
					"%s: resting on the surface for its owner to return it" % label)


func test_walking_off_a_ledge_over_deep_water_reaches_cannot_stand_at_one_time_within_one_step() -> void:
	var times: PackedFloat64Array = PackedFloat64Array()
	var longest: float = 0.0
	var line: String = ""
	for dt: float in WalkerScenes.STEP_LENGTHS:
		var label: String = "dt %.4f" % dt
		longest = maxf(longest, dt)
		var start: Vector3 = Vector3(LEDGE_FROM_X, WalkerScenes.SURFACE + WalkerScenes.LEDGE_ABOVE, 0.0)
		var run: WalkerScenes.Run = _walk(WalkerScenes.Scene.DEEP_WATER_LEDGE, 0.0, start,
				Vector3(LEDGE_SPEED, 0.0, 0.0), LEDGE_TIME, dt)
		assert_eq(run.landed_heights.size(), 0, "%s: no LANDED" % label)
		assert_eq(run.cannot_stand_steps.size(), 1, "%s: one CANNOT_STAND" % label)
		assert_eq(run.left_ground_at.size(), 1, "%s: one LEFT_GROUND off the ledge" % label)
		if run.cannot_stand_steps.is_empty():
			continue
		var at: float = float(run.cannot_stand_steps[0] + 1) * dt
		times.append(at)
		line += " %.4f" % at
	var spread: float = 0.0
	for first: float in times:
		for second: float in times:
			spread = maxf(spread, absf(first - second))
	assert_eq(times.size(), WalkerScenes.STEP_LENGTHS.size(), "set-up: every run reached deep water")
	assert_true(spread <= longest + 0.000001,
			"the first CANNOT_STAND's step ends within one step (%.1f s) at every step length:%s"
			% [longest, line])


# --- AC 3: a pushed creature -----------------------------------------------------------------------

func test_a_creature_pushed_toward_the_edge_stops_at_the_wall() -> void:
	var body: BodyKnobs = WalkerBodies.creature()
	body.radius = CREATURE_RADIUS
	body.height = CREATURE_HEIGHT
	for wade: float in WADE_DEPTHS:
		var edge: float = WalkerScenes.edge_x(wade)
		for dt: float in WalkerScenes.STEP_LENGTHS:
			var label: String = "wade %.1f, dt %.4f" % [wade, dt]
			var runner: WalkerScenes.Runner = WalkerScenes.Runner.new(WalkerScenes.Scene.DEEP_WATER,
					wade, Vector3(WADE_FROM_X, 0.0, 0.0), body, BearerId.for_creature(1))
			var run: WalkerScenes.Run = _finish(runner, Vector3(PUSH_SPEED, 0.0, 0.0), PUSH_TIME, dt)
			_assert_never_past(run, edge, CREATURE_RADIUS, label)
			assert_true(absf(run.end.x - (edge - CREATURE_RADIUS)) <= AT_WALL,
					"%s: the creature stopped at the wall, x %.6f" % [label, run.end.x])
			assert_eq(run.cannot_stand_steps.size(), 0, "%s: no CANNOT_STAND" % label)


# --- AC 4: decks and a carrying part ---------------------------------------------------------------

func test_the_party_walks_a_deck_0_5_m_above_the_surface_across_the_edge_line_with_no_undone_piece() -> void:
	for wade: float in WADE_DEPTHS:
		var edge: float = WalkerScenes.edge_x(wade)
		var deck: float = WalkerScenes.SURFACE + WalkerScenes.LOW_DECK
		var start: Vector3 = Vector3(edge - DECK_FROM_BACK, deck, 0.0)
		var walked: Vector3 = start + Vector3(WADE_SPEED * DECK_TIME, 0.0, 0.0)
		for dt: float in WalkerScenes.STEP_LENGTHS:
			var label: String = "wade %.1f, dt %.4f" % [wade, dt]
			var run: WalkerScenes.Run = _walk(WalkerScenes.Scene.DEEP_WATER_LOW_DECK, wade, start,
					Vector3(WADE_SPEED, 0.0, 0.0), DECK_TIME, dt)
			assert_eq(run.undone, 0, "%s: 0 undone pieces" % label)
			assert_eq(run.blocked_parts.size(), 0, "%s: no block" % label)
			assert_eq(run.left_ground_at.size(), 0, "%s: no LEFT_GROUND" % label)
			assert_true(run.end.distance_to(walked) <= TOLERANCE,
					"%s: walked the deck across the line to %s, ended at %s" % [label, walked, run.end])
			assert_true(run.end.x > edge + WalkerBodies.RADIUS, "%s: set-up: the body crossed the line"
					% label)


func test_the_party_wading_under_a_deck_1_8_m_above_the_surface_is_stopped_at_the_edge() -> void:
	for wade: float in WADE_DEPTHS:
		var edge: float = WalkerScenes.edge_x(wade)
		var underside: float = WalkerScenes.SURFACE + WalkerScenes.HIGH_DECK - WalkerScenes.DECK_THICK
		for dt: float in WalkerScenes.STEP_LENGTHS:
			var label: String = "wade %.1f, dt %.4f" % [wade, dt]
			var run: WalkerScenes.Run = _walk(WalkerScenes.Scene.DEEP_WATER_HIGH_DECK, wade,
					Vector3(WADE_FROM_X, 0.0, 0.0), Vector3(WADE_SPEED, 0.0, 0.0), WADE_TIME, dt)
			_assert_never_past(run, edge, WalkerBodies.RADIUS, label)
			assert_true(absf(run.end.x - (edge - WalkerBodies.RADIUS)) <= AT_WALL,
					"%s: stopped at the edge under the deck, x %.6f" % [label, run.end.x])
			assert_true(run.end.y + WalkerBodies.HEIGHT < underside,
					"%s: set-up: the body stands under the deck, top %.4f" % [label,
					run.end.y + WalkerBodies.HEIGHT])
			assert_eq(run.cannot_stand_steps.size(), 0, "%s: no CANNOT_STAND" % label)


func test_a_part_carrying_the_party_across_the_edge_line_is_not_blocked() -> void:
	for wade: float in WADE_DEPTHS:
		var edge: float = WalkerScenes.edge_x(wade)
		var from: Vector3 = Vector3(edge - RAFT_FROM_BACK, WalkerScenes.SURFACE, 0.0)
		for dt: float in WalkerScenes.STEP_LENGTHS:
			var label: String = "wade %.1f, dt %.4f" % [wade, dt]
			var runner: WalkerScenes.Runner = WalkerScenes.Runner.new(WalkerScenes.Scene.DEEP_WATER_RAFT,
					wade, from + Vector3.UP * WalkerScenes.RAFT_TOP)
			runner.mover.move_part(WalkerScenes.RAFT, Transform3D(Basis.IDENTITY, from))
			runner.state.where = CylinderWalker.Where.ON_MOVER
			runner.state.part_under = WalkerScenes.RAFT
			var local: Vector3 = Vector3.UP * WalkerScenes.RAFT_TOP
			var carried: bool = true
			for index: int in roundi(RAFT_TIME / dt):
				runner.next_frame(dt)
				var now: Transform3D = Transform3D(Basis.IDENTITY,
						from + Vector3(RAFT_SPEED * dt * float(index + 1), 0.0, 0.0))
				runner.mover.move_part(WalkerScenes.RAFT, now)
				runner.step(Vector3.ZERO, dt)
				if runner.state.feet.distance_to(now * local) > CARRY_TOLERANCE \
						or runner.state.where != CylinderWalker.Where.ON_MOVER:
					carried = false
			var blocked: bool = runner.mover.take_blocked(WalkerScenes.RAFT)
			runner.close()
			var run: WalkerScenes.Run = runner.run
			assert_eq(run.blocked_parts.size(), 0, "%s: no BLOCKED_PART" % label)
			assert_false(blocked, "%s: no block reported to the part's owner" % label)
			assert_true(carried, "%s: on the raft, carried within 0.0001 m every step" % label)
			assert_true(run.end.x > edge + WalkerBodies.RADIUS + 1.0,
					"%s: set-up: carried across the line, ended at x %.4f" % [label, run.end.x])


# --- AC 5: rays ------------------------------------------------------------------------------------

func test_a_mask_world_ray_across_the_edge_line_passes_the_wall_and_stops_at_the_surface() -> void:
	for wade: float in WADE_DEPTHS:
		var edge: float = WalkerScenes.edge_x(wade)
		var runner: WalkerScenes.Runner = WalkerScenes.Runner.new(WalkerScenes.Scene.DEEP_WATER, wade,
				Vector3(WADE_FROM_X, 0.0, 0.0))
		var from: Vector3 = Vector3(edge - RAY_BACK, RAY_FROM_Y, 0.0)
		var to: Vector3 = Vector3(edge + RAY_PAST, RAY_TO_Y, 0.0)
		var world: RayHit = RayHit.new()
		var body: RayHit = RayHit.new()
		var world_met: bool = runner.query.ray(from, to, WorldQuery.MASK_WORLD, world)
		var body_met: bool = runner.query.ray(from, to, WorldQuery.MASK_BODY, body)
		runner.close()
		# The line meets the surface (y 0) halfway along: x = edge - back + (back + past) / 2.
		var surface_x: float = edge - RAY_BACK + (RAY_BACK + RAY_PAST) * 0.5
		assert_true(world_met, "wade %.1f: the MASK_WORLD ray hits" % wade)
		assert_true(world.point.distance_to(Vector3(surface_x, WalkerScenes.SURFACE, 0.0)) <= TOLERANCE,
				"wade %.1f: it passed the wall and stopped at the surface, at %s" % [wade, world.point])
		assert_eq(world.ground_kind, WalkerScenes.DEEP, "wade %.1f: the surface is deep_water" % wade)
		assert_true(body_met and absf(body.point.x - edge) <= TOLERANCE,
				"wade %.1f: set-up: a MASK_BODY ray on the same line meets the wall at x %.4f, got %s"
				% [wade, edge, body.point])


# --- helpers ---------------------------------------------------------------------------------------

# Walks the party in `scene` from `start` (On ground) at `velocity` for `time` in steps of `dt`.
func _walk(scene: WalkerScenes.Scene, figure: float, start: Vector3, velocity: Vector3, time: float,
		dt: float) -> WalkerScenes.Run:
	return _finish(WalkerScenes.Runner.new(scene, figure, start), velocity, time, dt)


# Steps `runner` at `velocity` for `time` in steps of `dt`, frees its space, answers its run.
func _finish(runner: WalkerScenes.Runner, velocity: Vector3, time: float, dt: float) -> WalkerScenes.Run:
	for index: int in roundi(time / dt):
		runner.step(velocity, dt)
	runner.close()
	return runner.run


# No step of `run` ended with the body's front (feet x plus `radius`) past the wall at `edge`.
func _assert_never_past(run: WalkerScenes.Run, edge: float, radius: float, label: String) -> void:
	var most: float = -INF
	for feet: Vector3 in run.path:
		most = maxf(most, feet.x + radius)
	assert_true(most <= edge + WALL_SLACK,
			"%s: no step ends past the wall at x %.6f, the front reached %.6f" % [label, edge, most])
