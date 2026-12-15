## Place pipeline story 050: lifts, doors and rotating bridges are parts with poses, built by the
## kit (`PlaceKitLift`, `PlaceKitDoor`, `PlaceKitRotatingBridge`) and proved in-process on
## collision built from a builder (lead ruling 4): the cells' chunks and each part's baked shape
## entered into a real space, the parts moved through their poses by the real `PartMover`, the
## party's real `CylinderWalker` riding them over `PhysicsWorldQuery`. A lift's ridden top holds a
## 1.6 m disc and it travels when its climb crosses rooms; each part's swept check meets no cell
## collision, and a beam across a shaft fails it naming the part; a rotating bridge's deck ends
## meet their landings within 0.05 m in height and 0.1 m in plan at each pose; a door open leaves
## at least 1.0 by 2.0 m clear and shut blocks it; a ray finds a moved part where it was moved in
## the same call, and a rider's feet follow. Every figure read here is the shipped data's.
extends "res://tests/support/test_case.gd"

## The bake's cell and collision chunks, as the bake's knobs give them.
const CELL_SIZE: float = 64.0
const CHUNK_MAX: int = 2500
const TRIANGLES_MAX: int = 1000000
const SHADER: StringName = &"spatial_env_baked"
const PLACE: String = "mech"
const PLACE_SEED: int = 7
## The story's figures.
const DISC: float = 1.6
const END_HEIGHT: float = 0.05
const END_PLAN: float = 0.1
const CLEAR: Vector2 = Vector2(1.0, 2.0)
## The pieces: where each stands and its size, far from the walker scene's own wall round the
## origin.
const LIFT_ID: StringName = &"mech/lift/a"
const LIFT_AT: Vector3 = Vector3(100.0, 0.0, 0.0)
const LIFT_PARAMS: Dictionary = {"width": 2.0, "depth": 2.0, "rise": 4.0}
const SHORT_LIFT_ID: StringName = &"mech/lift/short"
const SHORT_LIFT_AT: Vector3 = Vector3(100.0, 0.0, 20.0)
const SHORT_LIFT_PARAMS: Dictionary = {"width": 2.0, "depth": 2.0, "rise": 1.5}
const DOOR_ID: StringName = &"mech/door/a"
const DOOR_AT: Vector3 = Vector3(120.0, 0.0, 0.0)
const DOOR_PARAMS: Dictionary = {"width": 1.2, "height": 2.2}
const BRIDGE_ID: StringName = &"mech/bridge/a"
const BRIDGE_AT: Vector3 = Vector3(140.0, 6.0, 0.0)
const BRIDGE_PARAMS: Dictionary = {"length": 8.0, "width": 2.2, "height": 6.0}
## The loft over the lift: the room its top pose lies in.
const LOFT: AABB = AABB(Vector3(94.0, 2.0, -6.0), Vector3(12.0, 10.0, 12.0))
## Riding: frames of 1/60 s, the run's frames, and how close the feet stay to where the part
## carried them (ADR-0010 P2 holds a tenth of a millimetre; the criterion is that they follow).
const STEP: float = 1.0 / 60.0
const RIDE_FRAMES: int = 120
const RIDE_TOLERANCE: float = 0.001
## Where the party stands: on the cage floor's middle, and on the deck off its axis.
const LIFT_FEET: Vector3 = Vector3(100.0, 0.0, 0.0)
const DECK_FEET: Vector3 = Vector3(142.0, 6.0, 0.5)
## Where across the deck its ends are probed, shares of its width from its middle: off its
## middle line and its pieces' corners, where a ray could run along an edge.
const END_ACROSS: Array[float] = [-0.37, 0.03, 0.41]
## Ray probes: the spacing of grids, how far inside an edge they start, and the samples of each way.
const GRID: float = 0.05
const INSET: float = 0.01
const WAY_SAMPLES: int = 8

