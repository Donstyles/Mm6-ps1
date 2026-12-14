## Place pipeline story 018's picture test: `gate_court`, baked by a second engine process as the
## owner bakes it, drawn through the production shaders at 960 by 540 from five eyes and one figure
## view and one figure at a baked shadow's edge, with the manifest's haze, `shadow_keep` and sun, and
## the bridge's own shadow look.
##
## The eyes are worked from the layout's own marks and knobs (`PlaceLayout`), never typed here, so a
## mark the owner moves moves the still with it:
##   01 the arrival: the arrival placement's feet plus `EYE_HEIGHT`, facing its own facing;
##   02 the gate from inside: on the court, looking back at the passage's inner mouth;
##   03 the court from the stair's top: at the stair's head, looking over the court;
##   04 the walkway: on the rampart's walk near its west end, looking east along it and down over
##      the court below;
##   05 the doorway: the portcullis lifted, from the court through the passage to the road beyond;
##   06 the figure: a figure-sized caster on the court in sun, side-on to the sun;
##   07 the figure at the shadow's edge: the same caster standing on the edge of the rampart's baked
##      shadow on the court (found in the bake's `s` along a line `SHADOW_LINE_AT` across the court),
##      half in it and half in sun, so its own shadow and the baked shadow lie side by side on the
##      same paving (story 018 lead ruling 8). Measured and noted, not checked: the tone of a mover's
##      shadow is story 079's.
##
## Checks (under Compatibility; under Mobile or Forward+ only that the views draw):
##  1. Every still draws: 960 by 540, not blank.
##  2. The light is not flat: in every still the spread of luminance between its 5th and 95th
##     percentile pixels is at least `SPREAD_MIN` in 255 (story 017's grey first frame has 29).
##  3. Nothing is black: no still's 1st-percentile luminance is under `DARK_FLOOR` in 255.
##  4. The near air: the haze takes at most `NEAR_HAZE_MAX` at `NEAR_DISTANCE` (art bible Section 2,
##     the Near row), with the manifest's figures through `HazeFormulas.haze_amount`.
##  5. The doorway: round the passage and both its mouths, the baked haze colour of the drawn cells
##     changes across any triangle edge by no more than the fade's own slope plus `HAZE_STEP_MAX` in
##     255: the passage fades into the open air's haze without a step (still 05 shows it drawn).
##  6. The figure: its sun shadow falls on the baked ground (the ground in it is darker than beside it
##     by at least `SHADOW_DEPTH_MIN` of its light), never below `shadow_keep` of the light it has
##     without it (less `KEEP_SLACK`), and its dark side is never black (at least `shadow_keep` of the
##     ground's light under its feet, less `KEEP_SLACK`).
##
## The figure is a stand-in (ADR-0014's figure shader, `spatial_char_mover`, is not built): a capsule
## 1.8 m tall and 0.5 m across drawn with `spatial_env_baked`, casting the engine's shadow, its `s` 0
## (it takes no shadow, as Decision 7 has a figure take none), its light the ground's under its feet
## on the side facing the sun and `shadow_keep` of it on the side away, its haze colour the ground's.
##
## Run: `bash tests/picture/run_picture.sh places_gate_court`. Stills go to
## `production/qa/evidence/place-pipeline-story-018-gate-court-look/` only with `-- --stills`.
extends SceneTree

