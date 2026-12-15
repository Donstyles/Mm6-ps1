## Place pipeline story 025: a layout line with `shape` `road` becomes a flattened strip laid on the
## height field after every other shape, its edges mesh edges, its faces the road's kind, its grade
## held under `road_grade_max` or the bake fails naming the stretch, its shoulders meeting the ground
## with no step, and a segment near the sun's line warned of. Shapes are built in code, not read
## from a baked place; the knobs and budgets are the shipped tool files.
extends "res://tests/support/test_case.gd"

## The place seed the fields draw from.
const SEED: int = 25
## The criteria's tolerances, metres: the strip's width, its centre in plan, a step at its edge.
const WIDTH_TOLERANCE: float = 0.05
const CENTRE_TOLERANCE: float = 0.1
const STEP_TOLERANCE: float = 0.05
## The hill road's strip, metres, and its line: 20.6 degrees off square across the ridge.
const ROAD_WIDTH: float = 4.0
const HILL_FROM: Vector3 = Vector3(-40, 0, -12)
const HILL_TO: Vector3 = Vector3(40, 0, 18)
## The gentle hill (a ridge along z) the road crosses, and the steep one it cannot, metres.
const HILL_WIDTH: float = 60.0
const HILL_HEIGHT: float = 8.0
const STEEP_WIDTH: float = 40.0
const STEEP_HEIGHT: float = 24.0
## The meshed area, metres: whole 2 m squares, inside one cell's borders.
const AREA: Rect2 = Rect2(-48.0, -32.0, 96.0, 64.0)
## The bake's cell, metres.
const CELL_SIZE: float = 64.0
## How far apart the cross sections and edge samples are along the road, metres.
const SECTION_STEP: float = 0.25
## How far either side of a strip edge the field is read for a step, metres.
const STEP_PROBE: float = 0.005
## The step the field's grade is read at along the centre, metres.
const GRADE_STEP: float = 0.25
## The sun test: each segment's bearing as a sun yaw (degrees: 0 north, 90 east), and the yaws.
const BEARINGS: Array[float] = [90.0, 150.0, 90.0]
const NEAR_OFF: float = 10.0
const CLEAR_OFF: float = 25.0
## The sun's pitch, degrees: the warning reads only the yaw.
const SUN_PITCH: float = 30.0


# --- criterion 1: width, centre, kind and grade ---------------------------------------------------

