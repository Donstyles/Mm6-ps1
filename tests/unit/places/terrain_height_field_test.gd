## Place pipeline story 023: authored valley, ridge, pass, basin, cliff and crag shapes make the
## ground's height field over a base, plus seeded slow noise of at most `noise_amp`; noise alone
## cannot make a mountain; one seed answers the same bits in any order, and moving a ridge changes
## the field only within its reach. Shapes are built in code, not read from a baked place.
extends "res://tests/support/test_case.gd"

## The place seed the fields draw from.
const SEED: int = 23
## Another seed, to show the seed matters.
const OTHER_SEED: int = 24
## The base height every field stands on, metres.
const BASE: float = 5.0
## The story's ridge: 200 m long, 30 m high, 40 m wide.
const RIDGE_LONG: float = 200.0
const RIDGE_HEIGHT: float = 30.0
const RIDGE_WIDTH: float = 40.0
## The story's tolerance on the ridge's peak, metres.
const PEAK_TOLERANCE: float = 0.5
## The story's cliff steepness floor, degrees.
const CLIFF_STEEPER_THAN: float = 70.0
## The story's move, metres.
const MOVE: float = 28.0
## A step across a profile, metres.
const FINE: float = 0.02
## Exactly equal, in metres, for shapes with no noise (sums of exact figures).
const EXACT: float = 1e-9


# --- the ridge ----------------------------------------------------------------------------------

func test_a_ridge_200_m_long_peaks_at_30_m_along_its_line_and_falls_to_the_base_at_its_width() -> void:
	var dir: Vector3 = Vector3(0.6, 0.0, 0.8)
	var side: Vector3 = Vector3(0.8, 0.0, -0.6)
	var line: PackedVector3Array = PackedVector3Array([Vector3.ZERO, dir * RIDGE_LONG])
	var field: PlaceHeightField = _field([_shape(&"spine", line, "ridge", RIDGE_WIDTH, RIDGE_HEIGHT, 1.0)])
	var quiet: PlaceHeightField = _field([_shape(&"spine", line, "ridge", RIDGE_WIDTH, RIDGE_HEIGHT, 1.0)], true)

	var worst: float = 0.0
	for s: int in range(0, int(RIDGE_LONG) + 1):
		var at: Vector3 = dir * float(s)
		worst = maxf(worst, absf(field.height(at.x, at.z) - (BASE + RIDGE_HEIGHT)))
	assert_le(worst, PEAK_TOLERANCE, "the peak along the line is 30 m within 0.5 m: worst %s m" % worst)

	var edge_worst: float = 0.0
	var inside_least: float = INF
	for s: int in range(20, int(RIDGE_LONG) - 19, 5):
		for sign_of: float in [-1.0, 1.0]:
			var edge: Vector3 = dir * float(s) + side * (sign_of * RIDGE_WIDTH * 0.5)
			var past: Vector3 = dir * float(s) + side * (sign_of * (RIDGE_WIDTH * 0.5 + 5.0))
			var inside: Vector3 = dir * float(s) + side * (sign_of * (RIDGE_WIDTH * 0.5 - 1.0))
			edge_worst = maxf(edge_worst, absf(quiet.height(edge.x, edge.z) - BASE))
			edge_worst = maxf(edge_worst, absf(quiet.height(past.x, past.z) - BASE))
			inside_least = minf(inside_least, quiet.height(inside.x, inside.z) - BASE)
	assert_le(edge_worst, EXACT, "at and past the width's edge the ridge is the base: %s m off" % edge_worst)
	assert_true(inside_least > 0.0, "a metre inside the edge the ridge still rises: %s m" % inside_least)


# --- the valley and the basin -------------------------------------------------------------------

