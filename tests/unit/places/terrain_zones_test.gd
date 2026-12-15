## Place pipeline story 026: zones with declared boundaries. A border stretch with no treatment fails
## naming the zones and the stretch; a flood on the `small` class from a zone's centre with every
## threshold shut stays in the zone and, opened, reaches exactly the zones its thresholds join; a
## threshold under `threshold_width` fails naming it; the report lists every zone, its area and its
## thresholds. The flood runs on a small fake navigation graph built here, never a bake; the knobs
## are the shipped `place_zone_knobs.json`.
##
## The fake area: three zones in a row along x, each 10 m deep in z: `west` (x -1 to 10), `mid`
## (10 to 20) and `east` (20 to 31). Navigation is 1 m squares centred on whole x, one row a metre
## of z; a wall at x 10 and at x 20 is a column of squares left out, and a gap in it a run of rows
## kept. The west wall's gap is z 3.5 to 6.5 (three squares), the `arch` threshold across it.
extends "res://tests/support/test_case.gd"

## The fake area's columns (square middles at whole x) and rows (z 0 to `ROWS`).
const COLUMNS: int = 31
const ROWS: int = 10
## The two walls' columns.
const WEST_WALL: int = 10
const EAST_WALL: int = 20
## The west wall's gap, rows; the arch's line spans it in z.
const GAP_ROWS: Array[int] = [4, 5, 6]
const ARCH_FROM: float = 3.5
const ARCH_TO: float = 6.5
## A narrow arch's line starts here instead (2.5 m wide, under the shipped 3 m).
const NARROW_FROM: float = 4.0
## The zones' outer x, past the first and last square.
const WEST_EDGE: float = -1.0
const EAST_EDGE: float = 31.0
## Two meshes' cell size and the class's climb for the graph test, metres.
const CELL_SIZE: float = 64.0
const CLIMB: float = 0.375


func test_a_full_declaration_has_no_fault_and_the_shipped_threshold_width_is_3_m() -> void:
	var knobs: PlaceZones.Knobs = _knobs()
	assert_almost_eq(knobs.threshold_width, 3.0, 1e-9, "the art bible's threshold: 3 m")
	var zones: PlaceZones = _declared(ARCH_FROM, true)
	zones.check_borders(knobs)
	zones.check_flood(_graph([] as Array[int]), knobs)
	assert_eq(zones.errors, PackedStringArray(), "a full declaration over sealed walls has no fault")


func test_a_border_stretch_with_no_treatment_fails_naming_the_zones_and_the_stretch() -> void:
	var zones: PlaceZones = _declared(ARCH_FROM, false)
	zones.check_borders(_knobs())
	assert_eq(zones.errors.size(), 1, "one uncovered stretch, one line: %s" % [zones.errors])
	var line: String = zones.errors[0] if not zones.errors.is_empty() else ""
	assert_true(line.begins_with("zones 'west' and 'mid': the border from (10.00, 7.00) to "), line)
	assert_true(line.ends_with(" has no boundary"), line)


func test_the_shut_flood_stays_in_each_zone_and_opened_reaches_exactly_the_zones_the_threshold_joins() -> void:
	var knobs: PlaceZones.Knobs = _knobs()
	var zones: PlaceZones = _declared(ARCH_FROM, true)
	zones.check_flood(_graph([] as Array[int]), knobs)
	assert_eq(zones.errors, PackedStringArray(), "shut, no zone leaks; opened, west and mid reach each other only")
	assert_eq(zones.joined(&"west").keys(), [&"west", &"mid"], "the arch joins west to mid")
	assert_eq(zones.joined(&"east").keys(), [&"east"], "nothing joins east")


func test_a_gap_with_no_threshold_leaks_shut_and_opened_reaches_a_zone_no_threshold_joins() -> void:
	var zones: PlaceZones = _declared(ARCH_FROM, true)
	zones.check_flood(_graph([2, 3] as Array[int]), _knobs())
	assert_true(_has(zones.errors, "zone 'mid': the small flood from its centre with every threshold shut leaves it: "), "%s" % [zones.errors])
	assert_true(_has(zones.errors, " in zone 'east'"), "the leak names the zone it reaches")
	assert_true(_has(zones.errors, "zone 'mid': opened, the small flood reaches zone 'east', which no threshold joins it to"), "%s" % [zones.errors])
	assert_true(_has(zones.errors, "zone 'west': opened, the small flood reaches zone 'east', which no threshold joins it to"),
			"west reaches east through mid")