func test_a_road_across_a_hill_holds_its_width_and_centre_takes_its_kind_and_keeps_under_its_grade() -> void:
	# Arrange
	var field: PlaceHeightField = _field([_ridge(HILL_WIDTH, HILL_HEIGHT), _road(&"lane", [HILL_FROM, HILL_TO],
			"flagstone_path")] as Array[PlaceTerrainShape])
	var road: PlaceTerrainRoad = field.roads()[0]
	var half: float = road.half_width()
	# Act
	var mesh: PlaceTerrainMesh = PlaceTerrainMesh.build(field, AREA, [] as Array[PackedVector2Array])
	var builder: PlaceBuilder = _builder()
	builder.terrain(&"spatial_env_baked", &"ground", field, AREA, _budgets(), CELL_SIZE,
			[] as Array[PackedVector2Array], 0.0)
	# Assert: the width and the centre, read across the faces of the road's kind.
	assert_eq(mesh.problems, PackedStringArray(), "the area meshes")
	var edges: Array[PackedVector2Array] = _boundary(mesh, &"flagstone_path")
	assert_true(edges.size() > 100, "the strip is bounded by mesh edges: %d" % edges.size())
	var worst_width: float = 0.0
	var worst_centre: float = 0.0
	var narrowest: float = INF
	var widest: float = 0.0
	var a: float = half + 1.0
	while a < road.shape.length() - half - 1.0:
		var c: Vector2 = road.shape.point_along(a)
		var dir: Vector2 = road.shape.segment_direction(0).normalized()
		var hits: PackedFloat64Array = _crossings(c, Vector2(-dir.y, dir.x), edges)
		if hits.size() < 2:
			fail("the section at %.2f m along finds %d edges" % [a, hits.size()])
			return
		var width: float = hits[hits.size() - 1] - hits[0]
		narrowest = minf(narrowest, width)
		widest = maxf(widest, width)
		worst_width = maxf(worst_width, absf(width - ROAD_WIDTH))
		worst_centre = maxf(worst_centre, absf((hits[hits.size() - 1] + hits[0]) * 0.5))
		a += SECTION_STEP
	assert_le(worst_width, WIDTH_TOLERANCE, "the strip is %s m wide within 0.05 m: worst off %.4f m" % [ROAD_WIDTH, worst_width])
	assert_le(widest - narrowest, WIDTH_TOLERANCE, "its width is constant: %.4f to %.4f m" % [narrowest, widest])
	assert_le(worst_centre, CENTRE_TOLERANCE, "its centre follows the line in plan: worst %.4f m" % worst_centre)
	# The kind: every face whose middle is inside the strip is the road's, and none outside.
	var wrong: PackedStringArray = PackedStringArray()
	var on_road: int = 0
	for t: int in mesh.rim_from:
		var c3: PackedVector3Array = mesh.corners(t)
		var mid: Vector3 = (c3[0] + c3[1] + c3[2]) / 3.0
		var inside: bool = road.shape.line_frame(mid.x, mid.z)[2] < half
		if inside:
			on_road += 1
		if inside != (mesh.kinds[t] == &"flagstone_path") and wrong.size() < 5:
			wrong.append("face %d at %s is %s" % [t, PlaceBuilder.point_text(mid), mesh.kinds[t]])
	assert_eq(wrong, PackedStringArray(), "the faces under the strip, and only those, are flagstone_path")
	assert_true(on_road > 100, "the strip has faces: %d" % on_road)
	# The grade, read on the field along the centre, and the bake.
	var steepest: float = 0.0
	a = 0.0
	while a + GRADE_STEP <= road.shape.length():
		var p: Vector2 = road.shape.point_along(a)
		var q: Vector2 = road.shape.point_along(a + GRADE_STEP)
		var rise: float = absf(field.height(q.x, q.y) - field.height(p.x, p.y))
		steepest = maxf(steepest, rad_to_deg(atan(rise / GRADE_STEP)))
		a += GRADE_STEP
	assert_true(steepest > 10.0, "the road climbs the hill: %.2f degrees" % steepest)
	assert_le(steepest, field.knobs().road_grade_max, "under road_grade_max: %.2f degrees" % steepest)
	assert_eq(builder.check(), PackedStringArray(), "the bake takes it")


func test_a_road_steeper_than_road_grade_max_fails_the_bake_naming_the_road_and_the_stretch() -> void:
	# Arrange
	var field: PlaceHeightField = _field([_ridge(STEEP_WIDTH, STEEP_HEIGHT), _road(&"lane",
			[Vector3(-40, 0, 0), Vector3(40, 0, 0)], "dirt_road")] as Array[PlaceTerrainShape])
	var builder: PlaceBuilder = _builder()
	# Act
	builder.terrain(&"spatial_env_baked", &"ground", field, AREA, _budgets(), CELL_SIZE,
			[] as Array[PackedVector2Array], 0.0)
	# Assert: one line a flank, each naming the road and a stretch on that flank.
	var lines: PackedStringArray = PackedStringArray()
	for line: String in builder.check():
		if line.contains("road '"):
			lines.append(line)
	assert_eq(lines.size(), 2, "one line a flank: %s" % builder.check())
	var pattern: RegEx = RegEx.create_from_string("from (-?[0-9.]+) m to (-?[0-9.]+) m along it")
	var ridge_at: float = 40.0
	var reach: float = STEEP_WIDTH * 0.5 + field.knobs().road_smooth_length * 0.5
	for line: String in lines:
		assert_true(line.contains("road 'lane'") and line.contains("road_grade_max 25"), "names the road: %s" % line)
		var found: RegExMatch = pattern.search(line)
		if not assert_not_null(found, "names the stretch: %s" % line):
			continue
		var start: float = float(found.get_string(1))
		var end: float = float(found.get_string(2))
		assert_true(start < end and start > ridge_at - reach and end < ridge_at + reach,
				"the stretch %.1f to %.1f m lies on the ridge's flank" % [start, end])
		var mid: float = (start + end) * 0.5
		var rise: float = absf(field.height(mid - 40.0 + GRADE_STEP, 0.0) - field.height(mid - 40.0, 0.0))
		assert_true(rad_to_deg(atan(rise / GRADE_STEP)) > field.knobs().road_grade_max,
				"the ground there is steeper than road_grade_max")