func test_a_valley_and_a_basin_lower_the_ground_and_the_basin_has_a_flat_floor_of_its_radius() -> void:
	var valley_line: PackedVector3Array = PackedVector3Array([Vector3(-80, 0, 0), Vector3(80, 0, 10)])
	var valley: PlaceHeightField = _field([_shape(&"vale", valley_line, "valley", 30.0, 9.0, 1.0)], true)
	assert_almost_eq(valley.height(0.0, 5.0), BASE - 9.0, EXACT, "the valley's line is 9 m down")
	assert_true(valley.height(0.0, 12.0) < BASE, "inside its width the valley lowers")
	assert_almost_eq(valley.height(0.0, 25.0), BASE, EXACT, "past its width the valley is the base")

	var depth: float = 8.0
	var radius: float = 15.0
	var centre: PackedVector3Array = PackedVector3Array([Vector3(10, 0, -20)])
	var settings: Array = [&"bowl", centre, "basin", 4.0 * radius, depth, 0.5]
	var basin: PlaceHeightField = _field([_shape_of(settings)], true)
	var floor_worst: float = 0.0
	var rim_least: float = INF
	for a: int in 24:
		var turn: float = TAU * a / 24.0
		for r: float in [0.0, 3.0, 7.5, 12.0, radius]:
			var x: float = 10.0 + cos(turn) * r
			var z: float = -20.0 + sin(turn) * r
			floor_worst = maxf(floor_worst, absf(basin.height(x, z) - (BASE - depth)))
		rim_least = minf(rim_least, basin.height(10.0 + cos(turn) * (radius + 1.0),
				-20.0 + sin(turn) * (radius + 1.0)) - (BASE - depth))
	assert_le(floor_worst, EXACT, "the floor is flat to its radius: %s m off" % floor_worst)
	assert_true(rim_least > 0.01, "a metre past the radius the rim rises: %s m" % rim_least)
	assert_almost_eq(basin.height(10.0 + 2.0 * radius, -20.0), BASE, EXACT, "past its width, the base")

	var rolling: PlaceHeightField = _field([_shape_of(settings)])
	var low: float = INF
	var high: float = -INF
	for a: int in 24:
		for r: float in [0.0, 5.0, 10.0, radius]:
			var y: float = rolling.height(10.0 + cos(TAU * a / 24.0) * r, -20.0 + sin(TAU * a / 24.0) * r)
			low = minf(low, y)
			high = maxf(high, y)
	assert_le(high - low, _knobs().noise_amp, "with noise the floor rolls by at most noise_amp")


# --- the pass -----------------------------------------------------------------------------------

func test_a_pass_through_a_ridge_leaves_a_saddle_at_least_3_m_wide_within_max_slope() -> void:
	var knobs: PlaceTerrainKnobs = _knobs()
	var ridge: PlaceTerrainShape = _shape(&"spine", PackedVector3Array([Vector3(-100, 0, 0),
			Vector3(100, 0, 0)]), "ridge", RIDGE_WIDTH, RIDGE_HEIGHT, 1.0)
	var saddle: float = 18.0
	var cut: PlaceTerrainShape = _shape(&"notch", PackedVector3Array([Vector3(0, 0, -30),
			Vector3(0, 0, 30)]), "pass", 12.0, saddle, 0.5)
	var field: PlaceHeightField = _field([ridge, cut])

	assert_almost_eq(field.height(0.0, 0.0), BASE + saddle, knobs.noise_amp, "the saddle is at its height")
	var limit: float = tan(deg_to_rad(knobs.max_slope))
	var steps: int = int(10.0 / FINE)
	var walkable: Array[bool] = []
	for i: int in range(-steps, steps):
		var x: float = i * FINE
		walkable.append(absf(field.height(x + FINE, 0.0) - field.height(x, 0.0)) / FINE <= limit)
	var left: int = steps
	while left > 0 and walkable[left - 1]:
		left -= 1
	var right: int = steps
	while right < walkable.size() and walkable[right]:
		right += 1
	var width: float = (right - left) * FINE
	assert_ge(width, knobs.pass_floor_min, "the saddle is walkable across %s m" % width)
	assert_true(width < RIDGE_WIDTH * 0.5, "the pass's walls rise out of max_slope: %s m" % width)
	assert_le(field.slope_deg(0.0, 0.0), knobs.max_slope, "the cross slope at the saddle's middle")

	var problems: PackedStringArray = PackedStringArray()
	var narrow: PlaceTerrainShape = PlaceTerrainShape.from_settings(&"slot", PackedVector3Array([Vector3.ZERO,
			Vector3(0, 0, 30)]), {"shape": "pass", "width": 4.0, "height": saddle, "falloff": 0.5},
			knobs, _seeds(SEED), problems)
	assert_true(narrow == null, "a pass whose floor is under pass_floor_min is refused")
	assert_eq(problems.size(), 1, "one line: " + str(problems))
	_has(problems, ["'slot'", "floor"])


# --- the cliff ----------------------------------------------------------------------------------

