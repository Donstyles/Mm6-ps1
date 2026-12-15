## Place pipeline story 051: pressure plates, levers and counterweights are kit parts with poses
## (`PlaceKitPlate`, `PlaceKitLever`, `PlaceKitCounterweight`) and trigger placements whose settings
## name what they drive, proved in-process (lead ruling 7) on collision and parts baked from a
## builder. A trigger driving a part or a pose that does not exist fails the bake's `triggers` step
## naming both; a lever's ring is `ring_height` (1.1 m) over its ground and Movement's body fits at
## its `use_spot`; a counterweight's and its lift's paired poses sum to one height within 0.01 m; a
## plate's part is of kind `plate` on walkable ground. The three sweep clear of the cells, and the
## part id scan reads the six mechanism calls (lead ruling 6). Every figure is the shipped data's.
extends "res://tests/support/test_case.gd"

## The bake's cell and collision chunks, as `mechanism_parts_test.gd` takes them.
const CELL_SIZE: float = 64.0
const CHUNK_MAX: int = 2500
const TRIANGLES_MAX: int = 1000000
const SHADER: StringName = &"spatial_env_baked"
const PLACE: String = "trig"
const PLACE_SEED: int = 7

const DOOR_ID: String = "trig/door/a"
const DOOR_AT: Vector3 = Vector3(0.0, 0.0, 0.0)
const DOOR_PARAMS: Dictionary = {"width": 1.2, "height": 2.2}
const LEVER_ID: String = "trig/lever/a"
const LEVER_AT: Vector3 = Vector3(8.0, 0.0, 0.0)
const STUCK_LEVER_ID: String = "trig/lever/b"
const STUCK_LEVER_AT: Vector3 = Vector3(12.0, 0.0, 0.0)
const PLATE_ID: String = "trig/plate/a"
const PLATE_AT: Vector3 = Vector3(16.0, 0.0, 0.0)
const PLATE_PARAMS: Dictionary = {"width": 1.0, "depth": 1.0}
const LIFT_ID: String = "trig/lift/a"
const LIFT_AT: Vector3 = Vector3(40.0, 0.0, 0.0)
const LIFT_PARAMS: Dictionary = {"width": 2.0, "depth": 2.0, "rise": 4.0}
const WEIGHT_ID: String = "trig/counterweight/a"
const WEIGHT_AT: Vector3 = Vector3(40.0, 0.0, -4.0)
const WEIGHT_SIZE: Vector3 = Vector3(0.8, 0.8, 0.6)
## The ground laid under the door, the levers and the plate (x, z).
const GROUND: Rect2 = Rect2(-4.0, -4.0, 26.0, 10.0)
const MISSING_PART: String = "trig/door/none"
const MISSING_POSE: String = "up"
## How near the ring stands to its height, metres (float rounding through two transforms).
const RING_SLACK: float = 1e-4

var _collision: PlaceCollisionBake = null
var _parts: PlacePartBake = null
var _world: World3D = null


## A step that hands the `triggers` step its inputs, as the bake's earlier steps would.
class Feed:
	extends BakeStep

	func step_name() -> StringName:
		return &"feed"

	func outputs() -> Array[StringName]:
		return [&"builder", &"part_bake", &"collision"] as Array[StringName]


func after_each() -> void:
	if _collision != null:
		_collision.free_bodies()
		_collision = null
	_parts = null
	_world = null


# --- criterion 1 ---------------------------------------------------------------------------------

