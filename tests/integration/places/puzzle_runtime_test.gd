## Place pipeline story 054: at run time a puzzle's state moves its parts through their poses
## (`PuzzleEval`, `PuzzleRunner`). Criterion 1 bakes `gate_court` (a second engine process, as the
## owner bakes), loads it through the place harness and walks the party's `CylinderWalker` from the
## layout's `start` mark up the stair to the lever's `use_spot`; the runner's `use` throws the lever,
## the gate rises over its `move_seconds`, and the walk goes out through the passage to the road. The
## run's steps are compared with the bake's reported solution. Criteria 2 to 4 run in-process on a
## real `MoverRegistry` and its `PartMover`, the parts made with poses as the kit makes them, their
## figures from `place_kit_mechanism_knobs.json`.
extends "res://tests/support/test_case.gd"

const ROOT: String = "user://puzzle_runtime"
const PLACE: StringName = &"gate_court"
const LAYOUT: String = "res://assets/places/gate_court/layout.tscn"
const BAKE_OUTPUT: String = ROOT + "/bake_output.txt"
const NAV_KNOBS: String = "res://tools/place/data/place_nav_knobs.json"
const CELL_SIZE: float = 64.0
const BAKE_SECONDS: String = "180"
const FRAME_LIMIT: int = 900
const GATE_ID: StringName = &"gate_court/gate/main"
const LEVER_ID: StringName = &"gate_court/lever/gate"
const PUZZLE_ID: String = "gate_court/puzzle/gate"
## The walk: one world step, the walking speed (m/s) and the steps a leg may take at most.
const STEP: float = 1.0 / 60.0
const SPEED: float = 3.0
const LEG_STEPS: int = 1800
const NEAR: float = 0.15
const STUCK_STEPS: int = 30
const STUCK_MOVE: float = 0.002
## A part's pose is matched to this, metres.
const TOLERANCE: float = 0.0001
## The in-process parts: ids, boxes in their own frames, the lift's climb (m), the bridge's pier.
const LIFT: StringName = &"test/lift/a"
const BRIDGE: StringName = &"test/bridge/a"
const PLATE: StringName = &"test/plate/a"
const DOOR: StringName = &"test/door/a"
const LIFT_BOX: AABB = AABB(Vector3(-2, -1, -2), Vector3(4, 1, 4))
const BRIDGE_BOX: AABB = AABB(Vector3(-3, -1, -3), Vector3(6, 1, 6))
const LIFT_CLIMB: float = 3.0
## The room over the blocked lift's rider's head, metres: a few frames' climb.
const ROOF_GAP: float = 0.05
## Frames run with nothing changing, for criterion 4.
const STILL_FRAMES: int = 120

var _harness: PlaceHarness = null
var _events: Array[WalkEvent] = []
var _knobs: PlaceKitMechanismKnobs = null
var _bodies: Array[RID] = []
var _loads: Array[StringName] = []


func before_each() -> void:
	frame_limit = 6000
	var problems: PackedStringArray = PackedStringArray()
	_knobs = PlaceKitMechanismKnobs.read_file(PlaceKitMechanismKnobs.FILE, problems)
	assert_true(problems.is_empty(), "knobs read: %s" % [problems])


func after_each() -> void:
	if _harness != null:
		_harness.teardown()
	_harness = null
	for body: RID in _bodies:
		PhysicsServer3D.free_rid(body)
	_bodies.clear()
	_events.clear()
	_loads.clear()


# Criterion 1 ---------------------------------------------------------------------------------

