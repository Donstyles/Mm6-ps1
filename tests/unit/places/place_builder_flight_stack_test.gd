## A worn flight in stacked rooms (place pipeline story 091): the clearance check does not read a
## flight's own treads as lying under each other, its ends never pass its run, a flight tucked on its
## open side leaves no slit against the mass, a flight that holds its back line never passes its
## back tuck (story 044 ruling 12), and the builder's check names a flight with too little head room.
extends "res://tests/support/test_case.gd"

const SHADER: StringName = &"spatial_env_baked"
const FOOT: Vector3 = Vector3(20.0, 0.0, 5.0)
const RISE: float = 4.0
const STEPS: int = 13
const GOING: float = 0.45
## A going the clearance check's 0.25 m sample grid divides exactly, so in the `unworn` row (no
## spread) every tread joint lies on sample points, the case story 090 ruling 20 fixed.
const GRID_GOING: float = 0.5
const WIDTH: float = 2.0
const WALKABLE_Y: float = 0.5
const NEAR: float = 1e-4
const SEEDS: Array[int] = [1, 2, 3, 7]
const ROWS: Array[StringName] = [&"kept", &"unworn"]
## The rows whose wander and dirt can carry a point toward the wall (story 044 ruling 12).
const WANDER_ROWS: Array[StringName] = [&"kept", &"yielding"]
## The second flight of the stacked pair stands this far over the first, with this rise.
const STACK_LIFT: float = 1.5
const STACK_RISE: float = 1.2
const STACK_STEPS: int = 4
## How far either side of the mass's face the tucked flight's walked treads are looked for, metres.
const SLIT_LOOK: float = 0.02
## The lintel over the head tread: too low (story 090's 2.1 m), and clear.
const LOW_LINTEL: float = 2.1
const CLEAR_LINTEL: float = 2.6


func test_a_flight_climbing_to_a_loft_is_not_read_as_passing_under_itself() -> void:
	for row: StringName in ROWS:
		# Arrange: the joint between the loft layer's lowest tread and the yard layer's highest falls
		# on the clearance check's sample grid, as story 090's flight's did.
		var builder: PlaceBuilder = _builder(_row(row), 7)
		builder.stair(SHADER, &"flight", FOOT, Vector3.RIGHT, RISE, STEPS, GRID_GOING, WIDTH, Vector3.BACK)
		var errors: PackedStringArray = PackedStringArray()
		var lines: PackedStringArray = PackedStringArray()
		# Act
		PlaceRouteGraph.clearance(builder.triangles(), PackedFloat64Array([0.0, RISE]), errors, lines)
		# Assert
		assert_eq(builder.errors(), PackedStringArray(), "row %s: the flight is built" % row)
		assert_eq(errors, PackedStringArray(), "row %s: no tread of the flight reads as lying over another" % row)


func test_two_flights_stacked_one_over_the_other_are_still_checked() -> void:
	# Arrange
	var builder: PlaceBuilder = _builder(PlaceBuilderFixtures.wear_knobs(), 7)
	_flight(builder, &"low", FOOT, STACK_RISE, STACK_STEPS)
	_flight(builder, &"high", FOOT + Vector3.UP * STACK_LIFT, STACK_RISE, STACK_STEPS)
	var errors: PackedStringArray = PackedStringArray()
	var lines: PackedStringArray = PackedStringArray()
	# Act
	PlaceRouteGraph.clearance(builder.triangles(), PackedFloat64Array([0.0, STACK_LIFT]), errors, lines)
	# Assert
	var named: bool = false
	for line: String in errors:
		named = named or (line.contains("stair #1") and line.contains("stair #2"))
	assert_true(named, "the low flight under the high one is a clearance fault: %s" % [errors])


