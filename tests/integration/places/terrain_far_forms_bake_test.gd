## Place pipeline story 038 on the baked proving ground (lead rulings 3, 7 and 8): `terrain_proving`
## bakes with four far layers east beyond the ridge, saved beside the cells as `far.scn` and named
## by the manifest; each is one plain mesh on the far shader, in no cell, casting nothing, within 600
## triangles; each is paler than the nearer by `layer_step` under the place's own haze; the sky's
## dome encloses them; and no cell's bounds moved for them. The landmark and overlook rulings are
## not built yet and have no test here. The bake runs once a run (a second engine process).
extends "res://tests/support/test_case.gd"

const PLACE: String = "terrain_proving"
const ROOT: String = "user://terrain_far_forms"
const BAKE_SECONDS: String = "600"
const FAR_SHADER: String = "res://src/render/shaders/spatial_env_far.gdshader"
## The story's own figures.
const NAMES: PackedStringArray = ["east_ridge", "east_mesa", "east_broken", "east_peaks"]
const DISTANCES: PackedFloat64Array = [130.0, 190.0, 310.0, 620.0]
## Lead ruling 14: the far peaks' height over the vista, metres, and the step the proving ground's
## distances must keep under `brown_fog`, in 255ths.
const PEAKS_HEIGHT: float = 170.0
const FOG_PRESET: String = "brown_fog"
const FOG_STEP: float = 8.0
const VISTA: Vector3 = Vector3(14.0, 2.0, 32.0)
const TRIANGLES_MAX: int = 600
const LAYER_STEP: float = 6.0
const CELL: float = 64.0
const EPS: float = 0.01


func test_the_baked_place_carries_four_far_layers_beside_its_cells_each_paler_than_the_nearer() -> void:
	var manifest: PlaceManifest = _manifest()
	if manifest == null:
		return
	assert_eq(manifest.far_path, _bake() + "/" + PlaceKitFarLayer.FILE_NAME, "the manifest names the far scene beside the cells")
	var scene: PackedScene = ResourceLoader.load(manifest.far_path, "", ResourceLoader.CACHE_MODE_IGNORE) as PackedScene
	if not assert_not_null(scene, "the far scene loads"):
		return
	var root: Node = scene.instantiate()
	assert_eq(root.get_child_count(), 4, "four layers")
	var knobs: Dictionary = PlaceKitFarLayer.read_knobs(PlaceKitFarLayer.FILE, PackedStringArray())
	var tone: Color = PlaceKitFarLayer.tone_of(knobs)
	var dome: float = PlaceKitSky.radius_of(PlaceKitSky.bounds_of(manifest.cells), _bake_knobs().sky_dome_margin)
	var middle: Vector3 = PlaceKitSky.bounds_of(manifest.cells).get_center()
	var before: float = -INF
	var report: String = FileAccess.get_file_as_string(_bake() + "/report.txt")
	for i: int in mini(root.get_child_count(), 4):
		var node: MeshInstance3D = root.get_child(i) as MeshInstance3D
		assert_eq(String(node.name), NAMES[i])
		assert_eq(node.cast_shadow, GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "it casts nothing")
		assert_eq((node.material_override as ShaderMaterial).shader.resource_path, FAR_SHADER, "on the far shader")
		assert_eq(node.get_child_count(), 0, "a mesh only: no body, no script")
		assert_null(node.get_script())
		var corners: PackedVector3Array = node.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		assert_true(corners.size() / 3 <= TRIANGLES_MAX and corners.size() > 0, "%s is %d triangles" % [NAMES[i], corners.size() / 3])
		var total: float = 0.0
		for corner: Vector3 in corners:
			assert_almost_eq(Vector2(corner.x - VISTA.x, corner.z - VISTA.z).length(), DISTANCES[i], EPS)
			assert_true(corner.distance_to(middle) < dome, "inside the sky's dome of %.1f m" % dome)
			var shown: Color = PlaceKitFarLayer.hazed(tone, corner.distance_to(VISTA), manifest.haze, float(knobs["haze_end"]))
			total += 255.0 * PlaceKitFarLayer.LUMA.dot(Vector3(shown.r, shown.g, shown.b))
		var now: float = total / corners.size()
		assert_true(now - before >= LAYER_STEP, "%s: mean haze luminance %.2f after %.2f" % [NAMES[i], now, before])
		assert_true(report.contains("far layer '%s': " % NAMES[i]) and report.contains("mean haze luminance %.2f in 255" % now),
				"the report gives %s its triangles and luminance" % NAMES[i])
		before = now
	root.free()


