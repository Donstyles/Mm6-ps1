## Place pipeline story 058, passes A and B: the walled town `hill_town` on real bake
## output. The bake is clean (no error, no warning but the listed ones, no break of world measure, ground reached from its
## arrival); on the baked `medium` navigation each gate is walked through and the two gates are
## joined inside the wall; on the `small` navigation a walker from the arrival outside the lower
## gate reaches the ground in front of every house door, and the middle of the floor of each house
## that is entered (a shut wall all round but for its door, so its door is passed). The market
## counters are reached from the arrival and the lane beyond leads up to the temple mark.
##
## The town is read from `assets/baked/hill_town`, which `bake_all` writes before the tests run; this
## suite bakes nothing, and fails with one line saying so when the folder or its report is missing.
## The environment variable `HILL_TOWN_BAKED` names another baked folder to read instead (an
## absolute path or a `res://` one), for a bench bake of a changed place script.
extends "res://tests/support/test_case.gd"

const LAYOUT: String = "res://assets/places/hill_town/layout.tscn"
const SCRIPT: String = "res://tools/places/hill_town/place.gd"
## Where `bake_all` writes the town, before the tests in CI and in the lead's verify.
const BAKED: String = "res://assets/baked/hill_town"
## The environment variable that names another baked folder to read (empty or unset: `BAKED`).
const BAKED_OVERRIDE: String = "HILL_TOWN_BAKED"
const GATE_CLASS: StringName = &"medium"
const DOOR_CLASS: StringName = &"small"
const GATE_KIND: StringName = &"gate"
const ARRIVAL_KIND: StringName = &"arrival"
## The gates the layout holds and the fewest houses the town is built of.
const GATES: int = 2
const HOUSES_LEAST: int = 30
## How far each side of a gate's mark a walker starts and ends, and the longest walk through it.
const GATE_REACH: float = 4.0
const GATE_WALK_MAX: float = 12.0
## A point is reached when the path ends within this of it across the ground, and this in height.
const REACH: float = 1.5
const FLOOR_BAND: float = 1.0
const FLOOR_REACH: float = 0.5
const SYNC_TICKS: int = 30
const NO_BREAKS: String = "world measure: 0 breaks of rule 25"
const ONE_ARRIVAL: String = "reached from 1 arrival points"
## The only warnings the town's bake may print, each with its reason (criterion 1).
const LISTED_WARNINGS: Array[String] = [
	# The open ground in full shade (under a house's north side) is under the never-black floor: a
	# level-design warning, as gate court's (story 081) and `wood_proving`'s are.
	"floor under cover: room outside:",
	# The floor of each house that is entered has no light of its own in pass A (a door and small
	# windows, no hearth or lamp): the same warning, for the level designer. Pass B's props and the
	# look of buildings (story 067) light them; the story's report names it.
	"floor under cover: room house_",
	# The place has no benchmark route yet (ADR-0013; pass C).
	"map: no benchmark route for 'hill_town'",
	# The cold bake's time against the cap of a place of gate court's size: wall-clock time, which
	# depends on the machine, so no test judges it (ruling 8: the town's seconds are reported).
	"cold-bake budget:",
]

var _rids: Array[RID] = []


func after_each() -> void:
	for rid: RID in _rids:
		NavigationServer3D.free_rid(rid)
	_rids.clear()


func test_the_bake_is_clean_and_its_ground_is_reached_from_the_arrival() -> void:
	# Arrange, Act
	var dir: String = _bake()
	if dir.is_empty():
		return
	var report: String = FileAccess.get_file_as_string(dir + "/report.txt")
	# Assert
	assert_false(report.contains("Error:"), "the bake's report has no error")
	var warnings: int = 0
	for line: String in report.split("\n"):
		if not line.begins_with("Warning: "):
			continue
		warnings += 1
		var listed: bool = false
		for head: String in LISTED_WARNINGS:
			listed = listed or line.begins_with("Warning: " + head)
		assert_true(listed, "a warning the list names with its reason: %s" % line)
	assert_true(warnings > 0, "the report's warnings were read: %d" % warnings)
	assert_true(report.contains(NO_BREAKS), "the bake lists no break of world measure")
	assert_true(report.contains(ONE_ARRIVAL), "world measure reaches the ground from the one arrival")


