## Place pipeline story 028, criterion 3 on real bake output (lead ruling 7): the test-only fixture
## `terrain_proving` lays rock masses and the cliff face `crags` with its trail `goat_trail`; its bake
## is read back. The `small` class's navigation runs along the cliff's ledge, from the ground at the
## trail's foot to its top, and the rock's faces collide on both faces (the collision bake's
## `backface_collision`, lead ruling 6): a ray from inside a mass is stopped by its face from behind.
##
## The bake runs once a run, to the same `user://` folder `terrain_water_test.gd` bakes the fixture
## to (a second engine process), and the tests read it.
extends "res://tests/support/test_case.gd"

const LAYOUT: String = "res://assets/places/terrain_proving/layout.tscn"
const SCRIPT: String = "res://tools/places/terrain_proving/place.gd"
const PLACE: String = "terrain_proving"
const ROOT: String = "user://terrain_water"
## The bake's time limit, seconds.
const BAKE_SECONDS: String = "300"
## The cliff and the mass the checks read, by their layout names.
const CLIFF: StringName = &"crags"
const MASS: StringName = &"old_tor"
## The size class whose path must run along the ledge.
const NAV_CLASS: StringName = &"small"
## Where a test arrives on the track (the layout's `arrival`), x and z.
const ARRIVAL: Vector2 = Vector2(14.0, 32.0)
## A ledge polygon: its middle at least this far over the ground (clear of the ground the trail
## starts from), within this of the trail's height, and within the ledge's depth behind the line.
const OVER_GROUND: float = 0.5
const NEAR_TREAD: float = 0.5
const LEDGE_DEPTH: float = 1.8
## The most the reached ledge polygons may leave uncovered along the trail, metres.
const ALONG_GAP: float = 2.0
## How near the trail's top end a reached polygon must be, metres along.
const TOP_REACH: float = 2.0
## How high inside the mass a ray starts, and how far it is cast, metres.
const INSIDE_RISE: float = 1.5
const RAY_LENGTH: float = 12.0

var _world: World3D = null
var _bodies: Array[RID] = []
var _keep: Array[Resource] = []


func after_each() -> void:
	for body: RID in _bodies:
		PhysicsServer3D.free_rid(body)
	_bodies.clear()
	_keep.clear()
	_world = null


func test_the_small_class_path_runs_from_the_track_along_the_cliffs_ledge_to_its_top() -> void:
	# Arrange
	var built: Object = _built_fixture()
	var line: PackedVector3Array = (built.get(&"cliff_lines") as Dictionary).get(CLIFF, PackedVector3Array())
	var trail: PackedVector3Array = (built.get(&"cliff_trails") as Dictionary).get(CLIFF, PackedVector3Array())
	if not assert_true(line.size() >= 2 and trail.size() >= 2, "the fixture lays the cliff with its trail"):
		return
	var mesh: NavigationMesh = _small_mesh(Vector2(line[0].x, line[0].z))
	if mesh == null:
		return
	var field: PlaceHeightField = built.get(&"field") as PlaceHeightField
	var vertices: PackedVector3Array = mesh.get_vertices()
	var links: Array[PackedInt32Array] = _links(mesh)
	var middles: PackedVector3Array = PackedVector3Array()
	for k: int in mesh.get_polygon_count():
		var middle: Vector3 = Vector3.ZERO
		for i: int in mesh.get_polygon(k):
			middle += vertices[i]
		middles.append(middle / float(mesh.get_polygon(k).size()))
	var along: Vector3 = Vector3(line[1].x - line[0].x, 0.0, line[1].z - line[0].z).normalized()
	var out: Vector3 = along.cross(Vector3.UP)
	var total: float = Vector2(line[1].x - line[0].x, line[1].z - line[0].z).length()
	# Act: the ledge's polygons, the path from the track, and the path along the ledge alone.
	var ledge: Dictionary[int, bool] = {}
	var s_of: Dictionary[int, float] = {}
	for k: int in middles.size():
		var m: Vector3 = middles[k]
		var rel: Vector3 = m - line[0]
		var s: float = rel.dot(along)
		var o: float = rel.dot(out)
		var tread: float = _trail_height(trail, line[0], along, s)
		if s < 0.0 or s > total or o > 0.0 or o < -LEDGE_DEPTH or is_nan(tread):
			continue
		if m.y - field.height(m.x, m.z) < OVER_GROUND or absf(m.y - tread) > NEAR_TREAD:
			continue
		ledge[k] = true
		s_of[k] = s
	var top: int = -1
	var low: int = -1
	for k: int in ledge:
		if top < 0 or s_of[k] > s_of[top]:
			top = k
		if low < 0 or s_of[k] < s_of[low]:
			low = k
	var from_track: Dictionary[int, bool] = _flood(links, _nearest(middles, ARRIVAL), {})
	var along_ledge: Dictionary[int, bool] = _flood(links, low, ledge)
	# Each reached polygon covers the stretch its corners span along the line (a long polygon's
	# middle stands far from its neighbours' though the two meet); the gap is the longest stretch
	# from the lowest to the topmost reached polygon that none covers.
	var spans: Array[Vector2] = []
	for k: int in along_ledge:
		var span: Vector2 = Vector2(INF, -INF)
		for i: int in mesh.get_polygon(k):
			var s: float = (vertices[i] - line[0]).dot(along)
			span = Vector2(minf(span.x, s), maxf(span.y, s))
		spans.append(span)
	spans.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.x < b.x)
	var gap: float = 0.0
	var covered: float = spans[0].y if not spans.is_empty() else 0.0
	for span: Vector2 in spans:
		gap = maxf(gap, span.x - covered)
		covered = maxf(covered, span.y)
	# Assert
	assert_true(ledge.size() > 0, "the small class's navigation has polygons on the ledge")
	if ledge.is_empty():
		return
	assert_true(from_track.has(top), "the path from the track reaches the ledge's top polygon at %.1f m along" % s_of[top])
	assert_true(along_ledge.has(top), "the ledge's polygons join from %.1f m to %.1f m along" % [s_of[low], s_of[top]])
	assert_true(total - s_of[top] <= TOP_REACH, "the path runs to the trail's top: %.1f of %.1f m" % [s_of[top], total])
	assert_true(gap <= ALONG_GAP, "the ledge's path leaves no stretch unmet over %.1f m (%.2f m)" % [ALONG_GAP, gap])