const OUT_DIR: String = "res://production/qa/evidence/place-pipeline-story-018-gate-court-look/"
const LAYOUT: String = "res://assets/places/gate_court/layout.tscn"
const BAKE_OUT: String = "user://gate_court_picture"
const BAKED: String = "res://src/render/shaders/spatial_env_baked.gdshader"
const SIZE: Vector2i = Vector2i(960, 540)
## ADR-0017 Decision 9's start values (`RenderRig.view_knob_values`), and the party view's field.
const EYE_HEIGHT: float = 1.6
const VIEW_NEAR: float = 0.1
const VIEW_FAR: float = 1000.0
const FOV: float = 75.0
## Frames let draw before a still is taken (shaders compile, the shadow settles).
const SETTLE_FRAMES: int = 12
## The bake's hang guard, seconds (a ceiling, not a count).
const BAKE_SECONDS: String = "180"
## Check 2: the least spread of luminance, 5th to 95th percentile, in 255.
const SPREAD_MIN: int = 60
## Check 3: the least 1st-percentile luminance, in 255.
const DARK_FLOOR: int = 20
## Check 4: art bible Section 2, distance haze, the Near row.
const NEAR_DISTANCE: float = 30.0
const NEAR_HAZE_MAX: float = 0.15
## Check 5: how far round the passage the haze colour is read, the largest step across an edge beyond
## the fade's own slope, in 255, and ADR-0001 Decision 13's `haze_blend` and `haze_fade_edge`.
const DOOR_REACH: float = 4.0
const HAZE_STEP_MAX: float = 3.0
const HAZE_BLEND: float = 4.0
const HAZE_FADE_EDGE: float = 0.26
## Check 6: the figure. Its size, where it stands from the court's south-west corner (a share of the
## court's width and depth), and how far the camera stands from it.
const FIGURE_HEIGHT: float = 1.8
const FIGURE_RADIUS: float = 0.25
const FIGURE_AT: Vector2 = Vector2(0.55, 0.45)
const FIGURE_CAMERA: float = 6.0
const SHADOW_DEPTH_MIN: float = 0.15
## Still 07: the share of the court's width where the line across the court toward the rampart is
## read, how far the eye stands from the figure (along the edge, and back from it into the sun), and
## the step the edge is looked for in, in metres.
const SHADOW_LINE_AT: float = 0.35
const EDGE_CAMERA: Vector2 = Vector2(5.0, 3.0)
const EDGE_STEP: float = 0.25
const KEEP_SLACK: float = 0.04
## The portcullis is lifted this far above its rest for still 05: its spring plus its head and a
## clearance, read from the layout's knobs (`passage_spring`) plus `GATE_LIFT_EXTRA`.
const GATE_LIFT_EXTRA: float = 2.3

var _failures: Array[String] = []
var _checks: int = 0
var _compat: bool = true
var _rig: RenderRig = null
var _bridge: RenderBridge = null
var _manifest: PlaceManifest = null
var _layout: PlaceLayout = null
var _stills: Dictionary[String, Image] = {}
var _notes: PackedStringArray = PackedStringArray()


func _initialize() -> void:
	_run()


func _expect(ok: bool, message: String) -> void:
	_checks += 1
	if not ok:
		_failures.append(message)
		print("PICTURE FAIL ", message)


func _note(line: String) -> void:
	_notes.append(line)
	print("PICTURE info: ", line)


func _run() -> void:
	_compat = RenderingServer.get_current_rendering_method() == "gl_compatibility"
	_layout = PlaceLayout.read(LAYOUT)
	_manifest = _bake()
	if _manifest == null or _layout == null:
		_expect(false, "gate_court did not bake, or its manifest or layout did not load")
	else:
		_rig = RenderRig.new()
		_bridge = _rig.set_up()
		_write_globals(_manifest)
		_check_near_haze()
		await _take_stills()
		if _compat:
			_check_stills()
	if OS.get_cmdline_user_args().has("--stills"):
		_save_stills()
	_manifest = null
	for child: Node in root.get_children():
		if child is SubViewport:
			child.free()
	await process_frame
	await process_frame
	if _rig != null:
		_rig.free_all()
	if _failures.is_empty():
		print("PICTURE PASS places_gate_court: %d checks, renderer %s" % [_checks, RenderingServer.get_current_rendering_method()])
		quit(0)
	else:
		print("PICTURE FAIL places_gate_court: %d of %d checks failed" % [_failures.size(), _checks])
		quit(1)


# --- the bake and the globals -------------------------------------------------------------------

# Bakes gate court as `bake_place.gd` is run by the owner, into `BAKE_OUT`, and loads its manifest.
func _bake() -> PlaceManifest:
	var args: Array[String] = [BAKE_SECONDS, OS.get_executable_path(), "--headless", "--fixed-fps", "60",
			"--path", ProjectSettings.globalize_path("res://"), "-s", "res://tools/bake_place.gd", "--",
			"--place", "gate_court", "--out", BAKE_OUT]
	var out: Array = []
	var code: int = OS.execute("timeout", args, out, true)
	if code != 0:
		print("PICTURE info: the bake exited %d:\n%s" % [code, "\n".join(out)])
		return null
	var path: String = BAKE_OUT + "/manifest.res"
	return ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_IGNORE) as PlaceManifest if FileAccess.file_exists(path) else null


