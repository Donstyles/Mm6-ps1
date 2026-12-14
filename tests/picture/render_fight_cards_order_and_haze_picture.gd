## Period rendering story 022's picture test (ADR-0002 Decisions 9 and 10, Validation 19 (a) and (b)):
## the fight cards share one `render_priority` above water, falls, mist and glows, draw back to back
## front added and see-through together, and take the haze by kind (added: x (1 - h); see-through:
## the colour toward the haze, the see-through value kept).
## Run: `bash tests/picture/run_picture.sh render_fight_cards_order_and_haze`. Retained stills and the
## run's figures go to `production/qa/evidence/period-rendering-story-022-fight-cards/` only with
## `-- --stills` given to the suite itself (run godot directly; the runner passes its trailing
## arguments to the engine).
## Checks (all under Compatibility; under Mobile or Forward+ only that the views draw):
##  1. The files: both card shaders start with their comment and read no clock; the added card is
##     `unshaded`, `blend_add`, `depth_draw_never`, takes no shared light, is scaled by (1 - h) and never
##     mixed toward the haze; the see-through card is `blend_mix`, `depth_draw_never`, takes the shared
##     light with NO_PATCH and `s` 0 (`GROUND_NO_SUN`), and carries `fade`, `haze_colour` and `baked_light` as instance
##     uniforms (the 16 a shader allows). One priority value for all cards, above the glows'.
##  2. A smoke card, a fire card and a second smoke card on one line from the eye, in all 6 depth orders:
##     the centre draws within 2 in 255 of the true back-to-front blend; with water, a fall, mist and a
##     glow card nearer to the eye on the same line, the cards still draw above all four (the four
##     composited in their fixed order, then the cards back to front). At least 3 of the 6 orders differ
##     by 6 or more from a fixed order by kind, so the check tells the orders apart.
##  3. An added card and a see-through card at h 0.5, each within 2 in 255 of the card in clear air with
##     the haze laid over it as its kind's rule says.
extends SceneTree

const VariantMesh = preload("res://tests/fixtures/render/variant_mesh.gd")
const OUT_DIR: String = "res://production/qa/evidence/period-rendering-story-022-fight-cards/"
const SHADERS: String = "res://src/render/shaders/"
const WATER: String = SHADERS + "spatial_env_water.gdshader"
const FALL: String = SHADERS + "spatial_env_fall.gdshader"
const GLOW: String = SHADERS + "spatial_fx_glow.gdshader"
const CARD_ADD: String = SHADERS + "spatial_fx_card_add.gdshader"
const CARD_MIX: String = SHADERS + "spatial_fx_card_mix.gdshader"
const CARDS: Array[String] = [CARD_ADD, CARD_MIX]
const CLOCKS: Array[String] = ["world_time", "stage_time", "interface_time", "TIME"]
const MAX_INSTANCE_UNIFORMS: int = 16

const BACKGROUND_NAME: String = "grey 0.40 (the order views) or black (the haze views)"
const SETTLE_FRAMES: int = 4
const SUN_FROM: Vector3 = Vector3(-0.5, 0.7, 0.5)
const NO_BAKE: Color = Color(0.5, 0.5, 0.5, 0.0)

## Check 2: the order. Three cards on the eye's line at these depths, in every order.
const ORDER_SIZE: Vector2i = Vector2i(160, 90)
const ORDER_FOV: float = 40.0
const CARD_DEPTHS: Array[float] = [3.0, 4.0, 5.0]
## The plain surfaces, nearer to the eye than every card, in the fixed order's own sense.
const PLAIN_DEPTHS: Array[float] = [1.0, 1.2, 1.4, 1.6]
const CARD_SCALE: float = 1.6
const PLAIN_HALF: float = 0.6
const ORDER_BACK: Color = Color(0.40, 0.40, 0.40)
## A see-through card is a colour and its see-through value; an added card only a colour. Every channel of
## what an added card adds is 0.2 or more (Compatibility's dark end, story 021 ruling 4).
const SMOKE_A: Color = Color(0.80, 0.75, 0.70, 0.60)
const SMOKE_B: Color = Color(0.35, 0.40, 0.45, 0.60)
const FIRE: Color = Color(0.30, 0.25, 0.20)
const PLAIN_WATER: Color = Color(0.10, 0.45, 0.40, 0.6)
const PLAIN_FALL: Color = Color(0.95, 0.95, 0.95, 0.5)
const PLAIN_MIST: Color = Color(0.55, 0.35, 0.75, 0.45)
const PLAIN_GLOW: Color = Color(0.30, 0.25, 0.20)
## The 8-bit blend lands exactly on 2 at worst; the epsilon is for float noise in the mean of 9 pixels.
const ORDER_TOLERANCE: float = 2.0
const EPSILON: float = 0.01
const ORDER_APART: float = 6.0
const ORDERS_APART_AT_LEAST: int = 3
const ORDER_WINDOW: int = 1

