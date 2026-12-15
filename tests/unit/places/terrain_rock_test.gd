## Place pipeline story 028: rock is large chunky faceted masses and cliff faces, seeded, flat-shaded,
## with a walkable ledge where a trail runs (`PlaceRock`, `tools/place/terrain/rock.gd`).
##
## Criterion 1: one seed gives the same triangles bit for bit, another differs, and every facet is a
## plane within 1e-3 m. Criterion 2: a mass has at least 8 facets whose every edge turns more than
## 20 degrees, and over its budget the bake fails naming it. Criterion 3: along a trail the cliff
## leaves a ledge at least 1.0 m wide with risers under 0.4 m, read by casting straight down onto the
## laid triangles. The `small` class's path along the ledge on the baked fixture and the facets'
## collision on both faces are proved in `tests/integration/places/terrain_rock_bake_test.gd`.
extends "res://tests/support/test_case.gd"

## The place seeds a mass is laid with, since one seed could pass by luck.
const SEEDS: Array[int] = [7, 11, 404, 2424, 90210]
## The mass every check lays: its mark, size and planes.
const AT: Vector3 = Vector3(2.0, 0.0, -3.0)
const SIZE: Vector3 = Vector3(6.0, 3.0, 4.5)
const FACETS: int = 12
## Criterion 1's planarity, metres, and criterion 2's least turn and facet count.
const PLANAR: float = 1e-3
const TURN_DEG: float = 20.0
const FACETS_LEAST: int = 8
## Two corners nearer than this, metres, are one corner when facets are matched along an edge.
const SAME: float = 1e-4
## The cliff criterion 3 lays: its line (west to east, so its face looks south, +z), height and
## trail (drawn 0.9 m behind the line, climbing 2 m).
const LINE: PackedVector3Array = [Vector3(0, 0, 0), Vector3(16, 0, 0)]
const HEIGHT: float = 5.0
const TRAIL: PackedVector3Array = [Vector3(0, 0.3, -0.9), Vector3(16, 2.3, -0.9)]
## Criterion 3's figures: the ledge's least width and the highest riser, metres.
const LEDGE_LEAST: float = 1.0
const RISER_UNDER: float = 0.4
## How the ledge is read: stations along the line, samples across it, the line the risers are read
## on (the trail's own), and a tread's least normal y.
const ALONG_STEP: float = 0.25
const ACROSS_STEP: float = 0.05
const ACROSS_FROM: float = 1.0
const ACROSS_TO: float = -5.0
const MID_LEDGE: float = -0.9
const RISER_STEP: float = 0.05
const FLAT_Y: float = 0.99
## Where a downward ray starts and how far it reaches.
const RAY_TOP: float = 50.0


# --- criterion 1: seeded, bit-identical, planar facets ---------------------------------------------

func test_a_rock_mass_is_bit_identical_on_rebuild_and_differs_under_another_seed() -> void:
	# Arrange
	var first: PlaceBuilder = _builder(7)
	var again: PlaceBuilder = _builder(7)
	var other: PlaceBuilder = _builder(11)
	# Act
	_rock(first).rock_mass(&"boulder", AT, SIZE, FACETS)
	_rock(again).rock_mass(&"boulder", AT, SIZE, FACETS)
	_rock(other).rock_mass(&"boulder", AT, SIZE, FACETS)
	# Assert
	assert_true(first.triangles().size() > 0, "the mass is laid")
	assert_eq(_corners(again), _corners(first), "the same seed lays the same triangles, bit for bit")
	assert_ne(_corners(other), _corners(first), "another seed lays another mass")


func test_a_cliff_is_bit_identical_on_rebuild_and_differs_under_another_seed() -> void:
	# Arrange
	var first: PlaceBuilder = _builder(7)
	var again: PlaceBuilder = _builder(7)
	var other: PlaceBuilder = _builder(11)
	# Act
	_rock(first).cliff_face(&"crags", LINE, HEIGHT, TRAIL)
	_rock(again).cliff_face(&"crags", LINE, HEIGHT, TRAIL)
	_rock(other).cliff_face(&"crags", LINE, HEIGHT, TRAIL)
	# Assert
	assert_true(first.triangles().size() > 0, "the cliff is laid")
	assert_eq(_corners(again), _corners(first), "the same seed lays the same cliff, bit for bit")
	assert_ne(_corners(other), _corners(first), "another seed lays another cliff")


