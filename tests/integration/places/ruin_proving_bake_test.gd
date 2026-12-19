## Place pipeline story 048, lead rulings 8 and 9: the test-only place `ruin_proving` on real bake
## output. The place builds clean, test-only, with one wall in each growth state and a kept and a
## swallowed house; it bakes to one cell with no error; and on the baked navigation of the small
## class a walker from the arrival walks the swallowed wall's arch from one side to the other, every
## step of the straight line through it on reached navigation, and reaches each house's door; the
## line through the ruin's door is on reached navigation for at least as many steps as the line
## through the kept house's (criterion 3: the ruin's connectivity is at least as good).
##
## Story 092 (lead ruling 5): the kept house has its window back, declared a window, and the bake
## lists no break of world measure; on the small class's baked navigation the walker's line through
## the kept house's door is on reached navigation for every step, and the middle of the house's
## floor is reached from the arrival on the court. (Until then the class's navigation stopped at
## the kit house's door, 2.1 m high with its leaf standing in it, in both forms.)
##
## The bake runs once a run, to its own `user://` folder (a second engine process).
extends "res://tests/support/test_case.gd"

const LAYOUT: String = "res://assets/places/ruin_proving/layout.tscn"
const SCRIPT: String = "res://tools/places/ruin_proving/place.gd"
const PLACE: String = "ruin_proving"
const ROOT: String = "user://ruin_proving_bake"
## The bake's hang guard, seconds (a ceiling, not a count).
const BAKE_SECONDS: String = "300"
const NAV_CLASS: StringName = &"small"
const ARRIVAL: Vector2 = Vector2(32.0, 30.0)
const HOUSES: Array[StringName] = [&"house_kept", &"house_swallowed"]
const ARCHED: StringName = &"wall_swallowed"
const WALL_STATES: Dictionary = {&"wall_kept": &"kept", &"wall_yielding": &"yielding", &"wall_swallowed": &"swallowed"}
## A walker's line through an opening: from this far before it to this far past it, a step apart.
const WALK_REACH: float = 1.2
const WALK_STEP: float = 0.2
## Navigation a walker stands on at an opening lies within this of the ground, metres.
const FLOOR_BAND: float = 0.6
## The line world measure writes when it lists nothing.
const NO_BREAKS: String = "world measure: 0 breaks of rule 25"


func test_the_place_builds_clean_with_a_wall_in_each_state_and_a_kept_and_a_swallowed_house() -> void:
	# Arrange, Act
	var built: Dictionary = _built()
	var builder: PlaceBuilder = built["builder"]
	var place: Object = built["place"]
	# Assert
	assert_eq(builder.check(), PackedStringArray(), "the place builds clean")
	assert_true(builder.is_test_only(), "the place is test-only")
	var walls: Dictionary = place.get(&"walls")
	for wall_name: StringName in WALL_STATES:
		if assert_true(walls.has(wall_name), "wall '%s' is built" % wall_name):
			var wall: AshlarWall = walls[wall_name]
			assert_eq(wall.fallen().is_empty(), WALL_STATES[wall_name] != &"swallowed", "'%s': only a swallowed wall drops stones" % wall_name)
			assert_eq(wall.growth_cards().is_empty(), WALL_STATES[wall_name] == &"kept", "'%s': only a kept wall has no growth" % wall_name)
	assert_not_null((walls[ARCHED] as AshlarWall).opening_rect(), "the swallowed wall has its arch")
	var houses: Dictionary = place.get(&"houses")
	if assert_eq(houses.size(), HOUSES.size(), "both houses are built"):
		assert_eq((houses[HOUSES[0]] as PlaceKitHouse).roof_hole(), Vector2.ZERO, "the kept house's roof is whole")
		var ruin: PlaceKitHouse = houses[HOUSES[1]]
		assert_true(ruin.roof_hole().y > ruin.roof_hole().x, "the swallowed house's roof is holed")
		assert_not_null(ruin.tree_shape(), "and a tree stands in it")
		for house_name: StringName in HOUSES:
			assert_not_null((houses[house_name] as PlaceKitHouse).door_rect(), "'%s' has a door" % house_name)


func test_the_kept_house_has_its_window_declared_a_window_and_its_door_a_passage() -> void:
	# Arrange, Act
	var built: Dictionary = _built()
	var builder: PlaceBuilder = built["builder"]
	var kept: PlaceKitHouse = (built["place"].get(&"houses") as Dictionary)[HOUSES[0]]
	# Assert
	var rects: Array[OpeningRect] = kept.opening_rects()
	assert_true(rects.size() > 1, "the kept house has a window beside its door: %d openings" % rects.size())
	var windows: int = 0
	var passages: int = 0
	var openings: Array[OpeningInfo] = builder.openings()
	for o: int in openings.size():
		for rect: OpeningRect in rects:
			if openings[o].centre.distance_to(rect.centre) < 1e-4:
				var window: bool = builder.opening_kind(o) == PlaceBuilder.OPENING_WINDOW
				windows += 1 if window else 0
				passages += 0 if window else 1
				assert_eq(window, rect != kept.door_rect(), "opening %d: only the door is a passage" % o)
	assert_eq(passages, 1, "the door is declared, a passage")
	assert_eq(windows, rects.size() - 1, "each window is declared, a window")