func test_a_trigger_driving_a_missing_part_or_a_missing_pose_fails_the_bake_naming_both() -> void:
	# Arrange: the lever drives the door open (sound); the plate drives a part that is not built; the
	# second lever drives the door to a pose it does not have.
	var builder: PlaceBuilder = _builder()
	_ground(builder, GROUND)
	PlaceKitDoor.new(_knobs(), _budgets()).door(DOOR_ID, builder, Transform3D(Basis.IDENTITY, DOOR_AT), DOOR_PARAMS)
	_lever(builder, LEVER_ID, LEVER_AT, [{"part": DOOR_ID, "pose": "open"}])
	_lever(builder, STUCK_LEVER_ID, STUCK_LEVER_AT, [{"part": DOOR_ID, "pose": MISSING_POSE}])
	var params: Dictionary = PLATE_PARAMS.duplicate()
	params["drives"] = [{"part": MISSING_PART, "pose": "open"}]
	PlaceKitPlate.new(_knobs(), _budgets()).plate(PLATE_ID, builder, Transform3D(Basis.IDENTITY, PLATE_AT), params)
	_rig(builder)
	var context: BakeContext = BakeContext.new()
	context.space = _world.space
	context.begin(Feed.new())
	context.write(&"builder", builder)
	context.write(&"part_bake", _parts)
	context.write(&"collision", _collision)
	var step: PlaceTriggerStep = PlaceTriggerStep.new()
	context.begin(step)
	# Act
	step.run(context)
	# Assert
	var lines: PackedStringArray = PackedStringArray()
	for line: String in context.report.errors:
		if line.begins_with("triggers:"):
			lines.append(line)
	assert_true(context.report.failed(), "the bake fails")
	assert_eq(lines.size(), 2, "two trigger lines, the sound lever none: %s" % [lines])
	assert_eq(lines.size(), context.report.errors.size(), "and nothing else fails: %s" % [context.report.errors])
	var plate_line: String = _line_with(lines, PLATE_ID)
	for word: String in [PLATE_ID, "'%s'" % MISSING_PART, "pose 'open'", "no part has that id"]:
		assert_true(plate_line.contains(word), "the plate's line names %s: %s" % [word, plate_line])
	var lever_line: String = _line_with(lines, STUCK_LEVER_ID)
	for word: String in [STUCK_LEVER_ID, "'%s'" % DOOR_ID, "pose '%s'" % MISSING_POSE, "does not have"]:
		assert_true(lever_line.contains(word), "the lever's line names %s: %s" % [word, lever_line])
	assert_eq(_line_with(lines, "'%s'" % LEVER_ID), "", "the sound lever is named in no line")
	assert_eq(context.value(&"triggers").size(), 3, "the three triggers are written for the manifest")


func test_a_trigger_in_a_mode_its_kind_does_not_take_fails_naming_the_mode() -> void:
	# Arrange
	var builder: PlaceBuilder = _builder()
	_ground(builder, GROUND)
	PlaceKitDoor.new(_knobs(), _budgets()).door(DOOR_ID, builder, Transform3D(Basis.IDENTITY, DOOR_AT), DOOR_PARAMS)
	PlaceKitLever.new(_knobs(), _budgets()).lever(LEVER_ID, builder, Transform3D(Basis.IDENTITY, LEVER_AT),
			{"drives": [{"part": DOOR_ID, "pose": "open"}], "mode": "hold"})
	PlaceKitLever.new(_knobs(), _budgets()).lever(STUCK_LEVER_ID, builder, Transform3D(Basis.IDENTITY, STUCK_LEVER_AT),
			{"drives": [{"part": DOOR_ID, "pose": "open"}], "mode": "latch"})
	_rig(builder)
	var check: PlaceTriggerCheck = PlaceTriggerCheck.new()
	# Act
	check.drives(builder.triggers(), _parts.parts)
	# Assert
	assert_eq(check.errors.size(), 1, "one line: %s" % [check.errors])
	var line: String = check.errors[0] if check.errors.size() > 0 else ""
	for word: String in [LEVER_ID, "mode 'hold'", "toggle or latch"]:
		assert_true(line.contains(word), "the line names %s: %s" % [word, line])


# --- criterion 2 ---------------------------------------------------------------------------------

func test_a_levers_ring_is_at_ring_height_in_both_poses_and_movements_body_fits_at_its_use_spot() -> void:
	# Arrange
	var knobs: PlaceKitMechanismKnobs = _knobs()
	var builder: PlaceBuilder = _builder()
	_ground(builder, GROUND)
	PlaceKitDoor.new(knobs, _budgets()).door(DOOR_ID, builder, Transform3D(Basis.IDENTITY, DOOR_AT), DOOR_PARAMS)
	var lever: PlaceKitLever = _lever(builder, LEVER_ID, LEVER_AT, [{"part": DOOR_ID, "pose": "open"}])
	_rig(builder)
	var figures: PlaceWorldMeasureCheck.Figures = _figures()
	var part: PlacePart = _part(LEVER_ID)
	var on: Transform3D = part.rest_transform * part.poses[PlaceKitLever.ON] * part.rest_transform.affine_inverse()
	var check: PlaceTriggerCheck = PlaceTriggerCheck.new()
	_collision.add_bodies(_world.space)
	# Act
	check.use_spots(builder.triggers(), _world.space, PlaceCollisionBake.LAYER_CHUNK, figures.body_radius,
			figures.body_height, knobs.use_lift, knobs.use_ground_reach)
	print("kit_triggers: ring %.4f m over its ground off, %.4f m on; body %s by %s m fits at use_spot %s; lever %d triangles"
			% [lever.last_ring().y - LEVER_AT.y, (on * lever.last_ring()).y - LEVER_AT.y, figures.body_radius,
			figures.body_height, lever.last_use_spot(), lever.last_count()])
	# Assert
	assert_almost_eq(knobs.ring_height, 1.1, 1e-9, "the shipped ring height is 1.1 m")
	assert_almost_eq(lever.last_ring().y - LEVER_AT.y, knobs.ring_height, RING_SLACK, "the ring is at ring_height off")
	assert_almost_eq((on * lever.last_ring()).y - LEVER_AT.y, knobs.ring_height, RING_SLACK, "and on")
	assert_true((on * lever.last_ring()).distance_to(lever.last_ring()) > 0.1, "the ring moves between the poses")
	assert_eq(check.errors, PackedStringArray(), "the body fits at the use_spot")
	assert_eq(check.spots_clear, 1, "one use_spot fitted clear")
	assert_eq(lever.last_use_spot().y, LEVER_AT.y, "the use_spot is on the lever's ground")