# The manifest's figures, as `RenderBridge._write_manifest_globals` writes them for a held place.
func _write_globals(manifest: PlaceManifest) -> void:
	var haze: HazeFigures = manifest.haze
	RenderingServer.global_shader_parameter_set(&"haze_reach", haze.reach)
	RenderingServer.global_shader_parameter_set(&"haze_curve", haze.curve)
	RenderingServer.global_shader_parameter_set(&"haze_most", haze.most)
	RenderingServer.global_shader_parameter_set(&"haze_end", _haze_end())
	RenderingServer.global_shader_parameter_set(&"haze_tone_span", haze.tone_span)
	RenderingServer.global_shader_parameter_set(&"haze_near_rgb", _rgb(haze.near_colour))
	RenderingServer.global_shader_parameter_set(&"haze_far_rgb", _rgb(haze.far_colour))
	RenderingServer.global_shader_parameter_set(&"shadow_keep", _rgb(manifest.shadow_keep))


func _haze_end() -> float:
	return HazeFormulas.haze_end(_manifest.far_far, _manifest.view_far, VIEW_FAR)


# --- check 4 ------------------------------------------------------------------------------------

func _check_near_haze() -> void:
	var haze: HazeFigures = _manifest.haze
	var at: float = HazeFormulas.haze_amount(NEAR_DISTANCE, haze.reach, haze.curve, haze.most, _haze_end())
	_note("haze at 10, 20, 30, 50, 100 m: %.3f, %.3f, %.3f, %.3f, %.3f (reach %.1f, curve %.2f, most %.2f)" % [
			_haze(10.0), _haze(20.0), at, _haze(50.0), _haze(100.0), haze.reach, haze.curve, haze.most])
	_note("shadow_keep %s, shade_light %s, sun toward %s" % [_manifest.shadow_keep, _manifest.shade_light,
			_manifest.sun_direction])
	_expect(at <= NEAR_HAZE_MAX, "the haze takes %.3f at %.0f m, over the Near row's %.2f" % [at, NEAR_DISTANCE, NEAR_HAZE_MAX])


func _haze(dist: float) -> float:
	var haze: HazeFigures = _manifest.haze
	return HazeFormulas.haze_amount(dist, haze.reach, haze.curve, haze.most, _haze_end())


# --- the eyes -----------------------------------------------------------------------------------

func _take_stills() -> void:
	var lo: Vector3 = _layout.anchor(&"court_sw").origin
	var hi: Vector3 = _layout.anchor(&"court_ne").origin
	var mouth: Vector3 = _layout.anchor(&"gate").origin
	var foot: Vector3 = _layout.anchor(&"stair_foot").origin
	var walkway: float = _layout.knob(&"walkway_height")
	var head_x: float = foot.x + _layout.knob(&"stair_steps") * _layout.knob(&"stair_tread")
	var stair_z: float = hi.z - _layout.knob(&"stair_width") * 0.5
	var rampart: float = _layout.knob(&"rampart_thick")
	var spring: float = _layout.knob(&"passage_spring")

	var arrival: Transform3D = _arrival()
	var eye: Vector3 = arrival.origin + Vector3.UP * EYE_HEIGHT
	_stills["01-arrival-eye"] = await _draw(eye, eye - arrival.basis.z * 10.0, false)

	var inner: Vector3 = Vector3(lo.x, spring * 0.8, mouth.z)
	_stills["02-gate-from-inside"] = await _draw(Vector3(lo.x + 13.0, EYE_HEIGHT, mouth.z + 5.0), inner, false)

	var head: Vector3 = Vector3(head_x - 0.5, walkway + EYE_HEIGHT, stair_z)
	_stills["03-court-from-stair-top"] = await _draw(head, Vector3(lo.x + (hi.x - lo.x) * 0.3, 0.0, lo.z + (hi.z - lo.z) * 0.3), false)

	var walk: Vector3 = Vector3(lo.x + 3.0, walkway + EYE_HEIGHT, hi.z + rampart * 0.4)
	_stills["04-walkway"] = await _draw(walk, Vector3(lo.x + (hi.x - lo.x) * 0.6, walkway * 0.4, hi.z - (hi.z - lo.z) * 0.25), false)

	var door_eye: Vector3 = Vector3(lo.x + 7.0, EYE_HEIGHT, mouth.z + 0.6)
	var door_to: Vector3 = Vector3(mouth.x - 20.0, EYE_HEIGHT * 0.6, mouth.z - 1.0)
	var lift: float = spring + GATE_LIFT_EXTRA
	_stills["05-doorway-haze"] = await _draw(door_eye, door_to, true, lift)
	_check_doorway(mouth, lo)

	var at: Vector3 = Vector3(lo.x + (hi.x - lo.x) * FIGURE_AT.x, 0.0, lo.z + (hi.z - lo.z) * FIGURE_AT.y)
	at.y = _ground_y(at)
	var sun_flat: Vector3 = Vector3(_manifest.sun_direction.x, 0.0, _manifest.sun_direction.z).normalized()
	var side: Vector3 = sun_flat.cross(Vector3.UP).normalized()
	var fig_eye: Vector3 = at + side * FIGURE_CAMERA - sun_flat * 1.5 + Vector3.UP * EYE_HEIGHT
	_stills["06-figure-caster"] = await _draw(fig_eye, at + Vector3.UP * 0.6 - sun_flat * 1.2, false, 0.0, at)
	_check_figure(at, fig_eye, at + Vector3.UP * 0.6 - sun_flat * 1.2)

	var edge: Vector3 = _shadow_edge(lo.x + (hi.x - lo.x) * SHADOW_LINE_AT, lo.z + (hi.z - lo.z) * 0.5, hi.z)
	if edge == Vector3.INF:
		_expect(false, "no edge of the rampart's baked shadow was found on the court for still 07")
		return
	edge.y = _ground_y(edge)
	var edge_eye: Vector3 = edge + Vector3(EDGE_CAMERA.x, EYE_HEIGHT, -EDGE_CAMERA.y)
	var edge_to: Vector3 = edge + Vector3(-1.0, 0.5, 0.0)
	_stills["07-figure-at-shadow-edge"] = await _draw(edge_eye, edge_to, false, 0.0, edge)
	_note_edge(edge, edge_eye, edge_to)