func test_a_ray_from_inside_a_rock_mass_is_stopped_by_its_face_from_behind_and_one_from_outside_too() -> void:
	# Arrange
	var built: Object = _built_fixture()
	var field: PlaceHeightField = built.get(&"field") as PlaceHeightField
	var layout: PlaceLayout = PlaceLayout.read(LAYOUT)
	var at: Vector3 = layout.anchor(MASS).origin
	var inside: Vector3 = Vector3(at.x, field.height(at.x, at.z) + INSIDE_RISE, at.z)
	if not _add_chunks():
		return
	var state: PhysicsDirectSpaceState3D = PhysicsServer3D.space_get_direct_state(_world.space)
	for way: Vector3 in [Vector3.RIGHT, Vector3.LEFT, Vector3.FORWARD, Vector3.BACK]:
		# Act
		var from_inside: Dictionary = state.intersect_ray(PhysicsRayQueryParameters3D.create(inside,
				inside + way * RAY_LENGTH))
		var outside: Vector3 = inside + way * RAY_LENGTH
		var from_outside: Dictionary = state.intersect_ray(PhysicsRayQueryParameters3D.create(outside, inside))
		# Assert
		assert_false(from_inside.is_empty(), "a ray from inside %s along %s is stopped" % [MASS, way])
		assert_false(from_outside.is_empty(), "a ray from outside %s against %s is stopped" % [MASS, -way])
		if from_inside.is_empty() or from_outside.is_empty():
			continue
		assert_true((from_inside["normal"] as Vector3).dot(-way) > 0.0,
				"from inside, the face met from behind turns toward the ray (%s)" % from_inside["normal"])
		assert_true((from_outside["normal"] as Vector3).dot(way) > 0.0,
				"from outside, the face turns toward the ray (%s)" % from_outside["normal"])
		assert_true((from_inside["position"] as Vector3).distance_to(inside) < RAY_LENGTH * 0.5,
				"from inside, the rock's own face stops it")


# --- helpers ---------------------------------------------------------------------------------------

# The trail's height `s` along the line from `start` along `along` (plan), NAN past its ends.
func _trail_height(trail: PackedVector3Array, start: Vector3, along: Vector3, s: float) -> float:
	var a: float = (trail[0] - start).dot(along)
	var b: float = (trail[trail.size() - 1] - start).dot(along)
	if s < minf(a, b) or s > maxf(a, b) or a == b:
		return NAN
	for i: int in range(1, trail.size()):
		var s0: float = (trail[i - 1] - start).dot(along)
		var s1: float = (trail[i] - start).dot(along)
		if s >= minf(s0, s1) and s <= maxf(s0, s1) and s0 != s1:
			return lerpf(trail[i - 1].y, trail[i].y, (s - s0) / (s1 - s0))
	return NAN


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