func test_a_cliff_makes_a_step_steeper_than_70_degrees_along_its_line_with_a_lip() -> void:
	var knobs: PlaceTerrainKnobs = _knobs()
	var line: PackedVector3Array = PackedVector3Array([Vector3(-50, 0, 0), Vector3(50, 0, 0)])
	var rise: float = 12.0
	var field: PlaceHeightField = _field([_shape(&"scarp", line, "cliff", 30.0, rise, 0.4)])
	var quiet: PlaceHeightField = _field([_shape(&"scarp", line, "cliff", 30.0, rise, 0.4)], true)

	for x: float in [-20.0, 0.0, 20.0]:
		var steepest: float = 0.0
		var z: float = -3.0
		while z < 10.0:
			var dh: float = absf(field.height(x, z + FINE) - field.height(x, z))
			steepest = maxf(steepest, rad_to_deg(atan(dh / FINE)))
			z += FINE
		assert_true(steepest > CLIFF_STEEPER_THAN, "at x %s the face is %s degrees" % [x, steepest])

	var top: float = quiet.height(0.0, 12.0)
	var crest: float = -INF
	var z_at: float = 0.0
	while z_at < 8.0:
		crest = maxf(crest, quiet.height(0.0, z_at))
		z_at += FINE
	assert_almost_eq(top, BASE + rise, EXACT, "behind the lip the top ground is the cliff's height")
	assert_ge(crest - top, knobs.cliff_lip * 0.9, "the lip stands %s m over the top ground" % (crest - top))
	var edge: float = (rise + knobs.cliff_lip) / tan(deg_to_rad(knobs.cliff_face_deg))
	var behind: float = quiet.height(0.0, edge + knobs.cliff_lip_width * 0.25) - top
	assert_ge(behind, knobs.cliff_lip * 0.5, "the lip is a rim, still %s m up a quarter of its width back" % behind)
	assert_almost_eq(quiet.height(0.0, -2.0), BASE, EXACT, "the low side is the base")
	assert_almost_eq(quiet.height(0.0, 31.0), BASE, EXACT, "past its width the top ground is back to the base")


# --- the crag -----------------------------------------------------------------------------------

func test_a_crag_is_broken_into_seeded_ledges() -> void:
	var knobs: PlaceTerrainKnobs = _knobs()
	var line: PackedVector3Array = PackedVector3Array([Vector3(-40, 0, 0), Vector3(40, 0, 0)])
	var settings: Dictionary = {"shape": "crag", "width": 40.0, "height": 20.0, "falloff": 1.0}
	var problems: PackedStringArray = PackedStringArray()
	var crag: PlaceTerrainShape = PlaceTerrainShape.from_settings(&"tor", line, settings, knobs,
			_seeds(SEED), problems)
	var again: PlaceTerrainShape = PlaceTerrainShape.from_settings(&"tor", line, settings, knobs,
			_seeds(SEED), problems)
	var other: PlaceTerrainShape = PlaceTerrainShape.from_settings(&"tor", line, settings, knobs,
			_seeds(OTHER_SEED), problems)
	assert_eq(problems, PackedStringArray(), "the crags build clean")
	if crag == null or again == null or other == null:
		return

	var levels: PackedFloat64Array = crag.ledges()
	var steps: int = levels.size() - 1
	assert_true(steps >= knobs.crag_ledges_min and steps <= knobs.crag_ledges_max,
			"%d steps, from crag_ledges_min to crag_ledges_max" % steps)
	assert_eq(again.ledges(), levels, "one seed draws the same ledges")
	assert_ne(other.ledges(), levels, "another seed draws other ledges")

	var quiet: PlaceHeightField = _field([crag], true)
	var starts: Array[PackedFloat64Array] = []
	for x: float in [-20.0, -12.0, -4.0, 4.0, 12.0, 20.0]:
		var found: PackedFloat64Array = _tread_starts(quiet, x, levels, 20.0)
		starts.append(found)
		assert_eq(found.size(), steps - 1, "at x %s every ledge between foot and top has a tread" % x)
	var spread: float = 0.0
	for i: int in steps - 1:
		var low: float = INF
		var high: float = -INF
		for found: PackedFloat64Array in starts:
			if i < found.size():
				low = minf(low, found[i])
				high = maxf(high, found[i])
		spread = maxf(spread, high - low)
	assert_true(spread > 0.1, "the ledges' edges are broken, not straight: they move %s m" % spread)

	var same: float = _field([crag], true).height(3.0, 7.0)
	assert_eq(_field([again], true).height(3.0, 7.0), same, "one seed, the same crag")


