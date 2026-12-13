## Period rendering story 014's picture test (ADR-0002 Decision 2 and Decision 9, Validation 17's
## dark end as a test quad): draws test quads with the project's renderer and measures pixels.
## Run: `bash tests/picture/run_picture.sh render_screen_and_haze`. Writes the retained stills to
## `production/qa/evidence/period-rendering-story-014-screen-and-haze/`, only when run with `-- --stills`.
## Checks (all under Compatibility; under Mobile or Forward+ only that every quad compiles and draws):
##  1. `to_screen(c)`: c from 0.2 to 1.0 shows c x 255 within 1; 0.10 shows 22 and 0.05 shows 7
##     within 2; 0 to 0.25 shows 65 distinct levels (no banding).
##  2. `engine_light(c)` shows the renderer's cubic.
##  3. The haze at 8, 20, 38, 120 and 300 m, for grey 0.5, matches the look test's own `env_haze`
##     drawn beside it within 2 in 255, and the same formula worked in this script; h at 300 m is
##     0.93 within 0.01; no distance gives the haze colour whole. These run with `haze_end` 0, the
##     one curve's no-climb branch (a fog place, or no place held: min(w, haze_most)).
##  3b. Story 035, the one curve's main branch: with `haze_end` set, h at 300 m (past the 0.60 knee
##     at 115.9 m) is `HazeFormulas.haze_amount`'s 0.611 within 0.01 and the quad shows the worked
##     colour within 2 in 255, and h at 38 m (inside the knee) is the near curve's as before.
##  4. Both haze colour branches (CUSTOM0.gba per vertex, instance uniform) compile and draw.
extends SceneTree

const OUT_DIR: String = "res://production/qa/evidence/period-rendering-story-014-screen-and-haze/"
const SCREEN_SHADER: String = "res://tests/fixtures/render/spatial_test_screen.gdshader"
const HAZE_SHADER: String = "res://tests/fixtures/render/spatial_test_haze_plain.gdshader"
const ROOM_VERTEX_SHADER: String = "res://tests/fixtures/render/spatial_test_haze_room_vertex.gdshader"
const ROOM_INSTANCE_SHADER: String = "res://tests/fixtures/render/spatial_test_haze_room_instance.gdshader"
## The look test's own haze include, read as text for the reference drawing.
const LOOK_TEST_HAZE: String = "res://prototypes/look-test-room/shaders/env_haze.gdshaderinc"

## The look test's figures (ADR-0002 Decision 9): the globals the bridge will be given by a manifest.
const REACH: float = 125.0
const CURVE: float = 1.15
const MOST: float = 0.93
## A lower cap, to see that haze_most is what stops the haze.
const CAPPED_MOST: float = 0.5
const TONE_SPAN: Vector2 = Vector2(20.0, 260.0)
const NEAR_RGB: Vector3 = Vector3(0.690, 0.715, 0.655)
const FAR_RGB: Vector3 = Vector3(0.830, 0.845, 0.790)
const DISTANCES: Array[float] = [8.0, 20.0, 38.0, 120.0, 300.0]
const SURFACE: float = 0.5
## engine_light() is read at a dark value lifted by a scale, where the cubic and the sRGB curve differ.
const ENGINE_C: float = 0.15
const ENGINE_SCALE: float = 40.0
## A haze colour that is not the near or far tone, for the two room branches.
const ROOM_RGB: Vector3 = Vector3(0.20, 0.40, 0.60)
## Renderer's cubic (ADR-0002 Decision 2).
const CUBIC: Vector3 = Vector3(0.305306011, 0.682171111, 0.012522878)

const VIEW: int = 64
const RAMP_W: int = 1024
const RAMP_H: int = 16
const SETTLE_FRAMES: int = 6
const FLAT_CHECKS: Array[Array] = [[0.05, 7.0, 2.0], [0.10, 22.0, 2.0], [0.2, 51.0, 1.0],
		[0.3, 76.5, 1.0], [0.5, 127.5, 1.0], [0.75, 191.25, 1.0], [1.0, 255.0, 1.0]]
const HAZE_TOLERANCE: float = 2.0
const H_FAR_TOLERANCE: float = 0.01
## Story 035: a haze end for the main branch (the art director's fixture far end).
const HAZE_END: float = 5500.0
const LEVELS_NEEDED: int = 65

var _failures: Array[String] = []
var _checks: int = 0
var _compat: bool = true
var _rig: RenderRig = null


func _initialize() -> void:
	_run()