var _collision: PlaceCollisionBake = null
var _parts: PlacePartBake = null
var _world: World3D = null
var _runner: WalkerScenes.Runner = null
var _hit: RayHit = RayHit.new()


func after_each() -> void:
	if _collision != null:
		_collision.free_bodies()
		_collision = null
	if _runner != null:
		_runner.close()
		_runner = null
	_world = null
	_parts = null


func test_a_lifts_ridden_top_holds_a_1_6_m_disc_at_both_poses_and_it_travels_only_across_rooms() -> void:
	# Arrange
	var builder: PlaceBuilder = _builder()
	var lift: PlaceKitLift = PlaceKitLift.new(_knobs(), _budgets())
	lift.build(builder, Transform3D(Basis.IDENTITY, LIFT_AT), LIFT_PARAMS, PlaceKitPiece.Detail.NEAR, LIFT_ID)
	var disc: float = lift.last_disc()
	lift.build(builder, Transform3D(Basis.IDENTITY, SHORT_LIFT_AT), SHORT_LIFT_PARAMS, PlaceKitPiece.Detail.NEAR,
			SHORT_LIFT_ID)
	# Act
	_rig(builder, LIFT_FEET)
	var misses: int = 0
	var rays: int = 0
	var part: PlacePart = _part(LIFT_ID)
	for pose: StringName in part.pose_names():
		var at: Transform3D = part.rest_transform * part.poses[pose]
		_runner.mover.move_part(LIFT_ID, at)
		var top: Vector3 = at * part.rest_transform.affine_inverse() * LIFT_AT
		var x: float = -DISC * 0.5
		while x <= DISC * 0.5 + 1e-6:
			var z: float = -DISC * 0.5
			while z <= DISC * 0.5 + 1e-6:
				if Vector2(x, z).length() <= DISC * 0.5:
					rays += 1
					var p: Vector3 = top + Vector3(x, 0.0, z)
					var met: bool = _runner.query.ray(p + Vector3.UP * 0.5, p + Vector3.DOWN * 0.5, WorldQuery.MASK_WORLD, _hit)
					if not met or _hit.part_id != LIFT_ID or absf(_hit.point.y - top.y) > 1e-4:
						misses += 1
				z += GRID * 2.0
			x += GRID * 2.0
	print("mechanism_parts: lift disc %.3f m (cage floor's clear inside); %d rays over a %.1f m disc at both poses, %d off the top"
			% [disc, rays, DISC, misses])
	# Assert
	assert_ge(disc, DISC, "the cage floor's clear inside holds the disc")
	assert_eq(misses, 0, "every ray over the disc lands on the cage floor's top at each pose")
	assert_eq(part.pose_names(), [PlacePart.REST, PlaceKitLift.UP] as Array[StringName], "rest and up")
	assert_true(part.travels, "a climb from the yard into the loft travels")
	assert_false(_part(SHORT_LIFT_ID).travels, "a climb within the yard does not")
	assert_true(part.swept_box().has_point(LIFT_AT + Vector3(0.0, 4.0, 0.0)), "the swept box reaches the top pose")


func test_each_mechanisms_sweep_between_its_poses_meets_no_cell_collision() -> void:
	# Arrange
	var builder: PlaceBuilder = _all_three()
	var knobs: PlaceKitMechanismKnobs = _knobs()
	_rig(builder, LIFT_FEET)
	var sweep: PlacePartSweep = PlacePartSweep.new(knobs.sweep_step, knobs.sweep_clearance)
	# Act
	var lines: PackedStringArray = sweep.check(_parts.parts, _parts.shapes, _world.space, PlaceCollisionBake.LAYER_CHUNK)
	print("mechanism_parts: sweep %d steps, none over %.4f m; deepest contact %.4f m (clearance %.3f m)"
			% [sweep.steps, sweep.longest_step, sweep.deepest, knobs.sweep_clearance])
	# Assert
	assert_eq(lines, PackedStringArray(), "no part's sweep meets the cells")
	assert_true(sweep.steps > 3 * 10, "each way is swept in many steps: %d" % sweep.steps)
	assert_le(sweep.longest_step, knobs.sweep_step, "no point moves more than the sweep step between steps")