# --- noise alone --------------------------------------------------------------------------------

func test_with_no_shapes_the_field_ranges_at_most_noise_amp_over_a_kilometre() -> void:
	var knobs: PlaceTerrainKnobs = _knobs()
	var field: PlaceHeightField = _field([])

	var grid: PackedFloat64Array = field.sample_grid(-500.0, -500.0, 4.0, 251, 251)
	var low: float = INF
	var high: float = -INF
	for y: float in grid:
		low = minf(low, y)
		high = maxf(high, y)
	assert_le(high - low, knobs.noise_amp, "range %s m with no shapes" % (high - low))
	assert_ge(high - low, knobs.noise_amp * 0.5, "the ground rolls; it is never a plane: %s m" % (high - low))
	assert_le(absf((high + low) * 0.5 - BASE), knobs.noise_amp * 0.5, "it rolls about the base")


# --- one seed, any order ------------------------------------------------------------------------

func test_one_seed_gives_bit_identical_heights_at_any_query_order() -> void:
	var first: PlaceHeightField = _field(_every_kind(SEED))
	var second: PlaceHeightField = _field(_every_kind(SEED))
	var other: PlaceHeightField = PlaceHeightField.new(_every_kind(OTHER_SEED), _knobs(), BASE, _seeds(OTHER_SEED))
	var points: PackedVector2Array = PackedVector2Array()
	for i: int in 997:
		points.append(Vector2(fmod(i * 37.31, 240.0) - 120.0, fmod(i * 53.77, 200.0) - 100.0))

	var forward: PackedFloat64Array = PackedFloat64Array()
	for p: Vector2 in points:
		forward.append(first.height(p.x, p.y))
	var differs: int = 0
	var mismatched: int = 0
	for k: int in points.size():
		var i: int = (k * 389) % points.size()
		second.height(points[(i + 1) % points.size()].x, 0.0)
		if second.height(points[i].x, points[i].y) != forward[i]:
			mismatched += 1
		var j: int = points.size() - 1 - k
		if first.height(points[j].x, points[j].y) != forward[j]:
			mismatched += 1
		if other.height(points[i].x, points[i].y) != forward[i]:
			differs += 1
	assert_eq(mismatched, 0, "every height is the same bits in reverse, scattered and on a second field")
	assert_true(differs * 2 > points.size(), "another seed moves the ground: %d of %d" % [differs, points.size()])

	var grid: PackedFloat64Array = first.sample_grid(-30.0, -20.0, 1.5, 41, 31)
	var grid_off: int = 0
	for j: int in 31:
		for i: int in 41:
			if grid[j * 41 + i] != first.height(-30.0 + i * 1.5, -20.0 + j * 1.5):
				grid_off += 1
	assert_eq(grid_off, 0, "a grid's heights are the same bits as asking each point")


# --- locality -----------------------------------------------------------------------------------

func test_moving_a_ridge_28_m_changes_the_field_only_inside_its_influence() -> void:
	var here: PackedVector3Array = PackedVector3Array([Vector3(-60, 0, 0), Vector3(20, 0, 10), Vector3(60, 0, 5)])
	var there: PackedVector3Array = PackedVector3Array()
	for p: Vector3 in here:
		there.append(p + Vector3(0, 0, MOVE))
	var far: PackedVector3Array = PackedVector3Array([Vector3(0, 0, 120)])
	var before: PlaceHeightField = _field([_shape(&"spine", here, "ridge", RIDGE_WIDTH, RIDGE_HEIGHT, 1.0),
			_shape(&"bowl", far, "basin", 40.0, 6.0, 0.5)])
	var after: PlaceHeightField = _field([_shape(&"spine", there, "ridge", RIDGE_WIDTH, RIDGE_HEIGHT, 1.0),
			_shape(&"bowl", far, "basin", 40.0, 6.0, 0.5)])

	var a: PackedFloat64Array = before.sample_grid(-110.0, -60.0, 2.0, 111, 111)
	var b: PackedFloat64Array = after.sample_grid(-110.0, -60.0, 2.0, 111, 111)
	var changed_inside: int = 0
	var changed_outside: int = 0
	for j: int in 111:
		for i: int in 111:
			var x: float = -110.0 + i * 2.0
			var z: float = -60.0 + j * 2.0
			if a[j * 111 + i] == b[j * 111 + i]:
				continue
			var reach: float = RIDGE_WIDTH * 0.5 + 0.01
			if _to_line(x, z, here) < reach or _to_line(x, z, there) < reach:
				changed_inside += 1
			else:
				changed_outside += 1
	assert_true(changed_inside > 0, "moving the ridge changes the ground it covers")
	assert_eq(changed_outside, 0, "nothing changes outside its old or new influence")