## Check 3: a card 10 m off on black, the haze taking half at 10 m.
const HAZE_SIZE: Vector2i = Vector2i(128, 128)
const HAZE_FOV: float = 12.0
const HAZE_DISTANCE: float = 10.0
const HAZE_CARD_HALF: float = 0.5
const HAZE_ADD_CARD: Color = Color(0.90, 0.70, 0.50)
const HAZE_MIX_CARD: Color = Color(0.80, 0.55, 0.35, 0.70)
const HAZE_RGB: Vector3 = Vector3(0.75, 0.78, 0.82)
const HAZE_H: float = 0.5
const HAZE_TOLERANCE: float = 2.0
const JUDGED_AT_LEAST: int = 200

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
		await _check_order()
		await _check_haze()
		if _stills:
			_make_stills()
		_stop()
	if _failures.is_empty():
		print("PICTURE PASS render_fight_cards_order_and_haze: %d checks, renderer %s" % [_checks, RenderingServer.get_current_rendering_method()])
		quit(0)
	else:
		print("PICTURE FAIL render_fight_cards_order_and_haze: %d of %d checks failed" % [_failures.size(), _checks])
		quit(1)


# --- Check 1: the files -------------------------------------------------------------------------

func _modes(code: String) -> String:
	var mode: RegExMatch = RegEx.create_from_string("render_mode([^;]*);").search(code)
	return mode.get_string(1) if mode != null else ""


func _bare(code: String) -> String:
	return RegEx.create_from_string("//[^\n]*").sub(code, "", true)


func _reads_a_clock(code: String) -> bool:
	var bare: String = _bare(code)
	for clock: String in CLOCKS:
		if RegEx.create_from_string("\\b%s\\b" % clock).search(bare) != null:
			return true
	return false