func _arrival() -> Transform3D:
	for placement: PlacementInfo in _manifest.placements:
		if placement.arrival:
			return placement.transform
	return Transform3D.IDENTITY


# Where the rampart's baked shadow begins on the court along the line x = `x` from `z_sun` (in sun)
# toward `z_wall` (the rampart's foot): the middle of the first `EDGE_STEP` band whose up-facing
# grounded vertices have a mean `s` under 0.5, read from the cells as drawn. `Vector3.INF` if none.
func _shadow_edge(x: float, z_sun: float, z_wall: float) -> Vector3:
	var bands: int = ceili((z_wall - z_sun) / EDGE_STEP)
	var sums: PackedFloat64Array = PackedFloat64Array()
	var counts: PackedInt32Array = PackedInt32Array()
	sums.resize(bands)
	counts.resize(bands)
	for cell: PlaceCell in _manifest.cells:
		var scene: PackedScene = ResourceLoader.load(cell.scene_path) as PackedScene
		if scene == null:
			continue
		var node: Node = scene.instantiate()
		for child: Node in node.get_children():
			var mi: MeshInstance3D = child as MeshInstance3D
			if mi == null or mi.get_meta(&"shader", &"") != &"spatial_env_baked":
				continue
			var arrays: Array = mi.mesh.surface_get_arrays(0)
			var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
			var custom: PackedFloat32Array = arrays[Mesh.ARRAY_CUSTOM0]
			for i: int in verts.size():
				if normals[i].y < 0.9 or absf(verts[i].x - x) > EDGE_STEP * 2.0 or absf(verts[i].y) > 0.05:
					continue
				var band: int = floori((verts[i].z - z_sun) / EDGE_STEP)
				if band >= 0 and band < bands:
					sums[band] += custom[i * 4]
					counts[band] += 1
		node.free()
	for band: int in bands:
		if counts[band] > 0 and sums[band] / counts[band] < 0.5:
			return Vector3(x, 0.0, z_sun + (band + 0.5) * EDGE_STEP)
	return Vector3.INF


