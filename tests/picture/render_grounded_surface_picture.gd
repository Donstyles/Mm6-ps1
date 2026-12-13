## Period rendering story 015's picture test (ADR-0002 Decision 7's sun branch of `light()`,
## Validation 3, the pass lines of Decision 7 and the `l1` yardstick): a grounded surface draws the
## plain picture until something casts on it, and a mover's shadow falls only where the bake found
## sun (`s`), keeping `shadow_keep`. The geometry carries `s` and the bake through
## `tests/fixtures/render/baked_mesh.gd` (ADR-0001 is Blocked).
## Run: `bash tests/picture/run_picture.sh render_grounded_surface`. Retained stills go to
## `production/qa/evidence/period-rendering-story-015-grounded-surface/` only with `-- --stills`.
## Checks (all under Compatibility; under Mobile or Forward+ only that every view compiles and draws):
##  1. A lit corridor, no mover and no dynamic light, against the same shaders unshaded: 0 in 255.
##  2. A box 3.2 m over ground with `s` 0 changes 0 pixels; over `s` 1 ground, no haze, it keeps
##     `shadow_keep` (0.30, 0.32, 0.36) of the light within 0.02 per channel and never less.
##  3. Under haze at h 0.12 and 0.52 the shadow keeps what the sun's function says (worked here from
##     the ADR's formula and the production figures); the ADR's 0.679 and 0.988 are printed beside.
##  4. The torch corridor's far end stays above the crush (0.03 of display) under a baked shade.
##  5. A torch on a sunlit floor: what it adds to the sun's value is measured and reported.
##  6. One floor receding 0 to 400 m into the haze shows no step; a torch's pool at 40 m stays under
##     the haze colour.
extends SceneTree

const BakedMesh = preload("res://tests/fixtures/render/baked_mesh.gd")
const OUT_DIR: String = "res://production/qa/evidence/period-rendering-story-015-grounded-surface/"
const BAKED: String = "res://src/render/shaders/spatial_env_baked.gdshader"
const UNSHADED: String = "res://tests/fixtures/render/spatial_test_baked_unshaded.gdshader"
const TORCH_VIEW: String = "res://tests/picture/views/torch_corridor_view.gd"

## The named colour behind every drawn still: near black, so a pale floor reads against it.
const BACKGROUND_NAME: String = "near black (0.04, 0.05, 0.05)"
const BACKGROUND: Color = Color(0.04, 0.05, 0.05)
const SHADOW_KEEP: Vector3 = Vector3(0.30, 0.32, 0.36)
const NEAR_RGB: Vector3 = Vector3(0.690, 0.715, 0.655)
const FAR_RGB: Vector3 = Vector3(0.830, 0.845, 0.790)
const TONE_SPAN: Vector2 = Vector2(20.0, 260.0)
const SPRING_REACH: float = 125.0
const SPRING_CURVE: float = 1.15
const SPRING_MOST: float = 0.93
## Ground 0.8 grey and no bake: lit = 0.8.
const GROUND: float = 0.8
const SHADOW_SIZE: Vector2i = Vector2i(160, 120)
const SETTLE_FRAMES: int = 6
const KEEP_TOLERANCE: float = 0.02
## Display value under which Compatibility shows black (art-director note 1, story 014).
const CRUSH: float = 0.03
const CUBIC: Vector3 = Vector3(0.305306011, 0.682171111, 0.012522878)
const LIGHT_RANGE: float = 10.0
## The l1 yardstick: mean 0.000 and no pixel off by more than this.
const YARDSTICK_MAX: int = 1

var _failures: Array[String] = []
var _checks: int = 0
var _compat: bool = true
var _rig: RenderRig = null
var _stills: bool = false
var _kept: Dictionary = {}


func _initialize() -> void:
	_run()


func _expect(ok: bool, message: String) -> void:
	_checks += 1
	if not ok:
		_failures.append(message)
		print("PICTURE FAIL ", message)


