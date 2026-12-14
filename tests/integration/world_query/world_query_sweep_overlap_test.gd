## World queries story 010: `sweep` stops an upright cylinder short of what it meets, leaving out
## one part if asked, and only `overlap` says what a cylinder stands inside (ADR-0010 Decision 2,
## Guidelines 2 and 3, Validation 1). The space is a scratch `World3D` with server static
## trimesh bodies: a wall chunk 2 m along +x, a part box between, two part boxes side by side, and
## a body-only wall on layer 3; parts entered in a real `MoverRegistry`. No floor: a rest info
## answers the nearest thing within its margin, so a floor under the feet would answer first.
## Every RID is freed in `after_each`.
extends "res://tests/support/test_case.gd"

## The party's cylinder (Movement rule 1).
const RADIUS: float = 0.4
const HEIGHT: float = 1.8
## Part ids. `door_b` is entered before `door_a` on purpose.
const GATE: StringName = &"gate"
const DOOR_A: StringName = &"door_a"
const DOOR_B: StringName = &"door_b"
## A second pair whose bodies are made in `part_id` order (the engine answered the first pair in
## the reverse of the order its bodies were made; probed), so one of the two pairs comes unsorted.
const DOOR_C: StringName = &"door_c"
const DOOR_D: StringName = &"door_d"
## The near face of the gate and of the wall, along +x.
const GATE_FACE: float = 0.6
const WALL_FACE: float = 2.0
## The safe fraction leaves the cylinder short of a face, and no further short than this.
const SHORT_MAX: float = 0.01

var _space: ScratchSpace
var _registry: MoverRegistry
var _query: PhysicsWorldQuery
var _hit: SweepHit
var _parts: Array[StringName] = []
var _wall: RID
var _side_wall: RID


func before_each() -> void:
	_space = ScratchSpace.new()
	var logger: Log = Log.new(RecordingLogSink.new())
	_registry = MoverRegistry.new(ClockView.new(), 4.0, logger)
	_wall = _space.add_trimesh(ScratchSpace.box_faces(Vector3(WALL_FACE, -1.0, -3.0),
			Vector3(2.5, 3.0, 3.0)), ScratchSpace.LAYER_CHUNK)
	var gate: RID = _space.add_trimesh(ScratchSpace.box_faces(Vector3(GATE_FACE, 0.0, -0.5),
			Vector3(1.0, 2.0, 0.5)), ScratchSpace.LAYER_PART)
	var door_b: RID = _space.add_trimesh(ScratchSpace.box_faces(Vector3(5.0, 0.0, -0.5),
			Vector3(5.4, 2.0, 0.5)), ScratchSpace.LAYER_PART)
	var door_a: RID = _space.add_trimesh(ScratchSpace.box_faces(Vector3(5.4, 0.0, -0.5),
			Vector3(5.8, 2.0, 0.5)), ScratchSpace.LAYER_PART)
	var door_c: RID = _space.add_trimesh(ScratchSpace.box_faces(Vector3(8.0, 0.0, -0.5),
			Vector3(8.4, 2.0, 0.5)), ScratchSpace.LAYER_PART)
	var door_d: RID = _space.add_trimesh(ScratchSpace.box_faces(Vector3(8.4, 0.0, -0.5),
			Vector3(8.8, 2.0, 0.5)), ScratchSpace.LAYER_PART)
	_side_wall = _space.add_trimesh(ScratchSpace.box_faces(Vector3(-5.0, -1.0, 3.0),
			Vector3(0.0, 3.0, 3.2)), ScratchSpace.LAYER_WALL)
	var registrar: PartRegistrar = _registry.registrar()
	registrar.add_part(GATE, gate, Transform3D.IDENTITY)
	registrar.add_part(DOOR_B, door_b, Transform3D.IDENTITY)
	registrar.add_part(DOOR_A, door_a, Transform3D.IDENTITY)
	registrar.add_part(DOOR_D, door_d, Transform3D.IDENTITY)
	registrar.add_part(DOOR_C, door_c, Transform3D.IDENTITY)
	_query = PhysicsWorldQuery.new()
	_query.setup(_space.world, _registry, null, null,
			CollisionKnobs.from_row(CollisionData.knobs()), logger)
	_hit = SweepHit.new()
	_parts.clear()


func after_each() -> void:
	_query = null
	_space.free_all()


# Sweeps the party's cylinder from a zeroed counter.
func _sweep(feet: Vector3, motion: Vector3, mask: int, exclude: StringName = &"") -> void:
	_query.reset_query_counts()
	_query.sweep(feet, motion, RADIUS, HEIGHT, mask, exclude, _hit)


# Where the cylinder's leading side (+x) ends after a sweep along +x.
func _lead_x(feet: Vector3, motion: Vector3) -> float:
	return feet.x + motion.x * _hit.fraction + RADIUS


# --- AC 1: sweep -------------------------------------------------------------------------------