func test_a_levers_use_spot_against_a_wall_or_over_no_ground_fails_naming_the_lever() -> void:
	# Arrange: a block stands where the first lever's worker would; the second lever's spot is over
	# nothing.
	var knobs: PlaceKitMechanismKnobs = _knobs()
	var builder: PlaceBuilder = _builder()
	_ground(builder, GROUND)
	PlaceKitDoor.new(knobs, _budgets()).door(DOOR_ID, builder, Transform3D(Basis.IDENTITY, DOOR_AT), DOOR_PARAMS)
	_lever(builder, LEVER_ID, LEVER_AT, [{"part": DOOR_ID, "pose": "open"}])
	builder.box(SHADER, LEVER_AT + Vector3(-0.5, 0.0, 0.9), LEVER_AT + Vector3(0.5, 2.0, 1.4), true, 0.0)
	_lever(builder, STUCK_LEVER_ID, Vector3(30.0, 0.0, 0.0), [{"part": DOOR_ID, "pose": "open"}])
	_rig(builder)
	var figures: PlaceWorldMeasureCheck.Figures = _figures()
	var check: PlaceTriggerCheck = PlaceTriggerCheck.new()
	_collision.add_bodies(_world.space)
	# Act
	check.use_spots(builder.triggers(), _world.space, PlaceCollisionBake.LAYER_CHUNK, figures.body_radius,
			figures.body_height, knobs.use_lift, knobs.use_ground_reach)
	# Assert
	assert_eq(check.errors.size(), 2, "two lines: %s" % [check.errors])
	assert_true(_line_with(check.errors, LEVER_ID).contains("meets the cells' collision"), "the walled spot: %s" % [check.errors])
	assert_true(_line_with(check.errors, STUCK_LEVER_ID).contains("no ground"), "the spot over nothing: %s" % [check.errors])


# --- criterion 3 ---------------------------------------------------------------------------------

func test_a_counterweight_and_its_lift_pair_poses_summing_to_one_height_within_0_01_m() -> void:
	# Arrange
	var knobs: PlaceKitMechanismKnobs = _knobs()
	var builder: PlaceBuilder = _builder()
	PlaceKitLift.new(knobs, _budgets()).lift(LIFT_ID, builder, Transform3D(Basis.IDENTITY, LIFT_AT), LIFT_PARAMS)
	var weight: PlaceKitCounterweight = _weight(builder, WEIGHT_ID, WEIGHT_AT, float(LIFT_PARAMS["rise"]))
	_rig(builder)
	var check: PlaceTriggerCheck = PlaceTriggerCheck.new()
	# Act
	check.pairs(builder.triggers(), _parts.parts, knobs.pair_tolerance)
	check.drives(builder.triggers(), _parts.parts)
	print("kit_triggers: counterweight and lift pair sums spread %.6f m (pair_tolerance %s m); counterweight %d triangles"
			% [check.widest_pair, knobs.pair_tolerance, weight.last_count()])
	# Assert
	assert_almost_eq(knobs.pair_tolerance, 0.01, 1e-9, "the shipped tolerance is 0.01 m")
	assert_eq(check.errors, PackedStringArray(), "the pairs sum to one height and the weight drives the lift's up")
	assert_le(check.widest_pair, knobs.pair_tolerance, "within the tolerance")
	assert_almost_eq(_part(WEIGHT_ID).poses[PlaceKitCounterweight.DOWN].origin.y, -float(LIFT_PARAMS["rise"]), 1e-5,
			"the weight falls as far as the lift climbs")