func _run() -> void:
	_compat = RenderingServer.get_current_rendering_method() == "gl_compatibility"
	_stills = OS.get_cmdline_user_args().has("--stills")
	_rig = RenderRig.new()
	_rig.set_up()
	# Look C by hand (story 016 makes the bridge's code for it).
	RenderingServer.directional_shadow_atlas_set_size(2048, true)
	RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_HIGH)
	RenderingServer.global_shader_parameter_set("shadow_keep", SHADOW_KEEP)
	_set_haze(0.0, 1.0)

	await _check_plain_picture()
	await _check_shadow_clear()
	await _check_shadow_under_haze()
	await _check_torch_corridor()
	await _check_torch_on_sun()
	await _check_receding_floor()

	if _stills:
		_save_stills()
	# Viewports go before the bridge takes the globals away (a material would warn about a removed global).
	for child: Node in root.get_children():
		if child is SubViewport:
			child.free()
	await process_frame
	await process_frame
	_rig.free_all()
	if _failures.is_empty():
		print("PICTURE PASS render_grounded_surface: %d checks, renderer %s" % [_checks, RenderingServer.get_current_rendering_method()])
		quit(0)
	else:
		print("PICTURE FAIL render_grounded_surface: %d of %d checks failed" % [_failures.size(), _checks])
		quit(1)


# --- Check 1: the plain picture ---------------------------------------------------------------

func _check_plain_picture() -> void:
	_set_haze(SPRING_MOST, 40.0)
	var lit: Image = await _draw_corridor(BAKED, true)
	var plain: Image = await _draw_corridor(UNSHADED, false)
	_kept["plain_unshaded"] = plain
	_kept["plain_grounded"] = lit
	if lit == null or plain == null or PictureMeasure.is_blank(lit) or PictureMeasure.is_blank(plain):
		_expect(false, "the corridor drew blank (grounded %s, unshaded %s)" % [lit != null, plain != null])
		return
	var result: Dictionary = PictureMeasure.compare(plain, lit)
	print("PICTURE info: grounded against unshaded: mean %.3f, worst %d, share over %.4f" % [result["mean"], result["worst_diff"], result["share_over"]])
	if _compat:
		_expect(result["worst_diff"] == 0, "the grounded corridor differs from the unshaded one by up to %d in 255 (wanted 0) at %s: %s against %s" % [result["worst_diff"], result["worst_at"], result["drawn_rgb"], result["kept_rgb"]])
		_expect(result["mean"] == 0.0 and result["worst_diff"] <= YARDSTICK_MAX, "the l1 yardstick fails: mean %.3f, max %d" % [result["mean"], result["worst_diff"]])
	else:
		_expect(result["mean"] < 255.0, "under another renderer the corridor did not draw")


# The corridor: textured floor in three strips, two walls and an end wall; the bake from 0.5 to 0.38
# with distance, `s` 1 on the floor and 0 on the walls, the room's haze colour at each edge. A sun with
# its shadow on when `with_sun` (the grounded shader needs one to be lit at all).
func _draw_corridor(shader_path: String, with_sun: bool) -> Image:
	var scene: Dictionary = _scene(Vector2i(320, 180), 75.0, Vector3(0.0, 1.6, 2.0), Vector3(0.0, 1.4, -20.0))
	var viewport: SubViewport = scene["viewport"]
	var mesh: BakedMesh = BakedMesh.new()
	var edges: Array[float] = [2.0, -8.0, -18.0, -28.0]
	var bakes: Array[float] = [0.5, 0.45, 0.41, 0.38]
	for i: int in 3:
		var near_haze: Vector3 = NEAR_RGB.lerp(FAR_RGB, float(i) / 3.0)
		var far_haze: Vector3 = NEAR_RGB.lerp(FAR_RGB, float(i + 1) / 3.0)
		mesh.quad(Vector3(-3, 0, edges[i]), Vector3(3, 0, edges[i]), Vector3(3, 0, edges[i + 1]), Vector3(-3, 0, edges[i + 1]),
				Vector3.UP, bakes[i], bakes[i + 1], 1.0, near_haze, far_haze, 4.0)
		mesh.quad(Vector3(-3, 3, edges[i]), Vector3(-3, 0, edges[i]), Vector3(-3, 0, edges[i + 1]), Vector3(-3, 3, edges[i + 1]),
				Vector3.RIGHT, bakes[i], bakes[i + 1], 0.0, near_haze, far_haze, 2.0)
		mesh.quad(Vector3(3, 0, edges[i]), Vector3(3, 3, edges[i]), Vector3(3, 3, edges[i + 1]), Vector3(3, 0, edges[i + 1]),
				Vector3.LEFT, bakes[i], bakes[i + 1], 0.0, near_haze, far_haze, 2.0)
	mesh.quad(Vector3(3, 0, -28), Vector3(-3, 0, -28), Vector3(-3, 3, -28), Vector3(3, 3, -28), Vector3.BACK,
			0.38, 0.38, 0.0, FAR_RGB, FAR_RGB, 2.0)
	var body: MeshInstance3D = MeshInstance3D.new()
	body.mesh = mesh.build()
	body.material_override = _material(shader_path, _checker(Color(0.72, 0.62, 0.45), Color(0.45, 0.40, 0.30)))
	body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	viewport.add_child(body)
	if with_sun:
		_add_sun(viewport, Vector3(-50.0, 30.0, 0.0))
	return await _grab(viewport)


