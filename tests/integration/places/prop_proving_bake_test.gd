## Place pipeline story 036, lead rulings 8 and 9: the test-only place `prop_proving` on real bake
## output. The place bakes to one cell; its well's shaft is 3 m deep under the ground with deep
## water at its foot, in the baked collision (lead ruling 13) as in the script's triangles; the shrine's id is in
## the manifest at its mark; and the carts and the crates collide in the baked collision.
##
## The bake runs once a run, to its own `user://` folder (a second engine process), and its report
## and manifest are read.
extends "res://tests/support/test_case.gd"

const LAYOUT: String = "res://assets/places/prop_proving/layout.tscn"
const SCRIPT: String = "res://tools/places/prop_proving/place.gd"
const PLACE: String = "prop_proving"
const ROOT: String = "user://prop_proving_bake"
## The bake's hang guard, seconds (a ceiling, not a count).
const BAKE_SECONDS: String = "300"
const CELLS: int = 1
const WELL: StringName = &"yard_well"
const SHAFT_DEPTH: float = 3.0
const WATER_DEPTH: float = 0.5
const DEEP: StringName = &"deep_water"
const SHRINE_ID: String = "prop_proving/shrine/wayside"
const SHRINE_KIND: StringName = &"shrine"
const SHRINE_MARK: StringName = &"wayside"
## How near the manifest's placement stands to the pier's frame in plan, metres.
const AT_MARK: float = 0.01
const CARTS: Array[StringName] = [&"whole_cart", &"broken_cart"]
const STACKS: Array[StringName] = [&"crates_a", &"crates_b", &"crates_c"]
const TIMBER: String = "res://assets/art/world/tiles/weathered_timber.png"
const FIT: float = 1e-3
## A ray's reach either side of a prop, metres, and how high over its foot it is cast: under the
## side board of the broken cart's bare side, which lies rolled down onto its axle's end.
const REACH: float = 1.5
const RAY_HEIGHT: float = 0.3
## The baked kinds read: the props', the ring's and the yard's ground.
const WOOD: StringName = &"wood"
const STONE: StringName = &"stone"
const GROUNDS: Array[StringName] = [&"dirt_road", &"grass"]
## The well's rays: how far over its ground the down rays start, the shaft ray's place off the
## middle (clear of the faces' shared corner there), how far beside the middle the ground and the
## ring are sought, the level ray's height, the ring's outer radius (half the table's 1.4 m), how
## far inside that a facet's middle and its knocked corner may stand, and how near the ground
## beside the ring lies to the well's own height.
const RAY_ABOVE: float = 5.0
const SHAFT_RAY_OFF: Vector3 = Vector3(0.11, 0.0, 0.07)
const BESIDE: float = 2.0
const RING_RAY_HEIGHT: float = 0.5
const RING_RADIUS: float = 0.7
const RING_FACET: float = 0.06
const GROUND_NEAR: float = 0.15


func test_the_place_builds_clean_with_its_wells_shaft_three_metres_deep_and_deep_water_at_its_foot() -> void:
	# Arrange
	var layout: PlaceLayout = PlaceLayout.read(LAYOUT)
	var builder: PlaceBuilder = PlaceBuilder.new(layout.place_seed(), Color(0, 0, 0, 0),
			PlaceBuilderFixtures.ground_kinds(), PlaceBuilderFixtures.knobs())
	var place: Object = (load(SCRIPT) as GDScript).new()
	# Act
	place.call(&"build", builder, layout)
	# Assert
	assert_eq(builder.check(), PackedStringArray(), "the place builds clean, every piece within budget")
	assert_true(builder.is_test_only(), "the place is test-only")
	var frames: Dictionary = place.get(&"frames")
	var levels: Dictionary = place.get(&"shaft_levels")
	if not assert_true(frames.has(WELL) and levels.has(WELL), "the well is built"):
		return
	var ground: float = (frames[WELL] as Transform3D).origin.y
	assert_almost_eq(ground - (levels[WELL] as Vector2).x, SHAFT_DEPTH, FIT, "the shaft's foot is 3 m under the ground")
	var water: int = 0
	for tri: BuilderTriangle in builder.triangles():
		if tri.is_water():
			water += 1
			assert_eq(tri.ground_kind, DEEP, "the well's water is deep water")
			assert_almost_eq(tri.a.y, ground - SHAFT_DEPTH + WATER_DEPTH, FIT, "and lies at the shaft's foot")
	assert_true(water > 0, "the well has water: %d faces" % water)
	for prop: StringName in CARTS + STACKS + ([SHRINE_MARK] as Array[StringName]):
		assert_true(frames.has(prop), "prop '%s' is built" % prop)