# Notes still 07's measured tones: the paving in the figure's shadow (on sunlit paving), in the
# rampart's baked shadow beside the figure, and in sun, as drawn.
func _note_edge(feet: Vector3, from: Vector3, to: Vector3) -> void:
	var image: Image = _stills.get("07-figure-at-shadow-edge")
	if image == null:
		_expect(false, "still 07 did not draw")
		return
	var camera: Camera3D = _projector(from, to)
	var toward: Vector3 = _manifest.sun_direction.normalized()
	var flat_toward: Vector3 = Vector3(toward.x, 0.0, toward.z).normalized()
	var length: float = FIGURE_HEIGHT * Vector2(toward.x, toward.z).length() / maxf(toward.y, 0.05)
	var mover: Vector3 = feet - flat_toward * (length * 0.5) + Vector3.UP * 0.02
	var baked: Vector3 = feet + Vector3(0.0, 0.02, 1.5)
	var sun: Vector3 = mover + Vector3.UP.cross(flat_toward).normalized() * 1.2
	var a: Color = _mean_at(image, camera, mover)
	var b: Color = _mean_at(image, camera, baked)
	var c: Color = _mean_at(image, camera, sun)
	camera.get_parent().free()
	_note("07 figure at the shadow's edge (%.2f, %.2f, %.2f): paving in its shadow %s, in the rampart's baked shadow %s, in sun %s; in light, the mover's shadow keeps %.3f of the sun's, the baked shadow %.3f (red)"
			% [feet.x, feet.y, feet.z, _hex(a), _hex(b), _hex(c), _lratio(a.r, c.r), _lratio(b.r, c.r)])


# The baked ground's height under `at`, from the cells' grounded meshes (the nearest up-facing vertex).
func _ground_y(at: Vector3) -> float:
	var found: Dictionary = _ground_sample(at)
	return found.get("y", at.y)


# The nearest up-facing grounded vertex to `at` in plan: {y, colour (the vertex colour, light / 2), haze}.
func _ground_sample(at: Vector3) -> Dictionary:
	var best: float = INF
	var out: Dictionary = {}
	for cell: PlaceCell in _manifest.cells:
		var scene: PackedScene = ResourceLoader.load(cell.scene_path) as PackedScene
		if scene == null:
			continue
		var node: Node = scene.instantiate()
		for child: Node in node.get_children():
			var mi: MeshInstance3D = child as MeshInstance3D
			if mi == null or mi.get_meta(&"shader", &"") != &"spatial_env_baked":
				continue
			var arrays: Array = mi.mesh.surface_get_arrays(0)
			var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
			var colours: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
			var custom: PackedFloat32Array = arrays[Mesh.ARRAY_CUSTOM0]
			for i: int in verts.size():
				if normals[i].y < 0.9:
					continue
				var d: float = Vector2(verts[i].x - at.x, verts[i].z - at.z).length()
				if d < best:
					best = d
					out = {"y": verts[i].y, "colour": colours[i], "s": custom[i * 4],
							"haze": Vector3(custom[i * 4 + 1], custom[i * 4 + 2], custom[i * 4 + 3])}
		node.free()
	return out


# --- drawing ------------------------------------------------------------------------------------

# Draws the place from `from` looking at `to`. `gate_open` lifts the part `lift` m; `figure` (not
# zero) stands the stand-in figure's feet there.
func _draw(from: Vector3, to: Vector3, gate_open: bool, lift: float = 0.0, figure: Vector3 = Vector3.ZERO) -> Image:
	var viewport: SubViewport = SubViewport.new()
	viewport.size = SIZE
	viewport.own_world_3d = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	var camera: Camera3D = Camera3D.new()
	camera.fov = FOV
	camera.near = VIEW_NEAR
	camera.far = VIEW_FAR
	var environment: Environment = Environment.new()
	environment.background_mode = Environment.BG_COLOR
	var far: Color = _manifest.haze.far_colour
	environment.background_color = Color(far.r, far.g, far.b, 1.0)
	camera.environment = environment
	viewport.add_child(camera)
	camera.look_at_from_position(from, to, Vector3.UP)
	var sun: DirectionalLight3D = _bridge.make_sun()
	sun.basis = Basis.looking_at(-_manifest.sun_direction.normalized(), Vector3.UP)
	viewport.add_child(sun)
	_bridge.hand_sun(sun)
	_bridge.present(ClockView.new())
	for cell: PlaceCell in _manifest.cells:
		var scene: PackedScene = ResourceLoader.load(cell.scene_path) as PackedScene
		if scene != null:
			viewport.add_child(scene.instantiate())
	for part: PlacePart in _manifest.parts:
		var part_scene: PackedScene = ResourceLoader.load(part.scene_path) as PackedScene
		if part_scene != null:
			var node: Node3D = part_scene.instantiate() as Node3D
			node.transform = part.rest_transform
			if gate_open:
				node.transform.origin += Vector3.UP * lift
			viewport.add_child(node)
	if figure != Vector3.ZERO:
		viewport.add_child(_figure(figure))
	for _i: int in SETTLE_FRAMES:
		await process_frame
	await RenderingServer.frame_post_draw
	var image: Image = viewport.get_texture().get_image()
	if image != null and not image.is_empty():
		image.convert(Image.FORMAT_RGB8)
	_bridge.hand_sun(null)
	viewport.free()
	return image