# --- Check 2: where the shadow falls ----------------------------------------------------------

func _check_shadow_clear() -> void:
	_set_haze(0.0, 1.0)
	var s0: Dictionary = await _caster_pair(0.0)
	var s1: Dictionary = await _caster_pair(1.0)
	_kept["caster_s0"] = s0["with"]
	_kept["caster_s1"] = s1["with"]
	_kept["caster_s0_without"] = s0["without"]
	_kept["caster_s1_without"] = s1["without"]
	if s0["with"] == null or s1["with"] == null:
		_expect(false, "a caster view did not draw")
		return
	var moved: Dictionary = PictureMeasure.compare(s0["without"], s0["with"])
	print("PICTURE info: s 0 ground, caster in and out: worst %d, share over %.4f" % [moved["worst_diff"], moved["share_over"]])
	if not _compat:
		return
	_expect(moved["worst_diff"] == 0, "a box 3.2 m over s 0 ground changed pixels (worst %d at %s)" % [moved["worst_diff"], moved["worst_at"]])
	var ratio: Vector3 = _light_ratio_at(s1["with"], s1["without"], s1["pixel"])
	var shown: Vector3 = _ratio_at(s1["with"], s1["without"], s1["pixel"])
	print("PICTURE info: s 1 open ground, full shadow keeps %.3f %.3f %.3f of the light (shadow_keep %s); %.3f %.3f %.3f of the display value" % [ratio.x, ratio.y, ratio.z, SHADOW_KEEP, shown.x, shown.y, shown.z])
	for channel: int in 3:
		_expect(absf(ratio[channel] - SHADOW_KEEP[channel]) <= KEEP_TOLERANCE, "channel %d: the full shadow keeps %.3f, wanted %.2f within 0.02" % [channel, ratio[channel], SHADOW_KEEP[channel]])
		_expect(ratio[channel] >= SHADOW_KEEP[channel] - 0.006, "channel %d: the shadow is darker than shadow_keep (%.3f < %.2f)" % [channel, ratio[channel], SHADOW_KEEP[channel]])


# --- Check 3: the shadow under haze -----------------------------------------------------------