func test_the_lever_thrown_raises_the_gate_over_its_time_the_walker_passes_and_the_run_matches_the_solution() -> void:
	# Arrange
	var bake_text: String = _baked_output()
	if bake_text.is_empty() or not await _loaded():
		return
	var layout: PlaceLayout = PlaceLayout.read(LAYOUT)
	var manifest: PlaceManifest = _harness.place.manifest
	var gate: PlacePart = _part(manifest, GATE_ID)
	var lever_info: PlacementInfo = _placement(manifest, String(LEVER_ID))
	assert_true(gate != null and lever_info != null, "the manifest holds the gate and the lever")
	if gate == null or lever_info == null:
		return
	assert_true(gate.move_seconds > 0.0, "the gate's move_seconds is baked: %s" % gate.move_seconds)
	assert_eq(gate.open_poses, [&"open"] as Array[StringName], "the gate's open_poses")
	var mover: PartMover = _harness.registry.take_part_mover()
	var runner: PuzzleRunner = PuzzleRunner.new(mover, manifest.parts, manifest.puzzles, manifest.placements)
	var walker: CylinderWalker = WalkerBodies.walker(_harness.query, null, _harness.registry)
	var start: Vector3 = layout.anchor(&"start").origin
	var state: WalkerState = WalkerBodies.on_ground(start)
	var foot: Vector3 = layout.anchor(&"stair_foot").origin
	var stair_top_x: float = foot.x + layout.knob(&"stair_steps") * layout.knob(&"stair_tread")
	var court_ne: Vector3 = layout.anchor(&"court_ne").origin
	var mouth: Vector3 = layout.anchor(&"gate").origin
	var spot: Vector3 = lever_info.data["use_spot"]
	# Act 1: from the start across the court, up the stair, along the walkway to the lever
	var at_foot: bool = _leg(walker, state, runner, Vector2(foot.x - 1.0, foot.z))
	var up: bool = _leg(walker, state, runner, Vector2(stair_top_x - 0.3, foot.z))
	_leg(walker, state, runner, Vector2(stair_top_x - 0.3, court_ne.z + 1.2))
	var at_lever: bool = _leg(walker, state, runner, Vector2(spot.x, spot.z))
	# Act 2: throw it, and wait while the gate rises
	var used: bool = runner.use(LEVER_ID)
	var frames_to_open: int = 0
	var gate_frames: int = 0
	while frames_to_open < 2000 and (runner.pose_of(GATE_ID) != &"open" or runner.is_moving(GATE_ID) or runner.is_moving(LEVER_ID)):
		_frame(walker, state, runner, Vector3.ZERO)
		frames_to_open += 1
		if runner.is_moving(GATE_ID):
			gate_frames += 1
	var open_at: Transform3D = gate.rest_transform * gate.poses[&"open"]
	var gate_now: Transform3D = mover.last_move_to(GATE_ID, gate.rest_transform)
	# Act 3: back down the stair and out through the passage to the road
	_leg(walker, state, runner, Vector2(stair_top_x - 0.3, foot.z))
	var down: bool = _leg(walker, state, runner, Vector2(foot.x - 1.0, foot.z))
	_leg(walker, state, runner, Vector2(court_ne.x - 30.0, mouth.z))
	var out: bool = _leg(walker, state, runner, Vector2(mouth.x - 2.0, mouth.z))
	# Assert
	assert_true(at_foot and up and at_lever, "the lever's use_spot %s is reached: %s" % [spot, state.feet])
	assert_true(used, "the lever is thrown")
	assert_eq(runner.pose_of(GATE_ID), &"open", "the gate is open")
	assert_true(gate_now.origin.distance_to(open_at.origin) <= TOLERANCE, "the gate stands at its open pose: %s" % gate_now.origin)
	assert_almost_eq(float(gate_frames), roundf(gate.move_seconds / STEP), 1.0,
			"the gate rose over its move_seconds %.2f s: %d frames" % [gate.move_seconds, gate_frames])
	assert_true(down and out, "the walker passes the opened gate to the road: %s" % state.feet)
	assert_true(state.feet.x < mouth.x, "outside the passage's mouth: %s" % state.feet)
	var eval: PuzzleEval = runner.eval_of(PUZZLE_ID)
	assert_true(eval != null and eval.goal_reached(), "the puzzle's goal holds")
	var solved: PackedStringArray = _solution(bake_text)
	assert_eq(runner.steps.size(), solved.size(), "as many steps as the bake's solution: run %s, bake %s" % [runner.steps, solved])
	for n: int in mini(runner.steps.size(), solved.size()):
		assert_true(solved[n].begins_with(runner.steps[n]), "step %d: run '%s', bake '%s'" % [n + 1, runner.steps[n], solved[n]])
	assert_eq(runner.blocks, [] as Array[StringName], "no part was blocked")


# Criterion 2 ---------------------------------------------------------------------------------