# --- criterion 2: the shoulders --------------------------------------------------------------------

func test_the_ground_beside_the_strip_meets_it_with_no_step() -> void:
	# Arrange
	var field: PlaceHeightField = _field([_ridge(HILL_WIDTH, HILL_HEIGHT), _road(&"lane", [HILL_FROM, HILL_TO],
			"dirt_road")] as Array[PlaceTerrainShape])
	var road: PlaceTerrainRoad = field.roads()[0]
	var dir: Vector2 = road.shape.segment_direction(0).normalized()
	var right: Vector2 = Vector2(-dir.y, dir.x)
	# Act
	var worst: float = 0.0
	var worst_at: Vector2 = Vector2.ZERO
	var cut: float = 0.0
	var a: float = 0.0
	while a <= road.shape.length():
		var c: Vector2 = road.shape.point_along(a)
		for side: float in [1.0, -1.0]:
			var edge: Vector2 = c + right * (side * road.half_width())
			var inner: Vector2 = edge - right * (side * STEP_PROBE)
			var outer: Vector2 = edge + right * (side * STEP_PROBE)
			var step: float = absf(field.height(outer.x, outer.y) - field.height(inner.x, inner.y))
			if step > worst:
				worst = step
				worst_at = edge
			var beyond: Vector2 = edge + right * (side * road.reach() - side * road.half_width())
			cut = maxf(cut, absf(field.height(beyond.x, beyond.y) - field.height(edge.x, edge.y)))
		a += SECTION_STEP
	# Assert
	assert_true(cut > 0.2, "the shoulder has ground to blend into: up to %.2f m" % cut)
	assert_le(worst, STEP_TOLERANCE, "no step at the strip's edge: worst %.4f m at %s" % [worst, worst_at])


# --- criterion 3: the sun -------------------------------------------------------------------------

func test_a_road_segment_10_degrees_off_the_sun_warns_naming_it_and_25_degrees_off_does_not() -> void:
	# Arrange: three segments, the middle one on its own bearing.
	var points: Array[Vector3] = [Vector3(-40, 0, -10)]
	for bearing: float in BEARINGS:
		var dir: Vector3 = PlaceLightBake.sun_direction(bearing, 0.0)
		points.append(points[points.size() - 1] + Vector3(dir.x, 0.0, dir.z) * 24.0)
	var field: PlaceHeightField = _field([_road(&"lane", points, "dirt_road")] as Array[PlaceTerrainShape])
	var yaws: Array[float] = [BEARINGS[1] + NEAR_OFF, BEARINGS[1] - NEAR_OFF + 180.0, BEARINGS[1] + CLEAR_OFF,
			BEARINGS[1] - CLEAR_OFF]
	# Act
	var warned: Array[PackedStringArray] = []
	for yaw: float in yaws:
		var builder: PlaceBuilder = _builder()
		builder.terrain(&"spatial_env_baked", &"ground", field, AREA, _budgets(), CELL_SIZE,
				[] as Array[PackedVector2Array], yaw)
		assert_eq(builder.check(), PackedStringArray(), "the road builds at sun yaw %s" % yaw)
		warned.append(builder.warnings())
	# Assert
	for k: int in 2:
		assert_eq(warned[k].size(), 1, "10 degrees off, either way along it, warns once: %s" % warned[k])
		_has(warned[k], ["road 'lane'", "segment 1 ", "10.0 degrees", "sun_road_clear 20"])
	for k: int in [2, 3]:
		assert_eq(warned[k], PackedStringArray(), "25 degrees off does not warn")
	assert_almost_eq(PlaceLightBake.sun_direction(yaws[0], SUN_PITCH).normalized().y, sin(deg_to_rad(SUN_PITCH)), 1e-6,
			"the warning reads the light bake's sun, whose pitch it leaves out")


