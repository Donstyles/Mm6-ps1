## Place pipeline story 027: ponds and rivers are water planes on shelving banks, deep water is a
## collision top with edge walls, and a river only runs downhill. Proved on the test-only fixture
## `terrain_proving` (lead ruling 5): its pond `mere` (20 by 14 m, surface -0.4 m, 1.5 m deep), its
## river `brook`, a wooden deck 0.5 m over the pond across its west edge line and a bridge 1.8 m over
## it across its east.
##
## Criteria 1 to 3 read the fixture as its script builds it (`PlaceBuilder`, `PlaceHeightField`,
## `PlaceTerrainWater`) and, for navigation, its bake. Criterion 4 drives the party's real walker
## (`CylinderWalker` over `PhysicsWorldQuery`, `WalkerScenes.Runner`) on the baked collision chunks
## entered as bodies (layer 1, or 3 when `body_only`), as ADR-0010's P9 spike did on its own
## shapes. The bake runs once a run, to `ROOT` under `user://` (a second engine process), and later
## tests read it.
extends "res://tests/support/test_case.gd"

const LAYOUT: String = "res://assets/places/terrain_proving/layout.tscn"
const SCRIPT: String = "res://tools/places/terrain_proving/place.gd"
const PLACE: String = "terrain_proving"
const ROOT: String = "user://terrain_water"
## The bake's hang guard, in seconds (a ceiling, not a count).
const BAKE_SECONDS: String = "300"
## The fixture's pond and river, by their layout lines' names.
const POND: StringName = &"mere"
const RIVER: StringName = &"brook"
## The fixture's decks (its script's `DECK_PLANS`, `DECK_ABOVE`, `DECK_THICK`): the low deck over
## the west edge line, the bridge over the east.
const LOW_DECK: Rect2 = Rect2(93.5, 12.0, 7.0, 2.0)
const BRIDGE: Rect2 = Rect2(109.5, 12.0, 7.0, 2.0)
const LOW_ABOVE: float = 0.5
const BRIDGE_ABOVE: float = 1.8
const DECK_THICK: float = 0.1
## ADR-0010 Decision 7's figures: the wall's rise over the surface and its cut under a span.
const WALL_RISE: float = 2.0
const WALL_CUT: float = 0.01
## A point of the edge line lies within this of `wade_depth` in depth (a 1 m grid's straight
## interpolation of a straight shelf: exact but for float slack and the outline's corners).
const LINE_SLACK: float = 0.02
## Heights the criteria compare exactly, but for float slack, metres.
const EXACT: float = 0.0001
## A wall top this near a deck's plan edge is the end of a stretch, not judged either way, metres.
const PLAN_MARGIN: float = 0.001
## The bank meets a river's surface within this, metres (criterion 3).
const BANK_MEETS: float = 0.1
## Along a river, its surface is read this often, metres.
const ALONG_STEP: float = 0.25
## A navigation polygon higher than this over the surface stands on a deck, metres.
const ON_DECK: float = 0.1
## The walk: the world step, the wading and walking speeds (m/s) and how long each lasts (s).
const STEP: float = 1.0 / 60.0
const WADE_SPEED: float = 3.0
const WADE_TIME: float = 2.0
const DECK_SPEED: float = 5.0
const DECK_TIME: float = 1.0
## The wade starts here under the bridge (depth 0.1 m) and heads west to the edge line at x 113.
const WADE_FROM: Vector2 = Vector2(114.6, 13.0)
const EAST_EDGE_X: float = 113.0
## The deck walk starts here on the low deck and heads west across the edge line at x 97.
const DECK_FROM: Vector2 = Vector2(99.5, 13.0)
const WEST_EDGE_X: float = 97.0
## The body stops this close to the wall (the skin and the sweep's margin), metres.
const AT_WALL: float = 0.02
## The walked deck's end agrees with the straight walk within this, metres.
const WALKED: float = 0.001


# --- unit: the cut and the river's surface ---------------------------------------------------------

func test_a_triangle_cut_on_a_depth_level_gives_a_triangle_and_a_quad_on_either_side() -> void:
	# Arrange
	var corners: PackedVector3Array = PackedVector3Array([Vector3(0, 0, 0), Vector3(2, 0, 0), Vector3(0, 0, 2)])
	var depths: PackedFloat64Array = PackedFloat64Array([0.0, 1.0, 1.0])
	# Act
	var cut: PlaceTerrainWater.Cut = PlaceTerrainWater.cut(corners, depths, 0.5)
	# Assert
	assert_eq(cut.pieces.size(), 3, "a triangle and a quad as two")
	assert_eq(cut.deeper, PackedByteArray([0, 1, 1]), "the lone shallow corner's piece is shallower")
	assert_eq(cut.edge, PackedVector3Array([Vector3(1, 0, 0), Vector3(0, 0, 1)]), "cut where the depth is 0.5")
	var area: float = 0.0
	for piece: PackedVector3Array in cut.pieces:
		area += (piece[2] - piece[0]).cross(piece[1] - piece[0]).y * 0.5
	assert_almost_eq(area, 2.0, EXACT, "the pieces keep the triangle's area and turn")