func test_a_rider_on_a_lift_is_carried_up_and_on_a_rotating_bridge_is_turned() -> void:
	# Arrange
	var world: FakeWorldQuery = FakeWorldQuery.new()
	var clocks: ClockView = ClockView.new()
	var writer: ClockWriter = ClockWriter.new(clocks)
	var registry: MoverRegistry = MoverRegistry.new(clocks, WalkerBodies.GRID)
	var mover: PartMover = registry.take_part_mover()
	var lift: PlacePart = _posed(LIFT, LIFT_BOX, Vector3.ZERO, &"up", Transform3D(Basis.IDENTITY, Vector3(0, LIFT_CLIMB, 0)),
			_knobs.lift_seconds)
	var bridge: PlacePart = _posed(BRIDGE, BRIDGE_BOX, Vector3(20, 0, 0), &"turned",
			Transform3D(Basis(Vector3.UP, deg_to_rad(_knobs.bridge_turn)), Vector3.ZERO), _knobs.bridge_seconds)
	_enter(registry, world, lift)
	_enter(registry, world, bridge)
	var runner: PuzzleRunner = PuzzleRunner.new(mover, [lift, bridge] as Array[PlacePart], [] as Array[PuzzleInfo],
			[] as Array[PlacementInfo])
	var walker: CylinderWalker = WalkerBodies.walker(world, null, registry)
	var on_lift: WalkerState = _on_part(Vector3(0.5, 0, 0.3), LIFT)
	var on_bridge: WalkerState = _on_part(Vector3(22, 0, 1), BRIDGE)
	on_bridge.facing = 0.0
	var bridge_start: Vector3 = on_bridge.feet
	# Act
	runner.drive(LIFT, &"up")
	runner.drive(BRIDGE, &"turned")
	var frames: int = ceili(maxf(_knobs.lift_seconds, _knobs.bridge_seconds) / STEP) + 2
	for frame: int in frames:
		writer.write(STEP, STEP, STEP, 1.0, ClockView.Level.RUNNING, true)
		runner.step_parts(STEP, _loads)
		_follow(world, mover, lift)
		_follow(world, mover, bridge)
		walker.step(on_lift, Vector3.ZERO, STEP, WorldQuery.MASK_BODY, _events)
		walker.step(on_bridge, Vector3.ZERO, STEP, WorldQuery.MASK_BODY, _events)
		runner.settle()
	# Assert
	var turn: Transform3D = bridge.rest_transform * bridge.poses[&"turned"] * bridge.rest_transform.affine_inverse()
	assert_almost_eq(on_lift.feet.y, LIFT_CLIMB, TOLERANCE, "the rider rose with the lift")
	assert_eq(on_lift.where, CylinderWalker.Where.ON_MOVER, "still riding the lift")
	assert_true(on_bridge.feet.distance_to(turn * bridge_start) <= 0.001,
			"the rider was carried round the pier: %s, expected %s" % [on_bridge.feet, turn * bridge_start])
	assert_almost_eq(on_bridge.facing, fposmod(deg_to_rad(_knobs.bridge_turn), TAU), 0.001, "the rider was turned")
	assert_eq(runner.pose_of(LIFT), &"up", "the lift arrived up")
	assert_false(runner.is_moving(BRIDGE), "the bridge arrived")
	assert_eq(runner.blocks, [] as Array[StringName], "nothing blocked")