func _check_shadow_under_haze() -> void:
	if not _compat:
		return
	var measured: Array[float] = []
	for target: float in [0.12, 0.52]:
		var eye_to_point: float = Vector3(0.0, 1.0, 9.0).length()
		# Curve 1, so h(d) = 1 - exp(-d / reach): the reach that gives `target` at the shadowed point.
		_set_haze(SPRING_MOST, -eye_to_point / log(1.0 - target), 1.0)
		var pair: Dictionary = await _caster_pair(1.0, NEAR_RGB)
		var ratio: Vector3 = _ratio_at(pair["with"], pair["without"], pair["pixel"])
		var light_ratio: Vector3 = _light_ratio_at(pair["with"], pair["without"], pair["pixel"])
		var worked: Vector3 = Vector3.ZERO
		for channel: int in 3:
			worked[channel] = _worked_keep(GROUND, NEAR_RGB[channel], target, SHADOW_KEEP[channel])
			_expect(absf(ratio[channel] - worked[channel]) <= KEEP_TOLERANCE, "h %.2f channel %d: the shadow keeps %.3f, worked %.3f" % [target, channel, ratio[channel], worked[channel]])
			_expect(ratio[channel] >= SHADOW_KEEP[channel] - 0.006, "h %.2f channel %d: darker than shadow_keep" % [target, channel])
		print("PICTURE info: h %.2f: shadow keeps %.3f %.3f %.3f, worked %.3f %.3f %.3f (ADR light spike: %s)" % [target, ratio.x, ratio.y, ratio.z, worked.x, worked.y, worked.z, "0.679" if target < 0.3 else "0.988"])
		measured.append(ratio.y)
		_kept["caster_haze_%d" % int(target * 100.0)] = pair["with"]
	_expect(measured[1] > measured[0], "the shadow does not fade with the haze: %.3f at h 0.52 against %.3f at h 0.12" % [measured[1], measured[0]])


# --- Check 4: the torch corridor's far end ----------------------------------------------------

func _check_torch_corridor() -> void:
	_set_haze(0.0, 1.0)
	var scene: Dictionary = _scene(Vector2i(480, 270), 75.0, Vector3(0.0, 1.6, 0.0), Vector3.ZERO, false)
	var viewport: SubViewport = scene["viewport"]
	var holder: Node3D = Node3D.new()
	viewport.add_child(holder)
	var view: RefCounted = (load(TORCH_VIEW) as GDScript).new()
	view.call("build", holder)
	var image: Image = await _grab(viewport)
	_kept["torch_corridor"] = image
	if image == null or PictureMeasure.is_blank(image):
		_expect(false, "the torch corridor drew blank")
		return
	# The far wall's middle and the far floor, 11 m off: the place's shadow tone, not black.
	var floor_far: Color = image.get_pixel(240, 159)
	var wall_far: Color = image.get_pixel(240, 118)
	print("PICTURE info: torch corridor far floor %d %d %d, end wall %d %d %d" % [floor_far.r8, floor_far.g8, floor_far.b8, wall_far.r8, wall_far.g8, wall_far.b8])
	if _compat:
		for pair: Array in [["far floor", floor_far], ["end wall", wall_far]]:
			var colour: Color = pair[1]
			_expect(colour.r > CRUSH and colour.g > CRUSH and colour.b > CRUSH, "the torch corridor's %s is %d %d %d: at or under the crush (%.0f in 255)" % [pair[0], colour.r8, colour.g8, colour.b8, CRUSH * 255.0])
		var pool: Color = image.get_pixel(240, 230)
		_expect(pool.get_luminance() > floor_far.get_luminance() + 0.05, "the torch's pool does not read above the far floor (%.3f against %.3f)" % [pool.get_luminance(), floor_far.get_luminance()])


# --- Check 5: a torch on a sunlit floor -------------------------------------------------------

