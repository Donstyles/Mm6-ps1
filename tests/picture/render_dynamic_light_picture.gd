## Period rendering story 017's picture test (ADR-0002 Decision 7's dynamic branch of `light()`,
## Decision 9's "lights the colour under the haze, never the haze", Validation 12): a grounded floor
## lit by one `OmniLight3D` the test makes, drawn with the project's renderer and measured.
## Run: `bash tests/picture/run_picture.sh render_dynamic_light`. Retained stills go to
## `production/qa/evidence/period-rendering-story-017-dynamic-light/` only with `-- --stills`.
## Checks (all under Compatibility; under Mobile or Forward+ only that every view compiles and draws):
##  1. Energy 1, white, range 10, 1 m over a 0.5 grey floor, no bake, no haze: 127 within 2; colour
##     (1, 0.86, 0.68): 127, 108, 84 within 2.
##  2. The fall-off at 3 m and 6 m matches `max(1 - (d / range)^4, 0)^2 / d` worked here.
##  3. With haze, the light's share is the colour's (1 - h) at 5 m and 40 m (worked here from the
##     same figures), less than without haze at 40 m; with the haze whole it adds nothing.
##  1b. A 0.5 texture under a dark bake (albedo 0.1) shows the same 127: v_tex uses engine_light().
##  4. A light under the floor adds nothing (the floor faces away from it).
##  5. The ADR's L1 figures (120.5, 126.0, 22.9, 40.9) are printed beside the measure as information
##     only: the spike's haze figures are not in the record (see the story's Completion Notes).
extends SceneTree

const OUT_DIR: String = "res://production/qa/evidence/period-rendering-story-017-dynamic-light/"
const SHADER: String = "res://tests/fixtures/render/spatial_test_ground_light.gdshader"