func test_a_lift_blocked_by_a_body_under_a_roof_returns_to_its_frame_start_and_reports_the_block() -> void:
	# Arrange: the rider's head is ROOF_GAP under a roof, so the lift rises a few frames and is then
	# blocked mid-way, where its frame-start transform is no pose of its own.
	var world: FakeWorldQuery = FakeWorldQuery.new()
	var clocks: ClockView = ClockView.new()
	var writer: ClockWriter = ClockWriter.new(clocks)
	var registry: MoverRegistry = MoverRegistry.new(clocks, WalkerBodies.GRID)
	var mover: PartMover = registry.take_part_mover()
	var rest_y: float = 0.65
	var roof_y: float = rest_y + WalkerBodies.HEIGHT + ROOF_GAP
	world.add_plane(Plane(Vector3.DOWN, -roof_y), &"stone")
	var lift: PlacePart = _posed(LIFT, LIFT_BOX, Vector3(0, rest_y, 0), &"up",
			Transform3D(Basis.IDENTITY, Vector3(0, LIFT_CLIMB, 0)), _knobs.lift_seconds)
	_enter(registry, world, lift)
	var runner: PuzzleRunner = PuzzleRunner.new(mover, [lift] as Array[PlacePart], [] as Array[PuzzleInfo],
			[] as Array[PlacementInfo])
	var walker: CylinderWalker = WalkerBodies.walker(world, null, registry)
	var state: WalkerState = _on_part(Vector3(0.5, rest_y, 0.3), LIFT)
	var frames_max: int = ceili(_knobs.lift_seconds / STEP)
	# Act: frame by frame until the first block
	runner.drive(LIFT, &"up")
	var frame: int = 0
	var before: Transform3D = lift.rest_transform
	var progress_before: float = 0.0
	var moved_to: Transform3D = lift.rest_transform
	while frame < frames_max and runner.blocks.is_empty():
		before = mover.last_move_to(LIFT, lift.rest_transform)
		progress_before = runner.progress_of(LIFT)
		writer.write(STEP, STEP, STEP, 1.0, ClockView.Level.RUNNING, true)
		runner.step_parts(STEP, _loads)
		moved_to = mover.last_move_to(LIFT, lift.rest_transform)
		_follow(world, mover, lift)
		walker.step(state, Vector3.ZERO, STEP, WorldQuery.MASK_BODY, _events)
		runner.settle()
		frame += 1
	var after: Transform3D = mover.last_move_to(LIFT, lift.rest_transform)
	# Assert
	assert_true(frame > 1 and frame < frames_max, "blocked mid-way, at frame %d of %d" % [frame, frames_max])
	assert_true(before.origin.y > rest_y, "the lift had risen before the block: %s" % before.origin)
	assert_true(moved_to.origin.y > before.origin.y, "step 1 of the blocked frame moved it up: %s" % moved_to.origin)
	assert_eq(runner.blocks, [LIFT] as Array[StringName], "the block is reported once")
	assert_true(after.origin.distance_to(before.origin) <= TOLERANCE,
			"the lift is back at its frame-start transform %s: %s" % [before.origin, after.origin])
	assert_true(after.origin.distance_to(mover.frame_start_xform(LIFT).origin) <= TOLERANCE, "the mover's frame start")
	assert_eq(runner.progress_of(LIFT), progress_before, "its progress is back too")
	assert_true(runner.is_moving(LIFT), "it still means to go up")
	assert_true(state.feet.y + WalkerBodies.HEIGHT <= roof_y, "the rider is never pushed into the roof: %s" % state.feet)


# Criterion 3 ---------------------------------------------------------------------------------

func test_a_hold_plate_starts_back_to_rest_the_frame_after_the_load_leaves_and_fires_its_rest_rule() -> void:
	# Arrange
	var registry: MoverRegistry = MoverRegistry.new(ClockView.new(), WalkerBodies.GRID)
	var mover: PartMover = registry.take_part_mover()
	var plate: PlacePart = _posed(PLATE, AABB(Vector3(-0.5, -0.08, -0.5), Vector3(1, 0.08, 1)), Vector3.ZERO, &"down",
			Transform3D(Basis.IDENTITY, Vector3(0, -_knobs.plate_sink, 0)), _knobs.plate_seconds)
	var door: PlacePart = _posed(DOOR, AABB(Vector3(-0.5, 0, -0.05), Vector3(1, 2, 0.1)), Vector3(5, 0, 0), &"open",
			Transform3D(Basis(Vector3.UP, deg_to_rad(_knobs.door_swing)), Vector3.ZERO), _knobs.door_seconds)
	for part: PlacePart in [plate, door]:
		_enter(registry, null, part)
	var trigger: PlacementInfo = PlacementInfo.new()
	trigger.id = String(PLATE)
	trigger.kind = &"plate"
	trigger.data = {"mode": "hold"}
	var runner: PuzzleRunner = PuzzleRunner.new(mover, [plate, door] as Array[PlacePart],
			[_plate_puzzle()] as Array[PuzzleInfo], [trigger] as Array[PlacementInfo])
	var eval: PuzzleEval = runner.eval_of("test/puzzle/a")
	# Act 1: loaded until the plate is down
	_loads.append(PLATE)
	var frames: int = 0
	while frames < 200 and (runner.pose_of(PLATE) != &"down" or runner.is_moving(PLATE)):
		runner.step_parts(STEP, _loads)
		runner.settle()
		frames += 1
	var opened: bool = eval.value_of(0) == 1 and runner.pose_of(DOOR) == &"open"
	# Act 2: the load leaves (the bodies' step of this frame); the next frame's step 1
	_loads.clear()
	var down_at: Transform3D = mover.last_move_to(PLATE, plate.rest_transform)
	runner.step_parts(STEP, _loads)
	var after: Transform3D = mover.last_move_to(PLATE, plate.rest_transform)
	runner.settle()
	while runner.is_moving(PLATE):
		runner.step_parts(STEP, _loads)
		runner.settle()
	# Assert
	assert_true(opened, "the plate down opened the door")
	assert_eq(runner.pose_of(PLATE), &"rest", "back to rest")
	assert_true(after.origin.y > down_at.origin.y, "the frame after the load left, the plate rose: %s from %s" % [after.origin, down_at.origin])
	assert_eq(eval.value_of(0), 0, "its rest rule shut the door's variable")
	assert_eq(runner.pose_of(DOOR), &"rest", "the door is sent shut")
	assert_eq(runner.steps, PackedStringArray(["use plate '%s' to 'down'" % PLATE]), "one load is one step")