func _expect(ok: bool, message: String) -> void:
	_checks += 1
	if not ok:
		_failures.append(message)
		print("PICTURE FAIL ", message)


func _run() -> void:
	_compat = RenderingServer.get_current_rendering_method() == "gl_compatibility"
	_rig = RenderRig.new()
	_rig.set_up()
	_set_haze_globals()
	var shots: Dictionary = {}

	# --- Views: all made together, drawn together --------------------------------------------
	var flat_views: Array[SubViewport] = []
	for check: Array in FLAT_CHECKS:
		flat_views.append(_view(VIEW, VIEW, SCREEN_SHADER, {"flat_rgb": Vector3.ONE * float(check[0])}, 2.0))
	var ramp_view: SubViewport = _view(RAMP_W, RAMP_H, SCREEN_SHADER, {"ramp_max": 0.25}, 2.0, true)
	var engine_view: SubViewport = _view(VIEW, VIEW, SCREEN_SHADER, {"flat_rgb": Vector3.ONE * ENGINE_C, "engine_light_scale": ENGINE_SCALE}, 2.0)
	var haze_views: Array[SubViewport] = []
	var h_views: Array[SubViewport] = []
	var reference_views: Array[SubViewport] = []
	for dist: float in DISTANCES:
		haze_views.append(_view(VIEW, VIEW, HAZE_SHADER, {"surface_rgb": Vector3.ONE * SURFACE}, dist))
		h_views.append(_view(VIEW, VIEW, HAZE_SHADER, {"surface_rgb": Vector3.ONE * SURFACE, "show_h": 1.0}, dist))
		reference_views.append(_view_reference(dist))
	var vertex_view: SubViewport = _view(VIEW, VIEW, ROOM_VERTEX_SHADER, {"surface_rgb": Vector3.ONE * SURFACE}, 38.0, false, true)
	var instance_material: ShaderMaterial = _material(ROOM_INSTANCE_SHADER, {"surface_rgb": Vector3.ONE * SURFACE})
	var instance_view: SubViewport = _view_with(VIEW, VIEW, instance_material, 38.0, false, false, ROOM_RGB)
	for _i: int in SETTLE_FRAMES:
		await process_frame

	# --- 1. to_screen --------------------------------------------------------------------------
	var flat_images: Array[Image] = []
	for i: int in FLAT_CHECKS.size():
		var image: Image = _grab(flat_views[i])
		flat_images.append(image)
		var shown: float = image.get_pixel(VIEW / 2, VIEW / 2).r8
		if _compat:
			var c: float = FLAT_CHECKS[i][0]
			_expect(absf(shown - FLAT_CHECKS[i][1]) <= FLAT_CHECKS[i][2],
					"to_screen(%.2f) shows %d, wanted %.1f within %.0f" % [c, shown, FLAT_CHECKS[i][1], FLAT_CHECKS[i][2]])
	var ramp: Image = _grab(ramp_view)
	var levels: Dictionary = {}
	var previous: int = -1
	var steps_back: int = 0
	for x: int in RAMP_W:
		var level: int = ramp.get_pixel(x, RAMP_H / 2).r8
		levels[level] = true
		steps_back += 1 if level < previous else 0
		previous = level
	print("PICTURE info: ramp 0 to 0.25 shows %d distinct levels" % levels.size())
	if _compat:
		_expect(levels.size() >= LEVELS_NEEDED, "the dark ramp shows %d levels, wanted %d" % [levels.size(), LEVELS_NEEDED])
		_expect(steps_back == 0, "the dark ramp never steps back (%d)" % steps_back)
	shots["to_screen_ramp.png"] = _ramp_still(ramp, flat_images)

	# --- 2. engine_light -----------------------------------------------------------------------
	var cubic: float = ENGINE_C * (ENGINE_C * (ENGINE_C * CUBIC.x + CUBIC.y) + CUBIC.z) * ENGINE_SCALE
	var engine_shown: float = engine_view.get_texture().get_image().get_pixel(VIEW / 2, VIEW / 2).r8
	if _compat:
		_expect(absf(engine_shown - cubic * 255.0) <= 1.0, "engine_light(0.15) x 40 shows %d, wanted %.1f" % [engine_shown, cubic * 255.0])

	# --- 3. the haze ---------------------------------------------------------------------------
	var haze_images: Array[Image] = []
	for i: int in DISTANCES.size():
		var image: Image = _grab(haze_views[i])
		haze_images.append(image)
		var shown: Color = image.get_pixel(VIEW / 2, VIEW / 2)
		var reference: Color = reference_views[i].get_texture().get_image().get_pixel(VIEW / 2, VIEW / 2)
		var h: float = h_views[i].get_texture().get_image().get_pixel(VIEW / 2, VIEW / 2).r8 / 255.0
		var worked: Vector3 = _worked_haze(DISTANCES[i])
		var tone: Vector3 = _tone(DISTANCES[i])
		print("PICTURE info: %3d m shows %d %d %d, look test %d %d %d, h %.3f" % [DISTANCES[i], shown.r8, shown.g8, shown.b8,
				reference.r8, reference.g8, reference.b8, h])
		if _compat:
			for channel: int in 3:
				_expect(absf(float(shown[channel]) * 255.0 - float(reference[channel]) * 255.0) <= HAZE_TOLERANCE,
						"%.0f m channel %d: %d against the look test's %d" % [DISTANCES[i], channel, shown[channel] * 255.0, reference[channel] * 255.0])
				_expect(absf(float(shown[channel]) * 255.0 - worked[channel] * 255.0) <= HAZE_TOLERANCE,
						"%.0f m channel %d: %d against the worked %.1f" % [DISTANCES[i], channel, shown[channel] * 255.0, worked[channel] * 255.0])
				_expect(absf(float(shown[channel]) * 255.0 - tone[channel] * 255.0) > 1.0,
						"%.0f m channel %d is the haze colour whole" % [DISTANCES[i], channel])
	var h_far: float = h_views[DISTANCES.size() - 1].get_texture().get_image().get_pixel(VIEW / 2, VIEW / 2).r8 / 255.0
	if _compat:
		_expect(absf(h_far - MOST) <= H_FAR_TOLERANCE, "h at 300 m is %.3f, wanted %.2f within %.2f" % [h_far, MOST, H_FAR_TOLERANCE])
	shots["haze_five_distances.png"] = _haze_still(haze_images)

	if not _compat:
		# Other renderers are promised to compile and draw, not to match: the near and far quads differ.
		_expect(haze_images[0].get_pixel(VIEW / 2, VIEW / 2) != haze_images[4].get_pixel(VIEW / 2, VIEW / 2),
				"under %s the near and far quads draw alike" % RenderingServer.get_current_rendering_method())

	# A lower cap is honoured: with haze_most at CAPPED_MOST the 300 m quad's h is that, not the curve's.
	RenderingServer.global_shader_parameter_set("haze_most", CAPPED_MOST)
	for _i: int in SETTLE_FRAMES:
		await process_frame
	var h_capped: float = _grab(h_views[DISTANCES.size() - 1]).get_pixel(VIEW / 2, VIEW / 2).r8 / 255.0
	if _compat:
		_expect(absf(h_capped - CAPPED_MOST) <= H_FAR_TOLERANCE, "h at 300 m with haze_most %.2f is %.3f" % [CAPPED_MOST, h_capped])
	RenderingServer.global_shader_parameter_set("haze_most", MOST)
	for _i: int in SETTLE_FRAMES:
		await process_frame

	# --- 3b. the one curve's main branch (story 035) --------------------------------------------
	RenderingServer.global_shader_parameter_set("haze_end", HAZE_END)
	for _i: int in SETTLE_FRAMES:
		await process_frame
	var last: int = DISTANCES.size() - 1
	var h_climb: float = _grab(h_views[last]).get_pixel(VIEW / 2, VIEW / 2).r8 / 255.0
	var want_climb: float = HazeFormulas.haze_amount(DISTANCES[last], REACH, CURVE, MOST, HAZE_END)
	var shown_climb: Color = _grab(haze_views[last]).get_pixel(VIEW / 2, VIEW / 2)
	var worked_climb: Vector3 = (Vector3.ONE * SURFACE).lerp(_tone(DISTANCES[last]), want_climb)
	var index_38: int = DISTANCES.find(38.0)
	var h_near: float = _grab(h_views[index_38]).get_pixel(VIEW / 2, VIEW / 2).r8 / 255.0
	print("PICTURE info: haze_end %.0f m: h at 300 m %.3f (curve %.3f), at 38 m %.3f (near curve %.3f)" % [
			HAZE_END, h_climb, want_climb, h_near, _amount(38.0)])
	if _compat:
		_expect(absf(h_climb - want_climb) <= H_FAR_TOLERANCE, "h at 300 m with haze_end %.0f is %.3f, the one curve %.3f" % [HAZE_END, h_climb, want_climb])
		for channel: int in 3:
			_expect(absf(float(shown_climb[channel]) * 255.0 - worked_climb[channel] * 255.0) <= HAZE_TOLERANCE,
					"300 m with haze_end channel %d: %d against the worked %.1f" % [channel, shown_climb[channel] * 255.0, worked_climb[channel] * 255.0])
		_expect(absf(h_near - _amount(38.0)) <= H_FAR_TOLERANCE, "h at 38 m with haze_end is %.3f, the near curve %.3f" % [h_near, _amount(38.0)])
	RenderingServer.global_shader_parameter_set("haze_end", 0.0)
	for _i: int in SETTLE_FRAMES:
		await process_frame

	# --- 4. both haze colour branches ----------------------------------------------------------
	var h38: float = _amount(38.0)
	var want_room: Vector3 = Vector3.ONE * SURFACE * (1.0 - h38) + ROOM_RGB * h38
	for pair: Array in [["vertex", vertex_view], ["instance", instance_view]]:
		var shown: Color = (pair[1] as SubViewport).get_texture().get_image().get_pixel(VIEW / 2, VIEW / 2)
		print("PICTURE info: %s branch shows %d %d %d" % [pair[0], shown.r8, shown.g8, shown.b8])
		if _compat:
			for channel: int in 3:
				_expect(absf(float(shown[channel]) * 255.0 - want_room[channel] * 255.0) <= HAZE_TOLERANCE,
						"%s room branch channel %d: %d, wanted %.1f" % [pair[0], channel, shown[channel] * 255.0, want_room[channel] * 255.0])

	# --- Retained stills -----------------------------------------------------------------------
	# Written only when asked (`-- --stills`): a normal run never rewrites signed-off evidence.
	if OS.get_cmdline_user_args().has("--stills"):
		var out_dir: String = ProjectSettings.globalize_path(OUT_DIR)
		DirAccess.make_dir_recursive_absolute(out_dir)
		for file_name: String in shots:
			(shots[file_name] as Image).save_png(out_dir.path_join(file_name))

	# Materials go before the globals they read (a removed global warns while a material holds it).
	for child: Node in root.get_children():
		if child is SubViewport:
			child.free()
	instance_material = null
	flat_views.clear()
	haze_views.clear()
	h_views.clear()
	reference_views.clear()
	ramp_view = null
	engine_view = null
	vertex_view = null
	instance_view = null
	await process_frame
	await process_frame
	_rig.free_all()
	if _failures.is_empty():
		print("PICTURE PASS render_screen_and_haze: %d checks, renderer %s" % [_checks, RenderingServer.get_current_rendering_method()])
		quit(0)
	else:
		print("PICTURE FAIL render_screen_and_haze: %d of %d checks failed" % [_failures.size(), _checks])
		quit(1)