func _check_code() -> void:
	for path: String in CARDS:
		var name: String = path.get_file()
		_expect(FileAccess.file_exists(path), "%s does not exist" % name)
		if not FileAccess.file_exists(path):
			continue
		var code: String = _source(path)
		_expect(code.begins_with("// Draws:"), "%s does not start with its comment (what it draws)" % name)
		_expect(code.contains("Texture reads:") and code.contains("Used by:"), "%s's comment does not name its texture reads and the surfaces that use it" % name)
		_expect(not _reads_a_clock(code), "%s reads a clock: a card is drawn at the moment it is handed, never animated by the shader" % name)
		_expect(code.contains("ALBEDO = to_screen("), "%s does not hand its colour to the screen with to_screen()" % name)
		_expect(_modes(code).contains("depth_draw_never"), "%s does not use depth_draw_never (render_mode%s)" % [name, _modes(code)])
		_expect(code.contains("instance uniform float fade"), "%s has no `instance uniform float fade` (ADR-0002 Decision 10)" % name)
		var count: int = RegEx.create_from_string("instance uniform").search_all(_bare(code)).size()
		_expect(count <= MAX_INSTANCE_UNIFORMS, "%s declares %d instance uniforms (at most %d)" % [name, count, MAX_INSTANCE_UNIFORMS])
	_expect(RenderPriorities.FIGHT_CARD > RenderPriorities.GLOW, "FIGHT_CARD (%d) is not above the glows' priority (%d)" % [RenderPriorities.FIGHT_CARD, RenderPriorities.GLOW])
	_expect(RenderPriorities.of(&"fight_card") == RenderPriorities.FIGHT_CARD, "RenderPriorities.of(&\"fight_card\") is not FIGHT_CARD")
	if not _failures.is_empty():
		return
	var add: String = _source(CARD_ADD)
	var add_modes: String = _modes(add)
	_expect(RegEx.create_from_string("\\bunshaded\\b").search(add_modes) != null, "spatial_fx_card_add is not unshaded: an added card takes no light (render_mode%s)" % add_modes)
	_expect(add_modes.contains("blend_add"), "spatial_fx_card_add does not add its light with blend_add (render_mode%s)" % add_modes)
	_expect(not add.contains("env_ground_light"), "spatial_fx_card_add takes the shared light: an added card takes none")
	_expect(add.contains("haze_amount(") and add.contains("(1.0 - h)"), "spatial_fx_card_add is not scaled by (1 - h) (Decision 9)")
	_expect(not add.contains("apply_haze"), "spatial_fx_card_add mixes toward the haze colour: an added card is only scaled by (1 - h)")
	var mix: String = _source(CARD_MIX)
	var mix_modes: String = _modes(mix)
	_expect(mix_modes.contains("blend_mix"), "spatial_fx_card_mix does not blend with blend_mix (render_mode%s)" % mix_modes)
	_expect(RegEx.create_from_string("\\bunshaded\\b").search(mix_modes) == null, "spatial_fx_card_mix is unshaded: a see-through card is lit through the shared light")
	_expect(mix.contains("env_ground_light.gdshaderinc"), "spatial_fx_card_mix does not take the shared light function")
	_expect(mix.contains("#define NO_PATCH"), "spatial_fx_card_mix does not define NO_PATCH: a card has no shade patch or skirt")
	_expect(mix.contains("GROUND_NO_SUN;"), "spatial_fx_card_mix does not set s to 0 (GROUND_NO_SUN)")
	_expect(mix.contains("#define HAZE_FROM_INSTANCE"), "spatial_fx_card_mix does not take its haze colour from the instance")
	_expect(mix.contains("instance uniform vec3 baked_light"), "spatial_fx_card_mix has no `instance uniform vec3 baked_light`")


## A card shader's source: its file and the body it includes (story 024 split each card into a shader and a shared body).
func _source(path: String) -> String:
	var code: String = FileAccess.get_file_as_string(path)
	for found: RegExMatch in RegEx.create_from_string("#include \"(res://src/render/shaders/fx_card_[a-z]+\\.gdshaderinc)\"").search_all(code):
		code += "\n" + FileAccess.get_file_as_string(found.get_string(1))
	return code


# --- Rig and scenes -----------------------------------------------------------------------------

func _start() -> void:
	_rig = RenderRig.new({"shadow_look": "c"}, null)
	_bridge = _rig.set_up()
	RenderingServer.global_shader_parameter_set("shadow_keep", Vector3(0.30, 0.32, 0.36))
	_set_haze(0.0, 1.0, 1.0)


func _stop() -> void:
	for child: Node in root.get_children():
		if child is SubViewport:
			child.free()
	_rig.free_all()
	_rig = null
	_bridge = null


func _set_haze(most: float, reach: float, curve: float) -> void:
	RenderingServer.global_shader_parameter_set("haze_reach", reach)
	RenderingServer.global_shader_parameter_set("haze_curve", curve)
	RenderingServer.global_shader_parameter_set("haze_most", most)


func _flat(value: Color) -> ImageTexture:
	var image: Image = Image.create(4, 4, false, Image.FORMAT_RGBA8)
	image.fill(value)
	return ImageTexture.create_from_image(image)


func _scene(size: Vector2i, fov: float, from: Vector3, to: Vector3, clear: Color) -> Dictionary:
	var viewport: SubViewport = SubViewport.new()
	viewport.size = size
	viewport.own_world_3d = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var camera: Camera3D = Camera3D.new()
	camera.fov = fov
	camera.far = 200.0
	var environment: Environment = Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = clear
	camera.environment = environment
	viewport.add_child(camera)
	root.add_child(viewport)
	camera.look_at_from_position(from, to, Vector3.UP)
	return {"viewport": viewport, "camera": camera}