# Criterion 4 ---------------------------------------------------------------------------------

func test_the_evaluator_and_runner_allocate_nothing_in_a_frame_with_no_change() -> void:
	# Arrange
	var registry: MoverRegistry = MoverRegistry.new(ClockView.new(), WalkerBodies.GRID)
	var mover: PartMover = registry.take_part_mover()
	var plate: PlacePart = _posed(PLATE, AABB(Vector3(-0.5, -0.08, -0.5), Vector3(1, 0.08, 1)), Vector3.ZERO, &"down",
			Transform3D(Basis.IDENTITY, Vector3(0, -_knobs.plate_sink, 0)), _knobs.plate_seconds)
	var door: PlacePart = _posed(DOOR, AABB(Vector3(-0.5, 0, -0.05), Vector3(1, 2, 0.1)), Vector3(5, 0, 0), &"open",
			Transform3D(Basis(Vector3.UP, deg_to_rad(_knobs.door_swing)), Vector3.ZERO), _knobs.door_seconds)
	for part: PlacePart in [plate, door]:
		_enter(registry, null, part)
	var trigger: PlacementInfo = PlacementInfo.new()
	trigger.id = String(PLATE)
	trigger.kind = &"plate"
	trigger.data = {"mode": "hold"}
	var runner: PuzzleRunner = PuzzleRunner.new(mover, [plate, door] as Array[PlacePart],
			[_plate_puzzle()] as Array[PuzzleInfo], [trigger] as Array[PlacementInfo])
	var eval: PuzzleEval = runner.eval_of("test/puzzle/a")
	var rest: int = eval.pose_index(0, PlacePart.REST)
	# A first run of the same frames warms every call and lets the test's own temporaries go
	# (a stack slot freed when it is reused reads as fewer bytes, not as the code under test).
	var read: int = _still_frames(runner, eval, rest, STILL_FRAMES)
	var changes: int = eval.change_count()
	var moves: int = mover.move_count()
	var objects_before: float = Performance.get_monitor(Performance.OBJECT_COUNT)
	var memory_before: int = OS.get_static_memory_usage()
	# Act
	read += _still_frames(runner, eval, rest, STILL_FRAMES)
	var memory_after: int = OS.get_static_memory_usage()
	var objects_after: float = Performance.get_monitor(Performance.OBJECT_COUNT)
	# Assert
	assert_eq(objects_after - objects_before, 0.0, "objects made")
	assert_eq(memory_after - memory_before, 0, "bytes allocated")
	assert_eq(eval.change_count(), changes, "no change")
	assert_eq(mover.move_count(), moves, "no part moved")
	assert_eq(read, 0, "all at rest, the goal not held")


# Helpers -------------------------------------------------------------------------------------