func test_a_counterweight_dropping_less_than_its_lift_climbs_fails_naming_both_and_the_spread() -> void:
	# Arrange
	var knobs: PlaceKitMechanismKnobs = _knobs()
	var builder: PlaceBuilder = _builder()
	PlaceKitLift.new(knobs, _budgets()).lift(LIFT_ID, builder, Transform3D(Basis.IDENTITY, LIFT_AT), LIFT_PARAMS)
	_weight(builder, WEIGHT_ID, WEIGHT_AT, float(LIFT_PARAMS["rise"]) - 0.5)
	_rig(builder)
	var check: PlaceTriggerCheck = PlaceTriggerCheck.new()
	# Act
	check.pairs(builder.triggers(), _parts.parts, knobs.pair_tolerance)
	# Assert
	assert_eq(check.errors.size(), 1, "one line: %s" % [check.errors])
	var line: String = check.errors[0] if check.errors.size() > 0 else ""
	for word: String in [WEIGHT_ID, LIFT_ID, "down + up", "0.5000 m apart"]:
		assert_true(line.contains(word), "the line names %s: %s" % [word, line])


# --- criterion 4 ---------------------------------------------------------------------------------

func test_a_plates_part_is_of_kind_plate_on_walkable_ground_even_on_ground_that_cannot_be_stood_on() -> void:
	# Arrange: the ground current is one no one stands on; the plate lays its own.
	var knobs: PlaceKitMechanismKnobs = _knobs()
	var builder: PlaceBuilder = _builder()
	_ground(builder, GROUND)
	builder.ground(&"deep_water")
	var plate: PlaceKitPlate = PlaceKitPlate.new(knobs, _budgets())
	plate.plate(PLATE_ID, builder, Transform3D(Basis.IDENTITY, PLATE_AT), PLATE_PARAMS)
	var after: StringName = builder.current_ground()
	builder.ground(&"stone")
	_rig(builder)
	var problems: PackedStringArray = PackedStringArray()
	var refused: Array[StringName] = PlaceWorldMeasureCheck.kinds_with(PlaceWorldMeasureCheck.GROUND_KINDS_PATH,
			"cannot_stand", problems)
	refused.append_array(PlaceWorldMeasureCheck.kinds_with(PlaceWorldMeasureCheck.GROUND_KINDS_PATH, "wade", problems))
	# Act
	var part: PlacePart = _part(PLATE_ID)
	print("kit_triggers: plate top %.3f m, sinks %.3f m, ground %s; plate %d triangles"
			% [plate.last_top(), -part.poses[PlaceKitPlate.DOWN].origin.y, part.ground_kinds, plate.last_count()])
	# Assert
	assert_eq(problems, PackedStringArray(), "the ground kinds read clean")
	assert_true(refused.has(&"deep_water"), "deep_water is a refused kind")
	assert_eq(part.kind, &"plate", "the part's kind is plate")
	assert_false(part.ground_kinds.is_empty(), "its faces have a ground kind")
	for kind: StringName in part.ground_kinds:
		assert_false(refused.has(kind), "its ground kind '%s' is walkable" % kind)
	assert_eq(after, &"deep_water", "the ground current before is current after")
	assert_almost_eq(part.poses[PlaceKitPlate.DOWN].origin.y, -knobs.plate_sink, 1e-6, "it sinks plate_sink")
	assert_almost_eq(knobs.plate_sink, 0.05, 1e-9, "the shipped sink is 0.05 m")
	var trigger: PlacementInfo = builder.triggers()[0]
	assert_eq([trigger.id, trigger.kind, trigger.data.get("mode")], [PLATE_ID, &"plate", "hold"], "its trigger, mode hold")


# --- the three together --------------------------------------------------------------------------

func test_a_plate_a_lever_and_a_counterweight_sweep_between_their_poses_clear_of_the_cells() -> void:
	# Arrange
	var knobs: PlaceKitMechanismKnobs = _knobs()
	var builder: PlaceBuilder = _builder()
	_ground(builder, GROUND)
	PlaceKitDoor.new(knobs, _budgets()).door(DOOR_ID, builder, Transform3D(Basis.IDENTITY, DOOR_AT), DOOR_PARAMS)
	_lever(builder, LEVER_ID, LEVER_AT, [{"part": DOOR_ID, "pose": "open"}])
	PlaceKitPlate.new(knobs, _budgets()).plate(PLATE_ID, builder, Transform3D(Basis.IDENTITY, PLATE_AT), PLATE_PARAMS)
	PlaceKitLift.new(knobs, _budgets()).lift(LIFT_ID, builder, Transform3D(Basis.IDENTITY, LIFT_AT), LIFT_PARAMS)
	_weight(builder, WEIGHT_ID, WEIGHT_AT, float(LIFT_PARAMS["rise"]))
	_rig(builder)
	var sweep: PlacePartSweep = PlacePartSweep.new(knobs.sweep_step, knobs.sweep_clearance)
	_collision.add_bodies(_world.space)
	# Act
	var lines: PackedStringArray = sweep.check(_parts.parts, _parts.shapes, _world.space, PlaceCollisionBake.LAYER_CHUNK)
	print("kit_triggers: sweep %d steps, none over %.4f m; deepest contact %.4f m"
			% [sweep.steps, sweep.longest_step, sweep.deepest])
	# Assert
	assert_eq(lines, PackedStringArray(), "no part's sweep meets the cells")
	assert_le(sweep.longest_step, knobs.sweep_step, "no point moves more than the sweep step")