func test_sweep_along_x_answers_the_part_short_of_it_with_a_rest_info_normal() -> void:
	var motion: Vector3 = Vector3(3.0, 0.0, 0.0)
	_sweep(Vector3.ZERO, motion, WorldQuery.MASK_BODY)
	var lead: float = _lead_x(Vector3.ZERO, motion)

	assert_true(_hit.hit, "the part is met")
	assert_eq(_hit.kind, WorldQuery.HitKind.PART, "kind PART")
	assert_eq(_hit.part_id, GATE, "its part_id")
	assert_true(lead < GATE_FACE, "the cylinder stops short of the box (lead %f)" % lead)
	assert_ge(lead, GATE_FACE - SHORT_MAX, "and not far short")
	assert_le(_hit.normal.x, -0.9, "the rest info's normal faces back along the sweep")
	assert_almost_eq(_hit.point.x, GATE_FACE, SHORT_MAX * 2.0, "the contact on the box's face")
	assert_eq(_query.cast_queries, 1, "one cast")
	assert_eq(_query.rest_queries, 1, "one rest info")
	assert_eq(_query.engine_queries(), 2, "nothing else")


func test_sweep_excluding_the_part_answers_the_wall_and_the_next_sweep_meets_the_part_again() -> void:
	var motion: Vector3 = Vector3(3.0, 0.0, 0.0)
	_sweep(Vector3.ZERO, motion, WorldQuery.MASK_BODY, GATE)
	var kind: WorldQuery.HitKind = _hit.kind
	var part_id: StringName = _hit.part_id
	var lead: float = _lead_x(Vector3.ZERO, motion)
	var queries: int = _query.engine_queries()

	_sweep(Vector3.ZERO, motion, WorldQuery.MASK_BODY)

	assert_eq(kind, WorldQuery.HitKind.STATIC, "excluding the part: the wall")
	assert_eq(part_id, &"", "no part id")
	assert_true(lead < WALL_FACE, "short of the wall (lead %f)" % lead)
	assert_ge(lead, WALL_FACE - SHORT_MAX, "and not far short")
	assert_eq(queries, 2, "one cast and one rest info")
	assert_eq(_hit.part_id, GATE, "the exclusion was cleared in its own call")


func test_sweep_starting_inside_the_part_passes_it_to_the_wall() -> void:
	var feet: Vector3 = Vector3(0.8, 0.0, 0.0)
	var motion: Vector3 = Vector3(3.0, 0.0, 0.0)
	_sweep(feet, motion, WorldQuery.MASK_BODY)
	var lead: float = _lead_x(feet, motion)

	assert_true(_hit.hit, "the wall is met")
	assert_eq(_hit.kind, WorldQuery.HitKind.STATIC, "the wall, not the part it started in")
	assert_true(lead < WALL_FACE, "short of the wall (lead %f)" % lead)
	assert_ge(lead, WALL_FACE - SHORT_MAX, "and past the part")


func test_sweep_stands_the_cylinder_on_its_feet_so_one_above_the_part_passes_over_it() -> void:
	_sweep(Vector3(0.0, 2.05, 0.0), Vector3(3.0, 0.0, 0.0), WorldQuery.MASK_BODY)

	assert_true(_hit.hit, "the wall is met")
	assert_eq(_hit.kind, WorldQuery.HitKind.STATIC, "over the 2 m part, to the wall")
	assert_ge(_lead_x(Vector3(0.0, 2.05, 0.0), Vector3(3.0, 0.0, 0.0)), WALL_FACE - SHORT_MAX,
			"stopped at the wall, not at the part below")


func test_sweep_that_meets_nothing_is_whole_with_one_cast_and_no_rest_info() -> void:
	_sweep(Vector3.ZERO, Vector3(-3.0, 0.0, 0.0), WorldQuery.MASK_BODY)

	assert_false(_hit.hit, "nothing met")
	assert_eq(_hit.fraction, 1.0, "the whole motion is safe")
	assert_eq(_hit.part_id, &"", "no part")
	assert_eq(_query.cast_queries, 1, "one cast")
	assert_eq(_query.rest_queries, 0, "no rest info on a miss")


func test_sweep_keeps_to_its_mask_mask_world_passes_the_body_only_wall() -> void:
	var feet: Vector3 = Vector3(-1.5, 0.0, 0.0)
	var motion: Vector3 = Vector3(0.0, 0.0, 5.0)
	_sweep(feet, motion, WorldQuery.MASK_WORLD)
	var world_hit: bool = _hit.hit

	_sweep(feet, motion, WorldQuery.MASK_BODY)

	assert_false(world_hit, "MASK_WORLD passes the layer 3 wall")
	assert_true(_hit.hit, "MASK_BODY meets it")
	assert_eq(_hit.kind, WorldQuery.HitKind.STATIC, "a wall is not a part")
	assert_true(feet.z + motion.z * _hit.fraction + RADIUS < 3.0, "short of the wall")