func test_every_facet_of_a_mass_and_a_cliff_is_planar_within_1e_3() -> void:
	for place_seed: int in SEEDS:
		# Arrange
		var builder: PlaceBuilder = _builder(place_seed)
		var rock: PlaceRock = _rock(builder)
		var worst: float = 0.0
		var facets: int = 0
		# Act
		for k: int in 2:
			if k == 0:
				rock.rock_mass(&"boulder", AT, SIZE, FACETS)
			else:
				rock.cliff_face(&"crags", LINE, HEIGHT, TRAIL)
			for f: int in rock.laid_facets().size():
				var points: PackedVector3Array = rock.laid_facets()[f]
				var n: Vector3 = rock.laid_normals()[f]
				facets += 1
				for p: Vector3 in points:
					worst = maxf(worst, absf(n.dot(p - points[0])))
		# Assert
		assert_true(facets > 0, "seed %d: facets are laid" % place_seed)
		assert_le(worst, PLANAR, "seed %d: every facet is planar within 1e-3 m (worst %.6f m)" % [place_seed, worst])
		assert_eq(builder.check(), PackedStringArray(), "seed %d: laid clean" % place_seed)


func test_every_rock_triangle_is_kind_rock_solid_and_lies_in_a_facet_of_its_call() -> void:
	# Arrange
	var builder: PlaceBuilder = _builder(7)
	var rock: PlaceRock = _rock(builder)
	# Act
	var made: int = rock.rock_mass(&"boulder", AT, SIZE, FACETS)
	# Assert
	var fans: int = 0
	for points: PackedVector3Array in rock.laid_facets():
		fans += points.size()
	assert_eq(made, builder.triangles().size(), "the count returned is the triangles laid")
	assert_true(made <= fans and made >= fans - rock.laid_facets().size(), "each facet is one fan round its middle: %d of %d" % [made, fans])
	for t: BuilderTriangle in builder.triangles():
		assert_eq(t.ground_kind, &"rock", "every face is of kind rock")
		assert_true(t.solid, "every face collides")
		assert_eq(t.shader, PlaceRock.SHADER, "every face is drawn by the baked environment shader")
		var within: bool = false
		for f: int in rock.laid_facets().size():
			var plane: Plane = Plane(rock.laid_normals()[f], rock.laid_facets()[f][0])
			if absf(plane.distance_to(t.a)) < PLANAR and absf(plane.distance_to(t.b)) < PLANAR \
					and absf(plane.distance_to(t.c)) < PLANAR:
				within = true
				break
		assert_true(within, "a triangle at %s lies in a facet's plane" % t.a)


# --- criterion 2: chunky facets, held to a budget ------------------------------------------------

func test_a_rock_mass_has_at_least_8_facets_whose_every_edge_turns_more_than_20_degrees() -> void:
	for place_seed: int in SEEDS:
		# Arrange
		var builder: PlaceBuilder = _builder(place_seed)
		var rock: PlaceRock = _rock(builder)
		# Act
		rock.rock_mass(&"boulder", AT, SIZE, FACETS)
		var sharp: int = _sharp_facets(rock)
		# Assert
		assert_ge(sharp, FACETS_LEAST, "seed %d: %d facets turn over 20 degrees at every edge" % [place_seed, sharp])


func test_a_rock_mass_asking_fewer_than_8_facets_is_refused_naming_it() -> void:
	# Arrange
	var builder: PlaceBuilder = _builder(7)
	# Act
	var made: int = _rock(builder).rock_mass(&"pebble", AT, SIZE, 6)
	# Assert
	assert_eq(made, 0, "nothing is laid")
	assert_true(" ".join(builder.check()).contains("rock 'pebble': 6 facets"), "the line names it: %s" % [builder.check()])


func test_a_rock_mass_over_its_budget_fails_the_bake_naming_it_and_within_it_does_not() -> void:
	# Arrange
	var tight: PlaceBuilder = _builder(7)
	var shipped: PlaceBuilder = _builder(7)
	# Act
	var made: int = PlaceRock.new(tight, _knobs(), _budgets_with(&"rock_mass", 10)).rock_mass(&"boulder", AT, SIZE, FACETS)
	_rock(shipped).rock_mass(&"boulder", AT, SIZE, FACETS)
	# Assert
	var lines: String = " ".join(tight.check())
	assert_true(lines.contains("kit rock_mass 'boulder': %d triangles, over its budget of 10" % made),
			"over its budget the line names the rock: %s" % lines)
	assert_eq(shipped.check(), PackedStringArray(), "within the shipped 400 nothing fails")