func test_a_river_surface_is_the_running_minimum_of_its_lower_bank_less_the_freeboard() -> void:
	# Arrange
	var knobs: PlaceTerrainKnobs = _knobs()
	var problems: PackedStringArray = PackedStringArray()
	var shape: PlaceTerrainShape = PlaceTerrainShape.from_settings(&"test_river",
			PackedVector3Array([Vector3(0, 0, 0), Vector3(4.0 * knobs.water_step, 0, 0)]),
			{"shape": "river", "width": 4.0, "depth": 1.0}, knobs, _seeds(), problems)
	assert_eq(problems, PackedStringArray(), "the river's settings read")
	var water: PlaceTerrainWater = PlaceTerrainWater.new(shape, knobs)
	# Five samples, left bank then right: the lower bank is 3, 2, 2.5 (rises), 1, 4 (rises).
	var banks: PackedFloat64Array = PackedFloat64Array([3.0, 5.0, 2.0, 6.0, 7.0, 2.5, 1.0, 1.5, 4.0, 4.0])
	assert_eq(water.bank_points().size(), banks.size(), "two bank points a sample")
	# Act
	water.set_banks(banks)
	# Assert
	var want: Array[float] = [3.0, 2.0, 2.0, 1.0, 1.0]
	for i: int in want.size():
		assert_almost_eq(water.profile_at(i * knobs.water_step), want[i] - knobs.river_freeboard, EXACT,
				"sample %d: the running minimum less the freeboard" % i)


# --- criterion 1: the shelving pool -------------------------------------------------------------------

func test_the_pond_bed_and_surface_are_cut_on_the_wade_depth_line_deep_faces_deep_water() -> void:
	# Arrange
	var builder: PlaceBuilder = _built_fixture()
	var field: PlaceHeightField = _field()
	var wade: float = _wade_depth()
	var pond: PlaceTerrainWater = _water(field, POND)
	var wrong: PackedStringArray = PackedStringArray()
	var deep_area: float = 0.0
	var wade_area: float = 0.0
	# Act
	for t: BuilderTriangle in builder.triangles():
		if t.call_name != &"terrain" and t.call_name != &"water":
			continue
		var mid: Vector3 = t.middle()
		if not pond.drawn_over(mid.x, mid.z):
			continue
		var bed: float = _drawn_depth(t, field)
		if absf(bed - wade) < LINE_SLACK:
			continue
		var deep: bool = bed > wade
		var area: float = (t.c - t.a).cross(t.b - t.a).length() * 0.5
		if t.call_name == &"water":
			if t.solid != deep or (deep and t.ground_kind != &"deep_water"):
				wrong.append("surface at %s (bed %.3f m down) solid %s kind %s" % [mid, bed, t.solid, t.ground_kind])
			if deep:
				deep_area += area
			elif bed > 0.0:
				wade_area += area
		elif bed > 0.0:
			var want: StringName = &"deep_water" if deep else &"wade"
			if t.ground_kind != want:
				wrong.append("bed at %s (%.3f m down) is %s, not %s" % [mid, bed, t.ground_kind, want])
	# Assert
	assert_eq(wrong.slice(0, 5), PackedStringArray(), "every face on its side of the wade_depth line")
	assert_true(deep_area > 50.0, "a deep part collides as deep_water: %.1f m2" % deep_area)
	assert_true(wade_area > 50.0, "a wading rim has no surface collision: %.1f m2" % wade_area)


func test_the_edge_walls_stand_on_the_wade_depth_line_from_the_bed_up() -> void:
	# Arrange
	var builder: PlaceBuilder = _built_fixture()
	var field: PlaceHeightField = _field()
	var wade: float = _wade_depth()
	# Act
	var walls: PackedVector3Array = builder.edge_walls()
	# Assert
	assert_true(walls.size() > 0, "the fixture has edge walls")
	var off: float = 0.0
	var not_upright: int = 0
	for f: int in walls.size() / 3:
		var n: Vector3 = (walls[f * 3 + 2] - walls[f * 3]).cross(walls[f * 3 + 1] - walls[f * 3])
		if absf(n.normalized().y) > EXACT:
			not_upright += 1
		for k: int in 3:
			var p: Vector3 = walls[f * 3 + k]
			off = maxf(off, absf(field.water_depth(p.x, p.z, field.height(p.x, p.z)) - wade))
	assert_eq(not_upright, 0, "every wall face is upright")
	assert_le(off, LINE_SLACK, "every wall corner stands on the wade_depth line: %.4f m off in depth" % off)