# The stand-in figure at `feet`: a capsule with the ground's light under its feet on its sun side and
# `shadow_keep` of it away from the sun, `s` 0, the ground's haze colour, casting the sun's shadow.
func _figure(feet: Vector3) -> MeshInstance3D:
	var ground: Dictionary = _ground_sample(feet)
	var light: Color = ground.get("colour", Color(0.36, 0.36, 0.36))
	var haze: Vector3 = ground.get("haze", _rgb(_manifest.haze_colour))
	var keep: Color = _manifest.shadow_keep
	var capsule: CapsuleMesh = CapsuleMesh.new()
	capsule.radius = FIGURE_RADIUS
	capsule.height = FIGURE_HEIGHT
	var arrays: Array = capsule.get_mesh_arrays()
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var colours: PackedColorArray = PackedColorArray()
	var custom: PackedFloat32Array = PackedFloat32Array()
	var toward: Vector3 = _manifest.sun_direction.normalized()
	for i: int in verts.size():
		var lit: float = smoothstep(-0.1, 0.4, normals[i].dot(toward))
		colours.append(Color(_keep_of(light.r, lerpf(keep.r, 1.0, lit)), _keep_of(light.g, lerpf(keep.g, 1.0, lit)),
				_keep_of(light.b, lerpf(keep.b, 1.0, lit)), 0.0))
		custom.append_array(PackedFloat32Array([0.0, haze.x, haze.y, haze.z]))
	arrays[Mesh.ARRAY_COLOR] = colours
	arrays[Mesh.ARRAY_CUSTOM0] = custom
	var mesh: ArrayMesh = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {},
			Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
	var material: ShaderMaterial = ShaderMaterial.new()
	material.shader = load(BAKED) as Shader
	mesh.surface_set_material(0, material)
	var node: MeshInstance3D = MeshInstance3D.new()
	node.mesh = mesh
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	node.position = feet + Vector3.UP * (FIGURE_HEIGHT * 0.5)
	return node


# A vertex colour (light / 2, drawn as `tex x bake x 2`) kept at `share` of its light in the space
# the shader's shadow multiplies (`to_light()`), as a mover's full shadow keeps the ground.
static func _keep_of(half: float, share: float) -> float:
	return PictureMeasure.to_display(PictureMeasure.to_light(minf(half * 2.0, 1.0)) * share) * 0.5


# --- checks 1 to 3 -------------------------------------------------------------------------------

func _check_stills() -> void:
	for key: String in _stills:
		var image: Image = _stills[key]
		_expect(image != null and image.get_size() == SIZE and not PictureMeasure.is_blank(image),
				"%s did not draw at %d by %d" % [key, SIZE.x, SIZE.y])
		if image == null or image.is_empty():
			continue
		var levels: PackedInt32Array = _luminance_percentiles(image, [1, 5, 50, 95])
		_note("%s: luminance 1st %d, 5th %d, median %d, 95th %d in 255" % [key, levels[0], levels[1], levels[2], levels[3]])
		_expect(levels[3] - levels[1] >= SPREAD_MIN, "%s is flat: 5th to 95th percentile luminance spans %d in 255, under %d"
				% [key, levels[3] - levels[1], SPREAD_MIN])
		_expect(levels[0] >= DARK_FLOOR, "%s has black in it: its 1st-percentile luminance is %d in 255, under %d"
				% [key, levels[0], DARK_FLOOR])


static func _luminance_percentiles(image: Image, percents: Array) -> PackedInt32Array:
	var counts: PackedInt32Array = PackedInt32Array()
	counts.resize(256)
	var data: PackedByteArray = image.get_data()
	var total: int = data.size() / 3
	for i: int in total:
		var y: int = int(round(0.2126 * data[i * 3] + 0.7152 * data[i * 3 + 1] + 0.0722 * data[i * 3 + 2]))
		counts[clampi(y, 0, 255)] += 1
	var out: PackedInt32Array = PackedInt32Array()
	for p: int in percents:
		var want: int = int(ceil(total * p / 100.0))
		var sum: int = 0
		for level: int in 256:
			sum += counts[level]
			if sum >= want:
				out.append(level)
				break
	return out


# --- check 5 ------------------------------------------------------------------------------------