func test_a_cliff_over_its_budget_fails_the_bake_naming_it() -> void:
	# Arrange
	var tight: PlaceBuilder = _builder(7)
	var shipped: PlaceBuilder = _builder(7)
	# Act
	PlaceRock.new(tight, _knobs(), _budgets_with(&"cliff_face", 10)).cliff_face(&"crags", LINE, HEIGHT, TRAIL)
	_rock(shipped).cliff_face(&"crags", LINE, HEIGHT, TRAIL)
	# Assert
	var lines: String = " ".join(tight.check())
	assert_true(lines.contains("kit cliff_face 'crags'") and lines.contains("over its budget"),
			"over its budget the line names the cliff: %s" % lines)
	assert_eq(shipped.check(), PackedStringArray(), "within the shipped 1,200 per 10 m nothing fails")


# --- criterion 3: the ledge along a trail ----------------------------------------------------------

func test_a_cliff_with_a_trail_leaves_a_ledge_at_least_1_m_wide_along_it() -> void:
	for place_seed: int in SEEDS:
		# Arrange
		var builder: PlaceBuilder = _builder(place_seed)
		_rock(builder).cliff_face(&"crags", LINE, HEIGHT, TRAIL)
		var triangles: Array[BuilderTriangle] = builder.triangles()
		var narrow: float = INF
		var at_narrow: float = 0.0
		# Act
		var x: float = ALONG_STEP
		while x < LINE[1].x - ALONG_STEP * 0.5:
			var width: float = _ledge_width(triangles, x)
			if width < narrow:
				narrow = width
				at_narrow = x
			x += ALONG_STEP
		# Assert
		assert_eq(builder.check(), PackedStringArray(), "seed %d: laid clean" % place_seed)
		assert_ge(narrow, LEDGE_LEAST, "seed %d: the ledge is at least 1.0 m wide (narrowest %.2f m at x %.2f)"
				% [place_seed, narrow, at_narrow])


func test_a_cliff_with_a_trail_climbs_its_ledge_in_risers_under_0_4_m() -> void:
	for place_seed: int in SEEDS:
		# Arrange
		var builder: PlaceBuilder = _builder(place_seed)
		_rock(builder).cliff_face(&"crags", LINE, HEIGHT, TRAIL)
		var triangles: Array[BuilderTriangle] = builder.triangles()
		var worst: float = 0.0
		var off_tread: int = 0
		var previous: float = NAN
		# Act
		var x: float = RISER_STEP
		while x < LINE[1].x - RISER_STEP * 0.5:
			var hit: Array = _top_hit(triangles, Vector3(x, 0.0, MID_LEDGE))
			if hit.is_empty() or (hit[1] as Vector3).y < FLAT_Y:
				off_tread += 1
			elif not is_nan(previous):
				worst = maxf(worst, absf(float(hit[0]) - previous))
			if not hit.is_empty():
				previous = float(hit[0])
			x += RISER_STEP
		# Assert
		assert_eq(off_tread, 0, "seed %d: the trail's line is on a level tread all along" % place_seed)
		assert_true(worst < RISER_UNDER, "seed %d: every riser is under 0.4 m (worst %.3f m)" % [place_seed, worst])
		assert_true(worst > 0.0, "seed %d: the ledge climbs" % place_seed)


func test_a_trail_too_steep_for_its_risers_fails_naming_the_cliff() -> void:
	# Arrange
	var builder: PlaceBuilder = _builder(7)
	var steep: PackedVector3Array = PackedVector3Array([Vector3(0, 0.3, -0.9), Vector3(6, 3.9, -0.9)])
	# Act
	_rock(builder).cliff_face(&"crags", LINE, HEIGHT, steep)
	# Assert
	var lines: String = " ".join(builder.check())
	assert_true(lines.contains("cliff 'crags': its trail rises"), "the line names the cliff: %s" % lines)


# --- helpers ---------------------------------------------------------------------------------------

# The facets of the last call whose every edge shared with another facet of its piece turns more
# than `TURN_DEG`.
func _sharp_facets(rock: PlaceRock) -> int:
	var facets: Array[PackedVector3Array] = rock.laid_facets()
	var normals: PackedVector3Array = rock.laid_normals()
	var pieces: PackedInt32Array = rock.laid_pieces()
	var limit: float = cos(deg_to_rad(TURN_DEG))
	var sharp: int = 0
	for f: int in facets.size():
		var all: bool = true
		var shared: int = 0
		for i: int in facets[f].size():
			var u: Vector3 = facets[f][i]
			var v: Vector3 = facets[f][(i + 1) % facets[f].size()]
			for g: int in facets.size():
				if g != f and pieces[g] == pieces[f] and _has(facets[g], u) and _has(facets[g], v):
					shared += 1
					if normals[f].dot(normals[g]) >= limit:
						all = false
		if all and shared >= 3:
			sharp += 1
	return sharp


