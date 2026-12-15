## Place pipeline story 026, lead rulings 5 and 7: the test-only fixture `zone_proving` (one cell, a
## flat floor, kit outer walls and a cross wall with a round arch; zones `west` and `east`, the cross
## wall's boundaries `wall`, `threshold` named `arch`, `wall`) proves zones on real bake output.
##
## Baked whole in a second engine process (as `place_world_measure_test.gd` bakes, into `user://`):
## the bake passes, world measure lists no break of rule 25, and the report lists each zone with its
## area and the arch threshold with its width and the zone across. Built in this process through its
## own script and the real weld, cut, collision and navigation (as `terrain_mesh_test.gd` does):
## a boundary left out fails the border check naming the two zones and the stretch it left bare,
## and the arch declared a `wall` instead leaks: the `small` flood from a zone's centre with every
## threshold shut leaves the zone through it. Here because this folder is the one allowed to read
## `res://assets/`.
extends "res://tests/support/test_case.gd"

## The fixture place's sources.
const PLACE: String = "zone_proving"
const LAYOUT: String = "res://assets/places/zone_proving/layout.tscn"
const SCRIPT: String = "res://tools/places/zone_proving/place.gd"
## Where the second process bakes, and its hang guard in seconds.
const BAKE_ROOT: String = "user://zone_proving_bake"
const BAKE_SECONDS: String = "180"
## The report's lines the bake must write (the fixture's layout: two zones of 8 m by 12 m, the
## arch's line 3.2 m long).
const BAKE_OK: String = "Result: OK"
const NO_BREAKS: String = "world measure: 0 breaks of rule 25"
const SUMMARY: String = "zones: 2 zones, 3 boundaries (1 thresholds)"
const WEST_LINE: String = "zone 'west': 96.00 m2; thresholds: 'arch' 3.20 m to 'east'"
const EAST_LINE: String = "zone 'east': 96.00 m2; thresholds: 'arch' 3.20 m to 'west'"
## The bake's cell and the collision chunks, as the bake's knobs give them.
const CELL_SIZE: float = 64.0
const CHUNK_MAX: int = 2500
const TRIANGLES_MAX: int = 1000000

var _collision: PlaceCollisionBake = null
var _world: World3D = null


func after_each() -> void:
	if _collision != null:
		_collision.free_bodies()
		_collision = null
	_world = null


# --- baked whole -------------------------------------------------------------------------------

func test_the_fixture_bakes_ok_with_no_break_and_reports_each_zone_its_area_and_the_arch() -> void:
	# Arrange / Act
	var output: String = _baked_output()
	if output.is_empty():
		return
	# Assert
	assert_true(output.contains(BAKE_OK), "the bake passes")
	assert_true(output.contains(NO_BREAKS), "world measure ran and listed nothing")
	assert_true(output.contains(SUMMARY), "the report sums the zones and boundaries:\n%s" % _zone_lines(output))
	assert_true(output.contains(WEST_LINE), "the report lists the west zone, its area and the arch:\n%s" % _zone_lines(output))
	assert_true(output.contains(EAST_LINE), "the report lists the east zone, its area and the arch:\n%s" % _zone_lines(output))


# --- built here --------------------------------------------------------------------------------

func test_leaving_out_a_boundary_fails_the_border_check_naming_the_zones_and_the_bare_stretch() -> void:
	# Arrange
	var whole: PlaceZones = _built().zones()
	whole.check_borders(_knobs())
	var zones: PlaceZones = _built().zones()
	zones.boundaries.remove_at(1)
	# Act
	zones.check_borders(_knobs())
	# Assert
	assert_eq(whole.errors, PackedStringArray(), "the fixture's boundaries cover its border")
	assert_eq(zones.errors.size(), 1, "one fault: %s" % [zones.errors])
	if zones.errors.size() == 1:
		assert_true(zones.errors[0].begins_with("zones 'west' and 'east': the border from (32.00, 30."),
				"it names both zones and starts at the arch's north end: %s" % zones.errors[0])
		assert_true(zones.errors[0].contains("to (32.00, 33.") and zones.errors[0].ends_with("has no boundary"),
				"it ends at the arch's south end: %s" % zones.errors[0])