func test_sweep_record_reused_after_a_hit_is_reset_by_a_miss() -> void:
	_sweep(Vector3.ZERO, Vector3(3.0, 0.0, 0.0), WorldQuery.MASK_BODY)

	_sweep(Vector3.ZERO, Vector3(-3.0, 0.0, 0.0), WorldQuery.MASK_BODY)

	assert_false(_hit.hit, "a miss")
	assert_eq(_hit.normal, Vector3.ZERO, "normal cleared")
	assert_eq(_hit.part_id, &"", "part id cleared")
	assert_eq(_hit.kind, WorldQuery.HitKind.STATIC, "kind reset")


# --- AC 2: overlap -----------------------------------------------------------------------------

func test_overlap_across_two_parts_answers_both_sorted_by_part_id_in_one_query() -> void:
	_parts.append(&"stale")
	_query.reset_query_counts()

	var overlapping: bool = _query.overlap(Vector3(5.4, 0.1, 0.0), RADIUS, HEIGHT,
			WorldQuery.MASK_BODY, _parts)

	assert_true(overlapping, "it stands inside both")
	assert_eq(_parts, [DOOR_A, DOOR_B] as Array[StringName], "part_id order, each once")
	assert_eq(_query.overlap_queries, 1, "one engine query")
	assert_eq(_query.engine_queries(), 1, "nothing else")


func test_overlap_low_across_a_second_pair_answers_each_part_once_in_part_id_order() -> void:
	var overlapping: bool = _query.overlap(Vector3(8.4, 0.001, 0.0), RADIUS, HEIGHT,
			WorldQuery.MASK_BODY, _parts)

	assert_true(overlapping, "it stands inside both")
	assert_eq(_parts, [DOOR_C, DOOR_D] as Array[StringName], "part_id order, each once")


func test_overlap_in_a_chunk_is_true_with_no_parts() -> void:
	_parts.append(&"stale")

	var overlapping: bool = _query.overlap(Vector3(2.2, 0.0, -2.0), RADIUS, HEIGHT,
			WorldQuery.MASK_BODY, _parts)

	assert_true(overlapping, "inside the wall chunk")
	assert_eq(_parts, [] as Array[StringName], "no part, the list cleared")


func test_overlap_in_the_open_or_outside_its_mask_is_false() -> void:
	var open: bool = _query.overlap(Vector3(-3.0, 0.0, 0.0), RADIUS, HEIGHT,
			WorldQuery.MASK_BODY, _parts)
	var masked: bool = _query.overlap(Vector3(2.2, 0.0, -2.0), RADIUS, HEIGHT,
			WorldQuery.MASK_PARTS, _parts)

	assert_false(open, "nothing there")
	assert_false(masked, "the chunk is not in MASK_PARTS")
	assert_eq(_parts, [] as Array[StringName], "no parts")


# --- Guideline 2: one shape and its parameters per cylinder size --------------------------------

func test_one_cylinder_is_kept_per_size_and_reused() -> void:
	for i: int in 3:
		_query.sweep(Vector3.ZERO, Vector3(3.0, 0.0, 0.0), RADIUS, HEIGHT, WorldQuery.MASK_BODY,
				&"", _hit)
		_query.overlap(Vector3(-3.0, 0.0, 0.0), RADIUS, HEIGHT, WorldQuery.MASK_BODY, _parts)
	var one_size: int = _query.cylinder_sizes()

	_query.sweep(Vector3.ZERO, Vector3(3.0, 0.0, 0.0), 0.5, 1.0, WorldQuery.MASK_BODY, &"", _hit)

	assert_eq(one_size, 1, "one size seen: one cylinder")
	assert_eq(_query.cylinder_sizes(), 2, "a second size: a second cylinder")


func test_up_cast_fraction_is_one_motion_cast_with_no_rest_info_and_the_sweeps_safe_fraction() -> void:
	# Story 026b: under the wall chunk's underside (y -1), and clear of everything.
	var under: Vector3 = Vector3(2.25, -3.5, 0.0)
	_sweep(under, Vector3.UP, WorldQuery.MASK_BODY)
	var swept: float = _hit.fraction
	_query.reset_query_counts()

	var fraction: float = _query.up_cast_fraction(under, 1.0, RADIUS, HEIGHT, WorldQuery.MASK_BODY)

	assert_true(_hit.hit, "set-up: the sweep meets the underside")
	assert_almost_eq(fraction, swept, 0.000001, "the sweep's own safe fraction")
	assert_true(fraction > 0.7 - SHORT_MAX and fraction <= 0.7, "0.7 m of 1.0 to the underside, got %f" % fraction)
	assert_eq(_query.cast_queries, 1, "one motion cast")
	assert_eq(_query.rest_queries, 0, "no rest info")
	assert_eq(_query.engine_queries(), 1, "1 engine query, as Decision 3 counts it")

	_query.reset_query_counts()
	assert_eq(_query.up_cast_fraction(Vector3(20.0, 0.0, 20.0), 1.0, RADIUS, HEIGHT,
			WorldQuery.MASK_BODY), 1.0, "clear: the whole rise")
	assert_eq(_query.engine_queries(), 1, "one motion cast when clear")
