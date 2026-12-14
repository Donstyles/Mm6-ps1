## World queries story 008: `WorldQuery` is whole (five questions, three masks, the records) and
## `FakeWorldQuery` answers from scripted planes, boxes and parts by plain arithmetic and counts
## each kind of call (ADR-0010 Decisions 1 and 2, Key Interfaces; ADR-0005: every base has a
## fake).
extends "res://tests/support/test_case.gd"

const TOLERANCE: float = 0.00001
const RADIUS: float = 0.4
const HEIGHT: float = 1.8

var _query: FakeWorldQuery


func before_each() -> void:
	_query = FakeWorldQuery.new()
	_query.add_plane(Plane(Vector3.UP, 0.0), &"grass")
	_query.add_box(AABB(Vector3(1.5, 0.0, -0.5), Vector3.ONE), &"stone")


func test_the_masks_are_the_records() -> void:
	assert_eq(WorldQuery.MASK_PARTS, 2)
	assert_eq(WorldQuery.MASK_WORLD, 3)
	assert_eq(WorldQuery.MASK_BODY, 7)


func test_each_question_answers_by_arithmetic_and_is_counted_once() -> void:
	var ray: RayHit = RayHit.new()
	var sweep: SweepHit = SweepHit.new()
	var parts: Array[StringName] = []
	var ground: GroundHit = GroundHit.new()

	var ray_hit: bool = _query.ray(Vector3(0, 2, 0), Vector3(0, -2, 0), WorldQuery.MASK_WORLD, ray)
	var swept: bool = _query.sweep(Vector3(0, 0.01, 0), Vector3(3, 0, 0), RADIUS, HEIGHT,
			WorldQuery.MASK_BODY, &"", sweep)
	var inside: bool = _query.overlap(Vector3(2, 0.1, 0), 0.2, 0.5, WorldQuery.MASK_BODY, parts)
	var found: bool = _query.ground_at(Vector3(0, 1, 0), 1.0, -1.0, 0.0, Vector3.RIGHT, ground)

	assert_true(ray_hit)
	assert_true(ray.hit)
	assert_eq(ray.kind, WorldQuery.HitKind.STATIC)
	assert_almost_eq(ray.fraction, 0.5, TOLERANCE)
	assert_eq(ray.normal, Vector3.UP)
	assert_eq(ray.ground_kind, &"grass")
	assert_true(swept)
	var contact: float = 1.1 / 3.0
	assert_true(sweep.fraction < contact, "the safe fraction stops short of the contact (%f)" % sweep.fraction)
	assert_ge(sweep.fraction, contact - 0.01)
	assert_almost_eq(sweep.point.x, 1.5, TOLERANCE)
	assert_eq(sweep.normal, Vector3.LEFT)
	assert_true(inside)
	assert_eq(parts, [] as Array[StringName], "a box is not a part")
	assert_true(found)
	assert_true(ground.found)
	assert_almost_eq(ground.height, 0.0, TOLERANCE)
	assert_eq(ground.normal, Vector3.UP)
	assert_false(ground.by_gap)
	assert_eq([_query.rays, _query.sweeps, _query.overlaps, _query.grounds], [1, 1, 1, 1])


func test_a_cylinder_meets_a_box_corner_round_not_square() -> void:
	var query: FakeWorldQuery = FakeWorldQuery.new()
	query.add_box(AABB(Vector3(1, 0, 1), Vector3.ONE))
	var out: SweepHit = SweepHit.new()

	assert_true(query.sweep(Vector3(0, 0.01, 0), Vector3(2, 0, 2), RADIUS, HEIGHT, WorldQuery.MASK_BODY, &"", out))
	var contact: float = (1.0 - RADIUS / sqrt(2.0)) / 2.0
	assert_true(out.fraction < contact)
	assert_ge(out.fraction, contact - 0.01, "a square body would stop at 0.3")
	assert_almost_eq(out.point.x, 1.0, TOLERANCE)
	assert_almost_eq(out.point.z, 1.0, TOLERANCE)


