## Period rendering story 023's picture test (ADR-0002 Decisions 5 and 10, Validation 19 (c)): a
## see-through fight card sits in the place's light. In a covered (dark) part, with its baked light
## handed in, it brightens under the torch and does not glow without it; in sun with no torch it
## matches an unshaded card with the same light handed in, exactly.
## Run: `bash tests/picture/run_picture.sh render_see_through_card_lit`. Stills and figures go to
## `production/qa/evidence/period-rendering-story-023-card-lit/` only with `-- --stills` given to the
## suite itself (run godot directly).
## Checks (under Compatibility; under Mobile or Forward+ only that the views draw):
##  1. The dark part: the lit card shows 48 in 255 with the torch off and 101 on, each within 2, and
##     never brighter than 48 + 2 off; the unshaded card with the same light handed in stays at 48 under
##     the torch; the unshaded card at its authored colour glows in the dark, brighter than the lit card.
##  2. In sun, no torch: the lit card matches the unshaded card with the same light handed in, to 0 in
##     255 a pixel, in the open and in a caster's shadow.
extends SceneTree

const OUT_DIR: String = "res://production/qa/evidence/period-rendering-story-023-card-lit/"
const SHADERS: String = "res://src/render/shaders/"
const CARD_MIX: String = SHADERS + "spatial_fx_card_mix.gdshader"
const UNSHADED: String = "res://tests/fixtures/render/spatial_test_card_unshaded.gdshader"

const SIZE: Vector2i = Vector2i(160, 90)
const FOV: float = 40.0
const SETTLE_FRAMES: int = 4
const CARD_AT: Vector3 = Vector3(0.0, 0.0, -4.0)
const CARD_SCALE: float = 2.4
## A grey smoke card, fully see-through-free (alpha 1) so the card's own value is what is read.
const SMOKE: Color = Color(0.5, 0.5, 0.5, 1.0)
## The covered part's baked light: 0.5 x 2 x this = the display value 48 in 255 with no torch.
const DARK_LIGHT: float = 49.0 / 255.0
const OPEN_LIGHT: float = 0.45
## The torch is at the eye (a little below), as the joined spike's M3 (c).
const TORCH_AT: Vector3 = Vector3(0.0, -0.1, 0.0)
const TORCH_COLOUR: Color = Color(1.0, 1.0, 1.0)
const TORCH_ENERGY: float = 0.68
const TORCH_RANGE: float = 10.0
const OFF_VALUE: float = 48.0
const ON_VALUE: float = 101.0
const TOLERANCE: float = 2.0
const WINDOW: int = 2
const SUN_FROM: Vector3 = Vector3(-0.5, 0.7, 0.5)
const CASTER: AABB = AABB(Vector3(-1.5, 3.0, -5.5), Vector3(3.0, 0.4, 3.0))

var _failures: Array[String] = []
var _checks: int = 0
var _compat: bool = true
var _stills: bool = false
var _rig: RenderRig = null
var _bridge: RenderBridge = null
var _kept: Dictionary = {}
var _figures: PackedStringArray = PackedStringArray()


func _initialize() -> void:
	_run()


func _expect(ok: bool, message: String) -> void:
	_checks += 1
	if not ok:
		_failures.append(message)
		print("PICTURE FAIL ", message)


func _info(line: String) -> void:
	print("PICTURE info: ", line)
	_figures.append(line)


func _run() -> void:
	_compat = RenderingServer.get_current_rendering_method() == "gl_compatibility"
	_stills = OS.get_cmdline_user_args().has("--stills")
	_check_code()
	if _failures.is_empty():
		_start()
		await _check_dark()
		await _check_sun()
		if _stills:
			_make_stills()
		_stop()
	if _failures.is_empty():
		print("PICTURE PASS render_see_through_card_lit: %d checks, renderer %s" % [_checks, RenderingServer.get_current_rendering_method()])
		quit(0)
	else:
		print("PICTURE FAIL render_see_through_card_lit: %d of %d checks failed" % [_failures.size(), _checks])
		quit(1)