func test_a_beam_across_a_lift_shaft_fails_the_sweep_naming_the_part_and_its_poses() -> void:
	# Arrange
	var builder: PlaceBuilder = _builder()
	PlaceKitLift.new(_knobs(), _budgets()).build(builder, Transform3D(Basis.IDENTITY, LIFT_AT), LIFT_PARAMS,
			PlaceKitPiece.Detail.NEAR, LIFT_ID)
	builder.box(SHADER, LIFT_AT + Vector3(-1.5, 3.0, -0.2), LIFT_AT + Vector3(1.5, 3.3, 0.2), true, 0.0)
	var knobs: PlaceKitMechanismKnobs = _knobs()
	_rig(builder, LIFT_FEET)
	var sweep: PlacePartSweep = PlacePartSweep.new(knobs.sweep_step, knobs.sweep_clearance)
	# Act
	var lines: PackedStringArray = sweep.check(_parts.parts, _parts.shapes, _world.space, PlaceCollisionBake.LAYER_CHUNK)
	# Assert
	assert_eq(lines.size(), 1, "one line: %s" % [lines])
	var line: String = lines[0] if lines.size() > 0 else ""
	for word: String in [String(LIFT_ID), "'rest'", "'up'", "meets cell collision"]:
		assert_true(line.contains(word), "the line names %s: %s" % [word, line])


func test_a_rotating_bridges_deck_ends_meet_their_landings_at_each_pose() -> void:
	# Arrange
	var builder: PlaceBuilder = _builder()
	var bridge: PlaceKitRotatingBridge = PlaceKitRotatingBridge.new(_knobs(), _budgets())
	bridge.build(builder, Transform3D(Basis.IDENTITY, BRIDGE_AT), BRIDGE_PARAMS, PlaceKitPiece.Detail.NEAR, BRIDGE_ID)
	_rig(builder, DECK_FEET)
	var part: PlacePart = _part(BRIDGE_ID)
	var ends: PackedVector3Array = bridge.last_ends()
	var radius: float = float(BRIDGE_PARAMS["length"]) * 0.5
	var width: float = float(BRIDGE_PARAMS["width"])
	var worst: Vector2 = Vector2.ZERO
	var unmet: PackedStringArray = PackedStringArray()
	# Act
	for p: int in part.pose_names().size():
		var pose: StringName = part.pose_names()[p]
		_runner.mover.move_part(BRIDGE_ID, part.rest_transform * part.poses[pose])
		for e: int in 2:
			var out: Vector3 = ends[(0 if pose == PlacePart.REST else 2) + e]
			var across: Vector3 = out.cross(Vector3.UP)
			for f: float in END_ACROSS:
				var side: Vector3 = across * f * width
				var gap: Vector2 = _end_gap(BRIDGE_AT + side, out, sqrt(radius * radius - side.length_squared()))
				if gap.x < 0.0:
					unmet.append("%s end %d at %.1f across: probe %d unmet" % [pose, e, f, roundi(-gap.x)])
				worst = Vector2(maxf(worst.x, gap.x), maxf(worst.y, gap.y))
	print("mechanism_parts: bridge end errors, worst over both poses: %.4f m in height, %.4f m in plan" % [worst.y, worst.x])
	# Assert
	assert_eq(unmet, PackedStringArray(), "every deck end has its landing beyond it")
	assert_le(worst.y, END_HEIGHT, "the deck's top meets each landing's within 0.05 m in height")
	assert_le(worst.x, END_PLAN, "and within 0.1 m in plan")