func test_under_brown_fog_every_step_is_8_in_255_and_each_layer_tops_out_above_the_nearer_ones_mean_top() -> void:
	var manifest: PlaceManifest = _manifest()
	if manifest == null:
		return
	var scene: PackedScene = ResourceLoader.load(manifest.far_path, "", ResourceLoader.CACHE_MODE_IGNORE) as PackedScene
	var presets: PlaceHazePresets = PlaceHazePresets.read_file(PlaceHazePresets.FILE, PackedStringArray())
	var fog: PlaceHazePresets.Preset = presets.preset(FOG_PRESET, PackedStringArray()) if presets != null else null
	if not assert_not_null(scene, "the far scene loads") or not assert_not_null(fog, "the shipped brown_fog reads"):
		return
	var knobs: Dictionary = PlaceKitFarLayer.read_knobs(PlaceKitFarLayer.FILE, PackedStringArray())
	var tone: Color = PlaceKitFarLayer.tone_of(knobs)
	var foot: float = VISTA.y - float(knobs["far_layer_foot_drop"])
	var root: Node = scene.instantiate()
	var before: float = -INF
	var mean_before: float = -INF
	for i: int in mini(root.get_child_count(), 4):
		var corners: PackedVector3Array = (root.get_child(i) as MeshInstance3D).mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		var total: float = 0.0
		var highest: float = -INF
		var tops: float = 0.0
		var top_count: int = 0
		for k: int in range(0, corners.size(), 3):
			for corner: Vector3 in [corners[k], corners[k + 1], corners[k + 2]]:
				var shown: Color = PlaceKitFarLayer.hazed(tone, corner.distance_to(VISTA), fog.figures, float(knobs["haze_end"]))
				total += 255.0 * PlaceKitFarLayer.LUMA.dot(Vector3(shown.r, shown.g, shown.b))
				highest = maxf(highest, corner.y - VISTA.y)
				if corner.y > VISTA.y:
					tops += corner.y - VISTA.y
					top_count += 1
		assert_true(corners[0].y <= foot + EPS and corners[corners.size() - 1].y <= foot + EPS, "%s ends at its foot" % NAMES[i])
		var now: float = total / corners.size()
		var elevation: float = rad_to_deg(atan2(highest, DISTANCES[i]))
		assert_true(now - before >= FOG_STEP, "%s under brown_fog: %.2f after %.2f" % [NAMES[i], now, before])
		assert_true(elevation > mean_before, "%s tops out %.2f degrees up, the nearer layer's mean top is %.2f" % [NAMES[i],
				elevation, mean_before])
		before = now
		mean_before = rad_to_deg(atan2(tops / maxi(top_count, 1), DISTANCES[i]))
		if i == 3:
			assert_almost_eq(highest, PEAKS_HEIGHT, EPS, "the far peaks stand near 170 m")
	root.free()


func test_no_cell_holds_or_reaches_for_a_far_layer() -> void:
	var manifest: PlaceManifest = _manifest()
	if manifest == null:
		return
	assert_eq(manifest.cells.size(), 2, "128 by 64 m is two cells still")
	for cell: PlaceCell in manifest.cells:
		assert_true(cell.bounds.end.x <= 2.0 * CELL + EPS and cell.bounds.size.x <= CELL + EPS, "cell %s keeps its square: %s"
				% [cell.cell_id, cell.bounds])
		assert_false(cell.scene_path.contains(PlaceKitFarLayer.FILE_NAME))


func _bake_knobs() -> PlaceBakeKnobs:
	return PlaceBakeKnobs.read_file(PlaceBakeKnobs.FILE, PackedStringArray())


func _manifest() -> PlaceManifest:
	var dir: String = _bake()
	if dir.is_empty():
		return null
	var manifest: PlaceManifest = ResourceLoader.load(dir + "/manifest.res", "", ResourceLoader.CACHE_MODE_IGNORE) as PlaceManifest
	if manifest == null:
		fail("no manifest in %s" % dir)
	return manifest


# Bakes the place once a run (a second engine process) and returns its folder, "" when it failed.
func _bake() -> String:
	var dir: String = ProjectSettings.globalize_path(ROOT + "/" + PLACE)
	if FileAccess.file_exists(dir + "/manifest.res"):
		return dir
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(ROOT))
	var args: Array[String] = [BAKE_SECONDS, OS.get_executable_path(), "--headless", "--fixed-fps", "60",
			"--path", ProjectSettings.globalize_path("res://"), "-s", "res://tools/bake_place.gd", "--",
			"--place", PLACE, "--out", dir]
	var out: Array = []
	var code: int = OS.execute("timeout", args, out, true)
	if code != 0 or not FileAccess.file_exists(dir + "/manifest.res"):
		fail("the %s bake failed (%d):\n%s" % [PLACE, code, "\n".join(out)])
		return ""
	return dir