# --- reading a layout and the knobs -------------------------------------------------------------

func test_a_layouts_line_and_mark_metadata_give_shapes_and_a_bad_setting_fails_by_name() -> void:
	var root: PlaceLayoutRoot = PlaceLayoutRoot.new()
	root.name = &"layout"
	root.place_name = &"memory_hills"
	_add_line(root, &"spine", {"shape": "ridge", "width": 40.0, "height": 30.0, "falloff": 1.0})
	_add_line(root, &"road", {})
	_add_line(root, &"bad_cliff", {"shape": "cliff", "width": "wide", "height": 5.0, "falloff": 0.5})
	var mark: PlaceMark = PlaceMark.make(&"bowl", PlaceMark.Role.ANCHOR)
	mark.set_meta(&"shape", "basin")
	mark.set_meta(&"width", 30.0)
	mark.set_meta(&"height", 4.0)
	mark.set_meta(&"falloff", 0.5)
	mark.position = Vector3(5, 0, 7)
	root.add_child(mark)
	mark.owner = root
	var layout: PlaceLayout = PlaceLayout.from_root(root, "memory")
	root.free()

	var problems: PackedStringArray = PackedStringArray()
	var shapes: Array[PlaceTerrainShape] = PlaceHeightField.shapes_from_layout(layout, _knobs(),
			_seeds(SEED), problems)

	assert_eq(layout.errors(), PackedStringArray(), "the layout reads clean")
	assert_eq(shapes.size(), 2, "the ridge line and the basin mark; the road is not terrain")
	if shapes.size() == 2:
		assert_eq(shapes[0].shape_name, &"spine", "the line first")
		assert_eq(shapes[0].kind, PlaceTerrainShape.Kind.RIDGE, "a ridge")
		assert_almost_eq(shapes[0].height, 30.0, EXACT, "its height from metadata")
		assert_eq(shapes[1].shape_name, &"bowl", "then the mark")
		assert_eq(shapes[1].plan_points(), PackedVector2Array([Vector2(5, 7)]), "at the mark")
	assert_eq(problems.size(), 1, "one line: " + str(problems))
	_has(problems, ["'bad_cliff'", "'width'"])


func test_the_shipped_terrain_knobs_read_clean_and_a_bad_knob_fails_by_name() -> void:
	var problems: PackedStringArray = PackedStringArray()
	var knobs: PlaceTerrainKnobs = PlaceTerrainKnobs.read_file(PlaceTerrainKnobs.FILE, problems)

	assert_eq(problems, PackedStringArray(), "the shipped file reads clean")
	assert_not_null(knobs, "knobs")
	if knobs != null:
		assert_almost_eq(knobs.noise_amp, 0.35, EXACT, "noise_amp starts at 0.35 m")
		assert_almost_eq(knobs.max_slope, 40.0, EXACT, "max_slope is 40 degrees")
		assert_true(knobs.cliff_face_deg > CLIFF_STEEPER_THAN, "a cliff face is steeper than 70 degrees")

	var bad: PackedStringArray = PackedStringArray()
	var row: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(PlaceTerrainKnobs.FILE))
	(row["knobs"] as Dictionary)["cliff_face_deg"] = 30.0
	(row["knobs"] as Dictionary)["noise_octaves"] = 1.5
	assert_true(PlaceTerrainKnobs.from_dict(row, bad) == null, "bad knobs are refused")
	assert_eq(bad.size(), 1, "the whole-number fault stops the cross checks: " + str(bad))
	_has(bad, ["'noise_octaves'"])


# --- helpers ------------------------------------------------------------------------------------

func _knobs() -> PlaceTerrainKnobs:
	var problems: PackedStringArray = PackedStringArray()
	return PlaceTerrainKnobs.read_file(PlaceTerrainKnobs.FILE, problems)


func _seeds(place_seed: int) -> Callable:
	return func(seed_name: StringName) -> int: return StableHash.stream_seed(place_seed, seed_name)