func test_a_sweep_starting_inside_passes_and_only_overlap_tells() -> void:
	var out: SweepHit = SweepHit.new()
	var parts: Array[StringName] = []

	assert_false(_query.sweep(Vector3(2, 0.1, 0), Vector3(0.1, 0, 0), 0.2, 0.5, WorldQuery.MASK_BODY, &"", out))
	assert_almost_eq(out.fraction, 1.0, TOLERANCE)
	assert_true(_query.overlap(Vector3(2, 0.1, 0), 0.2, 0.5, WorldQuery.MASK_BODY, parts))


func test_a_part_answers_as_a_part_with_its_id_and_ground_kind() -> void:
	_query.add_part(&"door", AABB(Vector3(-1, 0, 2), Vector3(2, 2, 0.2)), &"wood")
	var out: RayHit = RayHit.new()

	assert_true(_query.ray(Vector3(0, 1, 0), Vector3(0, 1, 4), WorldQuery.MASK_WORLD, out))
	assert_eq(out.kind, WorldQuery.HitKind.PART)
	assert_eq(out.part_id, &"door")
	assert_eq(out.ground_kind, &"wood")
	assert_almost_eq(out.fraction, 0.5, TOLERANCE)
	assert_eq(out.normal, Vector3.FORWARD)
	assert_false(out.started_inside)


func test_masks_choose_what_answers() -> void:
	_query.add_box(AABB(Vector3(-0.5, 0, 3), Vector3(1, 1, 0.2)), &"", 3)
	var ray: RayHit = RayHit.new()
	var sweep: SweepHit = SweepHit.new()

	assert_false(_query.ray(Vector3(0, 0.5, 0), Vector3(0, 0.5, 4), WorldQuery.MASK_WORLD, ray),
			"an edge wall stops no ray")
	assert_true(_query.sweep(Vector3(0, 0.01, 0), Vector3(0, 0, 4), RADIUS, HEIGHT, WorldQuery.MASK_BODY, &"", sweep),
			"an edge wall stops a body")
	assert_false(_query.ray(Vector3(3, 0.5, 0), Vector3(1, 0.5, 0), WorldQuery.MASK_PARTS, ray),
			"MASK_PARTS sees no chunk")


func test_overlap_lists_parts_sorted_and_a_sweep_leaves_out_the_one_excluded() -> void:
	_query.add_part(&"lift_b", AABB(Vector3(-4.5, 0, -0.5), Vector3.ONE))
	_query.add_part(&"lift_a", AABB(Vector3(-4.2, 0, -0.5), Vector3.ONE))
	var parts: Array[StringName] = []
	var out: SweepHit = SweepHit.new()

	assert_true(_query.overlap(Vector3(-3.8, 0.1, 0), 0.4, 1.0, WorldQuery.MASK_BODY, parts))
	assert_eq(parts, [&"lift_a", &"lift_b"] as Array[StringName])
	assert_true(_query.sweep(Vector3(-2, 0.01, 0), Vector3(-4, 0, 0), RADIUS, HEIGHT, WorldQuery.MASK_BODY, &"lift_a", out))
	assert_eq(out.part_id, &"lift_b", "the excluded part is left out")
	assert_eq(out.kind, WorldQuery.HitKind.PART)


func test_a_ray_starting_inside_a_box_hits_at_its_start() -> void:
	var out: RayHit = RayHit.new()

	assert_true(_query.ray(Vector3(2, 0.5, 0), Vector3(2, 0.5, 3), WorldQuery.MASK_WORLD, out))
	assert_almost_eq(out.fraction, 0.0, TOLERANCE)
	assert_true(out.started_inside)


func test_a_miss_clears_a_reused_record() -> void:
	_query.add_part(&"door", AABB(Vector3(-1, 0, 2), Vector3(2, 2, 0.2)), &"wood")
	var out: RayHit = RayHit.new()
	_query.ray(Vector3(0, 1, 0), Vector3(0, 1, 4), WorldQuery.MASK_WORLD, out)

	assert_false(_query.ray(Vector3(0, 1, 0), Vector3(0, 1, -4), WorldQuery.MASK_WORLD, out))
	assert_false(out.hit)
	assert_eq(out.part_id, &"")
	assert_eq(out.point, Vector3(0, 1, 0))