func test_the_kept_houses_door_is_walked_whole_and_the_court_has_a_path_to_its_floor() -> void:
	# Arrange
	var kept: PlaceKitHouse = (_built()["place"].get(&"houses") as Dictionary)[HOUSES[0]]
	var door: OpeningRect = kept.door_rect()
	var line: PackedVector3Array = _line(door.centre, door.normal)
	var inside: Vector3 = kept.last_frame().origin
	# Act
	var dir: String = _bake()
	if dir.is_empty():
		return
	var report: String = FileAccess.get_file_as_string(dir + "/report.txt")
	var mesh: NavigationMesh = _small_mesh(dir)
	# Assert
	assert_true(report.contains(NO_BREAKS), "the bake, the house's window in it, lists no break of world measure")
	assert_false(report.contains("Error:"), "the bake's report has no error")
	if not assert_not_null(mesh, "the cell has the small class's navigation"):
		return
	var corners: PackedVector3Array = mesh.get_vertices()
	var reached: Dictionary[int, bool] = _flood(_links(mesh), _start(mesh, corners))
	var stood: int = 0
	for point: Vector3 in line:
		if _on_reached(mesh, corners, reached, point):
			stood += 1
	assert_eq(stood, line.size(), "every step through the kept house's door is on navigation reached from the arrival")
	assert_true(_on_reached(mesh, corners, reached, inside),
			"the middle of the kept house's floor, %s, is reached from the arrival on the court" % inside)


func test_a_walker_from_the_arrival_passes_the_arch_and_the_ruins_door_at_least_as_well_as_the_kept_one() -> void:
	# Arrange
	var built: Dictionary = _built()
	var place: Object = built["place"]
	var lines: Dictionary[String, PackedVector3Array] = {}
	for house_name: StringName in HOUSES:
		var door: OpeningRect = ((place.get(&"houses") as Dictionary)[house_name] as PlaceKitHouse).door_rect()
		lines["the door of %s" % house_name] = _line(door.centre, door.normal)
	var arch: OpeningRect = ((place.get(&"walls") as Dictionary)[ARCHED] as AshlarWall).opening_rect()
	lines["the arch of %s" % ARCHED] = _line(arch.centre, arch.normal)
	# Act
	var dir: String = _bake()
	if dir.is_empty():
		return
	var report: String = FileAccess.get_file_as_string(dir + "/report.txt")
	var mesh: NavigationMesh = _small_mesh(dir)
	# Assert
	assert_true(report.contains("Line: cells: 1 cells;"), "the place bakes to one cell")
	assert_false(report.contains("Error:"), "the bake's report has no error")
	if not assert_not_null(mesh, "the cell has the small class's navigation"):
		return
	var corners: PackedVector3Array = mesh.get_vertices()
	var reached: Dictionary[int, bool] = _flood(_links(mesh), _start(mesh, corners))
	assert_true(reached.size() > 1, "the walker has ground to walk from the arrival: %d polygons" % reached.size())
	var stood: Dictionary[String, int] = {}
	for what: String in lines:
		stood[what] = 0
		for point: Vector3 in lines[what]:
			if _on_reached(mesh, corners, reached, point):
				stood[what] += 1
		assert_true(stood[what] > 0, "the walker reaches %s from the arrival" % what)
	var arch_line: String = "the arch of %s" % ARCHED
	assert_eq(stood[arch_line], lines[arch_line].size(), "every step through %s is on navigation reached from the arrival" % arch_line)
	assert_true(stood["the door of %s" % HOUSES[1]] >= stood["the door of %s" % HOUSES[0]],
			"the ruin's door is walked at least as well as the kept house's")


# The polygon of `mesh` a walker at the arrival stands on: the one near the ground whose middle is
# nearest the arrival; -1 when there is none.
func _start(mesh: NavigationMesh, corners: PackedVector3Array) -> int:
	var middles: PackedVector3Array = PackedVector3Array()
	for k: int in mesh.get_polygon_count():
		var middle: Vector3 = Vector3.ZERO
		for i: int in mesh.get_polygon(k):
			middle += corners[i]
		middles.append(middle / mesh.get_polygon(k).size())
	var start: int = -1
	for k: int in middles.size():
		if absf(middles[k].y) < FLOOR_BAND and (start < 0 or Vector2(middles[k].x, middles[k].z).distance_to(ARRIVAL)
				< Vector2(middles[start].x, middles[start].z).distance_to(ARRIVAL)):
			start = k
	return start