func test_a_flights_ends_never_pass_its_run_under_any_wear_row() -> void:
	# A flight built with `ends_cut` (story 091 ruling 7), as one with a floor cut at its ends is.
	for row: StringName in ROWS:
		for place_seed: int in SEEDS:
			# Arrange
			var builder: PlaceBuilder = _builder(_row(row), place_seed)
			# Act
			builder.stair(SHADER, &"flight", FOOT, Vector3.RIGHT, RISE, STEPS, GOING, WIDTH, Vector3.BACK, false, true)
			var run: float = _sum(builder.wear_record(&"flight")["goings"])
			# Assert
			var least: float = INF
			var most: float = -INF
			for t: BuilderTriangle in _made_by(builder, &"stair"):
				for p: Vector3 in [t.a, t.b, t.c]:
					least = minf(least, p.x - FOOT.x)
					most = maxf(most, p.x - FOOT.x)
			assert_eq(builder.errors(), PackedStringArray(), "row %s seed %d: the flight is built" % [row, place_seed])
			assert_true(least >= -NEAR, "row %s seed %d: nothing stands before the foot (%.4f m)" % [row, place_seed, least])
			assert_true(most <= run + NEAR, "row %s seed %d: nothing passes the run %.3f m (%.4f m)" % [row, place_seed, run, most])


func test_a_flight_holding_its_back_line_never_passes_its_back_tuck_under_kept_or_yielding() -> void:
	# A flight built with `ends_cut` and `back_held`, as a tower's or a keep's is (story 044 ruling 12).
	for row: StringName in WANDER_ROWS:
		var knobs: PlaceWearKnobs = _row(row)
		for place_seed: int in SEEDS:
			# Arrange
			var builder: PlaceBuilder = _builder(knobs, place_seed)
			var back_line: float = FOOT.z + WIDTH * 0.5
			# Act
			builder.stair(SHADER, &"flight", FOOT, Vector3.RIGHT, RISE, STEPS, GOING, WIDTH, Vector3.BACK, false,
					true, true)
			# Assert: no point, walked or drawn, lies past the back line and its tuck (the wall is +z).
			var most: float = -INF
			var walked_most: float = -INF
			for t: BuilderTriangle in _made_by(builder, &"stair"):
				for p: Vector3 in [t.a, t.b, t.c]:
					most = maxf(most, p.z - back_line)
					if t.walked_only:
						walked_most = maxf(walked_most, p.z - back_line)
			assert_eq(builder.errors(), PackedStringArray(), "row %s seed %d: the flight is built" % [row, place_seed])
			assert_true(walked_most <= knobs.back_tuck + NEAR,
					"row %s seed %d: no walked point passes the back tuck %.3f m (%.4f m)"
					% [row, place_seed, knobs.back_tuck, walked_most])
			assert_true(most <= knobs.back_tuck + NEAR, "row %s seed %d: no point passes the back tuck %.3f m (%.4f m)"
					% [row, place_seed, knobs.back_tuck, most])


func test_a_flight_tucked_on_its_open_side_leaves_no_slit_against_the_mass() -> void:
	for row: StringName in ROWS:
		for place_seed: int in SEEDS:
			# Arrange
			var builder: PlaceBuilder = _builder(_row(row), place_seed)
			# Act
			_flight(builder, &"flight", FOOT, RISE, STEPS, true)
			var goings: PackedFloat64Array = builder.wear_record(&"flight")["goings"]
			# Assert: over every tread, the walked flight runs on past the mass's face (z = foot - half).
			assert_eq(builder.errors(), PackedStringArray(), "row %s seed %d: the flight is built" % [row, place_seed])
			var walked: Array[BuilderTriangle] = _walkable_walked(builder)
			var u: float = 0.0
			for i: int in STEPS:
				var middle: float = FOOT.x + u + goings[i] * 0.5
				u += goings[i]
				for side: float in [SLIT_LOOK, -SLIT_LOOK]:
					var q: Vector2 = Vector2(middle, FOOT.z - WIDTH * 0.5 + side)
					assert_true(_covers(walked, q), "row %s seed %d: tread %d's walked top reaches %s"
							% [row, place_seed, i, q])