func _sun(viewport: SubViewport) -> void:
	var sun: DirectionalLight3D = DirectionalLight3D.new()
	viewport.add_child(sun)
	sun.look_at_from_position(SUN_FROM.normalized() * 30.0, Vector3.ZERO)
	_bridge.hand_sun(sun)
	_bridge.present(ClockView.new())


func _material(path: String, priority: int, parameters: Dictionary) -> ShaderMaterial:
	var material: ShaderMaterial = ShaderMaterial.new()
	material.shader = load(path) as Shader
	material.render_priority = priority
	for key: String in parameters:
		material.set_shader_parameter(key, parameters[key])
	return material


## A flat world quad (a plain surface: the vertex colour carries its see-through value in alpha).
func _plain(viewport: SubViewport, path: String, kind: StringName, depth: float, parameters: Dictionary, colour: Color) -> void:
	var mesh: VariantMesh = VariantMesh.new()
	mesh.card(Vector3(-PLAIN_HALF, -PLAIN_HALF, -depth), Vector3(PLAIN_HALF * 2.0, 0, 0), Vector3(0, PLAIN_HALF * 2.0, 0), Vector3.BACK, colour, 0.0, Vector3.ZERO)
	var body: MeshInstance3D = MeshInstance3D.new()
	body.mesh = mesh.build()
	body.material_override = _material(path, RenderPriorities.of(kind), parameters)
	body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	viewport.add_child(body)


## A fight card (a unit quad the shader turns to the eye) at `at`, `scale` metres across, its kind's
## shared priority, with the instance uniforms given.
func _card(viewport: SubViewport, path: String, at: Vector3, scale: float, parameters: Dictionary, instance: Dictionary = {}) -> MeshInstance3D:
	var body: MeshInstance3D = MeshInstance3D.new()
	body.mesh = QuadMesh.new()
	body.scale = Vector3(scale, scale, 1.0)
	body.position = at
	body.material_override = _material(path, RenderPriorities.FIGHT_CARD, parameters)
	body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	viewport.add_child(body)
	for key: String in instance:
		body.set_instance_shader_parameter(key, instance[key])
	return body


func _grab(viewport: SubViewport) -> Image:
	for _i: int in SETTLE_FRAMES:
		await process_frame
	await RenderingServer.frame_post_draw
	var image: Image = viewport.get_texture().get_image()
	image.convert(Image.FORMAT_RGBA8)
	return image


# --- Check 2: the order -------------------------------------------------------------------------

func _permutations(items: Array) -> Array:
	if items.size() <= 1:
		return [items.duplicate()]
	var out: Array = []
	for i: int in items.size():
		var rest: Array = items.duplicate()
		var first: Variant = rest.pop_at(i)
		for tail: Array in _permutations(rest):
			out.append([first] + tail)
	return out


func _round8(c: Vector3) -> Vector3:
	return Vector3(roundf(clampf(c.x, 0.0, 1.0) * 255.0), roundf(clampf(c.y, 0.0, 1.0) * 255.0), roundf(clampf(c.z, 0.0, 1.0) * 255.0)) / 255.0


func _v(c: Color) -> Vector3:
	return Vector3(c.r, c.g, c.b)


## A layer of the true blend: `rgb` laid over with see-through value `a`, or added when `a` < 0.
func _layer(rgb: Vector3, a: float) -> Array:
	return [rgb, a]


## The display colour after drawing `layers` in that order over ORDER_BACK, each rounded to 8 bits.
func _composite(layers: Array) -> Vector3:
	var c: Vector3 = _v(ORDER_BACK)
	for layer: Array in layers:
		if float(layer[1]) < 0.0:
			c = c + (layer[0] as Vector3)
		else:
			c = c.lerp(layer[0] as Vector3, float(layer[1]))
		c = _round8(c)
	return c


func _centre(image: Image) -> Vector3:
	var sum: Vector3 = Vector3.ZERO
	var count: int = 0
	var mid: Vector2i = image.get_size() / 2
	for y: int in range(mid.y - ORDER_WINDOW, mid.y + ORDER_WINDOW + 1):
		for x: int in range(mid.x - ORDER_WINDOW, mid.x + ORDER_WINDOW + 1):
			var c: Color = image.get_pixel(x, y)
			sum += Vector3(c.r, c.g, c.b)
			count += 1
	return sum / count