func _check_code() -> void:
	_expect(FileAccess.file_exists(CARD_MIX), "spatial_fx_card_mix.gdshader does not exist")
	_expect(FileAccess.file_exists(UNSHADED), "the unshaded reference card does not exist")
	if not _failures.is_empty():
		return
	var code: String = _source(CARD_MIX)
	_expect(code.contains("instance uniform vec3 baked_light"), "the card's baked light is not an instance uniform")
	_expect(code.contains("GROUND_NO_SUN;") and code.contains("#define NO_PATCH"), "the card is not s 0 with no patch")
	_expect(code.contains("env_ground_light.gdshaderinc") and not code.contains("DIFFUSE_LIGHT"), "the card takes its light only through the shared light()")


## A card shader's source: its file and the body it includes (story 024 split each card into a shader and a shared body).
func _source(path: String) -> String:
	var code: String = FileAccess.get_file_as_string(path)
	for found: RegExMatch in RegEx.create_from_string("#include \"(res://src/render/shaders/fx_card_[a-z]+\\.gdshaderinc)\"").search_all(code):
		code += "\n" + FileAccess.get_file_as_string(found.get_string(1))
	return code


func _start() -> void:
	_rig = RenderRig.new({"shadow_look": "c"}, null)
	_bridge = _rig.set_up()
	RenderingServer.global_shader_parameter_set("shadow_keep", Vector3(0.30, 0.32, 0.36))
	RenderingServer.global_shader_parameter_set("haze_most", 0.0)


func _stop() -> void:
	for child: Node in root.get_children():
		if child is SubViewport:
			child.free()
	_rig.free_all()
	_rig = null
	_bridge = null


func _flat(value: Color) -> ImageTexture:
	var image: Image = Image.create(4, 4, false, Image.FORMAT_RGBA8)
	image.fill(value)
	return ImageTexture.create_from_image(image)


func _scene() -> Dictionary:
	var viewport: SubViewport = SubViewport.new()
	viewport.size = SIZE
	viewport.own_world_3d = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var camera: Camera3D = Camera3D.new()
	camera.fov = FOV
	camera.far = 200.0
	var environment: Environment = Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0, 0, 0)
	camera.environment = environment
	viewport.add_child(camera)
	root.add_child(viewport)
	camera.look_at_from_position(Vector3.ZERO, Vector3(0, 0, -1), Vector3.UP)
	return {"viewport": viewport}


func _sun(viewport: SubViewport, with_shadow: bool) -> void:
	var sun: DirectionalLight3D = DirectionalLight3D.new()
	sun.shadow_enabled = with_shadow
	viewport.add_child(sun)
	sun.look_at_from_position(SUN_FROM.normalized() * 30.0, Vector3.ZERO)
	_bridge.hand_sun(sun)
	_bridge.present(ClockView.new())


func _caster(viewport: SubViewport) -> void:
	var body: MeshInstance3D = MeshInstance3D.new()
	var mesh: BoxMesh = BoxMesh.new()
	mesh.size = CASTER.size
	body.mesh = mesh
	body.position = CASTER.get_center()
	body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	viewport.add_child(body)


func _torch(viewport: SubViewport) -> OmniLight3D:
	var light: OmniLight3D = OmniLight3D.new()
	light.position = TORCH_AT
	light.light_color = TORCH_COLOUR
	light.light_energy = TORCH_ENERGY
	light.omni_range = TORCH_RANGE
	light.omni_attenuation = 1.0
	light.light_specular = 0.0
	light.shadow_enabled = false
	viewport.add_child(light)
	return light


