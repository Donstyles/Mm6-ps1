## Place pipeline story 038 on the baked proving ground (lead rulings 3, 7 and 8): `terrain_proving`
## bakes with four far layers east beyond the ridge, saved beside the cells as `far.scn` and named
## by the manifest; each is one plain mesh on the far shader, in no cell, casting nothing, within 600
## triangles; each is paler than the nearer by `layer_step` under the place's own haze; the sky's
## dome encloses them; and no cell's bounds moved for them. After the second pass (rulings 4 to 7):
## the ruined tower's far form and the far keep's, both beyond the rim, are saved after the
## layers, inside the dome, in `far_form_tone`, 100 m or more from the crest's overlook and the cells
## and 30 degrees or more of bearing apart as it sees them (rulings 23 to 25), and no room or cell holds either; the report gives each
## landmark, the pair's top profile gap and the crest overlook's clear sight, with no landmark
## warning; and each layer's note gives its top elevation. The bake runs once a run (a second
## engine process).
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
## Lead ruling 7: the landmark mark and its piece, the far keep, and the overlook on the crest.
const RUIN: String = "ruin"
const RUIN_PIECE: String = "terrain_proving/ruin"
const RUIN_FORM: String = "terrain_proving_ruin"
const FAR_KEEP: String = "far_keep"
const OVERLOOK: String = "crest_overlook"
## Story 040 ruling 6: the road the place script asks to lead the eye to the ruin.
const ROAD: String = "track"
## Lead rulings 23 and 24: where the overlook stands in plan (x, z), the least a far form stands from
## it and from the cells, metres, and the least bearing between the two forms as it sees them, degrees.
const OVERLOOK_PLAN: Vector2 = Vector2(64.0, 50.0)
const FORM_DISTANCE_MIN: float = 100.0
const BEARING_APART_MIN: float = 30.0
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
	assert_eq(root.get_child_count(), 6, "four layers, then the ruin's far form and the far keep's")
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
	var report: String = FileAccess.get_file_as_string(_bake() + "/report.txt")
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
		assert_true(report.contains("far layer '%s': " % NAMES[i]) and report.contains("tops out %.2f degrees up (mean top " % elevation),
				"the report gives %s its top elevation, %.2f degrees" % [NAMES[i], elevation])
		before = now
		mean_before = rad_to_deg(atan2(tops / maxi(top_count, 1), DISTANCES[i]))
		if i == 3:
			assert_almost_eq(highest, PEAKS_HEIGHT, EPS, "the far peaks stand near 170 m")
	root.free()


