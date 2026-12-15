## Place pipeline story 050, lead ruling 1: a part's poses are baked data on `PlacePart`, `rest` the
## identity; `builder.pose` records a move in the place's space and the part bake turns it into the
## part's own frame; the way between two poses is a screw (a door swings about its hinge); the
## swept box covers every pose and the way between; a part with no pose keeps story 069's box. And
## the mechanism knobs read clean from the shipped file and refuse a bad row.
extends "res://tests/support/test_case.gd"

## Figures compared to a tenth of a millimetre.
const TOLERANCE: float = 0.0001
## A door slab 1 m wide, 2 m high, 0.1 m thick, its hinge at its -x front edge.
const SLAB: AABB = AABB(Vector3(-0.5, 0.0, -0.05), Vector3(1.0, 2.0, 0.1))
const HINGE: Vector3 = Vector3(-0.5, 0.0, 0.05)


func test_the_way_between_two_poses_swings_about_the_hinge_and_keeps_every_point_on_its_circle() -> void:
	# Arrange
	var swing: Transform3D = _about(HINGE, -PI * 0.5)
	var free_edge: Vector3 = Vector3(0.5, 1.0, 0.05)
	# Act
	var ends: Array[Transform3D] = [PlacePart.pose_between(Transform3D.IDENTITY, swing, 0.0),
			PlacePart.pose_between(Transform3D.IDENTITY, swing, 1.0)]
	var middle: Transform3D = PlacePart.pose_between(Transform3D.IDENTITY, swing, 0.5)
	# Assert
	assert_true(ends[0].is_equal_approx(Transform3D.IDENTITY), "the way starts at the first pose")
	assert_true(ends[1].is_equal_approx(swing), "and ends at the second: %s" % ends[1])
	assert_true((middle * HINGE).is_equal_approx(HINGE), "the hinge stays put half way: %s" % (middle * HINGE))
	var flat: Vector3 = middle * free_edge - HINGE
	var flat_radius: float = Vector2(free_edge.x - HINGE.x, free_edge.z - HINGE.z).length()
	assert_almost_eq(Vector2(flat.x, flat.z).length(), flat_radius, TOLERANCE, "the free edge stays on its circle about the hinge")


func test_a_lifts_climb_is_a_straight_slide_and_its_way_length_is_the_rise() -> void:
	# Arrange
	var part: PlacePart = _part(AABB(Vector3(-1, -0.1, -1), Vector3(2, 2.5, 2)), Transform3D(Basis.IDENTITY, Vector3(10, 0, 4)))
	var up: Transform3D = Transform3D(Basis.IDENTITY, Vector3(0, 4, 0))
	# Act
	var half: Transform3D = PlacePart.pose_between(Transform3D.IDENTITY, up, 0.5)
	var length: float = part.way_length(Transform3D.IDENTITY, up)
	# Assert
	assert_true(half.is_equal_approx(Transform3D(Basis.IDENTITY, Vector3(0, 2, 0))), "half way is half the rise: %s" % half)
	assert_almost_eq(length, 4.0, TOLERANCE, "the way's length is the rise")


func test_a_turns_way_length_bounds_the_farthest_corners_arc() -> void:
	# Arrange
	var part: PlacePart = _part(SLAB, Transform3D.IDENTITY)
	var swing: Transform3D = _about(HINGE, -PI * 0.5)
	var farthest: float = 0.0
	for i: int in 8:
		var offset: Vector3 = SLAB.get_endpoint(i) - HINGE
		farthest = maxf(farthest, Vector2(offset.x, offset.z).length())
	# Act
	var length: float = part.way_length(Transform3D.IDENTITY, swing)
	# Assert
	assert_almost_eq(length, farthest * PI * 0.5, TOLERANCE, "the quarter arc of the farthest corner")


func test_the_swept_box_of_a_posed_part_holds_every_point_of_the_way() -> void:
	# Arrange
	var part: PlacePart = _part(SLAB, Transform3D(Basis.IDENTITY, Vector3(3, 0, -2)))
	part.poses = {PlacePart.REST: Transform3D.IDENTITY, &"open": _about(HINGE, -PI * 0.5)} as Dictionary[StringName, Transform3D]
	# Act
	var swept: AABB = part.swept_box()
	# Assert
	var outside: int = 0
	for k: int in 201:
		var at: Transform3D = part.rest_transform * PlacePart.pose_between(Transform3D.IDENTITY, part.poses[&"open"], k / 200.0)
		for i: int in 8:
			if not swept.grow(1e-5).has_point(at * SLAB.get_endpoint(i)):
				outside += 1
	assert_eq(outside, 0, "no corner of 201 samples lies outside %s" % swept)
	assert_true(swept.size.z > SLAB.size.x, "it reaches out over the swing: %s" % swept)


func test_a_part_with_no_pose_keeps_the_rest_box_joined_with_its_travel() -> void:
	# Arrange
	var part: PlacePart = _part(SLAB, Transform3D(Basis.IDENTITY, Vector3(3, 0, -2)))
	part.travel = Vector3(0, 2, 0)
	# Act
	var swept: AABB = part.swept_box()
	# Assert
	var rest: AABB = part.rest_transform * SLAB
	assert_eq(swept, rest.merge(AABB(rest.position + part.travel, rest.size)), "story 069's box")
	assert_eq(part.pose_names(), [] as Array[StringName], "and no poses")