# A field of `shapes` over BASE with the shipped knobs; `quiet` sets the noise to 0, for exact shapes.
func _field(shapes: Array[PlaceTerrainShape], quiet: bool = false) -> PlaceHeightField:
	var knobs: PlaceTerrainKnobs = _knobs()
	if quiet:
		knobs.noise_amp = 0.0
	return PlaceHeightField.new(shapes, knobs, BASE, _seeds(SEED))


func _shape(name_of: StringName, line: PackedVector3Array, word: String, width: float, rise: float,
		falloff: float, place_seed: int = SEED) -> PlaceTerrainShape:
	var problems: PackedStringArray = PackedStringArray()
	var shape: PlaceTerrainShape = PlaceTerrainShape.from_settings(name_of, line, {"shape": word,
			"width": width, "height": rise, "falloff": falloff}, _knobs(), _seeds(place_seed), problems)
	assert_eq(problems, PackedStringArray(), "shape '%s' builds clean" % name_of)
	return shape


func _shape_of(settings: Array) -> PlaceTerrainShape:
	return _shape(settings[0], settings[1], settings[2], settings[3], settings[4], settings[5])


func _every_kind(place_seed: int) -> Array[PlaceTerrainShape]:
	var out: Array[PlaceTerrainShape] = []
	out.append(_shape(&"spine", PackedVector3Array([Vector3(-100, 0, 0), Vector3(100, 0, 20)]), "ridge",
			RIDGE_WIDTH, RIDGE_HEIGHT, 1.0, place_seed))
	out.append(_shape(&"vale", PackedVector3Array([Vector3(-100, 0, 60), Vector3(100, 0, 40)]), "valley",
			30.0, 8.0, 1.0, place_seed))
	out.append(_shape(&"bowl", PackedVector3Array([Vector3(-60, 0, -60)]), "basin", 40.0, 6.0, 0.5, place_seed))
	out.append(_shape(&"scarp", PackedVector3Array([Vector3(20, 0, -80), Vector3(100, 0, -40)]), "cliff",
			30.0, 12.0, 0.4, place_seed))
	out.append(_shape(&"tor", PackedVector3Array([Vector3(-20, 0, -30), Vector3(30, 0, -20)]), "crag",
			30.0, 15.0, 1.0, place_seed))
	out.append(_shape(&"notch", PackedVector3Array([Vector3(0, 0, -30), Vector3(10, 0, 40)]), "pass",
			12.0, 18.0, 0.5, place_seed))
	return out


# Walks out from the crag's line at `x` to `out` metres and returns where each tread between the
# foot and the top starts: a run of 5 samples or more at exactly a ledge level.
func _tread_starts(field: PlaceHeightField, x: float, levels: PackedFloat64Array, out: float) -> PackedFloat64Array:
	var starts: PackedFloat64Array = PackedFloat64Array()
	var rise: float = 20.0
	for i: int in range(levels.size() - 2, 0, -1):
		var want: float = BASE + rise * levels[i]
		var run: int = 0
		var z: float = 0.0
		var first: float = -1.0
		while z < out:
			if absf(field.height(x, z) - want) < EXACT:
				if run == 0:
					first = z
				run += 1
				if run >= 5:
					break
			else:
				run = 0
			z += FINE * 2.5
		if run >= 5:
			starts.append(first)
	return starts


func _to_line(x: float, z: float, line: PackedVector3Array) -> float:
	var best: float = INF
	for i: int in line.size() - 1:
		var a: Vector2 = Vector2(line[i].x, line[i].z)
		var b: Vector2 = Vector2(line[i + 1].x, line[i + 1].z)
		var at: Vector2 = Geometry2D.get_closest_point_to_segment(Vector2(x, z), a, b)
		best = minf(best, at.distance_to(Vector2(x, z)))
	return best


func _add_line(root: Node, name_of: StringName, meta: Dictionary) -> void:
	var line: PlaceLine = PlaceLine.new()
	line.name = name_of
	line.curve = Curve3D.new()
	line.curve.add_point(Vector3(-50, 0, 0))
	line.curve.add_point(Vector3(50, 0, 0))
	for key: String in meta:
		line.set_meta(StringName(key), meta[key])
	root.add_child(line)
	line.owner = root


func _has(lines: PackedStringArray, parts: Array) -> void:
	for line: String in lines:
		var all_in: bool = true
		for part: String in parts:
			if not line.contains(part):
				all_in = false
		if all_in:
			return
	fail("no line holds %s: %s" % [parts, lines])