func test_each_gate_is_walked_through_and_the_two_are_joined_by_a_medium_path() -> void:
	# Arrange
	var layout: PlaceLayout = PlaceLayout.read(LAYOUT)
	var gates: Array[Transform3D] = []
	for row: PlaceLayout.MarkRow in layout.marks():
		if row.kind == GATE_KIND:
			gates.append(row.transform)
	if not assert_eq(gates.size(), GATES, "the layout holds two gates"):
		return
	# Act
	var dir: String = _bake()
	if dir.is_empty():
		return
	var map: RID = await _map(dir, GATE_CLASS)
	# Assert
	var inside: PackedVector3Array = PackedVector3Array()
	for gate: Transform3D in gates:
		var out: Vector3 = gate.basis.z.normalized()
		var from: Vector3 = NavigationServer3D.map_get_closest_point(map, gate.origin + out * GATE_REACH)
		var to: Vector3 = NavigationServer3D.map_get_closest_point(map, gate.origin - out * GATE_REACH)
		inside.append(to)
		var path: PackedVector3Array = NavigationServer3D.map_get_path(map, from, to, true)
		# The town's road climbs through its gates, so the walk's end is judged at the navigation's own
		# height there (`to`), under the point `GATE_REACH` inside the mark.
		var wanted: Vector3 = gate.origin - out * GATE_REACH
		assert_true(_ends_at(path, Vector3(wanted.x, to.y, wanted.z), REACH), "the gate at %s is walked from outside to inside: %s" % [gate.origin, path])
		assert_true(_length(path) <= GATE_WALK_MAX, "through the gate at %s, not round the wall: %.1f m" % [gate.origin, _length(path)])
	var joined: PackedVector3Array = NavigationServer3D.map_get_path(map, inside[0], inside[1], true)
	assert_true(_ends_at(joined, inside[1], REACH), "the gates are joined by a medium path of %.1f m" % _length(joined))


func test_a_walker_from_the_arrival_reaches_every_doors_forecourt_and_each_entered_houses_floor() -> void:
	# Arrange
	var built: Dictionary = _built()
	var houses: Dictionary = built["place"].get(&"houses")
	var forecourts: Dictionary = built["place"].get(&"forecourts")
	var arrival: Vector3 = Vector3.INF
	for row: PlaceLayout.MarkRow in (built["layout"] as PlaceLayout).marks():
		if row.kind == ARRIVAL_KIND:
			arrival = row.transform.origin
	if not assert_true(arrival.is_finite(), "the layout holds an arrival") \
			or not assert_true(houses.size() >= HOUSES_LEAST, "the town is built of its houses: %d" % houses.size()):
		return
	# Act
	var dir: String = _bake()
	if dir.is_empty():
		return
	var map: RID = await _map(dir, DOOR_CLASS)
	var from: Vector3 = NavigationServer3D.map_get_closest_point(map, arrival)
	# Assert
	var entered: int = 0
	for house_name: StringName in houses:
		var court: Vector3 = forecourts[house_name]
		var path: PackedVector3Array = NavigationServer3D.map_get_path(map, from, court, true)
		assert_true(_ends_at(path, court, REACH), "the ground before the door of '%s', %s, is reached from the arrival: the path ends at %s" % [house_name, court, _end(path)])
		var house: PlaceKitHouse = houses[house_name]
		if house.last_room().is_empty():
			continue
		entered += 1
		var floor_middle: Vector3 = house.last_frame().origin
		var into: PackedVector3Array = NavigationServer3D.map_get_path(map, from, floor_middle, true)
		assert_true(_ends_at(into, floor_middle, FLOOR_REACH), "the floor of '%s', %s, is reached from the arrival through its door: the path ends at %s" % [house_name, floor_middle, _end(into)])
	assert_true(entered > 0, "at least one house is entered")


func test_the_market_counters_and_the_lane_up_to_the_temple_are_reachable() -> void:
	var built: Dictionary = _built()
	var fronts: PackedVector3Array = built["place"].get(&"market_fronts")
	var field: PlaceHeightField = built["place"].get(&"field")
	var marks: Dictionary[StringName, Vector3] = {}
	for row: PlaceLayout.MarkRow in (built["layout"] as PlaceLayout).marks():
		if row.kind in [ARRIVAL_KIND, &"market", &"temple"]:
			var at: Vector3 = row.transform.origin
			marks[row.kind] = Vector3(at.x, field.height(at.x, at.z), at.z)
	if not assert_eq(fronts.size(), 3, "three market counters") \
			or not assert_eq(marks.size(), 3, "arrival, market and temple marks"):
		return
	var dir: String = _bake()
	if dir.is_empty():
		return
	var map: RID = await _map(dir, DOOR_CLASS)
	var centre: Vector3 = marks[&"market"]
	var approach: PackedVector3Array = NavigationServer3D.map_get_path(map, marks[ARRIVAL_KIND], centre, true)
	if not assert_true(_ends_at(approach, centre, FLOOR_REACH), "the market is reached from the arrival"):
		return
	var triangles: Array[BuilderTriangle] = (built["builder"] as PlaceBuilder).triangles()
	for front: Vector3 in fronts:
		assert_true(_at_stall(triangles, centre, front), "a timber counter under canvas at %s" % front)
		var path: PackedVector3Array = NavigationServer3D.map_get_path(map, centre, front, true)
		assert_true(_ends_at(path, front, FLOOR_REACH), "the customer can stand at %s, path ends at %s" % [front, _end(path)])
		assert_true(_length(path) <= centre.distance_to(front) * 1.5, "direct approach to the counter at %s" % front)
	var uphill: PackedVector3Array = NavigationServer3D.map_get_path(map, centre, marks[&"temple"], true)
	assert_true(_ends_at(uphill, marks[&"temple"], REACH), "the lane from the square reaches the temple site")
	assert_true(_length(uphill) <= centre.distance_to(marks[&"temple"]) * 1.25, "no long detour around the lane mouth")