const REACH: float = 125.0
const CURVE: float = 1.15
const MOST: float = 0.93
const TONE_SPAN: Vector2 = Vector2(20.0, 260.0)
const NEAR_RGB: Vector3 = Vector3(0.690, 0.715, 0.655)
const FAR_RGB: Vector3 = Vector3(0.830, 0.845, 0.790)
## Haze whole: a very short reach and no cap below 1.
const WHOLE_REACH: float = 0.5
const WARM: Color = Color(1.0, 0.86, 0.68)
const TEX: float = 0.5
## A dark bake (albedo 0.1), where the renderer's cubic and the sRGB curve part: v_tex must use the cubic.
const DARK_BAKE: float = 0.05
const LIGHT_RANGE: float = 10.0
const TOLERANCE: float = 2.0
## Renderer's cubic (ADR-0002 Decision 2).
const CUBIC: Vector3 = Vector3(0.305306011, 0.682171111, 0.012522878)
const VIEW: int = 64
const SETTLE_FRAMES: int = 6
## The light's height over the floor in every view but the planted below-floor one.
const LIGHT_UP: float = 1.0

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
	_set_haze(MOST, REACH)

	# Views: [name, camera height over the floor, light colour, light height over the floor].
	var specs: Array[Dictionary] = [
		{"name": "white_1m", "cam": 2.0, "colour": Color.WHITE, "up": LIGHT_UP},
		{"name": "warm_1m", "cam": 2.0, "colour": WARM, "up": LIGHT_UP},
		{"name": "white_3m", "cam": 4.0, "colour": Color.WHITE, "up": 3.0},
		{"name": "white_6m", "cam": 7.0, "colour": Color.WHITE, "up": 6.0},
		{"name": "near_5m", "cam": 5.0, "colour": Color.WHITE, "up": LIGHT_UP},
		{"name": "far_40m", "cam": 40.0, "colour": Color.WHITE, "up": LIGHT_UP},
		{"name": "dark_bake_1m", "cam": 2.0, "colour": Color.WHITE, "up": LIGHT_UP, "bake": DARK_BAKE},
		{"name": "below", "cam": 2.0, "colour": Color.WHITE, "up": -LIGHT_UP},
	]
	var views: Dictionary = {}
	for spec: Dictionary in specs:
		views[spec["name"]] = _view(spec)
	var sampled: Dictionary = {}

	# --- No haze: Validation 12, the fall-off, the facing --------------------------------------
	_set_haze(0.0, REACH)
	await _settle()
	for name: String in views:
		sampled["clear_" + name] = _centre(views[name])
	var white: Color = sampled["clear_white_1m"]
	var warm: Color = sampled["clear_warm_1m"]
	print("PICTURE info: white 1 m shows %d %d %d, warm %d %d %d" % [white.r8, white.g8, white.b8, warm.r8, warm.g8, warm.b8])
	if _compat:
		for channel: int in 3:
			_expect(absf(white[channel] * 255.0 - 127.0) <= TOLERANCE, "white light 1 m channel %d shows %.1f, wanted 127 within 2" % [channel, white[channel] * 255.0])
		var want_warm: Array[float] = [127.0, 108.0, 84.0]
		for channel: int in 3:
			_expect(absf(warm[channel] * 255.0 - want_warm[channel]) <= TOLERANCE, "warm light 1 m channel %d shows %.1f, wanted %.0f within 2" % [channel, warm[channel] * 255.0, want_warm[channel]])
		for pair: Array in [["white_3m", 3.0], ["white_6m", 6.0]]:
			var got: Color = sampled["clear_" + pair[0]]
			var want: float = _worked(TEX, 0.0, 1.0, float(pair[1]))
			_expect(absf(got.r * 255.0 - want * 255.0) <= TOLERANCE, "fall-off at %.0f m shows %.1f, worked %.1f" % [pair[1], got.r * 255.0, want * 255.0])
		var dark: Color = sampled["clear_dark_bake_1m"]
		var want_dark: float = _worked(TEX, 0.0, 1.0, 1.0)
		_expect(absf(dark.r * 255.0 - want_dark * 255.0) <= TOLERANCE, "a 0.5 texture on a dark bake shows %.1f, worked %.1f" % [dark.r * 255.0, want_dark * 255.0])
		var under: Color = sampled["clear_below"]
		_expect(under.r8 <= TOLERANCE and under.g8 <= TOLERANCE and under.b8 <= TOLERANCE, "a light under the floor adds %d %d %d" % [under.r8, under.g8, under.b8])

	# --- With the place's haze: the share under the haze --------------------------------------
	_set_haze(MOST, REACH)
	await _settle()
	var hazed_images: Array[Image] = []
	for pair: Array in [["near_5m", 5.0], ["far_40m", 40.0]]:
		var got: Color = _centre(views[pair[0]])
		var clear: Color = sampled["clear_" + pair[0]]
		var h: float = _amount(float(pair[1]))
		var want: float = _worked(TEX, h, 1.0, 1.0)
		print("PICTURE info: %2d m, h %.3f: clear %.1f, hazed %.1f, worked %.1f (ADR L1 spike: %s)" % [pair[1], h, clear.r * 255.0, got.r * 255.0, want * 255.0,
				"120.5 with, 126.0 without" if pair[1] == 5.0 else "22.9 with, 40.9 without"])
		if _compat:
			_expect(absf(got.r * 255.0 - want * 255.0) <= TOLERANCE, "%.0f m hazed shows %.1f, worked %.1f" % [pair[1], got.r * 255.0, want * 255.0])
			_expect(got.r <= clear.r + 0.5 / 255.0, "%.0f m: haze did not lower the light" % pair[1])
	# The 40 m view must be clearly dimmer than the same light unhazed: the haze takes its share.
	if _compat:
		_expect(_centre(views["far_40m"]).r * 255.0 < (sampled["clear_far_40m"] as Color).r * 255.0 - 3.0, "the haze takes no share of the light at 40 m")
	for name: String in ["white_1m", "warm_1m", "near_5m", "far_40m"]:
		hazed_images.append(_grab(views[name]))

	# --- Haze whole: nothing is added ----------------------------------------------------------
	_set_haze(1.0, WHOLE_REACH)
	await _settle()
	var whole: Color = _centre(views["near_5m"])
	print("PICTURE info: haze whole shows %d %d %d" % [whole.r8, whole.g8, whole.b8])
	if _compat:
		_expect(whole.r8 <= TOLERANCE and whole.g8 <= TOLERANCE and whole.b8 <= TOLERANCE, "with the haze whole the light adds %d %d %d" % [whole.r8, whole.g8, whole.b8])
	_set_haze(MOST, REACH)
	await _settle()

	if not _compat:
		_expect(_centre(views["white_1m"]) != Color(0, 0, 0), "under %s the lit floor draws black" % RenderingServer.get_current_rendering_method())

	# --- Retained stills (only when asked) -----------------------------------------------------
	if OS.get_cmdline_user_args().has("--stills"):
		_save_stills(views, sampled, hazed_images)

	for child: Node in root.get_children():
		if child is SubViewport:
			child.free()
	views.clear()
	await process_frame
	await process_frame
	_rig.free_all()
	if _failures.is_empty():
		print("PICTURE PASS render_dynamic_light: %d checks, renderer %s" % [_checks, RenderingServer.get_current_rendering_method()])
		quit(0)
	else:
		print("PICTURE FAIL render_dynamic_light: %d of %d checks failed" % [_failures.size(), _checks])
		quit(1)