func test_a_threshold_over_a_sealed_wall_is_not_reached_opened() -> void:
	var zones: PlaceZones = _declared(ARCH_FROM, true)
	zones.add_boundary(&"mid", &"east", &"threshold", _line(EAST_WALL, 1.0, 4.0), &"false_gate")
	zones.check_flood(_graph([] as Array[int]), _knobs())
	assert_true(_has(zones.errors, "zone 'mid': opened, the small flood does not reach zone 'east', which its thresholds join it to"),
			"%s" % [zones.errors])


func test_a_threshold_under_3_m_fails_naming_it() -> void:
	var zones: PlaceZones = _declared(NARROW_FROM, true)
	zones.check_borders(_knobs())
	assert_eq(zones.errors, PackedStringArray(["threshold 'arch' between zones 'west' and 'mid' is 2.50 m wide, under threshold_width 3.00 m"]))


func test_the_report_lists_every_zone_its_area_and_its_thresholds() -> void:
	var zones: PlaceZones = _declared(ARCH_FROM, true)
	assert_eq(zones.report_lines(123), PackedStringArray([
			"zones: 3 zones, 4 boundaries (1 thresholds); the small flood over 123 polygons",
			"zone 'west': 110.00 m2; thresholds: 'arch' 3.00 m to 'mid'",
			"zone 'mid': 100.00 m2; thresholds: 'arch' 3.00 m to 'west'",
			"zone 'east': 110.00 m2; thresholds: none"]))


func test_a_boundary_off_the_border_or_with_a_bad_treatment_or_zone_is_refused_or_fails() -> void:
	var zones: PlaceZones = _declared(ARCH_FROM, true)
	assert_eq(zones.add_boundary(&"west", &"mid", &"hedge", _line(WEST_WALL, 0.0, 1.0), &"b"),
			"boundary 'b': treatment 'hedge' is not one of cliff_lip, wall, tree_line, water, threshold")
	assert_eq(zones.add_boundary(&"west", &"north", &"wall", _line(WEST_WALL, 0.0, 1.0), &"b"),
			"boundary 'b': no zone 'north' is declared before it")
	assert_eq(zones.add_zone(&"west", _outline(0.0, 1.0)), "zone 'west' is declared twice")
	zones.add_boundary(&"west", &"mid", &"wall", _line(WEST_WALL + 1, 0.0, 1.0), &"stray")
	zones.check_borders(_knobs())
	assert_true(_has(zones.errors, "boundary 'stray' (wall) leaves the border of zones 'west' and 'mid' at (11.00, 0.00)"), "%s" % [zones.errors])


func test_navigation_meshes_join_within_a_cell_and_across_a_border_within_the_climb() -> void:
	var left: NavigationMesh = NavigationMesh.new()
	left.set_vertices(PackedVector3Array([Vector3(62, 0, 0), Vector3(63, 0, 0), Vector3(63, 0, 1), Vector3(62, 0, 1),
			Vector3(64, 0, 0), Vector3(64, 0, 1)]))
	left.add_polygon(PackedInt32Array([0, 1, 2, 3]))
	left.add_polygon(PackedInt32Array([1, 4, 5, 2]))
	var right: NavigationMesh = NavigationMesh.new()
	right.set_vertices(PackedVector3Array([Vector3(64, 0.2, 0), Vector3(65, 0.2, 0), Vector3(65, 0.2, 1), Vector3(64, 0.2, 1)]))
	right.add_polygon(PackedInt32Array([0, 1, 2, 3]))
	var high: NavigationMesh = NavigationMesh.new()
	high.set_vertices(PackedVector3Array([Vector3(63, 1.0, 64), Vector3(64, 1.0, 64), Vector3(64, 1.0, 65), Vector3(63, 1.0, 65)]))
	high.add_polygon(PackedInt32Array([0, 1, 2, 3]))
	var low: NavigationMesh = NavigationMesh.new()
	low.set_vertices(PackedVector3Array([Vector3(64, 0, 64), Vector3(65, 0, 64), Vector3(65, 0, 65), Vector3(64, 0, 65)]))
	low.add_polygon(PackedInt32Array([0, 1, 2, 3]))
	var graph: PlaceZones.NavGraph = PlaceZones.graph_from_meshes({Vector2i(0, 0): left, Vector2i(1, 0): right,
			Vector2i(0, 1): high, Vector2i(1, 1): low, Vector2i(2, 2): null}, CELL_SIZE, CLIMB)
	# Cells are taken in sorted order: (0, 0) gives nodes 0 and 1, (0, 1) node 2, (1, 0) node 3, (1, 1) node 4.
	assert_eq(graph.middles.size(), 5, "every polygon is a node; a cell with no mesh adds none")
	assert_eq(graph.middles[2], Vector2(63.5, 64.5), "the cells are taken in sorted order")
	assert_eq(graph.links[0], PackedInt32Array([1]), "two polygons sharing two corners of one mesh join")
	assert_true(graph.links[1].has(3), "edges on the border x 64 within the climb join")
	assert_eq(graph.links[2], PackedInt32Array(), "a 1 m height step at the border is over the climb")