# --- the road's settings and knobs ----------------------------------------------------------------

func test_a_road_of_another_kind_or_none_is_a_problem_and_a_road_with_no_sun_yaw_is_refused() -> void:
	# Arrange
	var line: PackedVector3Array = PackedVector3Array([HILL_FROM, HILL_TO])
	var problems: PackedStringArray = PackedStringArray()
	# Act
	var earth: PlaceTerrainShape = PlaceTerrainShape.from_settings(&"lane", line, {"shape": "road",
			"width": ROAD_WIDTH, "ground": "earth"}, _knobs(), _seeds(), problems)
	var none: PlaceTerrainShape = PlaceTerrainShape.from_settings(&"track", line, {"shape": "road",
			"width": ROAD_WIDTH}, _knobs(), _seeds(), problems)
	var builder: PlaceBuilder = _builder()
	var made: int = builder.terrain(&"spatial_env_baked", &"ground", _field([_road(&"lane", [HILL_FROM, HILL_TO],
			"dirt_road")] as Array[PlaceTerrainShape]), AREA, _budgets(), CELL_SIZE)
	# Assert
	assert_true(earth == null and none == null, "neither road is made")
	assert_eq(problems.size(), 2, "one line a road: %s" % problems)
	_has(problems, ["'lane'", "'ground' 'earth'", "dirt_road", "flagstone_path"])
	_has(problems, ["'track'", "'ground' is missing"])
	assert_eq(made, 0, "nothing is laid")
	_has(builder.check(), ["'ground'", "roads", "sun_yaw"])


func test_the_road_knobs_read_clean_and_a_bad_side_fails_by_name() -> void:
	# Arrange
	var problems: PackedStringArray = PackedStringArray()
	var row: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(PlaceTerrainKnobs.FILE))
	# Act
	var knobs: PlaceTerrainKnobs = PlaceTerrainKnobs.from_dict(row, problems)
	(row["knobs"] as Dictionary)["road_fall_side"] = 0.5
	var bad: PackedStringArray = PackedStringArray()
	var refused: PlaceTerrainKnobs = PlaceTerrainKnobs.from_dict(row, bad)
	# Assert
	assert_eq(problems, PackedStringArray(), "the shipped file reads clean")
	if assert_not_null(knobs, "knobs"):
		assert_almost_eq(knobs.road_cross_fall, 0.02, 1e-9, "a 2 percent cross-fall")
		assert_almost_eq(knobs.road_grade_max, 25.0, 1e-9, "road_grade_max 25 degrees")
		assert_almost_eq(knobs.sun_road_clear, 20.0, 1e-9, "sun_road_clear 20 degrees")
	assert_null(refused, "a side of 0.5 is refused")
	_has(bad, ["'road_fall_side'", "not 1 or -1"])


# --- helpers ------------------------------------------------------------------------------------

func _knobs() -> PlaceTerrainKnobs:
	return PlaceTerrainKnobs.read_file(PlaceTerrainKnobs.FILE, PackedStringArray())


func _budgets() -> PlaceKitBudgets:
	return PlaceKitBudgets.read_file(PlaceKitBudgets.FILE, PackedStringArray())


func _seeds() -> Callable:
	return func(seed_name: StringName) -> int: return StableHash.stream_seed(SEED, seed_name)