func _card(viewport: SubViewport, path: String, light: float) -> MeshInstance3D:
	var body: MeshInstance3D = MeshInstance3D.new()
	body.mesh = QuadMesh.new()
	body.scale = Vector3(CARD_SCALE, CARD_SCALE, 1.0)
	body.position = CARD_AT
	var material: ShaderMaterial = ShaderMaterial.new()
	material.shader = load(path) as Shader
	material.render_priority = RenderPriorities.FIGHT_CARD
	material.set_shader_parameter("card_tex", _flat(SMOKE))
	body.material_override = material
	body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	viewport.add_child(body)
	body.set_instance_shader_parameter("baked_light", Vector3(light, light, light))
	return body


func _grab(viewport: SubViewport) -> Image:
	for _i: int in SETTLE_FRAMES:
		await process_frame
	await RenderingServer.frame_post_draw
	var image: Image = viewport.get_texture().get_image()
	image.convert(Image.FORMAT_RGBA8)
	return image


## The card's centre, mean of the red channel in 255 over a small window.
func _centre(image: Image) -> float:
	var sum: float = 0.0
	var count: int = 0
	var mid: Vector2i = image.get_size() / 2
	for y: int in range(mid.y - WINDOW, mid.y + WINDOW + 1):
		for x: int in range(mid.x - WINDOW, mid.x + WINDOW + 1):
			sum += image.get_pixel(x, y).r * 255.0
			count += 1
	return sum / count


## One view of a card (`path`, handed `light`), the torch on or off, under the sun (with a caster's shadow over the card or not).
func _frame(path: String, light: float, torch_on: bool, shadowed: bool) -> Image:
	var scene: Dictionary = _scene()
	var viewport: SubViewport = scene["viewport"]
	_sun(viewport, shadowed)
	if shadowed:
		_caster(viewport)
	var torch: OmniLight3D = _torch(viewport)
	torch.visible = torch_on
	_card(viewport, path, light)
	var image: Image = await _grab(viewport)
	viewport.free()
	return image


func _check_dark() -> void:
	var lit_off: Image = await _frame(CARD_MIX, DARK_LIGHT, false, false)
	var lit_on: Image = await _frame(CARD_MIX, DARK_LIGHT, true, false)
	var flat_off: Image = await _frame(UNSHADED, DARK_LIGHT, false, false)
	var flat_on: Image = await _frame(UNSHADED, DARK_LIGHT, true, false)
	var authored: Image = await _frame(UNSHADED, 0.5, false, false)
	_kept["dark"] = {"lit_off": lit_off, "lit_on": lit_on, "unshaded_on": flat_on, "authored": authored}
	if not _compat:
		for key: String in _kept["dark"]:
			_expect(not PictureMeasure.is_blank(_kept["dark"][key]), "the dark view %s drew blank" % key)
		return
	var off: float = _centre(lit_off)
	var on: float = _centre(lit_on)
	_info("a smoke card in a covered part (baked light %.3f): lit torch off %.1f, torch on %.1f; unshaded with the same light off %.1f, on %.1f; unshaded at its authored colour %.1f" % [
			DARK_LIGHT, off, on, _centre(flat_off), _centre(flat_on), _centre(authored)])
	_expect(absf(off - OFF_VALUE) <= TOLERANCE, "the lit card with the torch off shows %.1f in 255 (%.0f within %.0f)" % [off, OFF_VALUE, TOLERANCE])
	_expect(off <= OFF_VALUE + TOLERANCE, "the lit card glows without the torch: %.1f in 255 (never brighter than %.0f)" % [off, OFF_VALUE])
	_expect(absf(on - ON_VALUE) <= TOLERANCE, "the lit card under the torch shows %.1f in 255 (%.0f within %.0f)" % [on, ON_VALUE, TOLERANCE])
	_expect(absf(_centre(flat_on) - _centre(flat_off)) <= 0.5, "the unshaded card with the light handed in changes under the torch: %.1f to %.1f" % [_centre(flat_off), _centre(flat_on)])
	_expect(_centre(authored) > off + 30.0, "the unshaded card at its authored colour (%.1f) does not glow brighter than the lit card in the dark (%.1f)" % [_centre(authored), off])