func test_the_arch_declared_a_wall_leaks_and_declared_a_threshold_holds_on_the_real_navigation() -> void:
	# Arrange
	var builder: PlaceBuilder = _built()
	var graph: PlaceZones.NavGraph = _graph(builder)
	var held: PlaceZones = builder.zones()
	var walled: PlaceZones = _built().zones()
	walled.boundaries[1].treatment = &"wall"
	# Act
	held.check_flood(graph, _knobs())
	walled.check_flood(graph, _knobs())
	# Assert
	assert_true(graph.middles.size() > 0, "the small class has navigation")
	assert_eq(held.errors, PackedStringArray(), "with the arch a threshold, each zone holds shut and reaches the other open")
	assert_true(_has(walled.errors, "zone 'west': the small flood from its centre with every threshold shut leaves it"),
			"the west zone leaks through the arch: %s" % [walled.errors])
	assert_true(_has(walled.errors, "zone 'west': opened, the small flood reaches zone 'east', which no threshold joins it to"),
			"opened, the west flood reaches a zone no threshold joins: %s" % [walled.errors])


# --- helpers -----------------------------------------------------------------------------------

func _knobs() -> PlaceZones.Knobs:
	return PlaceZones.Knobs.read_file(PlaceZones.FILE, PackedStringArray())


# The fixture built by its own script from its committed layout.
func _built() -> PlaceBuilder:
	var layout: PlaceLayout = PlaceLayout.read(LAYOUT)
	var builder: PlaceBuilder = PlaceBuilder.new(layout.place_seed(), Color(0, 0, 0, 0),
			PlaceBuilderFixtures.ground_kinds(), PlaceBuilderFixtures.knobs())
	builder.set_mark_reader(layout.anchor)
	var place: Object = (load(SCRIPT) as GDScript).new()
	place.call(&"build", builder, layout)
	assert_eq(builder.check(), PackedStringArray(), "the fixture builds clean")
	assert_eq(layout.errors(), PackedStringArray(), "its layout reads clean")
	assert_true(builder.is_test_only(), "the fixture is a test place")
	return builder


# The small class's graph: weld, cell cut, collision (its bodies in a fresh world) and navigation,
# as the bake runs them.
func _graph(builder: PlaceBuilder) -> PlaceZones.NavGraph:
	var triangles: Array[BuilderTriangle] = builder.triangles()
	var mesh: BakeMesh = PlaceWeld.weld(triangles)
	PlaceCellCut.cut(mesh, CELL_SIZE)
	var count: int = mesh.corners.size()
	mesh.corner_share.resize(count)
	mesh.corner_sky.resize(count)
	mesh.corner_sun.resize(count)
	_collision = PlaceCollisionBake.new(CELL_SIZE, CHUNK_MAX, TRIANGLES_MAX, PlaceBuilderFixtures.ground_kinds())
	_collision.build(mesh, triangles)
	_world = World3D.new()
	_collision.add_bodies(_world.space)
	var nav: PlaceNavBake = PlaceNavBake.read_file(PlaceNavBake.FILE, PackedStringArray())
	nav.bake(triangles, _collision, _collision.cells, CELL_SIZE, _world.space)
	var k: int = -1
	for i: int in nav.classes.size():
		if nav.classes[i].name == PlaceZones.NAV_CLASS:
			k = i
	var meshes: Dictionary = {}
	if k >= 0:
		for cell: Vector2i in _collision.cells:
			meshes[cell] = nav.mesh_of(cell, k)
	return PlaceZones.graph_from_meshes(meshes, CELL_SIZE, nav.classes[k].agent_max_climb if k >= 0 else 0.0)


# The fixture baked by `bake_place.gd` in a second engine process; "" (and a failure) when it fails.
func _baked_output() -> String:
	var dir: String = BAKE_ROOT + "/" + PLACE
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(BAKE_ROOT))
	var args: Array[String] = [BAKE_SECONDS, OS.get_executable_path(), "--headless", "--fixed-fps", "60",
			"--path", ProjectSettings.globalize_path("res://"), "-s", "res://tools/bake_place.gd", "--",
			"--place", PLACE, "--out", dir]
	var out: Array = []
	var code: int = OS.execute("timeout", args, out, true)
	var text: String = "\n".join(out)
	if code != 0 or not FileAccess.file_exists(dir + "/manifest.res"):
		fail("the %s bake failed (%d):\n%s" % [PLACE, code, text])
		return ""
	return text


# The report's zone lines, for a failure's message.
func _zone_lines(output: String) -> String:
	var lines: PackedStringArray = PackedStringArray()
	for line: String in output.split("\n"):
		if line.contains("zone"):
			lines.append(line)
	return "\n".join(lines)


func _has(lines: PackedStringArray, part: String) -> bool:
	for line: String in lines:
		if line.contains(part):
			return true
	return false