func _field(shapes: Array[PlaceTerrainShape]) -> PlaceHeightField:
	return PlaceHeightField.new(shapes, _knobs(), 0.0, _seeds())


# A ridge along z through x 0.
func _ridge(width: float, rise: float) -> PlaceTerrainShape:
	var problems: PackedStringArray = PackedStringArray()
	var shape: PlaceTerrainShape = PlaceTerrainShape.from_settings(&"hill", PackedVector3Array([Vector3(0, 0, -60),
			Vector3(0, 0, 60)]), {"shape": "ridge", "width": width, "height": rise, "falloff": 1.0}, _knobs(),
			_seeds(), problems)
	assert_eq(problems, PackedStringArray(), "the ridge builds clean")
	return shape


func _road(name_of: StringName, points: Array, kind: String) -> PlaceTerrainShape:
	var problems: PackedStringArray = PackedStringArray()
	var shape: PlaceTerrainShape = PlaceTerrainShape.from_settings(name_of, PackedVector3Array(points),
			{"shape": "road", "width": ROAD_WIDTH, "ground": kind}, _knobs(), _seeds(), problems)
	assert_eq(problems, PackedStringArray(), "the road builds clean")
	return shape


func _builder() -> PlaceBuilder:
	var builder: PlaceBuilder = PlaceBuilder.new(SEED, Color(0, 0, 0, 0), PlaceBuilderFixtures.ground_kinds(),
			PlaceBuilderFixtures.knobs())
	builder.room(&"outside", [AABB(Vector3(-50, -20, -34), Vector3(100, 80, 68))] as Array[AABB],
			Color(0, 0, 0, 0), true)
	return builder


# Every ground edge with a face of `kind` on one side and a face of another kind on the other, in plan.
func _boundary(mesh: PlaceTerrainMesh, kind: StringName) -> Array[PackedVector2Array]:
	var sides: Dictionary[Vector2i, Vector2i] = {}
	for t: int in mesh.rim_from:
		var on: bool = mesh.kinds[t] == kind
		for k: int in 3:
			var p: int = mesh.triangles[t * 3 + k]
			var q: int = mesh.triangles[t * 3 + (k + 1) % 3]
			var key: Vector2i = Vector2i(mini(p, q), maxi(p, q))
			var count: Vector2i = sides.get(key, Vector2i.ZERO)
			sides[key] = count + (Vector2i(1, 0) if on else Vector2i(0, 1))
	var out: Array[PackedVector2Array] = []
	for key: Vector2i in sides:
		if sides[key].x > 0 and sides[key].y > 0:
			var p3: Vector3 = mesh.positions[key.x]
			var q3: Vector3 = mesh.positions[key.y]
			out.append(PackedVector2Array([Vector2(p3.x, p3.z), Vector2(q3.x, q3.z)]))
	return out


# Where the line through `c` along `across` meets each edge, as distances along `across`, sorted.
func _crossings(c: Vector2, across: Vector2, edges: Array[PackedVector2Array]) -> PackedFloat64Array:
	var out: PackedFloat64Array = PackedFloat64Array()
	for edge: PackedVector2Array in edges:
		var hit: Variant = Geometry2D.line_intersects_line(c, across, edge[0], edge[1] - edge[0])
		if hit == null:
			continue
		var at: Vector2 = hit
		var t: float = (at - edge[0]).dot(edge[1] - edge[0]) / (edge[1] - edge[0]).length_squared()
		if t >= -1e-9 and t <= 1.0 + 1e-9 and absf((at - c).dot(across)) < ROAD_WIDTH:
			out.append((at - c).dot(across))
	out.sort()
	return out


func _has(lines: PackedStringArray, parts: Array) -> void:
	for line: String in lines:
		var all_in: bool = true
		for part: String in parts:
			if not line.contains(part):
				all_in = false
		if all_in:
			return
	fail("no line holds %s: %s" % [parts, lines])