func test_a_door_open_leaves_1_by_2_m_clear_and_shut_blocks_it() -> void:
	# Arrange
	var builder: PlaceBuilder = _builder()
	_ground(builder, Rect2(DOOR_AT.x - 3.0, DOOR_AT.z - 3.0, 6.0, 6.0))
	var door: PlaceKitDoor = PlaceKitDoor.new(_knobs(), _budgets())
	door.build(builder, Transform3D(Basis.IDENTITY, DOOR_AT), DOOR_PARAMS, PlaceKitPiece.Detail.NEAR, DOOR_ID)
	_rig(builder, LIFT_FEET)
	var part: PlacePart = _part(DOOR_ID)
	var hw: float = float(DOOR_PARAMS["width"]) * 0.5
	var high: float = float(DOOR_PARAMS["height"])
	var knobs: PlaceKitMechanismKnobs = _knobs()
	# Act: open, measure the clear width from the far jamb's face to the open slab and the height
	# from the floor to the head; shoot rays through the clear rectangle.
	_runner.mover.move_part(DOOR_ID, part.rest_transform * part.poses[PlaceKitDoor.OPEN])
	var clear_width: float = INF
	for y: float in [0.1, 1.0, 2.0]:
		for z: float in [0.1, 0.5, 1.0]:
			var from: Vector3 = DOOR_AT + Vector3(hw - INSET, y, z)
			if _runner.query.ray(from, from + Vector3(-3.0, 0.0, 0.0), WorldQuery.MASK_WORLD, _hit):
				clear_width = minf(clear_width, DOOR_AT.x + hw - _hit.point.x)
	var clear_height: float = INF
	for x: float in [-0.3, 0.0, 0.3]:
		var foot: Vector3 = DOOR_AT + Vector3(x, 0.01, 0.0)
		if _runner.query.ray(foot, foot + Vector3.UP * 4.0, WorldQuery.MASK_WORLD, _hit):
			clear_height = minf(clear_height, _hit.point.y - DOOR_AT.y)
	var open_rays: Vector2i = _through(-hw + knobs.door_gap + knobs.door_thick + INSET, hw - INSET, INSET, CLEAR.y)
	_runner.mover.move_part(DOOR_ID, part.rest_transform)
	var shut: Vector2i = _through(-hw + knobs.door_gap + INSET, hw - knobs.door_gap - INSET,
			knobs.door_gap + INSET, high - knobs.door_gap - INSET)
	print("mechanism_parts: door clear opening %.3f m by %.3f m (kit says %s); shut, %d of %d rays met the slab"
			% [clear_width, clear_height, door.last_clear(), shut.x, shut.y])
	# Assert
	assert_ge(clear_width, CLEAR.x, "open, at least 1.0 m clear across")
	assert_almost_eq(clear_width, door.last_clear().x, 0.005, "the open slab stands where its pose puts it")
	assert_ge(clear_height, CLEAR.y, "and 2.0 m high")
	assert_eq(open_rays.x, 0, "no ray of %d through the clear 1.0 by 2.0 m meets anything" % open_rays.y)
	assert_true(shut.y > 100, "set-up: many rays through the shut opening: %d" % shut.y)
	assert_eq(shut.x, shut.y, "shut, every ray through the opening meets the slab")