func test_scripted_ground_cell_state_and_fall_out_height() -> void:
	var scripted: GroundHit = GroundHit.new()
	scripted.found = true
	scripted.height = 0.3
	scripted.by_gap = true
	_query.ground_script = scripted
	_query.cell = WorldQuery.CellState.LOADING
	_query.fall_out = -50.0
	var out: GroundHit = GroundHit.new()

	assert_true(_query.ground_at(Vector3.ZERO, 1.0, -1.0, 0.2, Vector3.RIGHT, out))
	assert_true(out.by_gap)
	assert_almost_eq(out.height, 0.3, TOLERANCE)
	assert_eq(_query.cell_state(Vector3.ZERO), WorldQuery.CellState.LOADING)
	assert_almost_eq(_query.fall_out_height(), -50.0, TOLERANCE)
	assert_eq(_query.grounds, 1)
	assert_eq(_query.cell_asks, 1)


func test_ground_hit_copy_from_copies_every_field() -> void:
	var from: GroundHit = GroundHit.new()
	from.found = true
	from.kind = WorldQuery.HitKind.PART
	from.point = Vector3(1, 2, 3)
	from.height = 2.0
	from.normal = Vector3.UP
	from.ground_kind = &"mud"
	from.part_id = &"raft"
	from.face_index = 7
	from.by_gap = true
	var into: GroundHit = GroundHit.new()

	into.copy_from(from)

	for property: Dictionary in from.get_property_list():
		if int(property["usage"]) & PROPERTY_USAGE_SCRIPT_VARIABLE:
			assert_eq(into.get(property["name"]), from.get(property["name"]), property["name"])


func test_a_seam_stops_a_sweep_starting_at_it_but_not_one_leaving_or_starting_away() -> void:
	var seam: Vector3 = Vector3(0, 0.4, 0)
	var ghost: Vector3 = Vector3(-0.866, 0, 0.5).normalized()
	_query.add_seam(seam, ghost)
	var out: SweepHit = SweepHit.new()

	var stopped: bool = _query.sweep(seam + Vector3(0, 0, -0.0009), Vector3(0, 0, -0.1), RADIUS,
			HEIGHT, WorldQuery.MASK_BODY, &"", out)
	var stopped_fraction: float = out.fraction
	var stopped_normal: Vector3 = out.normal
	var leaving: bool = _query.sweep(seam, ghost * 0.002, RADIUS, HEIGHT, WorldQuery.MASK_BODY, &"", out)
	var away: bool = _query.sweep(seam + ghost * 0.002, Vector3(0, 0, -0.1), RADIUS, HEIGHT,
			WorldQuery.MASK_BODY, &"", out)

	assert_true(stopped, "a sweep starting within 1 mm of the seam meets the ghost")
	assert_eq(stopped_fraction, 0.0)
	assert_true(stopped_normal.distance_to(ghost) < TOLERANCE, "with the seam's normal")
	assert_false(leaving, "a cast leaving along the ghost's normal passes it")
	assert_false(away, "a sweep starting 2 mm off the seam passes it")
	assert_eq(_query.sweep_motions.size(), 3, "every sweep is logged")


func test_the_gap_rule_casts_the_along_pair_then_the_across_pair() -> void:
	var gaps: FakeWorldQuery = FakeWorldQuery.new()
	gaps.add_box(AABB(Vector3(-5, -1, -5), Vector3(5, 1, 10)), &"stone")
	gaps.add_box(AABB(Vector3(0.3, -1, -5), Vector3(5, 1.1, 10)), &"earth")
	var out: GroundHit = GroundHit.new()

	var along: bool = gaps.ground_at(Vector3(0.15, 0.5, 0), 0.5, -0.5, 0.4, Vector3(2, 0, 0), out)
	var along_rays: int = gaps.ground_rays

	assert_true(along, "a 0.3 m gap under the middle is ground by the along pair")
	assert_true(out.by_gap)
	assert_almost_eq(out.height, 0.1, TOLERANCE, "the higher hit of the pair")
	assert_eq(out.ground_kind, &"earth")
	assert_eq(along_rays, 3, "the middle ray and one pair")

	gaps.ground_rays = 0
	var across: bool = gaps.ground_at(Vector3(0.15, 0.5, 0), 0.5, -0.5, 0.4, Vector3(0, 0, 1), out)
	assert_true(across, "moving along the gap, the across pair spans it")
	assert_eq(gaps.ground_rays, 4, "the middle ray, the along pair's first miss, the across pair")

	gaps.ground_rays = 0
	var still: bool = gaps.ground_at(Vector3(0.15, 0.5, 0), 0.5, -0.5, 0.4, Vector3.UP, out)
	assert_true(still, "no flat part reads as -Z: the across pair then spans x")
	assert_eq(gaps.ground_rays, 4)

	gaps.ground_rays = 0
	var none: bool = gaps.ground_at(Vector3(0.15, 0.5, 0), 0.5, -0.5, 0.0, Vector3(1, 0, 0), out)
	assert_false(none, "no gap rule at gap_radius 0")
	assert_eq(gaps.ground_rays, 1)