# Runs `count` frames of step 1 and step 4 with no load and reads the evaluator each frame; returns
# the sum of each frame's distance from all at rest (0 when nothing changed).
func _still_frames(runner: PuzzleRunner, eval: PuzzleEval, rest: int, count: int) -> int:
	var read: int = 0
	for i: int in count:
		runner.step_parts(STEP, _loads)
		runner.settle()
		read += absi(eval.pose_of(0) - rest) + eval.value_of(0) + (1 if eval.goal_reached() else 0)
	return read


# A puzzle: plate down opens the door, plate back at rest shuts it; goal the door open.
func _plate_puzzle() -> PuzzleInfo:
	var puzzle: PuzzleInfo = PuzzleInfo.new()
	puzzle.id = "test/puzzle/a"
	puzzle.elements = PackedStringArray([String(PLATE), String(DOOR)])
	var variable: PuzzleState = PuzzleState.new()
	variable.name = "door"
	variable.values = PackedStringArray(["shut", "open"])
	puzzle.states = [variable] as Array[PuzzleState]
	puzzle.rules = [_rule(&"down", "open", &"open"), _rule(&"rest", "shut", PlacePart.REST)] as Array[PuzzleRule]
	puzzle.goal = [_setting("door", "open")] as Array[PuzzleSetting]
	return puzzle


func _rule(pose: StringName, value: String, door_pose: StringName) -> PuzzleRule:
	var rule: PuzzleRule = PuzzleRule.new()
	rule.element = String(PLATE)
	rule.pose = String(pose)
	rule.sets = [_setting("door", value)] as Array[PuzzleSetting]
	rule.moves = [_setting(String(DOOR), String(door_pose))] as Array[PuzzleSetting]
	return rule


func _setting(key: String, value: String) -> PuzzleSetting:
	var setting: PuzzleSetting = PuzzleSetting.new()
	setting.key = key
	setting.value = value
	return setting


# A part at `origin` with box `box`, poses rest and `pose` (`move`, in its own frame).
func _posed(id: StringName, box: AABB, origin: Vector3, pose: StringName, move: Transform3D, seconds: float) -> PlacePart:
	var part: PlacePart = PlacePart.new()
	part.id = id
	part.local_box = box
	part.rest_transform = Transform3D(Basis.IDENTITY, origin)
	part.poses = {PlacePart.REST: Transform3D.IDENTITY, pose: move}
	part.move_seconds = seconds
	return part


func _enter(registry: MoverRegistry, world: FakeWorldQuery, part: PlacePart) -> void:
	var body: RID = PhysicsServer3D.body_create()
	_bodies.append(body)
	registry.registrar().add_part(part.id, body, part.rest_transform)
	if world != null:
		world.add_part(part.id, part.rest_transform * part.local_box)


# The fake world's box follows the part where the runner moved it.
func _follow(world: FakeWorldQuery, mover: PartMover, part: PlacePart) -> void:
	world.move_part(part.id, mover.last_move_to(part.id, part.rest_transform) * part.local_box)


func _on_part(feet: Vector3, part_id: StringName) -> WalkerState:
	var state: WalkerState = WalkerBodies.on_ground(feet)
	state.where = CylinderWalker.Where.ON_MOVER
	state.part_under = part_id
	return state


# One frame of `w4_bodies` as the runner and the walker share it: parts, the walk, the settle.
func _frame(walker: CylinderWalker, state: WalkerState, runner: PuzzleRunner, velocity: Vector3) -> void:
	_loads.clear()
	if state.where == CylinderWalker.Where.ON_MOVER and state.part_under != &"":
		_loads.append(state.part_under)
	runner.step_parts(STEP, _loads)
	walker.step(state, velocity, STEP, WorldQuery.MASK_BODY, _events)
	runner.settle()


# Walks `state` toward `target` (x, z) at `SPEED`, a frame at a time; true when within `NEAR`.
func _leg(walker: CylinderWalker, state: WalkerState, runner: PuzzleRunner, target: Vector2) -> bool:
	var still: int = 0
	for i: int in LEG_STEPS:
		var flat: Vector2 = target - Vector2(state.feet.x, state.feet.z)
		if flat.length() <= NEAR:
			return true
		var heading: Vector2 = flat.normalized() * minf(SPEED, flat.length() / STEP)
		var before: Vector2 = Vector2(state.feet.x, state.feet.z)
		_frame(walker, state, runner, Vector3(heading.x, 0, heading.y))
		still = still + 1 if before.distance_to(Vector2(state.feet.x, state.feet.z)) < STUCK_MOVE else 0
		if still >= STUCK_STEPS:
			return false
	return false