func _check_torch_on_sun() -> void:
	_set_haze(0.0, 1.0)
	var values: Array[Color] = []
	for torch: bool in [false, true]:
		var scene: Dictionary = _scene(SHADOW_SIZE, 20.0, Vector3(0.0, 8.0, 0.0), Vector3.ZERO, false)
		var viewport: SubViewport = scene["viewport"]
		(scene["camera"] as Camera3D).look_at_from_position(Vector3(0.0, 8.0, 0.0), Vector3.ZERO, Vector3.FORWARD)
		var mesh: BakedMesh = BakedMesh.new()
		mesh.floor_quad(-4, 4, 4, -4, 0.5, 1.0, NEAR_RGB)
		var body: MeshInstance3D = MeshInstance3D.new()
		body.mesh = mesh.build()
		# A pale Mortar-like floor.
		body.material_override = _material(BAKED, _flat(Color(0.75, 0.72, 0.66)))
		body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		viewport.add_child(body)
		_add_sun(viewport, Vector3(-90.0, 0.0, 0.0))
		if torch:
			_add_torch(viewport, Vector3(0.0, 1.0, 0.0), Color(1.0, 0.86, 0.68), 1.0, LIGHT_RANGE)
		var image: Image = await _grab(viewport)
		values.append(image.get_pixel(SHADOW_SIZE.x / 2, SHADOW_SIZE.y / 2))
		_kept["torch_on_sun_%s" % ("with" if torch else "without")] = image
	var sun_only: Color = values[0]
	var both: Color = values[1]
	var clips: bool = both.r8 >= 255 or both.g8 >= 255 or both.b8 >= 255
	print("PICTURE info: torch 1 m up over a sunlit pale floor: sun alone %d %d %d, with the torch %d %d %d (clips: %s)" % [sun_only.r8, sun_only.g8, sun_only.b8, both.r8, both.g8, both.b8, "yes" if clips else "no"])
	if _compat:
		_expect(both.get_luminance() >= sun_only.get_luminance(), "a torch took light off a sunlit floor")


# --- Check 6: a floor receding into the haze --------------------------------------------------

func _check_receding_floor() -> void:
	# Four draws of one floor: hazed and unhazed, with the far torch and without. The floor is one flat
	# colour, so any step between rows is the haze's, not the texture's.
	var hazed: Image = await _draw_receding(true, true)
	var hazed_bare: Image = await _draw_receding(true, false)
	var clear: Image = await _draw_receding(false, true)
	var clear_bare: Image = await _draw_receding(false, false)
	_kept["receding_floor"] = hazed
	_kept["receding_floor_clear"] = clear
	if hazed == null or PictureMeasure.is_blank(hazed):
		_expect(false, "the receding floor drew blank")
		return
	if not _compat:
		return
	# A column beside the near torch's pool, from the bottom of the picture up to the horizon's rows:
	# the haze may bring no step between neighbouring rows.
	var worst_step: float = 0.0
	var previous: float = -1.0
	for y: int in range(179, 96, -1):
		var value: float = hazed_bare.get_pixel(60, y).get_luminance() * 255.0
		if previous >= 0.0:
			worst_step = maxf(worst_step, absf(value - previous))
		previous = value
	print("PICTURE info: receding floor (no torch), worst step between neighbouring rows %.2f in 255" % worst_step)
	_expect(worst_step <= 2.0, "the receding floor steps by %.2f in 255 between rows" % worst_step)
	# The far pool (40 m) sinks into the air: what the torch adds there is the clear add less the haze's share.
	var spot: Vector3 = Vector3(0.0, 0.0, -40.0)
	var add_hazed: float = _lum8(hazed, spot) - _lum8(hazed_bare, spot)
	var add_clear: float = _lum8(clear, spot) - _lum8(clear_bare, spot)
	var h40: float = minf(1.0 - exp(-pow(40.0 / SPRING_REACH, SPRING_CURVE)), SPRING_MOST)
	print("PICTURE info: the torch at 40 m adds %.1f hazed and %.1f clear (h %.3f, so at most %.1f)" % [add_hazed, add_clear, h40, add_clear * (1.0 - h40)])
	_expect(add_clear > 8.0, "the 40 m torch adds almost nothing even unhazed (%.1f): the check measures nothing" % add_clear)
	_expect(add_hazed <= add_clear * (1.0 - h40) + 3.0, "the 40 m pool glows through the haze: adds %.1f, at most %.1f" % [add_hazed, add_clear * (1.0 - h40)])
	_expect(add_hazed < add_clear, "the haze did not dim the 40 m pool")