func test_the_part_mover_moves_each_part_through_its_poses_and_a_ray_finds_it_there_in_the_same_call() -> void:
	# Arrange
	var builder: PlaceBuilder = _all_three()
	_rig(builder, LIFT_FEET)
	var found: int = 0
	var asked: int = 0
	var left_behind: int = 0
	# Act
	for id: StringName in [LIFT_ID, DOOR_ID, BRIDGE_ID]:
		var part: PlacePart = _part(id)
		var names: Array[StringName] = part.pose_names()
		var centre: Vector3 = part.local_box.get_center()
		var top: Vector3 = Vector3(centre.x, part.local_box.end.y, centre.z)
		var low: Vector3 = Vector3(centre.x, part.local_box.position.y, centre.z)
		for k: int in WAY_SAMPLES + 1:
			var at: Transform3D = part.rest_transform * PlacePart.pose_between(part.poses[names[0]], part.poses[names[1]],
					float(k) / WAY_SAMPLES)
			_runner.mover.move_part(id, at)
			asked += 1
			var up: Vector3 = at.basis.y
			if _runner.query.ray(at * top + up * 0.3, at * low - up * 0.05, WorldQuery.MASK_PARTS, _hit) \
					and _hit.part_id == id and part.local_box.grow(0.001).has_point(at.affine_inverse() * _hit.point):
				found += 1
		if id == LIFT_ID:
			var rest_top: Vector3 = part.rest_transform * top
			if _runner.query.ray(rest_top + Vector3.UP * 0.3, part.rest_transform * low, WorldQuery.MASK_PARTS, _hit):
				left_behind += 1
	# Assert
	assert_eq(found, asked, "every move is found by a ray at its new place in the same call")
	assert_eq(left_behind, 0, "and the lift raised is no longer where it stood")


func test_a_rider_on_the_lift_and_on_the_turning_bridge_keeps_its_feet_on_them() -> void:
	# Arrange
	var builder: PlaceBuilder = _all_three()
	_rig(builder, LIFT_FEET)
	# Act
	var lift_error: float = _ride(LIFT_ID, LIFT_FEET)
	var lift_ends: Vector3 = _runner.state.feet
	var bridge_error: float = _ride(BRIDGE_ID, DECK_FEET)
	var bridge_ends: Vector3 = _runner.state.feet
	print("mechanism_parts: rider follow error, lift %.6f m (ends %s), bridge %.6f m (ends %s)"
			% [lift_error, lift_ends, bridge_error, bridge_ends])
	# Assert
	assert_le(lift_error, RIDE_TOLERANCE, "the feet ride the lift to its top")
	assert_le(bridge_error, RIDE_TOLERANCE, "and turn with the bridge")
	assert_almost_eq(lift_ends.y, LIFT_FEET.y + float(LIFT_PARAMS["rise"]), RIDE_TOLERANCE, "up by the rise")
	assert_almost_eq(Vector2(bridge_ends.x - BRIDGE_AT.x, bridge_ends.z - BRIDGE_AT.z).length(),
			Vector2(DECK_FEET.x - BRIDGE_AT.x, DECK_FEET.z - BRIDGE_AT.z).length(), RIDE_TOLERANCE,
			"on the same circle about the pier")


# Rides the party on part `id` from `feet` along the way from its first pose to its second in
# `RIDE_FRAMES` frames, each frame the owner moving it and the walker stepping; returns the largest
# distance of the feet from where the part's motion carries the start, and fails if a step leaves it.
func _ride(id: StringName, feet: Vector3) -> float:
	var part: PlacePart = _part(id)
	var names: Array[StringName] = part.pose_names()
	var start: Transform3D = part.rest_transform * part.poses[names[0]]
	_runner.mover.move_part(id, start)
	_runner.state.feet = feet
	_runner.state.where = CylinderWalker.Where.ON_MOVER
	_runner.state.part_under = id
	var error: float = 0.0
	var off: int = 0
	for f: int in range(1, RIDE_FRAMES + 1):
		_runner.next_frame(STEP)
		var at: Transform3D = part.rest_transform * PlacePart.pose_between(part.poses[names[0]], part.poses[names[1]],
				float(f) / RIDE_FRAMES)
		_runner.mover.move_part(id, at)
		_runner.step(Vector3.ZERO, STEP)
		error = maxf(error, _runner.state.feet.distance_to(at * start.affine_inverse() * feet))
		if _runner.state.where != CylinderWalker.Where.ON_MOVER or _runner.state.part_under != id:
			off += 1
	assert_eq(off, 0, "the rider on '%s' stays on it every frame" % id)
	return error