func _max_diff(a: Vector3, b: Vector3) -> float:
	return maxf(maxf(absf(a.x - b.x), absf(a.y - b.y)), absf(a.z - b.z)) * 255.0


## Card `kind` (0 smoke A, 1 fire, 2 smoke B) at `depth`.
func _order_card(viewport: SubViewport, kind: int, depth: float) -> void:
	var at: Vector3 = Vector3(0, 0, -depth)
	match kind:
		0:
			_card(viewport, CARD_MIX, at, CARD_SCALE, {"card_tex": _flat(SMOKE_A)})
		2:
			_card(viewport, CARD_MIX, at, CARD_SCALE, {"card_tex": _flat(SMOKE_B)})
		_:
			_card(viewport, CARD_ADD, at, CARD_SCALE, {"card_tex": _flat(FIRE)})


func _card_layer(kind: int) -> Array:
	match kind:
		0:
			return _layer(_v(SMOKE_A), SMOKE_A.a)
		2:
			return _layer(_v(SMOKE_B), SMOKE_B.a)
	return _layer(_v(FIRE), -1.0)


func _plain_layers() -> Array:
	return [_layer(_v(PLAIN_WATER), PLAIN_WATER.a), _layer(_v(PLAIN_FALL), PLAIN_FALL.a), _layer(_v(PLAIN_MIST), PLAIN_MIST.a), _layer(_v(PLAIN_GLOW), -1.0)]


func _add_plains(viewport: SubViewport) -> void:
	_plain(viewport, WATER, &"water", PLAIN_DEPTHS[0], {"water_tex": _flat(PLAIN_WATER)}, Color(0.5, 0.5, 0.5, PLAIN_WATER.a))
	_plain(viewport, FALL, &"fall", PLAIN_DEPTHS[1], {"fall_tex": _flat(Color(PLAIN_FALL.r, PLAIN_FALL.g, PLAIN_FALL.b, 1.0))}, Color(0.5, 0.5, 0.5, PLAIN_FALL.a))
	_plain(viewport, FALL, &"mist", PLAIN_DEPTHS[2], {"fall_tex": _flat(Color(PLAIN_MIST.r, PLAIN_MIST.g, PLAIN_MIST.b, 1.0))}, Color(0.5, 0.5, 0.5, PLAIN_MIST.a))
	_plain(viewport, GLOW, &"glow", PLAIN_DEPTHS[3], {"glow_tex": _flat(PLAIN_GLOW)}, NO_BAKE)


func _check_order() -> void:
	var worst: float = 0.0
	var worst_text: String = ""
	var apart: int = 0
	var frames: Dictionary = {}
	var by_kind: Vector3 = _composite([_card_layer(0), _card_layer(2), _card_layer(1)])
	for with_plains: bool in [false, true]:
		for depths: Array in _permutations([0, 1, 2]):
			var scene: Dictionary = _scene(ORDER_SIZE, ORDER_FOV, Vector3.ZERO, Vector3(0, 0, -1), ORDER_BACK)
			var viewport: SubViewport = scene["viewport"]
			_sun(viewport)
			if with_plains:
				_add_plains(viewport)
			var by_depth: Array = []
			for kind: int in 3:
				_order_card(viewport, kind, CARD_DEPTHS[depths[kind]])
				by_depth.append([CARD_DEPTHS[depths[kind]], kind])
			var image: Image = await _grab(viewport)
			viewport.free()
			by_depth.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
			var layers: Array = _plain_layers() if with_plains else []
			var label: PackedStringArray = PackedStringArray()
			for entry: Array in by_depth:
				layers.append(_card_layer(entry[1]))
				label.append(["smoke_a", "fire", "smoke_b"][entry[1]])
			var name: String = ("plains_" if with_plains else "") + "-".join(label)
			frames[name] = image
			if not _compat:
				_expect(not PictureMeasure.is_blank(image), "the order view %s drew blank" % name)
				continue
			var truth: Vector3 = _composite(layers)
			var off: float = _max_diff(_centre(image), truth)
			if not with_plains and _max_diff(truth, by_kind) >= ORDER_APART:
				apart += 1
			if off > worst:
				worst = off
				worst_text = "%s: drew %s, the true blend gives %s" % [name, _centre(image) * 255.0, truth * 255.0]
	_kept["order"] = frames
	if not _compat:
		return
	_info("smoke, fire, smoke on one line from the eye in 6 depth orders, alone and with water, a fall, mist and a glow nearer: the worst is %.1f in 255 from the true blend (%s); %d of 6 orders differ at least %.0f from a fixed order by kind" % [
			worst, worst_text, apart, ORDER_APART])
	_expect(worst <= ORDER_TOLERANCE + EPSILON, "the fight cards do not draw back to front above the plain surfaces: %.1f in 255 off (%s)" % [worst, worst_text])
	_expect(apart >= ORDERS_APART_AT_LEAST, "only %d of 6 depth orders differ from a fixed order by kind (at least %d): the check cannot tell the orders apart" % [apart, ORDERS_APART_AT_LEAST])