func _draw_receding(haze_on: bool, far_torch: bool) -> Image:
	_set_haze(SPRING_MOST if haze_on else 0.0, SPRING_REACH)
	var scene: Dictionary = _scene(Vector2i(320, 180), 60.0, Vector3(0.0, 1.6, 0.0), Vector3(0.0, 1.0, -400.0), false)
	var viewport: SubViewport = scene["viewport"]
	var mesh: BakedMesh = BakedMesh.new()
	# 40 strips of 10 m, each edge carrying the haze tone of its own distance, as the bake would write.
	for i: int in 40:
		var near_z: float = -10.0 * i
		var far_z: float = -10.0 * (i + 1)
		mesh.quad(Vector3(-30, 0, near_z), Vector3(30, 0, near_z), Vector3(30, 0, far_z), Vector3(-30, 0, far_z), Vector3.UP,
				0.5, 0.5, 1.0, _tone(-near_z), _tone(-far_z), 1.0)
	var body: MeshInstance3D = MeshInstance3D.new()
	body.mesh = mesh.build()
	body.material_override = _material(BAKED, _flat(Color(0.40, 0.38, 0.30)))
	body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	viewport.add_child(body)
	_add_sun(viewport, Vector3(-60.0, 20.0, 0.0))
	_add_torch(viewport, Vector3(0.0, 1.0, -3.0), Color(1.0, 0.86, 0.68), 0.5, LIGHT_RANGE)
	if far_torch:
		_add_torch(viewport, Vector3(0.0, 1.0, -40.0), Color(1.0, 0.86, 0.68), 0.5, LIGHT_RANGE)
	var camera: Camera3D = scene["camera"]
	camera.look_at_from_position(Vector3(0.0, 1.6, 0.0), Vector3(0.0, 1.0, -30.0), Vector3.UP)
	return await _grab(viewport)


func _lum8(image: Image, world: Vector3) -> float:
	var camera: Camera3D = (root.get_children().filter(func(n: Node) -> bool: return n is SubViewport).back() as SubViewport).get_camera_3d()
	return image.get_pixelv(Vector2i(camera.unproject_position(world))).get_luminance() * 255.0


# --- Helpers -----------------------------------------------------------------------------------

# Draws the box caster (6 m square, 0.2 m thick, its underside 3.2 m up) over 14 m of ground with the
# sun straight down, from 1 m up and 9 m back, and again without the box. Returns both pictures and
# the pixel of the ground's centre.
func _caster_pair(sun_share: float, haze: Vector3 = Vector3.ZERO) -> Dictionary:
	var scene: Dictionary = _scene(SHADOW_SIZE, 40.0, Vector3(0.0, 1.0, 9.0), Vector3.ZERO)
	var viewport: SubViewport = scene["viewport"]
	var mesh: BakedMesh = BakedMesh.new()
	mesh.floor_quad(-7, 7, 7, -7, 0.5, sun_share, haze)
	var body: MeshInstance3D = MeshInstance3D.new()
	body.mesh = mesh.build()
	body.material_override = _material(BAKED, _flat(Color(GROUND, GROUND, GROUND)))
	body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	viewport.add_child(body)
	_add_sun(viewport, Vector3(-90.0, 0.0, 0.0))
	var box: MeshInstance3D = MeshInstance3D.new()
	var box_mesh: BoxMesh = BoxMesh.new()
	box_mesh.size = Vector3(6.0, 0.2, 6.0)
	box.mesh = box_mesh
	box.position = Vector3(0.0, 3.3, 0.0)
	# Seen by nothing, casting: the shadow is all the box adds to the picture.
	box.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	viewport.add_child(box)
	var with_box: Image = await _grab(viewport)
	box.visible = false
	var without_box: Image = await _grab(viewport)
	var pixel: Vector2i = Vector2i((scene["camera"] as Camera3D).unproject_position(Vector3.ZERO))
	return {"with": with_box, "without": without_box, "pixel": pixel}


# The shadowed pixel over the open one, in display values (what the ADR's 0.679 and 0.988 are).
func _ratio_at(shadowed: Image, open: Image, pixel: Vector2i) -> Vector3:
	var a: Color = shadowed.get_pixelv(pixel)
	var b: Color = open.get_pixelv(pixel)
	return Vector3(a.r / maxf(b.r, 0.001), a.g / maxf(b.g, 0.001), a.b / maxf(b.b, 0.001))