func _settle() -> void:
	for _i: int in SETTLE_FRAMES:
		await process_frame


# What the floor shows, in 0 to 1, worked here from the engine's own conversions and the formulas
# of the ADR, independent of any shader: the light's linear share of the texture, times (1 - h),
# times the fall-off at d, back through the sRGB curve.
func _worked(tex: float, h: float, light_lin: float, d: float) -> float:
	var attenuation: float = pow(maxf(1.0 - pow(d / LIGHT_RANGE, 4.0), 0.0), 2.0) / d
	var linear: float = tex * (tex * (tex * CUBIC.x + CUBIC.y) + CUBIC.z) * (1.0 - h) * light_lin * attenuation
	return _encode(linear)


func _encode(linear: float) -> float:
	return 12.92 * linear if linear <= 0.0031308 else 1.055 * pow(linear, 1.0 / 2.4) - 0.055


func _amount(dist: float) -> float:
	return minf(1.0 - exp(-pow(dist / REACH, CURVE)), MOST)


func _set_haze(most: float, reach: float) -> void:
	RenderingServer.global_shader_parameter_set("haze_reach", reach)
	RenderingServer.global_shader_parameter_set("haze_curve", CURVE)
	RenderingServer.global_shader_parameter_set("haze_most", most)
	RenderingServer.global_shader_parameter_set("haze_tone_span", TONE_SPAN)
	RenderingServer.global_shader_parameter_set("haze_near_rgb", NEAR_RGB)
	RenderingServer.global_shader_parameter_set("haze_far_rgb", FAR_RGB)


# A floor of 2 m square facing up, a camera `cam` m over its middle looking down, and the test's own
# OmniLight3D `up` m over the floor (shadow off, omni_attenuation 1, energy 1, range 10).
func _view(spec: Dictionary) -> SubViewport:
	var viewport: SubViewport = SubViewport.new()
	viewport.size = Vector2i(VIEW, VIEW)
	viewport.own_world_3d = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var camera: Camera3D = Camera3D.new()
	camera.position = Vector3(0.0, float(spec["cam"]), 0.0)
	camera.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
	camera.fov = 10.0
	camera.far = 1000.0
	viewport.add_child(camera)
	var floor_mesh: MeshInstance3D = MeshInstance3D.new()
	floor_mesh.mesh = _floor_mesh()
	var material: ShaderMaterial = ShaderMaterial.new()
	material.shader = load(SHADER) as Shader
	material.set_shader_parameter("bake_rgb", Vector3.ONE * float(spec.get("bake", 0.5)))
	material.set_shader_parameter("tex_rgb", Vector3.ONE * float(spec.get("tex", TEX)))
	floor_mesh.material_override = material
	viewport.add_child(floor_mesh)
	var light: OmniLight3D = OmniLight3D.new()
	light.position = Vector3(0.0, float(spec["up"]), 0.0)
	light.light_color = spec["colour"]
	light.light_energy = 1.0
	light.omni_range = LIGHT_RANGE
	light.omni_attenuation = 1.0
	light.shadow_enabled = false
	viewport.add_child(light)
	root.add_child(viewport)
	return viewport