# The look test's haze, worked here in code, independent of any shader.
func _amount(dist: float) -> float:
	return minf(1.0 - exp(-pow(dist / REACH, CURVE)), MOST)


func _tone(dist: float) -> Vector3:
	return NEAR_RGB.lerp(FAR_RGB, smoothstep(TONE_SPAN.x, TONE_SPAN.y, dist))


func _worked_haze(dist: float) -> Vector3:
	return (Vector3.ONE * SURFACE).lerp(_tone(dist), _amount(dist))


func _set_haze_globals() -> void:
	RenderingServer.global_shader_parameter_set("haze_reach", REACH)
	RenderingServer.global_shader_parameter_set("haze_curve", CURVE)
	RenderingServer.global_shader_parameter_set("haze_most", MOST)
	RenderingServer.global_shader_parameter_set("haze_tone_span", TONE_SPAN)
	RenderingServer.global_shader_parameter_set("haze_near_rgb", NEAR_RGB)
	RenderingServer.global_shader_parameter_set("haze_far_rgb", FAR_RGB)


func _material(path: String, params: Dictionary) -> ShaderMaterial:
	var material: ShaderMaterial = ShaderMaterial.new()
	material.shader = load(path) as Shader
	for key: String in params:
		material.set_shader_parameter(key, params[key])
	return material