# --- Check 3: each kind in haze -----------------------------------------------------------------

func _haze_frame(path: String, most: float) -> Dictionary:
	_set_haze(most, HAZE_DISTANCE / log(2.0), 1.0)
	var scene: Dictionary = _scene(HAZE_SIZE, HAZE_FOV, Vector3.ZERO, Vector3(0, 0, -1), Color(0, 0, 0))
	var viewport: SubViewport = scene["viewport"]
	_sun(viewport)
	var at: Vector3 = Vector3(0, 0, -HAZE_DISTANCE)
	if path == CARD_ADD:
		_card(viewport, path, at, HAZE_CARD_HALF * 2.0, {"card_tex": _flat(HAZE_ADD_CARD)})
	else:
		_card(viewport, path, at, HAZE_CARD_HALF * 2.0, {"card_tex": _flat(HAZE_MIX_CARD)}, {"haze_colour": HAZE_RGB})
	var image: Image = await _grab(viewport)
	var camera: Camera3D = scene["camera"]
	var low: Vector2 = camera.unproject_position(Vector3(-HAZE_CARD_HALF * 0.8, HAZE_CARD_HALF * 0.8, -HAZE_DISTANCE))
	var high: Vector2 = camera.unproject_position(Vector3(HAZE_CARD_HALF * 0.8, -HAZE_CARD_HALF * 0.8, -HAZE_DISTANCE))
	viewport.free()
	return {"image": image, "rect": Rect2i(Vector2i(low), Vector2i(high - low))}


## Over every pixel the clear card lights (any channel above 1 step), the largest distance in 255 of
## the hazed card from the clear card x (1 - h), with where it is; plus every pixel the hazed card lights
## that the clear one does not (counted as off by its own value).
func _every_pixel_off(clear: Image, hazed: Image) -> Dictionary:
	var out: Dictionary = {"count": 0, "worst": 0.0, "at": Vector2i.ZERO, "clear": 0, "hazed": 0}
	for y: int in clear.get_height():
		for x: int in clear.get_width():
			var a: Color = clear.get_pixel(x, y)
			var b: Color = hazed.get_pixel(x, y)
			if maxf(a.r, maxf(a.g, a.b)) * 255.0 < 1.5 and maxf(b.r, maxf(b.g, b.b)) * 255.0 < 1.5:
				continue
			out["count"] = int(out["count"]) + 1
			for channel: int in 3:
				var off: float = absf(b[channel] - a[channel] * (1.0 - HAZE_H)) * 255.0
				if off > float(out["worst"]):
					out["worst"] = off
					out["at"] = Vector2i(x, y)
					out["clear"] = roundi(a[channel] * 255.0)
					out["hazed"] = roundi(b[channel] * 255.0)
	return out