# The bake's solution steps for the gate's puzzle, from its report lines.
func _solution(text: String) -> PackedStringArray:
	var steps: PackedStringArray = PackedStringArray()
	var head: String = "puzzle solve: '%s' step " % PUZZLE_ID
	for line: String in text.split("\n"):
		var at: int = line.find(head)
		if at < 0:
			continue
		var rest: String = line.substr(at + head.length())
		steps.append(rest.substr(rest.find(": ") + 2).strip_edges())
	return steps


func _part(manifest: PlaceManifest, id: StringName) -> PlacePart:
	for part: PlacePart in manifest.parts:
		if part.id == id:
			return part
	return null


func _placement(manifest: PlaceManifest, id: String) -> PlacementInfo:
	for info: PlacementInfo in manifest.placements:
		if info.id == id:
			return info
	return null


func _dir() -> String:
	return ROOT + "/" + String(PLACE)


# The bake's printed report, baking first when none is held; "" (failed) when the bake failed.
func _baked_output() -> String:
	if FileAccess.file_exists(BAKE_OUTPUT) and FileAccess.file_exists(_dir() + "/manifest.res"):
		return FileAccess.get_file_as_string(BAKE_OUTPUT)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(ROOT))
	var args: Array[String] = [BAKE_SECONDS, OS.get_executable_path(), "--headless", "--fixed-fps", "60",
			"--path", ProjectSettings.globalize_path("res://"), "-s", "res://tools/bake_place.gd", "--",
			"--place", String(PLACE), "--out", _dir()]
	var out: Array = []
	var code: int = OS.execute("timeout", args, out, true)
	var text: String = "\n".join(out)
	if code != 0 or not FileAccess.file_exists(_dir() + "/manifest.res"):
		fail("the bake failed (%d):\n%s" % [code, text])
		return ""
	var file: FileAccess = FileAccess.open(BAKE_OUTPUT, FileAccess.WRITE)
	file.store_string(text)
	file.close()
	return text


# Loads the baked place through memory files into Exploring; false (failed) when it did not.
func _loaded() -> bool:
	var report: ValidationReport = ValidationReport.new()
	var catalog: PlaceCatalog = PlaceCatalog.new(_nav_classes(), Log.new(RecordingLogSink.new()))
	catalog.load_all(ROOT, report)
	var manifest: PlaceManifest = catalog.manifest_of(PLACE)
	var problems: PackedStringArray = PackedStringArray()
	var nav: PlaceNavBake = PlaceNavBake.read_file(NAV_KNOBS, problems)
	var place: TestPlace = TestPlace.new()
	place.place_name = PLACE
	place.manifest = manifest
	place.nav_classes = nav.classes
	place.cell_size = CELL_SIZE
	place.nav_cell_size = nav.cell_size
	place.nav_cell_height = nav.cell_height
	var paths: PackedStringArray = PackedStringArray()
	for cell: PlaceCell in manifest.cells:
		paths.append(cell.scene_path)
		for chunk: CellChunk in cell.chunks:
			paths.append(chunk.path)
		paths.append_array(cell.nav_paths)
	for part: PlacePart in manifest.parts:
		paths.append(part.shape_path)
		paths.append(part.scene_path)
	for path: String in paths:
		if path != "":
			place.resources[path] = ResourceLoader.load(path)
	_harness = PlaceHarness.new(scene_root, place, 1, null, catalog)
	_harness.launch([_harness.load_task_for(PLACE)] as Array[LoadingTask], &"exploring")
	var reached: bool = await _harness.step_until_top(&"exploring", FRAME_LIMIT)
	if not reached or _harness.load_task().failure_text_key() != &"":
		fail("the place did not load: %s" % [_harness.sink.entries])
		return false
	return true


func _nav_classes() -> Array[NavClass]:
	var problems: PackedStringArray = PackedStringArray()
	return PlaceNavBake.read_file(NAV_KNOBS, problems).classes