# The polygons reached from `start` across shared edges, through only those in `within` when it
# holds any.
func _flood(links: Array[PackedInt32Array], start: int, within: Dictionary[int, bool]) -> Dictionary[int, bool]:
	var seen: Dictionary[int, bool] = {}
	if start < 0:
		return seen
	seen[start] = true
	var queue: PackedInt32Array = PackedInt32Array([start])
	var at: int = 0
	while at < queue.size():
		for n: int in links[queue[at]]:
			if not seen.has(n) and (within.is_empty() or within.has(n)):
				seen[n] = true
				queue.append(n)
		at += 1
	return seen


# The polygon whose middle lies nearest `plan` (x, z).
func _nearest(middles: PackedVector3Array, plan: Vector2) -> int:
	var best: int = -1
	for k: int in middles.size():
		if best < 0 or Vector2(middles[k].x, middles[k].z).distance_to(plan) < Vector2(middles[best].x,
				middles[best].z).distance_to(plan):
			best = k
	return best


# The small class's navigation mesh of the baked cell holding `plan` (x, z); null (failing) when none.
func _small_mesh(plan: Vector2) -> NavigationMesh:
	var manifest: PlaceManifest = _manifest()
	if manifest == null:
		return null
	var index: int = -1
	for i: int in manifest.nav_classes.size():
		if manifest.nav_classes[i].name == NAV_CLASS:
			index = i
	if not assert_true(index >= 0, "the bake has a '%s' class" % NAV_CLASS):
		return null
	for cell: PlaceCell in manifest.cells:
		if cell.square.has_point(plan) and index < cell.nav_paths.size() and cell.nav_paths[index] != "":
			return ResourceLoader.load(cell.nav_paths[index], "", ResourceLoader.CACHE_MODE_IGNORE) as NavigationMesh
	fail("no cell holds %s with '%s' navigation" % [plan, NAV_CLASS])
	return null


# Enters every baked collision chunk as a static body in a scratch world, each checked for
# `backface_collision`. False (failing) when the bake failed.
func _add_chunks() -> bool:
	var manifest: PlaceManifest = _manifest()
	if manifest == null:
		return false
	_world = World3D.new()
	var chunks: int = 0
	for cell: PlaceCell in manifest.cells:
		for chunk: CellChunk in cell.chunks:
			var shape: ConcavePolygonShape3D = ResourceLoader.load(chunk.path, "",
					ResourceLoader.CACHE_MODE_IGNORE) as ConcavePolygonShape3D
			if shape == null:
				fail("chunk %s does not load" % chunk.path)
				continue
			assert_true(shape.backface_collision, "%s has backface_collision on" % chunk.path)
			_keep.append(shape)
			var body: RID = PhysicsServer3D.body_create()
			PhysicsServer3D.body_set_mode(body, PhysicsServer3D.BODY_MODE_STATIC)
			PhysicsServer3D.body_add_shape(body, shape.get_rid())
			PhysicsServer3D.body_set_collision_layer(body, 1)
			PhysicsServer3D.body_set_collision_mask(body, 0)
			PhysicsServer3D.body_set_space(body, _world.space)
			_bodies.append(body)
			chunks += 1
	return assert_true(chunks > 0, "the bake wrote collision chunks")


func _manifest() -> PlaceManifest:
	var dir: String = _bake()
	if dir.is_empty():
		return null
	var manifest: PlaceManifest = ResourceLoader.load(dir + "/manifest.res", "", ResourceLoader.CACHE_MODE_IGNORE)
	assert_not_null(manifest, "the manifest loads")
	return manifest


func _built_fixture() -> Object:
	var layout: PlaceLayout = PlaceLayout.read(LAYOUT)
	var builder: PlaceBuilder = PlaceBuilder.new(layout.place_seed(), Color(0, 0, 0, 0),
			PlaceBuilderFixtures.ground_kinds(), PlaceBuilderFixtures.knobs())
	var place: Object = (load(SCRIPT) as GDScript).new()
	place.call(&"build", builder, layout)
	assert_eq(builder.check(), PackedStringArray(), "the fixture builds clean")
	return place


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