# The same in light, through the sRGB curve as to_light() has it: the share of the light the shadow
# keeps, which is what shadow_keep is (Compatibility multiplies the light, then encodes for the screen).
func _light_ratio_at(shadowed: Image, open: Image, pixel: Vector2i) -> Vector3:
	var a: Color = shadowed.get_pixelv(pixel)
	var b: Color = open.get_pixelv(pixel)
	return Vector3(_to_light(a.r) / maxf(_to_light(b.r), 0.0001), _to_light(a.g) / maxf(_to_light(b.g), 0.0001),
			_to_light(a.b) / maxf(_to_light(b.b), 0.0001))


# The sun's function worked from the ADR's formula, independent of the shader: what a full shadow
# keeps of the display value at haze share h. tex 0.8 on a 0.5 bake is lit 0.8; the split uses the sRGB
# curve (to_light), the renderer's own multiplication the cubic of ADR Decision 2, and the screen the
# sRGB encoding.
func _worked_keep(lit: float, haze: float, h: float, keep: float) -> float:
	var albedo: float = maxf(lerpf(lit, haze, h), 0.004)
	var v_lit: float = _to_light(lit) * (1.0 - h) / _to_light(albedo)
	var factor: float = (1.0 - v_lit) + v_lit * keep
	var linear: float = albedo * (albedo * (albedo * CUBIC.x + CUBIC.y) + CUBIC.z)
	return _encode(linear * factor) / _encode(linear)


func _encode(linear: float) -> float:
	return 12.92 * linear if linear <= 0.0031308 else 1.055 * pow(linear, 1.0 / 2.4) - 0.055


func _to_light(c: float) -> float:
	return c / 12.92 if c < 0.04045 else pow((c + 0.055) / 1.055, 2.4)


func _tone(dist: float) -> Vector3:
	return NEAR_RGB.lerp(FAR_RGB, smoothstep(TONE_SPAN.x, TONE_SPAN.y, dist))


func _set_haze(most: float, reach: float, curve: float = SPRING_CURVE) -> void:
	RenderingServer.global_shader_parameter_set("haze_reach", reach)
	RenderingServer.global_shader_parameter_set("haze_curve", curve)
	RenderingServer.global_shader_parameter_set("haze_most", most)
	RenderingServer.global_shader_parameter_set("haze_tone_span", TONE_SPAN)
	RenderingServer.global_shader_parameter_set("haze_near_rgb", NEAR_RGB)
	RenderingServer.global_shader_parameter_set("haze_far_rgb", FAR_RGB)


# A SubViewport with its own world, a camera at `from` looking at `to` (fov degrees) and the named
# background colour. `to` of ZERO with `sun` pictures looks along -Z.
func _scene(size: Vector2i, fov: float, from: Vector3, to: Vector3, look: bool = true) -> Dictionary:
	var viewport: SubViewport = SubViewport.new()
	viewport.size = size
	viewport.own_world_3d = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var camera: Camera3D = Camera3D.new()
	camera.fov = fov
	camera.far = 1000.0
	var environment: Environment = Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = BACKGROUND
	camera.environment = environment
	viewport.add_child(camera)
	root.add_child(viewport)
	if look and from != to:
		camera.look_at_from_position(from, to, Vector3.UP)
	else:
		camera.position = from
	return {"viewport": viewport, "camera": camera}


func _add_sun(viewport: SubViewport, rotation_deg: Vector3) -> void:
	var sun: DirectionalLight3D = DirectionalLight3D.new()
	sun.rotation_degrees = rotation_deg
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance = 40.0
	sun.shadow_normal_bias = 0.0
	sun.light_angular_distance = 0.0
	sun.shadow_blur = 1.0
	viewport.add_child(sun)


func _add_torch(viewport: SubViewport, at: Vector3, colour: Color, energy: float, reach: float) -> void:
	var light: OmniLight3D = OmniLight3D.new()
	light.position = at
	light.light_color = colour
	light.light_energy = energy
	light.omni_range = reach
	light.omni_attenuation = 1.0
	light.shadow_enabled = false
	viewport.add_child(light)