# --- lead ruling 6 -------------------------------------------------------------------------------

func test_the_six_mechanism_calls_ids_pass_the_part_id_scan_as_literals_and_fail_otherwise() -> void:
	# Arrange
	var calls: PackedStringArray = PackedStringArray(["lift", "door", "rotating_bridge", "plate", "lever", "counterweight"])
	var good: PackedStringArray = PackedStringArray()
	var bad: PackedStringArray = PackedStringArray()
	for call: String in calls:
		good.append('kit.%s("trig/%s/a", builder, frame, {})' % [call, call])
		good.append('kit.%s(layout.mark_id(&"%s_mark") + "/%s", builder, frame, {})' % [call, call, call])
		bad.append('kit.%s(part_id, builder, frame, {})' % call)
	good.append("_lever(builder)")
	# Act
	var good_lines: PackedStringArray = PartIdScan.scan_text("\n".join(good), "place.gd")
	var bad_lines: PackedStringArray = PartIdScan.scan_text("\n".join(bad), "place.gd")
	# Assert
	assert_eq(good_lines, PackedStringArray(), "literal and mark ids pass the scan")
	assert_eq(bad_lines.size(), calls.size(), "a variable fails each call: %s" % [bad_lines])
	for i: int in mini(bad_lines.size(), calls.size()):
		assert_true(bad_lines[i].contains("place.gd:%d: %s(" % [i + 1, calls[i]]), "line %d names %s: %s"
				% [i + 1, calls[i], bad_lines[i]])


# --- helpers -------------------------------------------------------------------------------------

func _lever(builder: PlaceBuilder, id: String, at: Vector3, drives: Array) -> PlaceKitLever:
	var lever: PlaceKitLever = PlaceKitLever.new(_knobs(), _budgets())
	lever.lever(id, builder, Transform3D(Basis.IDENTITY, at), {"drives": drives, "mode": "toggle"})
	return lever


func _weight(builder: PlaceBuilder, id: String, at: Vector3, drop: float) -> PlaceKitCounterweight:
	var weight: PlaceKitCounterweight = PlaceKitCounterweight.new(_knobs(), _budgets())
	weight.counterweight(id, builder, Transform3D(Basis.IDENTITY, at), {"width": WEIGHT_SIZE.x,
			"height": WEIGHT_SIZE.y, "depth": WEIGHT_SIZE.z, "drop": drop, "partner": LIFT_ID})
	return weight


# Welds, cuts and bakes `builder`'s collision and parts as the bake does, poses taken; a world to
# query in. The cells' bodies are added by each test that queries them.
func _rig(builder: PlaceBuilder) -> void:
	assert_eq(builder.check(), PackedStringArray(), "set-up: built clean, every piece within its budget")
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


func _part(id: String) -> PlacePart:
	for part: PlacePart in _parts.parts:
		if part.id == StringName(id):
			return part
	fail("no part '%s'" % id)
	return PlacePart.new()


# The first of `lines` holding `word`; "" when none does.
func _line_with(lines: PackedStringArray, word: String) -> String:
	for line: String in lines:
		if line.contains(word):
			return line
	return ""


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


func _figures() -> PlaceWorldMeasureCheck.Figures:
	var problems: PackedStringArray = PackedStringArray()
	var figures: PlaceWorldMeasureCheck.Figures = PlaceWorldMeasureCheck.read_figures(
			PlaceWorldMeasureCheck.MOVEMENT_FILE, PlaceWorldMeasureCheck.KNOBS_FILE, problems)
	assert_eq(problems, PackedStringArray(), "Movement's figures read clean")
	return figures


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


func _builder() -> PlaceBuilder:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder(PLACE_SEED)
	builder.room(&"yard", [AABB(Vector3(-20, -10, -30), Vector3(100, 40, 60))] as Array[AABB])
	builder.ground(&"stone")
	return builder