func _view(width: int, height: int, path: String, params: Dictionary, dist: float,
		ortho: bool = false, with_custom0: bool = false) -> SubViewport:
	return _view_with(width, height, _material(path, params), dist, ortho, with_custom0, Vector3.ZERO)


# The reference: the look test's env_haze text, its apply_haze() on grey 0.5 at the distance.
func _view_reference(dist: float) -> SubViewport:
	var shader: Shader = Shader.new()
	shader.code = "shader_type spatial;\nrender_mode unshaded, cull_disabled;\n" \
			+ FileAccess.get_file_as_string(LOOK_TEST_HAZE) \
			+ "\nvoid fragment() { ALBEDO = apply_haze(vec3(%f), length(VERTEX)); }\n" % SURFACE
	var material: ShaderMaterial = ShaderMaterial.new()
	material.shader = shader
	return _view_with(VIEW, VIEW, material, dist, false, false, Vector3.ZERO)


# One viewport with a camera at the origin and a quad `dist` metres ahead that fills the view.
func _view_with(width: int, height: int, material: ShaderMaterial, dist: float, ortho: bool,
		with_custom0: bool, instance_rgb: Vector3) -> SubViewport:
	var viewport: SubViewport = SubViewport.new()
	viewport.size = Vector2i(width, height)
	viewport.own_world_3d = true  # else every view draws every quad of the shared world
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var camera: Camera3D = Camera3D.new()
	camera.far = 1000.0
	if ortho:
		camera.projection = Camera3D.PROJECTION_ORTHOGONAL
		camera.size = 1.0
	else:
		camera.fov = 30.0
	viewport.add_child(camera)
	var quad: MeshInstance3D = MeshInstance3D.new()
	var extent_h: float = 1.0 if ortho else dist * 2.0
	var extent_w: float = extent_h * (float(width) / float(height) if ortho else 1.0)
	quad.mesh = _quad_mesh(Vector2(extent_w, extent_h), with_custom0)
	quad.position = Vector3(0.0, 0.0, -dist)
	quad.material_override = material
	if instance_rgb != Vector3.ZERO:
		quad.set_instance_shader_parameter("haze_colour", instance_rgb)
	viewport.add_child(quad)
	root.add_child(viewport)
	return viewport