# --- helpers ------------------------------------------------------------------------------------

func _knobs() -> PlaceZones.Knobs:
	var problems: PackedStringArray = PackedStringArray()
	var knobs: PlaceZones.Knobs = PlaceZones.Knobs.read_file(PlaceZones.FILE, problems)
	assert_eq(problems, PackedStringArray(), "the shipped zone knobs read")
	return knobs


# The three zones and their boundaries: the west wall in two stretches either side of the arch
# (from `arch_from` to `ARCH_TO`), the north stretch left out unless `north`, and the east wall.
func _declared(arch_from: float, north: bool) -> PlaceZones:
	var zones: PlaceZones = PlaceZones.new()
	assert_eq(zones.add_zone(&"west", _outline(WEST_EDGE, WEST_WALL)), "")
	assert_eq(zones.add_zone(&"mid", _outline(WEST_WALL, EAST_WALL)), "")
	assert_eq(zones.add_zone(&"east", _outline(EAST_WALL, EAST_EDGE)), "")
	assert_eq(zones.add_boundary(&"west", &"mid", &"wall", _line(WEST_WALL, 0.0, arch_from), &"west_wall_south"), "")
	assert_eq(zones.add_boundary(&"west", &"mid", &"threshold", _line(WEST_WALL, arch_from, ARCH_TO), &"arch"), "")
	if north:
		assert_eq(zones.add_boundary(&"mid", &"west", &"wall", _line(WEST_WALL, ARCH_TO, ROWS), &"west_wall_north"), "")
	assert_eq(zones.add_boundary(&"mid", &"east", &"cliff_lip", _line(EAST_WALL, 0.0, ROWS), &"east_lip"), "")
	return zones


func _outline(x0: float, x1: float) -> PackedVector3Array:
	return PackedVector3Array([Vector3(x0, 0, 0), Vector3(x1, 0, 0), Vector3(x1, 0, ROWS), Vector3(x0, 0, ROWS), Vector3(x0, 0, 0)])


func _line(x: float, z0: float, z1: float) -> PackedVector3Array:
	return PackedVector3Array([Vector3(x, 0, z0), Vector3(x, 0, z1)])


# The fake navigation: a square a column and row, but the walls' columns, which keep only the west
# gap's rows and the east wall's `east_gap` rows; squares sharing an edge are joined.
func _graph(east_gap: Array[int]) -> PlaceZones.NavGraph:
	var graph: PlaceZones.NavGraph = PlaceZones.NavGraph.new()
	var at: Dictionary[Vector2i, int] = {}
	for i: int in COLUMNS:
		for j: int in ROWS:
			if (i == WEST_WALL and not GAP_ROWS.has(j)) or (i == EAST_WALL and not east_gap.has(j)):
				continue
			var x: float = float(i)
			var z: float = float(j)
			at[Vector2i(i, j)] = graph.add(PackedVector2Array([Vector2(x - 0.5, z), Vector2(x + 0.5, z),
					Vector2(x + 0.5, z + 1.0), Vector2(x - 0.5, z + 1.0)]))
	for square: Vector2i in at:
		for step: Vector2i in [Vector2i(1, 0), Vector2i(0, 1)]:
			if at.has(square + step):
				graph.join(at[square], at[square + step])
	return graph


func _has(lines: PackedStringArray, part: String) -> bool:
	for line: String in lines:
		if line.contains(part):
			return true
	return false