# Every drawn triangle with a corner within `DOOR_REACH` of the passage (its two mouths and between)
# changes its baked haze colour (`CUSTOM0.gba`) across any edge by at most `HAZE_STEP_MAX` in 255
# plus the fade's own slope over one `HAZE_FADE_EDGE` (the rooms' difference x edge / blend): the
# passage fades into the open air's haze, never steps. Read from the cells as drawn.
func _check_doorway(mouth: Vector3, lo: Vector3) -> void:
	var half: float = _layout.knob(&"passage_width") * 0.5
	var region: AABB = AABB(Vector3(mouth.x - DOOR_REACH, -2.0, mouth.z - half - DOOR_REACH), Vector3.ZERO)
	region = region.expand(Vector3(lo.x + DOOR_REACH, 12.0, mouth.z + half + DOOR_REACH))
	var rooms_apart: float = 0.0
	for room: RoomInfo in _manifest.rooms:
		var c: Color = room.haze_colour if room.own_haze else _manifest.haze_colour
		rooms_apart = maxf(rooms_apart, _apart(c, _manifest.haze_colour))
	var bound: float = HAZE_STEP_MAX + rooms_apart * HAZE_FADE_EDGE / HAZE_BLEND
	var worst: float = 0.0
	var triangles: int = 0
	for cell: PlaceCell in _manifest.cells:
		var scene: PackedScene = ResourceLoader.load(cell.scene_path) as PackedScene
		if scene == null:
			continue
		var node: Node = scene.instantiate()
		for child: Node in node.get_children():
			var mi: MeshInstance3D = child as MeshInstance3D
			if mi == null:
				continue
			var arrays: Array = mi.mesh.surface_get_arrays(0)
			var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var custom: PackedFloat32Array = arrays[Mesh.ARRAY_CUSTOM0]
			var index: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
			for t: int in index.size() / 3:
				var ids: Array[int] = [index[t * 3], index[t * 3 + 1], index[t * 3 + 2]]
				if not (region.has_point(verts[ids[0]]) or region.has_point(verts[ids[1]]) or region.has_point(verts[ids[2]])):
					continue
				triangles += 1
				for k: int in 3:
					var a: int = ids[k] * 4
					var b: int = ids[(k + 1) % 3] * 4
					for c: int in range(1, 4):
						worst = maxf(worst, absf(custom[a + c] - custom[b + c]) * 255.0)
		node.free()
	_note("doorway: %d drawn triangles within %.0f m of the passage; the rooms' haze colours differ by up to %.1f in 255; the baked haze colour steps by at most %.2f in 255 across an edge (bound %.2f)"
			% [triangles, DOOR_REACH, rooms_apart, worst, bound])
	_expect(triangles > 100, "only %d drawn triangles near the passage" % triangles)
	_expect(worst <= bound, "the doorway's baked haze colour steps by %.2f in 255 across an edge, over %.2f" % [worst, bound])


static func _apart(a: Color, b: Color) -> float:
	return maxf(maxf(absf(a.r - b.r), absf(a.g - b.g)), absf(a.b - b.b)) * 255.0


# A camera posed as the still's, in a viewport of the still's size that draws nothing, for
# `unproject_position`. The caller frees its viewport (`camera.get_parent()`).
func _projector(from: Vector3, to: Vector3) -> Camera3D:
	var viewport: SubViewport = SubViewport.new()
	viewport.size = SIZE
	viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	root.add_child(viewport)
	var camera: Camera3D = Camera3D.new()
	camera.fov = FOV
	camera.near = VIEW_NEAR
	camera.far = VIEW_FAR
	viewport.add_child(camera)
	camera.look_at_from_position(from, to, Vector3.UP)
	return camera


# --- check 6 ------------------------------------------------------------------------------------