func test_the_bake_passes_to_one_cell_with_the_shrines_id_in_the_manifest_at_its_mark() -> void:
	# Arrange
	var layout: PlaceLayout = PlaceLayout.read(LAYOUT)
	# Act
	var dir: String = _bake()
	if dir.is_empty():
		return
	var report: String = FileAccess.get_file_as_string(dir + "/report.txt")
	var manifest: Resource = load(dir + "/manifest.res")
	# Assert
	assert_true(report.contains("Line: cells: %d cells;" % CELLS), "the place bakes to one cell:\n%s"
			% "\n".join(Array(report.split("\n")).filter(func(line: String) -> bool: return line.contains(" cells"))))
	var found: Variant = null
	for placement: Variant in manifest.get(&"placements"):
		if str(placement.get(&"id")) == SHRINE_ID:
			found = placement
	if not assert_not_null(found, "the manifest keeps the shrine's id"):
		return
	assert_eq(StringName(str(found.get(&"kind"))), SHRINE_KIND, "its kind is the mark's")
	var present: bool = false
	for entry: Variant in manifest.get(&"ids_present"):
		present = present or (str(entry.get(&"id")) == SHRINE_ID and StringName(str(entry.get(&"kind"))) == SHRINE_KIND)
	assert_true(present, "the manifest lists the shrine's id among the ids present, as a shrine")
	assert_false(report.contains("Error:"), "the bake's report has no error")
	var at: Vector3 = (found.get(&"transform") as Transform3D).origin
	var mark: Vector3 = layout.anchor(SHRINE_MARK).origin
	assert_true(Vector2(at.x - mark.x, at.z - mark.z).length() < AT_MARK, "it stands at the mark, where the pier is built: %s, %s" % [at, mark])


func test_the_baked_wells_shaft_is_open_three_metres_deep_with_deep_water_at_its_foot_and_a_ring_that_collides() -> void:
	# Arrange
	var dir: String = _bake()
	if dir.is_empty():
		return
	var frames: Dictionary = _frames()
	if not assert_true(frames.has(WELL), "the well is built"):
		return
	var middle: Vector3 = (frames[WELL] as Transform3D).origin
	var faces: PackedVector3Array = PackedVector3Array()
	var kinds: Array[StringName] = []
	_baked(dir, faces, kinds)
	# Act: a ray down the shaft beside its middle, one down beside the ring, one level at the ring.
	var down: Array[Dictionary] = _hits(faces, kinds, middle + SHAFT_RAY_OFF + Vector3.UP * RAY_ABOVE, Vector3.DOWN)
	var beside: Array[Dictionary] = _hits(faces, kinds, middle + Vector3(BESIDE, RAY_ABOVE, 0.0), Vector3.DOWN)
	var level: Array[Dictionary] = _hits(faces, kinds, middle + Vector3(-BESIDE, RING_RAY_HEIGHT, 0.0), Vector3.RIGHT)
	# Assert
	if not assert_eq(down.size(), 2, "down the baked shaft a ray meets the water and the floor, and no ground: %s" % [down]):
		return
	assert_eq(down[0]["kind"], DEEP, "the baked water is deep water")
	assert_almost_eq(middle.y - (down[0]["at"] as Vector3).y, SHAFT_DEPTH - WATER_DEPTH, FIT, "the baked water lies half a metre over the foot")
	assert_eq(down[1]["kind"], STONE, "the shaft's foot is stone")
	assert_almost_eq(middle.y - (down[1]["at"] as Vector3).y, SHAFT_DEPTH, FIT, "the baked shaft is 3 m deep under the well's ground")
	if assert_true(not beside.is_empty(), "the baked ground lies beside the ring"):
		assert_true(GROUNDS.has(beside[0]["kind"]) and absf((beside[0]["at"] as Vector3).y - middle.y) < GROUND_NEAR,
				"the ground beside the ring is the yard's, at the well's own height: %s" % [beside[0]])
	if assert_true(not level.is_empty(), "the baked ring collides"):
		assert_eq(level[0]["kind"], STONE, "the ring is stone")
		var gone: float = float(level[0]["far"])
		assert_true(gone > BESIDE - RING_RADIUS - FIT and gone < BESIDE - RING_RADIUS + RING_FACET,
				"the ring's outer face stands 0.7 m from the shaft's middle: met after %s m" % gone)