func test_navigation_has_no_polygon_over_the_deep_part() -> void:
	# Arrange
	var dir: String = _bake()
	if dir.is_empty():
		return
	var manifest: PlaceManifest = ResourceLoader.load(dir + "/manifest.res", "", ResourceLoader.CACHE_MODE_IGNORE)
	if not assert_not_null(manifest, "the manifest loads"):
		return
	var field: PlaceHeightField = _field()
	var deep: Array[PackedVector2Array] = _deep_surface(_built_fixture())
	var over: PackedStringArray = PackedStringArray()
	var polygons: int = 0
	# Act
	for cell: PlaceCell in manifest.cells:
		for path: String in cell.nav_paths:
			var mesh: NavigationMesh = ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_IGNORE)
			if mesh == null:
				continue
			var vertices: PackedVector3Array = mesh.get_vertices()
			for k: int in mesh.get_polygon_count():
				var centre: Vector3 = Vector3.ZERO
				var polygon: PackedInt32Array = mesh.get_polygon(k)
				for i: int in polygon:
					centre += vertices[i]
				centre /= float(polygon.size())
				polygons += 1
				var bed: float = field.water_depth(centre.x, centre.z, field.height(centre.x, centre.z))
				var surface: float = bed + field.height(centre.x, centre.z)
				if centre.y < surface + ON_DECK and _over_any(deep, Vector2(centre.x, centre.z)):
					over.append("%s %s at %s, %.3f m deep" % [cell.cell_id, path, centre, bed])
	# Assert
	assert_true(polygons > 0, "the bake has navigation")
	assert_eq(over.slice(0, 5), PackedStringArray(), "no polygon over deep water: %d" % over.size())


# --- criterion 2: the deck over the edge line --------------------------------------------------------

func test_the_wall_ends_0_01_m_under_the_decks_lowest_face_and_2_m_over_the_surface_beside_it() -> void:
	# Arrange
	var builder: PlaceBuilder = _built_fixture()
	var pond: PlaceTerrainWater = _water(_field(), POND)
	var surface: float = pond.shape.surface
	var walls: PackedVector3Array = builder.edge_walls()
	var under_low: int = 0
	var under_bridge: int = 0
	var beside: int = 0
	var wrong: PackedStringArray = PackedStringArray()
	# Act
	for p: Vector3 in walls:
		if p.y < surface or not pond.drawn_over(p.x, p.z):
			continue
		var want: float = surface + WALL_RISE
		if _inside(LOW_DECK, p, PLAN_MARGIN):
			want = surface + LOW_ABOVE - WALL_CUT
			under_low += 1
		elif _inside(BRIDGE, p, PLAN_MARGIN):
			want = surface + BRIDGE_ABOVE - WALL_CUT
			under_bridge += 1
		elif _inside(LOW_DECK, p, -PLAN_MARGIN) or _inside(BRIDGE, p, -PLAN_MARGIN):
			continue
		else:
			beside += 1
		if absf(p.y - want) > EXACT:
			wrong.append("wall top at %s, not %.4f" % [p, want])
	# Assert
	assert_eq(wrong.slice(0, 5), PackedStringArray(), "every wall top where it belongs")
	assert_true(under_low > 0, "set-up: the low deck spans the edge line")
	assert_true(under_bridge > 0, "set-up: the bridge spans the edge line")
	assert_true(beside > 0, "set-up: the wall stands beside the decks")


# --- criterion 3: the river runs downhill, the pond is flat ------------------------------------------

func test_a_rivers_surface_never_rises_along_the_flow_and_its_bank_meets_it_within_0_1_m() -> void:
	# Arrange
	var field: PlaceHeightField = _field()
	var river: PlaceTerrainWater = _water(field, RIVER)
	var length: float = river.shape.length()
	var rises: int = 0
	# Act
	var along: float = ALONG_STEP
	while along <= length:
		if river.profile_at(along) > river.profile_at(along - ALONG_STEP):
			rises += 1
		along += ALONG_STEP
	var worst: float = 0.0
	for p: Vector2 in river.bank_points():
		worst = maxf(worst, absf(field.height(p.x, p.y) - river.level(p.x, p.y)))
	# Assert
	assert_eq(rises, 0, "the surface never rises along the line")
	assert_true(river.profile_at(0.0) > river.profile_at(length), "set-up: the river falls: %.3f m to %.3f m"
			% [river.profile_at(0.0), river.profile_at(length)])
	assert_le(worst, BANK_MEETS, "the bank meets the surface: %.4f m off at worst" % worst)
	assert_eq(river.grade_problems(), PackedStringArray(), "within river_grade_max")