# The steps of a walker's straight line through an opening at `centre` facing `normal`, on the ground.
func _line(centre: Vector3, normal: Vector3) -> PackedVector3Array:
	var out: PackedVector3Array = PackedVector3Array()
	var flat: Vector3 = Vector3(normal.x, 0.0, normal.z).normalized()
	var steps: int = roundi(2.0 * WALK_REACH / WALK_STEP)
	for i: int in steps + 1:
		out.append(Vector3(centre.x, 0.0, centre.z) + flat * lerpf(WALK_REACH, -WALK_REACH, float(i) / steps))
	return out


# True when `point` lies, in plan, in a polygon of `reached` near the ground.
func _on_reached(mesh: NavigationMesh, corners: PackedVector3Array, reached: Dictionary[int, bool], point: Vector3) -> bool:
	for k: int in reached:
		var polygon: PackedInt32Array = mesh.get_polygon(k)
		var outline: PackedVector2Array = PackedVector2Array()
		var low: bool = true
		for i: int in polygon:
			outline.append(Vector2(corners[i].x, corners[i].z))
			low = low and absf(corners[i].y) < FLOOR_BAND
		if low and Geometry2D.is_point_in_polygon(Vector2(point.x, point.z), outline):
			return true
	return false


# Each polygon's neighbours: the polygons it shares an edge (two corners) with.
func _links(mesh: NavigationMesh) -> Array[PackedInt32Array]:
	var by_edge: Dictionary[int, PackedInt32Array] = {}
	var links: Array[PackedInt32Array] = []
	for k: int in mesh.get_polygon_count():
		links.append(PackedInt32Array())
		var polygon: PackedInt32Array = mesh.get_polygon(k)
		for i: int in polygon.size():
			var a: int = polygon[i]
			var b: int = polygon[(i + 1) % polygon.size()]
			var key: int = mini(a, b) * 1048576 + maxi(a, b)
			if not by_edge.has(key):
				by_edge[key] = PackedInt32Array()
			by_edge[key].append(k)
	for key: int in by_edge:
		var shared: PackedInt32Array = by_edge[key]
		for i: int in shared.size():
			for j: int in shared.size():
				if i != j and not links[shared[i]].has(shared[j]):
					links[shared[i]].append(shared[j])
	return links


# The polygons reached from `start` across shared edges.
func _flood(links: Array[PackedInt32Array], start: int) -> Dictionary[int, bool]:
	var seen: Dictionary[int, bool] = {}
	if start < 0:
		return seen
	seen[start] = true
	var queue: PackedInt32Array = PackedInt32Array([start])
	var at: int = 0
	while at < queue.size():
		for n: int in links[queue[at]]:
			if not seen.has(n):
				seen[n] = true
				queue.append(n)
		at += 1
	return seen


# The small class's navigation mesh of the one baked cell under `dir`; null when there is none.
func _small_mesh(dir: String) -> NavigationMesh:
	var manifest: PlaceManifest = ResourceLoader.load(dir + "/manifest.res", "", ResourceLoader.CACHE_MODE_IGNORE)
	if not assert_not_null(manifest, "the manifest loads"):
		return null
	var index: int = -1
	for i: int in manifest.nav_classes.size():
		if manifest.nav_classes[i].name == NAV_CLASS:
			index = i
	for cell: PlaceCell in manifest.cells:
		if index >= 0 and cell.square.has_point(ARRIVAL) and index < cell.nav_paths.size() and cell.nav_paths[index] != "":
			return ResourceLoader.load(cell.nav_paths[index], "", ResourceLoader.CACHE_MODE_IGNORE) as NavigationMesh
	return null


# The place built on a fresh builder: `{"builder", "place"}`.
func _built() -> Dictionary:
	var layout: PlaceLayout = PlaceLayout.read(LAYOUT)
	var builder: PlaceBuilder = PlaceBuilder.new(layout.place_seed(), Color(0, 0, 0, 0),
			PlaceBuilderFixtures.ground_kinds(), PlaceBuilderFixtures.knobs())
	var place: Object = (load(SCRIPT) as GDScript).new()
	place.call(&"build", builder, layout)
	return {"builder": builder, "place": place}


# Bakes the place once a run; returns its folder, or "" after failing the test.
func _bake() -> String:
	var dir: String = ROOT + "/" + PLACE
	if FileAccess.file_exists(dir + "/manifest.res"):
		return dir
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(ROOT))
	var args: Array[String] = [BAKE_SECONDS, OS.get_executable_path(), "--headless", "--fixed-fps", "60",
			"--path", ProjectSettings.globalize_path("res://"), "-s", "res://tools/bake_place.gd", "--",
			"--place", PLACE, "--out", ProjectSettings.globalize_path(dir)]
	var out: Array = []
	var code: int = OS.execute("timeout", args, out, true)
	if code != 0 or not FileAccess.file_exists(dir + "/manifest.res"):
		fail("the %s bake failed (%d):\n%s" % [PLACE, code, "\n".join(out)])
		return ""
	return dir