func _check_haze() -> void:
	var add_clear: Dictionary = await _haze_frame(CARD_ADD, 0.0)
	var add_hazed: Dictionary = await _haze_frame(CARD_ADD, 0.93)
	var mix_clear: Dictionary = await _haze_frame(CARD_MIX, 0.0)
	var mix_hazed: Dictionary = await _haze_frame(CARD_MIX, 0.93)
	_set_haze(0.0, 1.0, 1.0)
	_kept["haze"] = {"add_clear": add_clear["image"], "add_hazed": add_hazed["image"], "mix_clear": mix_clear["image"], "mix_hazed": mix_hazed["image"]}
	if not _compat:
		for key: String in _kept["haze"]:
			_expect(not PictureMeasure.is_blank(_kept["haze"][key]), "the haze view %s drew blank" % key)
		return
	var rect: Rect2i = add_clear["rect"]
	# Added: the clear card x (1 - h), per pixel.
	var worst_add: float = 0.0
	var add_text: String = ""
	var count: int = 0
	for y: int in range(rect.position.y, rect.end.y):
		for x: int in range(rect.position.x, rect.end.x):
			var a: Color = add_clear["image"].get_pixel(x, y)
			var b: Color = add_hazed["image"].get_pixel(x, y)
			count += 1
			for channel: int in 3:
				var off: float = absf(b[channel] - a[channel] * (1.0 - HAZE_H)) * 255.0
				if off > worst_add:
					worst_add = off
					add_text = "(%d, %d) %s: clear %d, hazed %d, clear x (1 - h) %.1f" % [x, y, ["red", "green", "blue"][channel], roundi(a[channel] * 255.0), roundi(b[channel] * 255.0), a[channel] * (1.0 - HAZE_H) * 255.0]
	# Every pixel the card covers (its corners and edge band included), not only the inner window.
	var every: Dictionary = _every_pixel_off(add_clear["image"], add_hazed["image"])
	_info("an added card at h %.2f over all %d pixels it covers: worst %.1f in 255 at (%d, %d) (clear %d, hazed %d, clear x (1 - h) %.1f)" % [
			HAZE_H, every["count"], every["worst"], every["at"].x, every["at"].y, every["clear"], every["hazed"], every["clear"] * (1.0 - HAZE_H)])
	_expect(every["count"] >= JUDGED_AT_LEAST, "the whole-card view judges %d pixels (at least %d)" % [every["count"], JUDGED_AT_LEAST])
	_expect(every["worst"] <= HAZE_TOLERANCE + EPSILON, "an added card at h %.1f: pixel (%d, %d) is %.1f in 255 from the clear card x (1 - h) (over %.0f); clear %d, hazed %d" % [
			HAZE_H, every["at"].x, every["at"].y, every["worst"], HAZE_TOLERANCE, every["clear"], every["hazed"]])
	_info("an added card 10 m off at h %.2f: clear %s, hazed %s at its centre; worst %.1f in 255 from clear x (1 - h) over %d pixels, %s" % [
			HAZE_H, add_clear["image"].get_pixelv(rect.get_center()), add_hazed["image"].get_pixelv(rect.get_center()), worst_add, count, add_text])
	_expect(count >= JUDGED_AT_LEAST, "the haze view judges %d pixels (at least %d)" % [count, JUDGED_AT_LEAST])
	_expect(worst_add <= HAZE_TOLERANCE, "an added card at h %.1f is %.1f in 255 from the clear card x (1 - h) (over %.0f): %s" % [HAZE_H, worst_add, HAZE_TOLERANCE, add_text])
	# See-through: the colour mixed toward the haze, the see-through value kept, over black:
	# alpha x mix(colour, haze, h). The clear card is alpha x colour.
	var worst_mix: float = 0.0
	var worst_clear: float = 0.0
	var mix_text: String = ""
	var colour: Vector3 = _v(HAZE_MIX_CARD)
	var truth: Vector3 = colour.lerp(HAZE_RGB, HAZE_H) * HAZE_MIX_CARD.a
	var clear_truth: Vector3 = colour * HAZE_MIX_CARD.a
	for y: int in range(rect.position.y, rect.end.y):
		for x: int in range(rect.position.x, rect.end.x):
			var b: Color = mix_hazed["image"].get_pixel(x, y)
			var a: Color = mix_clear["image"].get_pixel(x, y)
			for channel: int in 3:
				var off: float = absf(b[channel] - truth[channel]) * 255.0
				worst_clear = maxf(worst_clear, absf(a[channel] - clear_truth[channel]) * 255.0)
				if off > worst_mix:
					worst_mix = off
					mix_text = "(%d, %d) %s: hazed %d, expected %.1f" % [x, y, ["red", "green", "blue"][channel], roundi(b[channel] * 255.0), truth[channel] * 255.0]
	_info("a see-through card 10 m off at h %.2f: clear card %.1f in 255 from alpha x colour; hazed worst %.1f in 255 from alpha x mix(colour, haze, h), %s" % [HAZE_H, worst_clear, worst_mix, mix_text])
	_expect(worst_clear <= HAZE_TOLERANCE, "the see-through card in clear air is %.1f in 255 from its own colour x its see-through value (over %.0f)" % [worst_clear, HAZE_TOLERANCE])
	_expect(worst_mix <= HAZE_TOLERANCE, "a see-through card at h %.1f is %.1f in 255 from the clear card with its colour toward the haze and its see-through value kept (over %.0f): %s" % [HAZE_H, worst_mix, HAZE_TOLERANCE, mix_text])