func test_a_ponds_surface_is_flat() -> void:
	# Arrange
	var builder: PlaceBuilder = _built_fixture()
	var pond: PlaceTerrainWater = _water(_field(), POND)
	var corners: int = 0
	var off: float = 0.0
	# The surface as a mesh corner holds it (single precision), which every corner must equal.
	var level: float = Vector3(0.0, pond.shape.surface, 0.0).y
	# Act
	for t: BuilderTriangle in builder.triangles():
		if t.call_name != &"water" or not pond.drawn_over(t.middle().x, t.middle().z):
			continue
		for p: Vector3 in [t.a, t.b, t.c]:
			off = maxf(off, absf(p.y - level))
			corners += 1
	# Assert
	assert_true(corners > 0, "the pond has a surface")
	assert_eq(off, 0.0, "every corner at the pond's surface")


# --- criterion 4: the walker on the baked collision --------------------------------------------------

func test_a_body_wading_under_the_bridge_is_stopped_at_the_edge() -> void:
	# Arrange
	var field: PlaceHeightField = _field()
	var start: Vector3 = Vector3(WADE_FROM.x, field.height(WADE_FROM.x, WADE_FROM.y), WADE_FROM.y)
	var runner: WalkerScenes.Runner = _runner(start)
	if runner == null:
		return
	# Act
	var most: float = INF
	for i: int in roundi(WADE_TIME / STEP):
		runner.step(Vector3(-WADE_SPEED, 0.0, 0.0), STEP)
		most = minf(most, runner.run.end.x - WalkerBodies.RADIUS)
	runner.close()
	var run: WalkerScenes.Run = runner.run
	# Assert
	var underside: float = _water(field, POND).shape.surface + BRIDGE_ABOVE
	assert_true(run.end.y + WalkerBodies.HEIGHT < underside, "set-up: the body stands under the bridge")
	assert_true(most >= EAST_EDGE_X - AT_WALL, "never past the edge wall: the front reached x %.4f" % most)
	assert_almost_eq(run.end.x, EAST_EDGE_X + WalkerBodies.RADIUS, AT_WALL, "stopped at the edge")
	assert_eq(run.cannot_stand_steps.size(), 0, "no CANNOT_STAND")


func test_a_body_on_the_deck_crosses_the_edge_line_and_meets_nothing() -> void:
	# Arrange
	var surface: float = _water(_field(), POND).shape.surface
	var start: Vector3 = Vector3(DECK_FROM.x, surface + LOW_ABOVE + DECK_THICK, DECK_FROM.y)
	var runner: WalkerScenes.Runner = _runner(start)
	if runner == null:
		return
	var walked: Vector3 = start + Vector3(-DECK_SPEED * DECK_TIME, 0.0, 0.0)
	# Act
	for i: int in roundi(DECK_TIME / STEP):
		runner.step(Vector3(-DECK_SPEED, 0.0, 0.0), STEP)
	runner.close()
	var run: WalkerScenes.Run = runner.run
	# Assert
	assert_eq(run.undone, 0, "no undone piece")
	assert_eq(run.left_ground_at.size(), 0, "no LEFT_GROUND")
	assert_true(run.end.distance_to(walked) <= WALKED, "walked the deck to %s, ended at %s" % [walked, run.end])
	assert_true(run.end.x < WEST_EDGE_X - WalkerBodies.RADIUS, "set-up: the body crossed the edge line")


# --- helpers ----------------------------------------------------------------------------------------

func _knobs() -> PlaceTerrainKnobs:
	return PlaceTerrainKnobs.read_file(PlaceTerrainKnobs.FILE, PackedStringArray())


func _seeds() -> Callable:
	var layout: PlaceLayout = PlaceLayout.read(LAYOUT)
	return func(seed_name: StringName) -> int: return StableHash.stream_seed(layout.place_seed(), seed_name)


func _wade_depth() -> float:
	return PlaceTerrainWater.read_wade_depth(PlaceTerrainWater.MOVEMENT_FILE, PackedStringArray())