func test_builder_pose_is_turned_into_the_parts_own_frame_by_the_part_bake() -> void:
	# Arrange
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder()
	builder.room(&"hall", [AABB(Vector3(-10, -1, -10), Vector3(20, 10, 20))] as Array[AABB])
	builder.part("hall/door/a", &"door")
	builder.box(&"spatial_env_baked", Vector3(2, 0, 1), Vector3(3, 2, 1.1), true, 0.0)
	builder.end_part()
	var move: Transform3D = _about(Vector3(2, 0, 1.1), -PI * 0.5)
	builder.pose("hall/door/a", &"open", move)
	var bake: PlacePartBake = PlacePartBake.new("hall", builder.parts(), builder.triangles(),
			PlaceBuilderFixtures.ground_kinds(), [] as Array[StringName])
	bake.parts[0].rest_transform = Transform3D(Basis.IDENTITY, Vector3(2.5, 0, 1.05))
	# Act
	bake.take_poses(builder.pose_moves())
	# Assert
	var part: PlacePart = bake.parts[0]
	assert_eq(builder.check(), PackedStringArray(), "built clean")
	assert_eq(part.pose_names(), [&"open", PlacePart.REST] as Array[StringName], "rest and open")
	assert_eq(part.poses[PlacePart.REST], Transform3D.IDENTITY, "rest is the identity")
	var corner: Vector3 = Vector3(3, 2, 1)
	var local: Vector3 = part.rest_transform.affine_inverse() * corner
	assert_true((part.rest_transform * part.poses[&"open"] * local).is_equal_approx(move * corner),
			"the body at rest_transform * pose stands where the move puts it")


func test_builder_pose_refuses_rest_a_repeat_an_unknown_part_and_a_scale() -> void:
	# Arrange
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder()
	builder.room(&"hall", [AABB(Vector3(-10, -1, -10), Vector3(20, 10, 20))] as Array[AABB])
	builder.part("hall/lift/a", &"lift")
	builder.box(&"spatial_env_baked", Vector3(0, 0, 0), Vector3(1, 0.2, 1), true, 0.0)
	builder.end_part()
	# Act
	builder.pose("hall/lift/a", PlacePart.REST, Transform3D.IDENTITY)
	builder.pose("hall/lift/a", &"up", Transform3D(Basis.IDENTITY, Vector3(0, 3, 0)))
	builder.pose("hall/lift/a", &"up", Transform3D(Basis.IDENTITY, Vector3(0, 4, 0)))
	builder.pose("hall/lift/b", &"up", Transform3D.IDENTITY)
	builder.pose("hall/lift/a", &"big", Transform3D(Basis.IDENTITY.scaled(Vector3(2, 2, 2)), Vector3.ZERO))
	# Assert
	var errors: PackedStringArray = builder.errors()
	assert_eq(errors.size(), 4, "four refusals: %s" % [errors])
	assert_eq(builder.pose_moves()[&"hall/lift/a"].size(), 1, "only the first 'up' is kept")
	var named: String = "\n".join(errors)
	for word: String in ["rest", "twice", "not started", "scales"]:
		assert_true(named.contains(word), "a refusal says '%s': %s" % [word, named])


func test_the_shipped_mechanism_knobs_read_clean_and_a_bad_row_is_refused_by_field() -> void:
	# Arrange
	var problems: PackedStringArray = PackedStringArray()
	var bad_problems: PackedStringArray = PackedStringArray()
	# Act
	var knobs: PlaceKitMechanismKnobs = PlaceKitMechanismKnobs.read_file(PlaceKitMechanismKnobs.FILE, problems)
	var row: Dictionary = {}
	for field: StringName in PlaceKitMechanismKnobs.fields():
		row[String(field)] = knobs.get(field) if knobs != null else 1.0
	row["door_swing"] = 200.0
	var bad: PlaceKitMechanismKnobs = PlaceKitMechanismKnobs.from_dict(row, bad_problems)
	row["spare"] = 1.0
	var spare_problems: PackedStringArray = PackedStringArray()
	PlaceKitMechanismKnobs.from_dict(row, spare_problems)
	# Assert
	assert_eq(problems, PackedStringArray(), "the shipped file reads clean")
	assert_not_null(knobs, "and gives knobs")
	assert_null(bad, "a bad row gives none")
	assert_true("\n".join(bad_problems).contains("'door_swing'"), "the swing over a half turn is named: %s" % [bad_problems])
	assert_true("\n".join(spare_problems).contains("'spare'"), "an unknown field is named: %s" % [spare_problems])


func _part(box: AABB, rest: Transform3D) -> PlacePart:
	var part: PlacePart = PlacePart.new()
	part.id = &"test/part"
	part.local_box = box
	part.rest_transform = rest
	return part


func _about(point: Vector3, angle: float) -> Transform3D:
	return Transform3D(Basis.IDENTITY, point) * Transform3D(Basis(Vector3.UP, angle), Vector3.ZERO) \
			* Transform3D(Basis.IDENTITY, -point)