func _check_figure(feet: Vector3, from: Vector3, to: Vector3) -> void:
	var image: Image = _stills.get("06-figure-caster")
	if image == null:
		_expect(false, "the figure still did not draw")
		return
	var ground: Dictionary = _ground_sample(feet)
	_note("figure: the ground under its feet has s %.2f and baked light %s (vertex colour, light / 2)" % [ground.get("s", -1.0), ground.get("colour", Color())])
	_expect(float(ground.get("s", 0.0)) >= 0.99, "the figure does not stand in full sun (s %.2f): move FIGURE_AT" % ground.get("s", 0.0))
	var camera: Camera3D = _projector(from, to)
	var toward: Vector3 = _manifest.sun_direction.normalized()
	var flat_toward: Vector3 = Vector3(toward.x, 0.0, toward.z).normalized()
	# The shadow's middle lies away from the sun, about half the figure's shadow length from its feet.
	var length: float = FIGURE_HEIGHT * Vector2(toward.x, toward.z).length() / maxf(toward.y, 0.05)
	var in_shadow: Vector3 = feet - flat_toward * (length * 0.5) + Vector3.UP * 0.02
	var side: Vector3 = flat_toward.cross(Vector3.UP).normalized()
	var beside: Vector3 = in_shadow + side * 1.2
	var dark_side: Vector3 = feet + Vector3.UP * (FIGURE_HEIGHT * 0.55) - flat_toward * (FIGURE_RADIUS * 0.6) \
			+ (from - feet).normalized() * 0.2
	var a: Color = _mean_at(image, camera, in_shadow)
	var b: Color = _mean_at(image, camera, beside)
	var d: Color = _mean_at(image, camera, dark_side)
	camera.get_parent().free()
	var keep: Color = _manifest.shadow_keep
	var ratio: Vector3 = Vector3(_lratio(a.r, b.r), _lratio(a.g, b.g), _lratio(a.b, b.b))
	_note("figure: ground in its shadow %s, beside it %s, ratio in light %s, shadow_keep %s; its dark side %s" % [
			_hex(a), _hex(b), ratio, keep, _hex(d)])
	_expect(ratio.x <= 1.0 - SHADOW_DEPTH_MIN, "the figure's shadow is not on the ground: the ground in it keeps %.2f of the light beside it" % ratio.x)
	_expect(ratio.x >= keep.r - KEEP_SLACK and ratio.y >= keep.g - KEEP_SLACK and ratio.z >= keep.b - KEEP_SLACK,
			"the figure's shadow is darker than shadow_keep %s: %s" % [keep, ratio])
	var light: Color = ground.get("colour", Color())
	var floor_r: float = _keep_of(light.r, keep.r - KEEP_SLACK) * 2.0 * (1.0 - _haze(from.distance_to(feet)))
	_expect(d.r >= floor_r, "the figure's dark side is %s, darker than shadow_keep of the ground's light (%.3f)" % [_hex(d), floor_r])
	_expect(d.get_luminance() * 255.0 >= DARK_FLOOR, "the figure's dark side is black: %s" % _hex(d))


# The mean colour of the 5 by 5 pixels round `point`'s place in the still.
func _mean_at(image: Image, camera: Camera3D, point: Vector3) -> Color:
	var px: Vector2i = Vector2i(camera.unproject_position(point))
	var sum: Color = Color(0, 0, 0, 0)
	var n: int = 0
	for dx: int in range(-2, 3):
		for dy: int in range(-2, 3):
			var at: Vector2i = px + Vector2i(dx, dy)
			if at.x >= 0 and at.y >= 0 and at.x < SIZE.x and at.y < SIZE.y:
				sum += image.get_pixelv(at)
				n += 1
	return Color(sum.r / maxi(n, 1), sum.g / maxi(n, 1), sum.b / maxi(n, 1))


static func _lratio(a: float, b: float) -> float:
	return PictureMeasure.to_light(a) / maxf(PictureMeasure.to_light(b), 0.0001)


static func _hex(c: Color) -> String:
	return "(%d, %d, %d)" % [roundi(c.r * 255.0), roundi(c.g * 255.0), roundi(c.b * 255.0)]


static func _rgb(colour: Color) -> Vector3:
	return Vector3(colour.r, colour.g, colour.b)


# --- stills -------------------------------------------------------------------------------------

func _save_stills() -> void:
	var out_dir: String = ProjectSettings.globalize_path(OUT_DIR)
	DirAccess.make_dir_recursive_absolute(out_dir)
	for key: String in _stills:
		var image: Image = _stills[key]
		if image != null and not image.is_empty():
			image.save_png(out_dir.path_join("%s-960x540.png" % key))
	var stamp: String = "Story 018 stills. Godot %s, %s, adapter %s, written %s.\n%s\n" % [
			Engine.get_version_info()["string"], RenderingServer.get_current_rendering_method(),
			RenderingServer.get_video_adapter_name(), Time.get_datetime_string_from_system(), "\n".join(_notes)]
	var file: FileAccess = FileAccess.open(out_dir.path_join("stamp.txt"), FileAccess.WRITE)
	file.store_string(stamp)
	file.close()