func _field() -> PlaceHeightField:
	var layout: PlaceLayout = PlaceLayout.read(LAYOUT)
	var problems: PackedStringArray = PackedStringArray()
	var knobs: PlaceTerrainKnobs = _knobs()
	var shapes: Array[PlaceTerrainShape] = PlaceHeightField.shapes_from_layout(layout, knobs, _seeds(), problems)
	assert_eq(problems, PackedStringArray(), "the fixture's shapes read")
	return PlaceHeightField.new(shapes, knobs, 0.0, _seeds())


func _water(field: PlaceHeightField, water_name: StringName) -> PlaceTerrainWater:
	for water: PlaceTerrainWater in field.waters():
		if water.shape.shape_name == water_name:
			return water
	fail("the fixture has no water '%s'" % water_name)
	return null


func _built_fixture() -> PlaceBuilder:
	var layout: PlaceLayout = PlaceLayout.read(LAYOUT)
	var builder: PlaceBuilder = PlaceBuilder.new(layout.place_seed(), Color(0, 0, 0, 0),
			PlaceBuilderFixtures.ground_kinds(), PlaceBuilderFixtures.knobs())
	var place: Object = (load(SCRIPT) as GDScript).new()
	place.call(&"build", builder, layout)
	assert_eq(builder.check(), PackedStringArray(), "the fixture builds clean")
	return builder


# True when `p` lies inside `plan` in x and z, shrunk by `margin` (grown when negative).
# The plan of every surface face the build made deep (`deep_water`, colliding): the deep part as
# drawn, its corners chamfered where a straight triangle crosses the outline's corner bisectors.
func _deep_surface(builder: PlaceBuilder) -> Array[PackedVector2Array]:
	var out: Array[PackedVector2Array] = []
	for t: BuilderTriangle in builder.triangles():
		if t.call_name == &"water" and t.solid and t.ground_kind == &"deep_water":
			out.append(PackedVector2Array([Vector2(t.a.x, t.a.z), Vector2(t.b.x, t.b.z), Vector2(t.c.x, t.c.z)]))
	return out


# True when `at` lies inside any of the plan triangles `faces`.
func _over_any(faces: Array[PackedVector2Array], at: Vector2) -> bool:
	for f: PackedVector2Array in faces:
		if Geometry2D.point_is_inside_triangle(at, f[0], f[1], f[2]):
			return true
	return false


# How deep the water stands over face `t`'s middle as the mesh draws it: a bed face's own height
# there, or under a surface face the bed straight across its corners (the field is creased on the
# outline's corner bisectors, which a straight triangle does not follow).
func _drawn_depth(t: BuilderTriangle, field: PlaceHeightField) -> float:
	var mid: Vector3 = t.middle()
	if t.call_name != &"water":
		return field.water_depth(mid.x, mid.z, mid.y)
	var total: float = 0.0
	for p: Vector3 in [t.a, t.b, t.c]:
		total += field.water_depth(p.x, p.z, field.height(p.x, p.z))
	return total / 3.0


func _inside(plan: Rect2, p: Vector3, margin: float) -> bool:
	return p.x > plan.position.x + margin and p.x < plan.end.x - margin \
			and p.z > plan.position.y + margin and p.z < plan.end.y - margin


# The fixture baked to `ROOT` by a second engine process, once a run; "" (failing) when it failed.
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


# A runner for the party at `start` with every baked chunk entered as a body (layer 1, or 3 when
# `body_only`) and its kinds held; the runner's own scene (`WALL`, round the origin) lies far from the
# pond. Null (failing) when the bake failed.
func _runner(start: Vector3) -> WalkerScenes.Runner:
	var dir: String = _bake()
	if dir.is_empty():
		return null
	var manifest: PlaceManifest = ResourceLoader.load(dir + "/manifest.res", "", ResourceLoader.CACHE_MODE_IGNORE)
	if not assert_not_null(manifest, "the manifest loads"):
		return null
	var runner: WalkerScenes.Runner = WalkerScenes.Runner.new(WalkerScenes.Scene.WALL, 0.0, start)
	var walls: int = 0
	for cell: PlaceCell in manifest.cells:
		for chunk: CellChunk in cell.chunks:
			var shape: ConcavePolygonShape3D = ResourceLoader.load(chunk.path, "",
					ResourceLoader.CACHE_MODE_IGNORE) as ConcavePolygonShape3D
			if shape == null:
				fail("chunk %s does not load" % chunk.path)
				continue
			var body: RID = runner.add_trimesh(shape.get_faces(), 4 if chunk.body_only else 1)
			runner.kinds.add_chunk(body, chunk)
			if chunk.body_only:
				walls += 1
	assert_true(walls > 0, "set-up: the bake wrote body-only edge-wall chunks")
	return runner