# --- Stills -------------------------------------------------------------------------------------

func _save(image: Image, name: String, scale: int) -> void:
	var out_dir: String = ProjectSettings.globalize_path(OUT_DIR)
	DirAccess.make_dir_recursive_absolute(out_dir)
	var copy: Image = image.duplicate()
	copy.resize(copy.get_width() * scale, copy.get_height() * scale, Image.INTERPOLATE_NEAREST)
	copy.save_png(out_dir.path_join(name + ".png"))


func _make_stills() -> void:
	var order: Dictionary = _kept["order"]
	# Every one of the six depth orders alone (smoke_b-smoke_a-fire is the run's worst, 2.0 in 255), and two with the plains.
	var names: Array[String] = []
	for kinds: Array in _permutations(["smoke_a", "fire", "smoke_b"]):
		names.append("-".join(PackedStringArray(kinds)))
	names.append_array(["plains_smoke_a-fire-smoke_b", "plains_fire-smoke_b-smoke_a"])
	for name: String in names:
		_expect(order.has(name), "no order view %s to keep" % name)
		if order.has(name):
			_save(order[name], "order_" + name.replace("-", "_"), 4)
	var haze: Dictionary = _kept["haze"]
	_save(haze["add_clear"], "added_card_clear_air", 2)
	_save(haze["add_hazed"], "added_card_in_haze_h50", 2)
	_save(haze["mix_clear"], "see_through_card_clear_air", 2)
	_save(haze["mix_hazed"], "see_through_card_in_haze_h50", 2)
	var stamp: String = "Story 022 stills. Godot %s, %s, adapter %s, written %s.\n%s\nThe run's figures:\n%s\n" % [
			Engine.get_version_info()["string"], RenderingServer.get_current_rendering_method(), RenderingServer.get_video_adapter_name(),
			Time.get_datetime_string_from_system(), _stills_list(), "\n".join(_figures)]
	var file: FileAccess = FileAccess.open(ProjectSettings.globalize_path(OUT_DIR).path_join("stamp.txt"), FileAccess.WRITE)
	file.store_string(stamp)
	file.close()


func _stills_list() -> String:
	return ("Every view is drawn by the renderer on %s, enlarged with nearest filtering by the factor given.\n" % BACKGROUND_NAME
			+ "order_* (4x, on grey 0.40; all six depth orders alone, and two with the plains): a smoke card (smoke_a, light), a fire card (added) and a second smoke card (smoke_b, dark) on one line from the eye at 3, 4 and 5 m; the name lists them back to front. The centre is the true back-to-front blend in every order. The plains_ views add water, a fall, mist and a glow card nearer than the cards (1 to 1.6 m): the cards still draw above all four.\n"
			+ "added_card_clear_air / added_card_in_haze_h50 (2x, on black): an added card 10 m off with no haze, then with the haze taking half there (haze colour %s): half as bright, never greyed.\n" % HAZE_RGB
			+ "see_through_card_clear_air / see_through_card_in_haze_h50 (2x, on black): a see-through card 10 m off with no haze, then in haze: its colour sinks toward the haze colour and it keeps its see-through value.\n")