# A quad facing +z; with `with_custom0` it carries ROOM_RGB in CUSTOM0.gba (the bake's branch).
func _quad_mesh(size: Vector2, with_custom0: bool) -> Mesh:
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	var hx: float = size.x * 0.5
	var hy: float = size.y * 0.5
	arrays[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3(-hx, -hy, 0), Vector3(hx, -hy, 0), Vector3(hx, hy, 0), Vector3(-hx, hy, 0)])
	arrays[Mesh.ARRAY_NORMAL] = PackedVector3Array([Vector3.BACK, Vector3.BACK, Vector3.BACK, Vector3.BACK])
	arrays[Mesh.ARRAY_TEX_UV] = PackedVector2Array([Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0)])
	arrays[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 1, 2, 0, 2, 3])
	var flags: int = 0
	if with_custom0:
		var custom: PackedFloat32Array = PackedFloat32Array()
		for _v: int in 4:
			custom.append_array(PackedFloat32Array([0.0, ROOM_RGB.x, ROOM_RGB.y, ROOM_RGB.z]))
		arrays[Mesh.ARRAY_CUSTOM0] = custom
		flags = Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT
	var mesh: ArrayMesh = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, flags)
	return mesh


# A viewport's picture as RGBA8, whatever the renderer draws it in.
func _grab(view: SubViewport) -> Image:
	var image: Image = view.get_texture().get_image()
	image.convert(Image.FORMAT_RGBA8)
	return image


# The dark ramp, tall enough to see, with the flat checks' squares under it.
func _ramp_still(ramp: Image, flats: Array[Image]) -> Image:
	var still: Image = Image.create(RAMP_W, RAMP_H * 4 + VIEW, false, Image.FORMAT_RGBA8)
	still.fill(Color(0.2, 0.2, 0.2))
	for row: int in 4:
		still.blit_rect(ramp, Rect2i(0, 0, RAMP_W, RAMP_H), Vector2i(0, row * RAMP_H))
	for i: int in flats.size():
		still.blit_rect(flats[i], Rect2i(0, 0, VIEW, VIEW), Vector2i(i * (VIEW + 8), RAMP_H * 4))
	return still


# Five grey quads at 8, 20, 38, 120 and 300 m side by side.
func _haze_still(images: Array[Image]) -> Image:
	var still: Image = Image.create(images.size() * (VIEW + 8) + 8, VIEW + 16, false, Image.FORMAT_RGBA8)
	still.fill(Color(0.1, 0.1, 0.1))
	for i: int in images.size():
		still.blit_rect(images[i], Rect2i(0, 0, VIEW, VIEW), Vector2i(8 + i * (VIEW + 8), 8))
	return still