func test_a_wide_gap_is_not_ground_and_costs_three_rays() -> void:
	var gaps: FakeWorldQuery = FakeWorldQuery.new()
	gaps.add_box(AABB(Vector3(-5, -1, -5), Vector3(5, 1, 10)))
	gaps.add_box(AABB(Vector3(0.9, -1, -5), Vector3(5, 1, 10)))
	var out: GroundHit = GroundHit.new()

	assert_false(gaps.ground_at(Vector3(0.45, 0.5, 0), 0.5, -0.5, 0.4, Vector3(1, 0, 0), out))
	assert_false(out.found)
	assert_eq(gaps.ground_rays, 3, "each pair stops at its first miss")


func test_a_bounded_plane_answers_only_inside_its_bounds() -> void:
	var ramp: FakeWorldQuery = FakeWorldQuery.new()
	var normal: Vector3 = Vector3(-0.6, 0.8, 0)
	ramp.add_plane(Plane(normal, 0.0), &"stone", 1, AABB(Vector3(0, -1, -1), Vector3(2, 3, 2)))
	var out: GroundHit = GroundHit.new()

	assert_true(ramp.ground_at(Vector3(1, 5, 0), 5, -5, 0.0, Vector3.ZERO, out), "inside: the plane")
	assert_almost_eq(out.height, 0.75, TOLERANCE)
	assert_false(ramp.ground_at(Vector3(3, 5, 0), 5, -5, 0.0, Vector3.ZERO, out), "outside: nothing")


func test_a_sweep_onto_a_sloped_plane_reports_the_contact_at_the_rim() -> void:
	# Party movement story 006, lead ruling 2: the contact is where the cylinder touches (its
	# lowest rim on the uphill side), not the middle line's point projected onto the plane.
	var slope: FakeWorldQuery = FakeWorldQuery.new()
	var normal: Vector3 = Vector3(-sin(PI / 4.0), cos(PI / 4.0), 0)
	slope.add_plane(Plane(normal, 0.0), &"stone")
	var out: SweepHit = SweepHit.new()

	assert_true(slope.sweep(Vector3(0, 2, 0), Vector3(0, -3, 0), RADIUS, HEIGHT, WorldQuery.MASK_BODY, &"", out))

	assert_almost_eq(out.point.x, RADIUS, TOLERANCE, "the uphill rim's x")
	assert_almost_eq(out.point.y, RADIUS, TOLERANCE, "the uphill rim's height")


func test_up_cast_fraction_answers_the_safe_fraction_under_a_roof_and_1_when_clear() -> void:
	# Story 026b: the motion-only up cast. Each is also logged and counted as a sweep straight up.
	_query.add_box(AABB(Vector3(-1.0, 3.0, -1.0), Vector3(2.0, 1.0, 2.0)))

	var clear: float = _query.up_cast_fraction(Vector3.ZERO, 0.4, 0.4, 1.8, WorldQuery.MASK_BODY)
	var roofed: float = _query.up_cast_fraction(Vector3.ZERO, 2.0, 0.4, 1.8, WorldQuery.MASK_BODY)

	assert_eq(clear, 1.0, "clear: the whole rise")
	assert_almost_eq(roofed, 0.6 - _query.skin / 2.0, 0.000001, "1.2 of 2.0 m, less the skin")
	assert_eq(_query.up_casts, 2, "two up casts")
	assert_eq(_query.up_sweeps(), 2, "logged as sweeps straight up")
	assert_eq(_query.sweeps, 2, "and counted as sweeps")