func _material(shader_path: String, texture: Texture2D) -> ShaderMaterial:
	var material: ShaderMaterial = ShaderMaterial.new()
	material.shader = load(shader_path) as Shader
	material.set_shader_parameter("albedo_tex", texture)
	return material


func _flat(colour: Color) -> Texture2D:
	var image: Image = Image.create(4, 4, false, Image.FORMAT_RGBA8)
	image.fill(colour)
	return ImageTexture.create_from_image(image)


func _checker(a: Color, b: Color, cells: int = 4) -> Texture2D:
	var size: int = 8 * cells
	var image: Image = Image.create(size, size, false, Image.FORMAT_RGBA8)
	for y: int in size:
		for x: int in size:
			image.set_pixel(x, y, a if ((x / 8) + (y / 8)) % 2 == 0 else b)
	return ImageTexture.create_from_image(image)


# Settles the viewport, grabs its picture as RGBA8 and returns it; the viewport stays for more grabs.
func _grab(viewport: SubViewport) -> Image:
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	for _i: int in SETTLE_FRAMES:
		await process_frame
	await RenderingServer.frame_post_draw
	var image: Image = viewport.get_texture().get_image()
	if image != null and not image.is_empty():
		image.convert(Image.FORMAT_RGBA8)
	viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	return image


func _save_stills() -> void:
	var out_dir: String = ProjectSettings.globalize_path(OUT_DIR)
	DirAccess.make_dir_recursive_absolute(out_dir)
	var names: Dictionary = {
		"plain_unshaded": "plain_corridor_unshaded", "plain_grounded": "plain_corridor_grounded",
		"caster_s0": "caster_over_s0_ground", "caster_s1": "caster_over_s1_ground",
		"caster_haze_12": "caster_shadow_under_haze_h12", "caster_haze_52": "caster_shadow_under_haze_h52",
		"torch_corridor": "torch_corridor_with_sun_and_bake", "torch_on_sun_with": "torch_on_sunlit_floor",
		"torch_on_sun_without": "sunlit_floor_no_torch", "receding_floor": "floor_receding_into_haze", "receding_floor_clear": "floor_receding_no_haze",
	}
	for key: String in names:
		var image: Image = _kept.get(key)
		if image == null:
			continue
		var copy: Image = image.duplicate()
		copy.resize(copy.get_width() * 3, copy.get_height() * 3, Image.INTERPOLATE_NEAREST)
		copy.save_png(out_dir.path_join(names[key] + ".png"))
	var stamp: String = "Story 015 stills. Godot %s, %s, adapter %s, written %s.\nEvery view is drawn by the renderer (not swatches) on the named background %s, enlarged 3 times with nearest filtering.\nplain_corridor_unshaded / plain_corridor_grounded: the same corridor under the unshaded twin and under spatial_env_baked with a sun; they match to 0 in 255.\ncaster_over_s0_ground / caster_over_s1_ground: a 6 m box 3.2 m up, sun straight down; the s 0 floor is untouched, the s 1 floor takes the shadow (shadow_keep %s).\ncaster_shadow_under_haze_h12 / h52: the same shadow with the haze taking 0.12 and 0.52 of the ground.\ntorch_corridor_with_sun_and_bake: the kept torch corridor view after the sun branch and a baked shade of 0.30.\ntorch_on_sunlit_floor / sunlit_floor_no_torch: a torch 1 m over a pale sunlit floor, and the sun alone.\nfloor_receding_into_haze: one floor 0 to 400 m in the Spring wood's haze with a torch pool at 3 m and at 40 m.\n" % [
			Engine.get_version_info()["string"], RenderingServer.get_current_rendering_method(),
			RenderingServer.get_video_adapter_name(), Time.get_datetime_string_from_system(), BACKGROUND_NAME, SHADOW_KEEP]
	var file: FileAccess = FileAccess.open(out_dir.path_join("stamp.txt"), FileAccess.WRITE)
	file.store_string(stamp)
	file.close()