func test_the_baked_carts_and_crates_collide_from_both_sides() -> void:
	# Arrange
	var dir: String = _bake()
	if dir.is_empty():
		return
	var frames: Dictionary = _frames()
	var faces: PackedVector3Array = PackedVector3Array()
	var kinds: Array[StringName] = []
	_baked(dir, faces, kinds)
	# Act and assert: a level ray at each prop from either side first meets baked wood, on its own side.
	for prop: StringName in CARTS + STACKS:
		if not frames.has(prop):
			fail("prop '%s' is not built" % prop)
			continue
		var frame: Transform3D = frames[prop]
		var axis: Vector3 = frame.basis.z if CARTS.has(prop) else frame.basis.x
		var along: Vector3 = Vector3(axis.x, 0.0, axis.z).normalized()
		for way: float in [-1.0, 1.0]:
			var from: Vector3 = frame.origin + Vector3.UP * RAY_HEIGHT - along * way * REACH
			var met: Array[Dictionary] = _hits(faces, kinds, from, along * way)
			if not assert_true(not met.is_empty(), "a ray at '%s' from its %s side meets the baked collision" % [prop, "near" if way > 0.0 else "far"]):
				continue
			assert_eq(met[0]["kind"], WOOD, "'%s' from its %s side: the first face met is wood" % [prop, "near" if way > 0.0 else "far"])
			assert_true(float(met[0]["far"]) < REACH, "'%s' from its %s side: met on that side, after %s m" % [prop, "near" if way > 0.0 else "far", met[0]["far"]])


# Where the place's script built each prop (its frame on the ground), by its mark's name.
func _frames() -> Dictionary:
	var layout: PlaceLayout = PlaceLayout.read(LAYOUT)
	var builder: PlaceBuilder = PlaceBuilder.new(layout.place_seed(), Color(0, 0, 0, 0),
			PlaceBuilderFixtures.ground_kinds(), PlaceBuilderFixtures.knobs())
	var place: Object = (load(SCRIPT) as GDScript).new()
	place.call(&"build", builder, layout)
	return place.get(&"frames")


# Appends every face of the baked place's world collision to `faces` (three corners a face) and
# each face's ground kind to `kinds`, from the manifest's cells' chunks.
func _baked(dir: String, faces: PackedVector3Array, kinds: Array[StringName]) -> void:
	var manifest: PlaceManifest = ResourceLoader.load(dir + "/manifest.res", "", ResourceLoader.CACHE_MODE_IGNORE) as PlaceManifest
	if not assert_not_null(manifest, "the baked manifest loads"):
		return
	for cell: PlaceCell in manifest.cells:
		for chunk: CellChunk in cell.chunks:
			if chunk.body_only:
				continue
			var shape: ConcavePolygonShape3D = ResourceLoader.load(chunk.path, "", ResourceLoader.CACHE_MODE_IGNORE) as ConcavePolygonShape3D
			if not assert_not_null(shape, "%s loads" % chunk.path):
				continue
			var own: PackedVector3Array = shape.get_faces()
			faces.append_array(own)
			for face: int in own.size() / 3:
				kinds.append(chunk.kind_of_face(face))
	assert_true(kinds.size() > 0, "the baked place has collision: %d faces" % kinds.size())


# Every baked face the ray from `from` along `way` meets, nearest first: `at`, `kind` and `far`
# (metres from `from`). Either side of a face is met, as the baked shapes collide.
func _hits(faces: PackedVector3Array, kinds: Array[StringName], from: Vector3, way: Vector3) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for face: int in kinds.size():
		var at: Variant = Geometry3D.ray_intersects_triangle(from, way, faces[face * 3], faces[face * 3 + 1], faces[face * 3 + 2])
		if at != null:
			out.append({"at": at, "kind": kinds[face], "far": from.distance_to(at)})
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["far"]) < float(b["far"]))
	return out


# The place baked to `ROOT` by a second engine process, once a run; "" (failing) when it failed.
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