func _floor_mesh() -> Mesh:
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3(-1, 0, 1), Vector3(1, 0, 1), Vector3(1, 0, -1), Vector3(-1, 0, -1)])
	arrays[Mesh.ARRAY_NORMAL] = PackedVector3Array([Vector3.UP, Vector3.UP, Vector3.UP, Vector3.UP])
	arrays[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 2, 1, 0, 3, 2])  # clockwise seen from above (Godot front faces)
	var mesh: ArrayMesh = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh


func _grab(view: SubViewport) -> Image:
	var image: Image = view.get_texture().get_image()
	image.convert(Image.FORMAT_RGBA8)
	return image


func _centre(view: SubViewport) -> Color:
	return _grab(view).get_pixel(VIEW / 2, VIEW / 2)


# Four hazed squares side by side (white and warm light 1 m over the floor, then 5 m and 40 m off in
# the place's haze), enlarged so they can be looked at.
func _save_stills(views: Dictionary, sampled: Dictionary, hazed: Array[Image]) -> void:
	var out_dir: String = ProjectSettings.globalize_path(OUT_DIR)
	DirAccess.make_dir_recursive_absolute(out_dir)
	var names: Array[String] = ["white_1m", "warm_1m", "near_5m", "far_40m"]
	var clear_row: Image = Image.create(names.size() * (VIEW + 8) + 8, VIEW + 16, false, Image.FORMAT_RGBA8)
	clear_row.fill(Color(0.35, 0.35, 0.35))
	var hazed_row: Image = clear_row.duplicate()
	for i: int in names.size():
		hazed_row.blit_rect(hazed[i], Rect2i(0, 0, VIEW, VIEW), Vector2i(8 + i * (VIEW + 8), 8))
	# The unhazed squares are redrawn from the stored views at the settings they were last drawn at.
	for i: int in names.size():
		clear_row.fill_rect(Rect2i(8 + i * (VIEW + 8), 8, VIEW, VIEW), sampled["clear_" + names[i]])
	hazed_row.resize(hazed_row.get_width() * 3, hazed_row.get_height() * 3, Image.INTERPOLATE_NEAREST)
	clear_row.resize(clear_row.get_width() * 3, clear_row.get_height() * 3, Image.INTERPOLATE_NEAREST)
	hazed_row.save_png(out_dir.path_join("light_hazed_near_and_far.png"))
	clear_row.save_png(out_dir.path_join("light_clear_white_and_warm.png"))
	var stamp: String = "Story 017 stills. Godot %s, %s, adapter %s, written %s.\nlight_clear_white_and_warm.png: the floor centre without haze, flat squares of the measured colours (white 1 m, warm 1 m, 5 m, 40 m).\nlight_hazed_near_and_far.png: the same four views drawn with the Spring wood's haze figures (reach 125, curve 1.15, most 0.93); drawn, not flat.\ntorch_corridor.png: the kept picture tests/picture/kept/torch_corridor.png.\n" % [
			Engine.get_version_info()["string"], RenderingServer.get_current_rendering_method(),
			RenderingServer.get_video_adapter_name(), Time.get_datetime_string_from_system()]
	var file: FileAccess = FileAccess.open(out_dir.path_join("stamp.txt"), FileAccess.WRITE)
	file.store_string(stamp)
	file.close()