func _check_sun() -> void:
	var worst: int = 0
	for shadowed: bool in [false, true]:
		var lit: Image = await _frame(CARD_MIX, OPEN_LIGHT, false, shadowed)
		var flat: Image = await _frame(UNSHADED, OPEN_LIGHT, false, shadowed)
		_kept["sun_shadow" if shadowed else "sun_open"] = lit
		if not _compat:
			_expect(not PictureMeasure.is_blank(lit), "the sun view drew blank")
			continue
		var differ: int = 0
		var biggest: int = 0
		for y: int in SIZE.y:
			for x: int in SIZE.x:
				var a: Color = lit.get_pixel(x, y)
				var b: Color = flat.get_pixel(x, y)
				var d: int = maxi(maxi(absi(roundi((a.r - b.r) * 255.0)), absi(roundi((a.g - b.g) * 255.0))), absi(roundi((a.b - b.b) * 255.0)))
				if d > 0:
					differ += 1
				biggest = maxi(biggest, d)
		worst = maxi(worst, biggest)
		_info("in sun, no torch, %s: the lit card centre %.1f, unshaded %.1f; %d pixels differ (worst %d in 255)" % [
				"in a caster's shadow" if shadowed else "in the open", _centre(lit), _centre(flat), differ, biggest])
		_expect(differ == 0, "in sun %s the lit card and the unshaded card with the same light differ in %d pixels (worst %d in 255)" % [
				"in a caster's shadow" if shadowed else "in the open", differ, biggest])


func _save(image: Image, name: String, scale: int) -> void:
	var out_dir: String = ProjectSettings.globalize_path(OUT_DIR)
	DirAccess.make_dir_recursive_absolute(out_dir)
	var copy: Image = image.duplicate()
	copy.resize(copy.get_width() * scale, copy.get_height() * scale, Image.INTERPOLATE_NEAREST)
	copy.save_png(out_dir.path_join(name + ".png"))


func _make_stills() -> void:
	var dark: Dictionary = _kept["dark"]
	_save(dark["lit_off"], "dark_part_lit_card_torch_off", 4)
	_save(dark["lit_on"], "dark_part_lit_card_torch_on", 4)
	_save(dark["unshaded_on"], "dark_part_unshaded_card_torch_on", 4)
	_save(dark["authored"], "dark_part_unshaded_card_authored_colour", 4)
	_save(_kept["sun_open"], "in_sun_lit_card", 4)
	_save(_kept["sun_shadow"], "in_sun_lit_card_in_caster_shadow", 4)
	var stamp: String = "Story 023 stills. Godot %s, %s, adapter %s, written %s.\n%s\nThe run's figures:\n%s\n" % [
			Engine.get_version_info()["string"], RenderingServer.get_current_rendering_method(), RenderingServer.get_video_adapter_name(),
			Time.get_datetime_string_from_system(), _stills_list(), "\n".join(_figures)]
	var file: FileAccess = FileAccess.open(ProjectSettings.globalize_path(OUT_DIR).path_join("stamp.txt"), FileAccess.WRITE)
	file.store_string(stamp)
	file.close()


func _stills_list() -> String:
	return ("Every view is drawn by the renderer on black, 160 by 90 enlarged 4x with nearest filtering. A grey smoke card 2.4 m across, 4 m from the eye; the torch (white, energy %s, range %s) just under the eye.\n" % [str(TORCH_ENERGY), str(TORCH_RANGE)]
			+ "dark_part_lit_card_torch_off / _on: the lit card in a covered part (baked light %.3f): about 48 in 255 off, about 101 on.\n" % DARK_LIGHT
			+ "dark_part_unshaded_card_torch_on: an unshaded card with the same light handed in: stays at 48 under the torch.\n"
			+ "dark_part_unshaded_card_authored_colour: an unshaded card at its authored colour glows in the dark.\n"
			+ "in_sun_lit_card / _in_caster_shadow: the lit card in sun with no torch (baked light %.2f), in the open and under a caster's shadow: identical to the unshaded card.\n" % OPEN_LIGHT)