# The end of the deck out along `out` from `through` (a point on the deck's top, the deck's end
# `reach` out from it): (plan gap from the deck's end to its landing's face, height gap between
# their tops); x below 0 when a probe meets nothing, minus the probe's number.
func _end_gap(through: Vector3, out: Vector3, reach: float) -> Vector2:
	var below: Vector3 = Vector3(0.0, -0.1, 0.0)
	var in_gap: Vector3 = through + out * (reach + 0.01) + below
	if not _runner.query.ray(in_gap, in_gap - out * 1.0, WorldQuery.MASK_PARTS, _hit):
		return Vector2(-1.0, 0.0)
	var deck_end: Vector3 = _hit.point
	if not _runner.query.ray(in_gap, in_gap + out * 1.0, 1, _hit):
		return Vector2(-2.0, 0.0)
	var landing_face: Vector3 = _hit.point
	var deck_top: Vector3 = deck_end - out * 0.2
	var landing_top: Vector3 = landing_face + out * 0.2
	if not _runner.query.ray(deck_top + Vector3.UP, deck_top + Vector3.DOWN, WorldQuery.MASK_PARTS, _hit):
		return Vector2(-3.0, 0.0)
	var deck_y: float = _hit.point.y
	if not _runner.query.ray(landing_top + Vector3.UP, landing_top + Vector3.DOWN, 1, _hit):
		return Vector2(-4.0, 0.0)
	return Vector2(Vector2(landing_face.x - deck_end.x, landing_face.z - deck_end.z).length(), absf(_hit.point.y - deck_y))


# Rays along +z through the door's plane, on a grid from x `x0` to `x1` and y `y0` to `y1` (the
# door's frame): (how many meet anything, how many were cast).
func _through(x0: float, x1: float, y0: float, y1: float) -> Vector2i:
	var hits: int = 0
	var cast: int = 0
	var x: float = x0
	while x <= x1 + 1e-6:
		var y: float = y0
		while y <= y1 + 1e-6:
			var from: Vector3 = DOOR_AT + Vector3(x, y, -1.0)
			cast += 1
			if _runner.query.ray(from, from + Vector3(0.0, 0.0, 3.0), WorldQuery.MASK_WORLD, _hit):
				hits += 1
			y += GRID * 2.0
		x += GRID
	return Vector2i(hits, cast)


# Bakes `builder` as the bake's steps 4 to 6 do (weld, cut, collision, part shapes and poses),
# enters the cells' chunks into a scratch world for the sweep, and makes a walker runner whose space
# holds the chunks and each part's body at rest, entered with the registry; the party stands at
# `start`.
func _rig(builder: PlaceBuilder, start: Vector3) -> void:
	assert_eq(builder.check(), PackedStringArray(), "set-up: built clean")
	var triangles: Array[BuilderTriangle] = builder.triangles()
	var mesh: BakeMesh = PlaceWeld.weld(triangles)
	PlaceCellCut.cut(mesh, CELL_SIZE)
	var count: int = mesh.corners.size()
	mesh.corner_share.resize(count)
	mesh.corner_sky.resize(count)
	mesh.corner_sun.resize(count)
	_collision = PlaceCollisionBake.new(CELL_SIZE, CHUNK_MAX, TRIANGLES_MAX, PlaceBuilderFixtures.ground_kinds())
	_collision.build(mesh, triangles)
	_parts = PlacePartBake.new(PLACE, builder.parts(), triangles, PlaceBuilderFixtures.ground_kinds(),
			[] as Array[StringName])
	_parts.build_shapes(mesh)
	_parts.take_poses(builder.pose_moves())
	assert_eq(_collision.errors, PackedStringArray(), "set-up: the collision bakes clean")
	assert_eq(_parts.errors, PackedStringArray(), "set-up: the parts bake clean")
	_world = World3D.new()
	_collision.add_bodies(_world.space)
	_runner = WalkerScenes.Runner.new(WalkerScenes.Scene.WALL, 0.0, start)
	for i: int in _collision.shapes.size():
		var body: RID = _runner.add_trimesh(_collision.shapes[i].get_faces(), ScratchSpace.LAYER_CHUNK)
		_runner.kinds.add_chunk(body, _collision.chunks[i])
	for p: int in _parts.parts.size():
		var part: PlacePart = _parts.parts[p]
		var body: RID = _runner.add_trimesh((_parts.shapes[p] as ConcavePolygonShape3D).get_faces(), ScratchSpace.LAYER_PART)
		PhysicsServer3D.body_set_state(body, PhysicsServer3D.BODY_STATE_TRANSFORM, part.rest_transform)
		_runner.kinds.add_part(body, part)
		_runner.registry.registrar().add_part(part.id, body, part.rest_transform, part.local_box)