func test_a_flight_under_a_low_lintel_fails_the_check_naming_the_flight_and_the_height() -> void:
	# Arrange
	var builder: PlaceBuilder = _builder(PlaceBuilderFixtures.wear_knobs(), 7)
	_flight(builder, &"cellar_flight", FOOT, RISE, STEPS)
	# Act
	_lintel(builder, RISE + LOW_LINTEL)
	var problems: PackedStringArray = builder.check()
	# Assert
	var line: String = ""
	for p: String in problems:
		if p.contains("cellar_flight"):
			line = p
	assert_true(line.contains("stair 'cellar_flight'"), "the check names the flight: %s" % [problems])
	assert_true(line.contains("2.30 m"), "and the clear height it needs: %s" % line)
	assert_true(line.contains("quad #1"), "and the call over it: %s" % line)


func test_a_flight_under_a_clear_lintel_passes_the_check() -> void:
	# Arrange
	var builder: PlaceBuilder = _builder(PlaceBuilderFixtures.wear_knobs(), 7)
	_flight(builder, &"cellar_flight", FOOT, RISE, STEPS)
	# Act
	_lintel(builder, RISE + CLEAR_LINTEL)
	# Assert
	assert_eq(builder.check(), PackedStringArray(), "a lintel 2.6 m over the head tread leaves room")


# --- helpers --------------------------------------------------------------------------------------

func _builder(knobs: PlaceWearKnobs, place_seed: int) -> PlaceBuilder:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder(place_seed)
	builder.room(&"outside", [AABB(Vector3(-50, -50, -50), Vector3(100, 100, 100))] as Array[AABB],
			Color(0, 0, 0, 0), true)
	builder.ground(&"stone")
	builder.set_wear(knobs)
	return builder


# A flight rising along +x from `foot`, its wall toward +z.
func _flight(builder: PlaceBuilder, flight_name: StringName, foot: Vector3, rise: float, steps: int,
		tucked: bool = false) -> int:
	return builder.stair(SHADER, flight_name, foot, Vector3.RIGHT, rise, steps, GOING, WIDTH, Vector3.BACK, tucked)


# The shipped file's row `row_name`, with the fixture's climb and agent height.
func _row(row_name: StringName) -> PlaceWearKnobs:
	var problems: PackedStringArray = PackedStringArray()
	var knobs: PlaceWearKnobs = PlaceWearKnobs.read_file(PlaceWearKnobs.FILE, row_name, problems)
	assert_eq(problems, PackedStringArray(), "row %s reads" % row_name)
	return knobs


# A solid ceiling facing down at `y`, over the flight's last two treads and on past its head.
func _lintel(builder: PlaceBuilder, y: float) -> void:
	var x0: float = FOOT.x + GOING * (STEPS - 2)
	var x1: float = FOOT.x + GOING * STEPS + 1.0
	var z0: float = FOOT.z - WIDTH
	var z1: float = FOOT.z + WIDTH
	builder.quad(SHADER, Vector3(x0, y, z0), Vector3(x1, y, z0), Vector3(x1, y, z1), Vector3(x0, y, z1), Vector3.DOWN)


func _made_by(builder: PlaceBuilder, call_name: StringName) -> Array[BuilderTriangle]:
	var out: Array[BuilderTriangle] = []
	for t: BuilderTriangle in builder.triangles():
		if t.call_name == call_name:
			out.append(t)
	return out


func _walkable_walked(builder: PlaceBuilder) -> Array[BuilderTriangle]:
	var out: Array[BuilderTriangle] = []
	for t: BuilderTriangle in builder.triangles():
		if t.walked_only and t.facing().y > WALKABLE_Y:
			out.append(t)
	return out


func _covers(triangles: Array[BuilderTriangle], q: Vector2) -> bool:
	for t: BuilderTriangle in triangles:
		if Geometry2D.point_is_inside_triangle(q, Vector2(t.a.x, t.a.z), Vector2(t.b.x, t.b.z), Vector2(t.c.x, t.c.z)):
			return true
	return false


static func _sum(values: PackedFloat64Array) -> float:
	var total: float = 0.0
	for v: float in values:
		total += v
	return total