func test_the_far_keep_stands_beyond_the_rim_in_the_far_scene_and_the_ruin_is_seen_from_the_crest() -> void:
	var manifest: PlaceManifest = _manifest()
	if manifest == null:
		return
	var scene: PackedScene = ResourceLoader.load(manifest.far_path, "", ResourceLoader.CACHE_MODE_IGNORE) as PackedScene
	if not assert_not_null(scene, "the far scene loads"):
		return
	var root: Node = scene.instantiate()
	var report: String = FileAccess.get_file_as_string(_bake() + "/report.txt")
	var bounds: AABB = PlaceKitSky.bounds_of(manifest.cells)
	var dome: float = PlaceKitSky.radius_of(bounds, _bake_knobs().sky_dome_margin)
	var knobs: Dictionary = PlaceKitFarLayer.read_knobs(PlaceKitFarLayer.FILE, PackedStringArray())
	var bearings: PackedFloat64Array = PackedFloat64Array()
	for row: Array in [[RUIN_FORM, RUIN_PIECE, RUIN, 4, true], [FAR_KEEP, FAR_KEEP, FAR_KEEP, 5, true]]:
		var form: MeshInstance3D = root.get_node_or_null(String(row[0])) as MeshInstance3D
		if not assert_not_null(form, "the far form %s is in the far scene" % row[0]):
			continue
		assert_eq(form.get_index(), row[3], "after the four layers")
		assert_eq(form.cast_shadow, GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "it casts nothing")
		assert_eq((form.material_override as ShaderMaterial).shader.resource_path, FAR_SHADER, "on the far shader")
		var corners: PackedVector3Array = form.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		assert_true(corners.size() > 0 and corners.size() / 3 <= TRIANGLES_MAX, "%s is %d triangles" % [row[0], corners.size() / 3])
		for corner: Vector3 in corners:
			var beyond: bool = corner.x > bounds.end.x or corner.z > bounds.end.z
			assert_eq(beyond, bool(row[4]), "%s: the keep and the ruin both stand beyond the rim: %s" % [row[0], corner])
			assert_true(corner.distance_to(bounds.get_center()) < dome, "inside the sky's dome")
			assert_true(Vector2(corner.x, corner.z).distance_to(OVERLOOK_PLAN) >= FORM_DISTANCE_MIN,
					"%s: 100 m or more from the overlook: %s" % [row[0], corner])
			var off: Vector2 = Vector2(maxf(maxf(bounds.position.x - corner.x, corner.x - bounds.end.x), 0.0),
					maxf(maxf(bounds.position.z - corner.z, corner.z - bounds.end.z), 0.0))
			assert_true(off.length() >= FORM_DISTANCE_MIN, "%s: 100 m or more from the cells: %s" % [row[0], corner])
		var colours: PackedColorArray = form.mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]
		for colour: Color in colours:
			assert_true(colour.is_equal_approx(PlaceKitFarLayer.form_tone_of(knobs)), "%s is drawn in far_form_tone: %s" % [row[0], colour])
		var middle: Vector3 = form.mesh.get_aabb().get_center()
		bearings.append(rad_to_deg(atan2(middle.z - OVERLOOK_PLAN.y, middle.x - OVERLOOK_PLAN.x)))
		assert_true(report.contains("far form '%s': %d triangles" % [row[1], corners.size() / 3]), "the report gives its triangles")
		assert_true(report.contains("landmark '%s': far form '%s', %d triangles" % [row[2], row[1], corners.size() / 3]),
				"%s is a landmark" % row[2])
	root.free()
	if assert_eq(bearings.size(), 2):
		assert_true(absf(bearings[0] - bearings[1]) >= BEARING_APART_MIN, "the ruin bears %.1f degrees and the keep %.1f from the overlook"
				% [bearings[0], bearings[1]])
	assert_false(report.contains("a far form stands far"), "no far form is refused for standing near")
	assert_true(report.contains("landmarks '%s' and '%s': their top profiles are " % [RUIN, FAR_KEEP]), "the pair's gap is reported")
	assert_true(report.contains("overlook '%s': landmark '%s' is in clear sight" % [OVERLOOK, RUIN]), "the crest sees the ruin")
	assert_false(report.contains("from afar they read as one"), "the tower and the keep are not too alike")
	assert_eq(manifest.rooms.size(), 1, "no far form made a room: the open air only")


# Place pipeline story 040 (lead rulings 6 and 7): the proving ground asks the three composition
# checks in their warning form, and the bake's report carries a line for each: the road's share
# toward the ruin (it may warn), the four layers paler with distance, and the crest's clear sight.
func test_the_report_carries_the_three_composition_lines_the_place_script_asked_for() -> void:
	if _manifest() == null:
		return
	var report: String = FileAccess.get_file_as_string(_bake() + "/report.txt")
	var lead: RegEx = RegEx.create_from_string(("composition: lead_path: road '%s' leads the eye to landmark '%s' at \\d+ of \\d+"
			+ " samples, a share of \\d\\.\\d\\d \\(lead_share asks 0\\.70\\)") % [ROAD, RUIN])
	assert_not_null(lead.search(report), "the road's share toward the ruin is reported")
	assert_true(report.contains(("composition: paler_layers: each of 4 far layers is paler than the nearer one (mean haze luminance"
			+ " in 255, nearest first: '%s' ") % NAMES[0]), "the four layers are paler with distance")
	assert_true(report.contains("composition: clear_overlook: overlook '%s' has landmark '%s' in clear sight" % [OVERLOOK, RUIN]),
			"the crest's sight of the ruin is clear")
	assert_false(report.contains("composition: require_"), "every check is in its warning form")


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