func _has(points: PackedVector3Array, p: Vector3) -> bool:
	for q: Vector3 in points:
		if q.distance_to(p) < SAME:
			return true
	return false


# The ledge's width at `x` along the line: from the trail's line, the run across of samples whose
# topmost face is a level tread within a riser of the sample before.
func _ledge_width(triangles: Array[BuilderTriangle], x: float) -> float:
	var near: Array[BuilderTriangle] = _near(triangles, x, 0.2)
	var steps: int = roundi((ACROSS_FROM - ACROSS_TO) / ACROSS_STEP)
	var middle: int = roundi((ACROSS_FROM - MID_LEDGE) / ACROSS_STEP)
	var hits: Array = []
	for k: int in steps + 1:
		hits.append(_top_hit(near, Vector3(x, 0.0, ACROSS_FROM - ACROSS_STEP * k)))
	if not _tread(hits[middle]):
		return 0.0
	var count: int = 1
	for way: int in [-1, 1]:
		var k: int = middle
		while k + way >= 0 and k + way <= steps and _tread(hits[k + way]) \
				and absf(float(hits[k + way][0]) - float(hits[k][0])) < RISER_UNDER:
			k += way
			count += 1
	return float(count - 1) * ACROSS_STEP


func _tread(hit: Array) -> bool:
	return not hit.is_empty() and (hit[1] as Vector3).y >= FLAT_Y


# The triangles with a corner within `reach` of `x` along, or spanning it.
func _near(triangles: Array[BuilderTriangle], x: float, reach: float) -> Array[BuilderTriangle]:
	var out: Array[BuilderTriangle] = []
	for t: BuilderTriangle in triangles:
		if minf(t.a.x, minf(t.b.x, t.c.x)) <= x + reach and maxf(t.a.x, maxf(t.b.x, t.c.x)) >= x - reach:
			out.append(t)
	return out


# The topmost face straight under `at` (its x and z): `[height, facing]`, or empty when none.
func _top_hit(triangles: Array[BuilderTriangle], at: Vector3) -> Array:
	var from: Vector3 = Vector3(at.x, RAY_TOP, at.z)
	var best: Array = []
	for t: BuilderTriangle in triangles:
		var hit: Variant = Geometry3D.ray_intersects_triangle(from, Vector3.DOWN, t.a, t.b, t.c)
		if hit == null:
			continue
		var y: float = (hit as Vector3).y
		if best.is_empty() or y > float(best[0]):
			best = [y, t.facing().normalized()]
	return best


func _corners(builder: PlaceBuilder) -> PackedVector3Array:
	var out: PackedVector3Array = PackedVector3Array()
	for t: BuilderTriangle in builder.triangles():
		out.append_array(PackedVector3Array([t.a, t.b, t.c]))
	return out


func _rock(builder: PlaceBuilder) -> PlaceRock:
	return PlaceRock.new(builder, _knobs(), _budgets())


func _knobs() -> PlaceRockKnobs:
	var problems: PackedStringArray = PackedStringArray()
	var knobs: PlaceRockKnobs = PlaceRockKnobs.read_file(PlaceRockKnobs.FILE, problems)
	assert_eq(problems.size(), 0, "the shipped rock knobs read clean: %s" % [problems])
	return knobs


func _budgets() -> PlaceKitBudgets:
	var problems: PackedStringArray = PackedStringArray()
	var budgets: PlaceKitBudgets = PlaceKitBudgets.read_file(PlaceKitBudgets.FILE, problems)
	assert_eq(problems.size(), 0, "the shipped budgets read clean: %s" % [problems])
	return budgets


# The shipped budgets with `kind` held to `triangles`.
func _budgets_with(kind: StringName, triangles: int) -> PlaceKitBudgets:
	var rows: Dictionary = {}
	for k: StringName in PlaceKitBudgets.KINDS:
		rows[String(k)] = {"triangles": 1000, "per": "piece"}
	rows[String(kind)] = {"triangles": triangles, "per": "piece"}
	var problems: PackedStringArray = PackedStringArray()
	var budgets: PlaceKitBudgets = PlaceKitBudgets.from_dict(rows, problems)
	assert_eq(problems.size(), 0, "the fixture budgets are sound: %s" % [problems])
	return budgets


func _builder(place_seed: int) -> PlaceBuilder:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder(place_seed)
	builder.room(&"yard", [AABB(Vector3(-60, -10, -60), Vector3(120, 40, 120))] as Array[AABB],
			Color(0, 0, 0, 0), true)
	return builder