# The baked part `id`.
func _part(id: StringName) -> PlacePart:
	for part: PlacePart in _parts.parts:
		if part.id == id:
			return part
	fail("no part '%s'" % id)
	return PlacePart.new()


# A builder with the lift, the door (on its ground) and the bridge.
func _all_three() -> PlaceBuilder:
	var builder: PlaceBuilder = _builder()
	PlaceKitLift.new(_knobs(), _budgets()).build(builder, Transform3D(Basis.IDENTITY, LIFT_AT), LIFT_PARAMS,
			PlaceKitPiece.Detail.NEAR, LIFT_ID)
	_ground(builder, Rect2(DOOR_AT.x - 3.0, DOOR_AT.z - 3.0, 6.0, 6.0))
	PlaceKitDoor.new(_knobs(), _budgets()).build(builder, Transform3D(Basis.IDENTITY, DOOR_AT), DOOR_PARAMS,
			PlaceKitPiece.Detail.NEAR, DOOR_ID)
	PlaceKitRotatingBridge.new(_knobs(), _budgets()).build(builder, Transform3D(Basis.IDENTITY, BRIDGE_AT),
			BRIDGE_PARAMS, PlaceKitPiece.Detail.NEAR, BRIDGE_ID)
	return builder


# Lays level ground at 0 over `area` (x, z) in 1 m squares.
func _ground(builder: PlaceBuilder, area: Rect2) -> void:
	var x: float = area.position.x
	while x < area.end.x - 1e-6:
		var z: float = area.position.y
		while z < area.end.y - 1e-6:
			builder.quad(SHADER, Vector3(x, 0, z), Vector3(x + 1, 0, z), Vector3(x + 1, 0, z + 1),
					Vector3(x, 0, z + 1), Vector3.UP)
			z += 1.0
		x += 1.0


func _knobs() -> PlaceKitMechanismKnobs:
	var problems: PackedStringArray = PackedStringArray()
	var knobs: PlaceKitMechanismKnobs = PlaceKitMechanismKnobs.read_file(PlaceKitMechanismKnobs.FILE, problems)
	assert_eq(problems.size(), 0, "the shipped mechanism knobs read clean: %s" % [problems])
	return knobs


func _budgets() -> PlaceKitBudgets:
	var problems: PackedStringArray = PackedStringArray()
	var budgets: PlaceKitBudgets = PlaceKitBudgets.read_file(PlaceKitBudgets.FILE, problems)
	assert_eq(problems.size(), 0, "the shipped budgets read clean: %s" % [problems])
	return budgets


# The loft over the lift first, so its top pose's point is the loft's; then the yard round
# everything, current while building.
func _builder() -> PlaceBuilder:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder(PLACE_SEED)
	builder.room(&"loft", [LOFT] as Array[AABB])
	builder.room(&"yard", [AABB(Vector3(80, -10, -30), Vector3(80, 40, 60))] as Array[AABB])
	builder.ground(&"stone")
	return builder