# A path to an empty field would pass too. Check for a solid timber counter within
# reach beyond the customer, then for an awning above it.
func _at_stall(triangles: Array[BuilderTriangle], centre: Vector3, front: Vector3) -> bool:
	var out: Vector3 = Vector3(front.x - centre.x, 0, front.z - centre.z).normalized()
	var hand: Vector3 = front + Vector3.UP * 0.8
	var over: Vector3 = hand + out
	var counter: bool = false
	var cloth: bool = false
	for t: BuilderTriangle in triangles:
		if t.solid and t.ground_kind == &"wood":
			counter = counter or Geometry3D.segment_intersects_triangle(hand, hand + out * 1.3, t.a, t.b, t.c) != null
		elif t.tile.contains("/cloth_"):
			cloth = cloth or Geometry3D.segment_intersects_triangle(over + Vector3.UP * 1.2,
					over + Vector3.UP * 3.0, t.a, t.b, t.c) != null
		if counter and cloth:
			return true
	return false


# True when `path` ends within `reach` of `point` across the ground and `FLOOR_BAND` in height.
func _ends_at(path: PackedVector3Array, point: Vector3, reach: float) -> bool:
	if path.is_empty():
		return false
	var end: Vector3 = path[path.size() - 1]
	return Vector2(end.x - point.x, end.z - point.z).length() <= reach and absf(end.y - point.y) <= FLOOR_BAND


# Where `path` ends, as text; "nowhere" for an empty path.
func _end(path: PackedVector3Array) -> String:
	return "nowhere" if path.is_empty() else str(path[path.size() - 1])


func _length(path: PackedVector3Array) -> float:
	var sum: float = 0.0
	for i: int in range(1, path.size()):
		sum += path[i].distance_to(path[i - 1])
	return sum


# A synced map holding every baked cell's navigation of `nav_class`; freed in `after_each`.
func _map(dir: String, nav_class: StringName) -> RID:
	var map: RID = NavigationServer3D.map_create()
	_rids.append(map)
	NavigationServer3D.map_set_use_async_iterations(map, false)
	NavigationServer3D.map_set_active(map, true)
	var manifest: PlaceManifest = ResourceLoader.load(dir + "/manifest.res", "", ResourceLoader.CACHE_MODE_IGNORE)
	if not assert_not_null(manifest, "the manifest loads"):
		return map
	var index: int = -1
	for i: int in manifest.nav_classes.size():
		if manifest.nav_classes[i].name == nav_class:
			index = i
	var regions: int = 0
	for cell: PlaceCell in manifest.cells:
		if index < 0 or index >= cell.nav_paths.size() or cell.nav_paths[index] == "":
			continue
		var mesh: NavigationMesh = ResourceLoader.load(cell.nav_paths[index], "", ResourceLoader.CACHE_MODE_IGNORE) as NavigationMesh
		if mesh == null:
			continue
		if regions == 0:
			NavigationServer3D.map_set_cell_size(map, mesh.cell_size)
			NavigationServer3D.map_set_cell_height(map, mesh.cell_height)
		var region: RID = NavigationServer3D.region_create()
		_rids.append(region)
		NavigationServer3D.region_set_use_async_iterations(region, false)
		NavigationServer3D.region_set_map(region, map)
		NavigationServer3D.region_set_transform(region, Transform3D.IDENTITY)
		NavigationServer3D.region_set_navigation_mesh(region, mesh)
		regions += 1
	assert_true(regions > 1, "the town's cells hold '%s' navigation: %d" % [nav_class, regions])
	var before: int = NavigationServer3D.map_get_iteration_id(map)
	for i: int in SYNC_TICKS:
		await physics_frames(1)
		if NavigationServer3D.map_get_iteration_id(map) > before:
			break
	return map


# The place built on a fresh builder: `{"builder", "place", "layout"}`.
func _built() -> Dictionary:
	var layout: PlaceLayout = PlaceLayout.read(LAYOUT)
	var builder: PlaceBuilder = PlaceBuilder.new(layout.place_seed(), Color(0, 0, 0, 0),
			PlaceBuilderFixtures.ground_kinds(), PlaceBuilderFixtures.knobs())
	var place: Object = (load(SCRIPT) as GDScript).new()
	place.call(&"build", builder, layout)
	return {"builder": builder, "place": place, "layout": layout}


# The town as `bake_all` wrote it; "" after failing the test when it is not there.
func _bake() -> String:
	var dir: String = OS.get_environment(BAKED_OVERRIDE)
	if dir.is_empty():
		dir = BAKED
	if not FileAccess.file_exists(dir + "/manifest.res") or not FileAccess.file_exists(dir + "/report.txt"):
		fail("no baked town at %s (its manifest or its report is missing): run `godot --headless --path . -s res://tools/bake_all.gd` first" % dir)
		return ""
	return dir
