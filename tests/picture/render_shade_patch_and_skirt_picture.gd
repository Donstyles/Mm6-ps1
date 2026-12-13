## Period rendering story 018's picture test (ADR-0002 Decision 7: the shade patch and the skirt in
## `light()`, Validation 16 (b)): a figure in shade keeps a soft patch at its feet, a figure in sun
## has a skirt that widens its shadow's rim, with both switched off nothing is read. The figures'
## own sizes are ADR-0014's (Blocked); the test writes `MoverFeet` with the record's stand-in figures
## (a 1.8 m figure, patch strength 0.85, skirt strength 0.7). Geometry carries `s` and the bake through
## `tests/fixtures/render/baked_mesh.gd`.
## Run: `bash tests/picture/run_picture.sh render_shade_patch_and_skirt`. Retained stills go to
## `production/qa/evidence/period-rendering-story-018-patch-and-skirt/` only with `-- --stills`;
## `-- --sweep` prints the combined edge for a few skirt shapes (for choosing the stand-in).
## Checks (all under Compatibility; under Mobile or Forward+ only that the views draw):
##  1. Patch in shade (s 0, no haze): 0.15 m before the feet the floor keeps 0.41 (red) within 0.03,
##     and the other channels what shadow_keep says; 1.000 within 0.01 at 0.60 m.
##  2. Under a torch alone the torch's light keeps 0.41 (red) within 0.03 at 0.15 m; under the sun and
##     a torch together the torch's own pass does.
##  3. On s 1 ground a patch changes 0 pixels; on s 0 ground a skirt changes 0 pixels.
##  4. A ceiling (facing down) over the feet takes no patch: 0 pixels changed.
##  5. The hand-over, s from 1 to 0 in five steps: under the figure's body the floor keeps at least
##     shadow_keep (never both at full) and at most 0.5 (never neither); the patch alone on the sun
##     side grows monotonically as s falls and follows its formula.
##  6. The skirt: the darkened area is wider than with the skirt off, the darkest point is unchanged
##     within 0.02, the combined edge (look C plus skirt, 10 to 90 percent) at 5 m and 15 m is within
##     the band 21 to 28 cm and one monotonic ramp; with no skirt written the edge is look C's alone.
##  7. Both switches off (in the knobs, and in the include through the globals): the picture matches
##     the no-figure picture to 0 in 255, with a patch and a skirt written.
extends SceneTree

const BakedMesh = preload("res://tests/fixtures/render/baked_mesh.gd")
const OUT_DIR: String = "res://production/qa/evidence/period-rendering-story-018-patch-and-skirt/"
const BAKED: String = "res://src/render/shaders/spatial_env_baked.gdshader"
const BACKGROUND_NAME: String = "near black (0.04, 0.05, 0.05)"
const BACKGROUND: Color = Color(0.04, 0.05, 0.05)
const SHADOW_KEEP: Vector3 = Vector3(0.30, 0.32, 0.36)
const GROUND: float = 0.8
## The record's own test figure: 1.8 m tall, 0.5 by 0.4 m, patch half size 0.55 m and strength 0.85,
## skirt strength 0.7 (ADR-0002 Validation 16 (b); ADR-0014's per-kind figures are Blocked).
const FIGURE: Vector3 = Vector3(0.5, 1.8, 0.4)
const PATCH_HALF: float = 0.55
const PATCH_STRENGTH: float = 0.85
const SKIRT_STRENGTH: float = 0.7
## The skirt stand-in: centre this far along the sun's ground line from the feet, half along, half across.
const SKIRT_CENTRE: float = 1.4
const SKIRT_ALONG: float = 0.98
const SKIRT_ACROSS: float = 0.45
const SETTLE_FRAMES: int = 4
const SIDE_SIZE: Vector2i = Vector2i(960, 540)
const EYE: Vector3 = Vector3(0.0, 1.6, 0.0)
## Side view: [distance, x of the feet]; the sun travels +x, 45 degrees down, so shadows lie to the right.
const MOVERS: Array[Vector2] = [Vector2(5.0, -4.2), Vector2(15.0, 1.0)]
const EDGE_MIN_CM: float = 21.0
const EDGE_MAX_CM: float = 28.0
const LOOK_C_MAX_CM: float = 23.0
const KEEP_TOLERANCE: float = 0.03

var _failures: Array[String] = []
var _checks: int = 0
var _compat: bool = true
var _stills: bool = false
var _rig: RenderRig = null
var _bridge: RenderBridge = null
var _kept: Dictionary = {}
## The floor's texture value; the sun-and-torch check lowers it so the two passes do not clip.
var _tex: float = GROUND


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
	_start({})
	if OS.get_cmdline_user_args().has("--sweep"):
		await _sweep()
	await _check_patch_in_shade()
	await _check_torch()
	await _check_gates()
	await _check_ceiling()
	await _check_handover()
	await _check_skirt()
	await _check_switches_off()
	if _stills:
		await _make_stills()
	_stop()
	if _failures.is_empty():
		print("PICTURE PASS render_shade_patch_and_skirt: %d checks, renderer %s" % [_checks, RenderingServer.get_current_rendering_method()])
		quit(0)
	else:
		print("PICTURE FAIL render_shade_patch_and_skirt: %d of %d checks failed" % [_failures.size(), _checks])
		quit(1)


# --- Rig ----------------------------------------------------------------------------------------

func _start(knobs: Dictionary) -> void:
	var all: Dictionary = {"shadow_look": "c"}
	all.merge(knobs, true)
	_rig = RenderRig.new(all, null)
	_bridge = _rig.set_up()
	RenderingServer.global_shader_parameter_set("shadow_keep", SHADOW_KEEP)
	RenderingServer.global_shader_parameter_set("haze_most", 0.0)


func _stop() -> void:
	for child: Node in root.get_children():
		if child is SubViewport:
			child.free()
	_rig.free_all()
	_rig = null
	_bridge = null


func _restart(knobs: Dictionary) -> void:
	_stop()
	await process_frame
	_start(knobs)


# --- Scenes -------------------------------------------------------------------------------------

# A SubViewport with its own world, a camera looking from `from` at `to` and the named background.
func _scene(size: Vector2i, fov: float, from: Vector3, to: Vector3, up: Vector3 = Vector3.UP) -> Dictionary:
	var viewport: SubViewport = SubViewport.new()
	viewport.size = size
	viewport.own_world_3d = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var camera: Camera3D = Camera3D.new()
	camera.fov = fov
	camera.far = 200.0
	var environment: Environment = Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = BACKGROUND
	camera.environment = environment
	viewport.add_child(camera)
	root.add_child(viewport)
	camera.look_at_from_position(from, to, up)
	return {"viewport": viewport, "camera": camera}


# Ground from strips [x0, x1, z_near, z_far, s]: bake none, a flat 0.8 texture, casting off.
func _ground(viewport: SubViewport, strips: Array) -> void:
	var mesh: BakedMesh = BakedMesh.new()
	for strip: Array in strips:
		mesh.floor_quad(strip[0], strip[1], strip[2], strip[3], 0.5, strip[4], Vector3.ZERO)
	_add_mesh(viewport, mesh.build())


func _add_mesh(viewport: SubViewport, array_mesh: ArrayMesh) -> void:
	var body: MeshInstance3D = MeshInstance3D.new()
	body.mesh = array_mesh
	var material: ShaderMaterial = ShaderMaterial.new()
	material.shader = load(BAKED) as Shader
	var image: Image = Image.create(4, 4, false, Image.FORMAT_RGBA8)
	image.fill(Color(_tex, _tex, _tex))
	material.set_shader_parameter("albedo_tex", ImageTexture.create_from_image(image))
	body.material_override = material
	body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	viewport.add_child(body)


# The sun, 45 degrees down, travelling along +x turned `yaw_off` degrees; handed to the bridge so look C applies.
func _sun(viewport: SubViewport, yaw_off: float = 0.0, pitch: float = -45.0) -> void:
	var sun: DirectionalLight3D = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(pitch, -90.0 + yaw_off, 0.0)
	viewport.add_child(sun)
	_bridge.hand_sun(sun)
	_bridge.present(ClockView.new())


func _torch(viewport: SubViewport, at: Vector3, energy: float = 1.0) -> void:
	var light: OmniLight3D = OmniLight3D.new()
	light.position = at
	light.light_color = Color(1.0, 0.86, 0.68)
	light.light_energy = energy
	light.omni_range = 10.0
	light.omni_attenuation = 1.0
	light.shadow_enabled = false
	viewport.add_child(light)


# A figure-sized caster standing at `feet`. `mode`: "cast" (invisible, throws the shadow only: the
# measured views), "figure" (visible; unshaded so its dark side takes the shadow tone's grey, never black)
# or "plain" (a lift-sized box, visible). Returns the node.
func _caster(viewport: SubViewport, feet: Vector3, mode: String) -> Node3D:
	var holder: Node3D = Node3D.new()
	holder.position = feet
	var size: Vector3 = FIGURE if mode != "plain" else Vector3(1.2, 1.2, 0.5)
	var body: MeshInstance3D = MeshInstance3D.new()
	var box: BoxMesh = BoxMesh.new()
	box.size = size
	body.mesh = box
	body.position = Vector3(0.0, size.y * 0.5, 0.0)
	if mode == "cast":
		body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	else:
		var material: StandardMaterial3D = StandardMaterial3D.new()
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		material.albedo_color = Color(0.42, 0.48, 0.40) if mode == "figure" else Color(0.55, 0.47, 0.34)
		body.material_override = material
	holder.add_child(body)
	viewport.add_child(holder)
	return holder


func _grab(viewport: SubViewport) -> Image:
	for _i: int in SETTLE_FRAMES:
		await process_frame
	await RenderingServer.frame_post_draw
	var image: Image = viewport.get_texture().get_image()
	image.convert(Image.FORMAT_RGBA8)
	return image


func _patch(feet: Vector3, facing: Vector2 = Vector2(0.0, 1.0)) -> FeetPatch:
	var patch: FeetPatch = FeetPatch.new()
	patch.centre = feet
	patch.facing = facing
	patch.half_along = PATCH_HALF
	patch.half_across = PATCH_HALF
	patch.strength = PATCH_STRENGTH
	return patch


# A skirt whose centre sits `centre` metres from the feet along `falls`, the ground direction (world x, z)
# the shadow falls in, with its long axis along that same line: never set apart from the shadow.
func _skirt(feet: Vector3, centre: float = SKIRT_CENTRE, along: float = SKIRT_ALONG, across: float = SKIRT_ACROSS,
		falls: Vector2 = Vector2(1.0, 0.0)) -> FeetSkirt:
	var skirt: FeetSkirt = FeetSkirt.new()
	skirt.centre = feet + Vector3(falls.x, 0.0, falls.y) * centre
	skirt.axis = falls
	skirt.half_along = along
	skirt.half_across = across
	skirt.strength = SKIRT_STRENGTH
	return skirt


func _write(patches: Array[FeetPatch], skirts: Array[FeetSkirt]) -> void:
	_bridge.mover_feet().write(patches, skirts)


func _clear() -> void:
	_write([], [])


# --- Measures -----------------------------------------------------------------------------------

func _to_light(c: float) -> float:
	return c / 12.92 if c < 0.04045 else pow((c + 0.055) / 1.055, 2.4)


# The share of the light kept at `at` (world) in `with` against `without`, per channel, in light.
func _kept_at(with: Image, without: Image, camera: Camera3D, at: Vector3) -> Vector3:
	var p: Vector2i = Vector2i(camera.unproject_position(at))
	var a: Color = with.get_pixelv(p)
	var b: Color = without.get_pixelv(p)
	return Vector3(_to_light(a.r) / maxf(_to_light(b.r), 0.0001), _to_light(a.g) / maxf(_to_light(b.g), 0.0001),
			_to_light(a.b) / maxf(_to_light(b.b), 0.0001))


# What the patch keeps at full, per channel: shadow_keep taken to PATCH_STRENGTH of the way.
func _patch_full(channel: int) -> float:
	return 1.0 - PATCH_STRENGTH * (1.0 - SHADOW_KEEP[channel])


func _changed(a: Image, b: Image) -> int:
	var result: Dictionary = PictureMeasure.compare(a, b)
	return int(result["worst_diff"])


func _sample(image: Image, at: Vector2) -> Color:
	var p: Vector2 = at - Vector2(0.5, 0.5)
	var x0: int = clampi(floori(p.x), 0, image.get_width() - 2)
	var y0: int = clampi(floori(p.y), 0, image.get_height() - 2)
	var fx: float = clampf(p.x - float(x0), 0.0, 1.0)
	var fy: float = clampf(p.y - float(y0), 0.0, 1.0)
	var top: Color = image.get_pixel(x0, y0).lerp(image.get_pixel(x0 + 1, y0), fx)
	var bottom: Color = image.get_pixel(x0, y0 + 1).lerp(image.get_pixel(x0 + 1, y0 + 1), fx)
	return top.lerp(bottom, fy)


# --- Check 1: the patch in shade --------------------------------------------------------------

# A top-down view of s 0 ground, the figure at the origin facing -z, the sun on with its shadow.
func _shade_scene(torch: bool, sun: bool, energy: float = 1.0) -> Dictionary:
	var scene: Dictionary = _scene(Vector2i(320, 320), 24.0, Vector3(0.0, 10.0, 0.0), Vector3.ZERO, Vector3.FORWARD)
	var viewport: SubViewport = scene["viewport"]
	_ground(viewport, [[-5.0, 5.0, 5.0, -5.0, 0.0]])
	_caster(viewport, Vector3.ZERO, "cast")
	if sun:
		_sun(viewport)
	if torch:
		_torch(viewport, Vector3(0.0, 1.0, 0.0), energy)
	return scene


func _check_patch_in_shade() -> void:
	var scene: Dictionary = _shade_scene(false, true)
	var viewport: SubViewport = scene["viewport"]
	var camera: Camera3D = scene["camera"]
	_clear()
	var without: Image = await _grab(viewport)
	_write([_patch(Vector3.ZERO, Vector2(0.0, -1.0))], [])
	var with: Image = await _grab(viewport)
	_kept["shade_with"] = with
	_kept["shade_without"] = without
	if not _compat:
		_expect(not PictureMeasure.is_blank(with), "the shade view drew blank")
		return
	var near: Vector3 = _kept_at(with, without, camera, Vector3(0.0, 0.0, -0.15))
	var far: Vector3 = _kept_at(with, without, camera, Vector3(0.0, 0.0, -0.60))
	print("PICTURE info: patch in shade: 0.15 m before the feet keeps %.3f %.3f %.3f of the light, 0.60 m keeps %.3f %.3f %.3f" % [near.x, near.y, near.z, far.x, far.y, far.z])
	_expect(absf(near.x - 0.41) <= KEEP_TOLERANCE, "0.15 m before the feet the floor keeps %.3f (red), wanted 0.41 within 0.03" % near.x)
	for channel: int in 3:
		_expect(absf(near[channel] - _patch_full(channel)) <= KEEP_TOLERANCE, "channel %d at 0.15 m keeps %.3f, the patch's formula gives %.3f" % [channel, near[channel], _patch_full(channel)])
		_expect(absf(far[channel] - 1.0) <= 0.01, "channel %d at 0.60 m keeps %.3f, wanted 1.000" % [channel, far[channel]])
	# Centred at the feet: the same keep on the opposite side, and sideways (no lean away from anything).
	var behind: Vector3 = _kept_at(with, without, camera, Vector3(0.0, 0.0, 0.15))
	var side: Vector3 = _kept_at(with, without, camera, Vector3(0.15, 0.0, 0.0))
	_expect(absf(behind.x - near.x) <= 0.02 and absf(side.x - near.x) <= 0.02, "the patch is not centred at the feet: %.3f before, %.3f behind, %.3f beside" % [near.x, behind.x, side.x])


# --- Check 2: under a torch -------------------------------------------------------------------

func _check_torch() -> void:
	if not _compat:
		return
	# The torch alone (no sun in the scene): the single pass keeps the patch's share.
	var scene: Dictionary = _shade_scene(true, false)
	var viewport: SubViewport = scene["viewport"]
	var camera: Camera3D = scene["camera"]
	_clear()
	var without: Image = await _grab(viewport)
	_write([_patch(Vector3.ZERO, Vector2(0.0, -1.0))], [])
	var with: Image = await _grab(viewport)
	var kept: Vector3 = _kept_at(with, without, camera, Vector3(0.0, 0.0, -0.15))
	print("PICTURE info: torch alone, 0.15 m before the feet keeps %.3f %.3f %.3f of the torch's light" % [kept.x, kept.y, kept.z])
	_expect(absf(kept.x - 0.41) <= KEEP_TOLERANCE, "under the torch the patch keeps %.3f (red) of its light at 0.15 m, wanted 0.41 within 0.03" % kept.x)
	_kept["torch_with"] = with
	viewport.free()
	# The sun and the torch: the torch's own pass is the difference of the two pictures (the passes add as
	# display values), and it keeps the same share.
	_tex = 0.5
	var both: Dictionary = _shade_scene(true, true, 0.6)
	var sun_only: Dictionary = _shade_scene(false, true)
	var results: Array[Vector3] = []
	for with_patch: bool in [false, true]:
		if with_patch:
			_write([_patch(Vector3.ZERO, Vector2(0.0, -1.0))], [])
		else:
			_clear()
		var a: Image = await _grab(both["viewport"])
		var b: Image = await _grab(sun_only["viewport"])
		var p: Vector2i = Vector2i((both["camera"] as Camera3D).unproject_position(Vector3(0.0, 0.0, -0.15)))
		var pass_display: Color = a.get_pixelv(p) - b.get_pixelv(p)
		results.append(Vector3(_to_light(pass_display.r), _to_light(pass_display.g), _to_light(pass_display.b)))
	var share: float = results[1].x / maxf(results[0].x, 0.0001)
	print("PICTURE info: sun and torch together, the torch's own pass keeps %.3f (red)" % share)
	_tex = GROUND
	_expect(absf(share - 0.41) <= KEEP_TOLERANCE, "under sun and torch the torch's pass keeps %.3f (red), wanted 0.41 within 0.03" % share)


# --- Check 3: the gates -----------------------------------------------------------------------

func _check_gates() -> void:
	# A patch on s 1 ground changes 0 pixels (the figure's shadow is in both pictures).
	var sunny: Dictionary = _scene(Vector2i(320, 320), 24.0, Vector3(0.0, 10.0, 0.0), Vector3.ZERO, Vector3.FORWARD)
	_ground(sunny["viewport"], [[-5.0, 5.0, 5.0, -5.0, 1.0]])
	_caster(sunny["viewport"], Vector3.ZERO, "cast")
	_sun(sunny["viewport"])
	_clear()
	var plain: Image = await _grab(sunny["viewport"])
	_write([_patch(Vector3.ZERO, Vector2(0.0, -1.0))], [])
	var patched: Image = await _grab(sunny["viewport"])
	_kept["s1_patch"] = patched
	# A skirt on s 0 ground changes 0 pixels.
	var shade: Dictionary = _shade_scene(false, true)
	_clear()
	var shade_plain: Image = await _grab(shade["viewport"])
	_write([], [_skirt(Vector3.ZERO)])
	var skirted: Image = await _grab(shade["viewport"])
	var worst_patch: int = _changed(plain, patched)
	var worst_skirt: int = _changed(shade_plain, skirted)
	print("PICTURE info: patch on s 1 ground changed up to %d in 255; skirt on s 0 ground up to %d" % [worst_patch, worst_skirt])
	if not _compat:
		return
	_expect(worst_patch == 0, "a patch on s 1 ground changed pixels (worst %d in 255)" % worst_patch)
	_expect(worst_skirt == 0, "a skirt on s 0 ground changed pixels (worst %d in 255)" % worst_skirt)
	_expect(patched.get_pixel(160, 160).get_luminance() > 0.1 and skirted.get_pixel(160, 160).get_luminance() > 0.1, "a gate view drew black")


# --- Check 4: a ceiling takes no patch --------------------------------------------------------

func _check_ceiling() -> void:
	var scene: Dictionary = _scene(Vector2i(256, 256), 24.0, Vector3(0.0, -10.0, 0.0), Vector3(0.0, 0.3, 0.0), Vector3.FORWARD)
	var viewport: SubViewport = scene["viewport"]
	var mesh: BakedMesh = BakedMesh.new()
	# A quad 0.3 m over the feet facing down (counter-clockwise seen from below), s 0.
	mesh.quad(Vector3(5, 0.3, 5), Vector3(-5, 0.3, 5), Vector3(-5, 0.3, -5), Vector3(5, 0.3, -5), Vector3.DOWN, 0.5, 0.5, 0.0, Vector3.ZERO, Vector3.ZERO)
	_add_mesh(viewport, mesh.build())
	_torch(viewport, Vector3(0.0, -0.4, 0.0))
	_clear()
	var without: Image = await _grab(viewport)
	_write([_patch(Vector3.ZERO)], [])
	var with: Image = await _grab(viewport)
	var worst: int = _changed(without, with)
	print("PICTURE info: a ceiling 0.3 m over the feet, torch under it: changed up to %d in 255 (lit: %s)" % [worst, "no" if PictureMeasure.is_blank(without) else "yes"])
	if _compat:
		_expect(not PictureMeasure.is_blank(without), "the ceiling view drew blank: the torch does not light it, so the check measures nothing")
		_expect(worst == 0, "a ceiling took the patch: changed up to %d in 255" % worst)


# --- Check 5: the hand-over from sun to shade -------------------------------------------------

const LANES: Array[float] = [1.0, 0.75, 0.5, 0.25, 0.0]


func _handover_scene(with_casters: bool) -> Dictionary:
	var scene: Dictionary = _scene(Vector2i(640, 400), 50.0, Vector3(1.0, 12.0, -4.0), Vector3(1.0, 0.0, -4.0), Vector3.FORWARD)
	var viewport: SubViewport = scene["viewport"]
	var strips: Array = []
	for k: int in LANES.size():
		strips.append([-3.0, 5.0, -2.0 * k + 1.0, -2.0 * k - 1.0, LANES[k]])
		if with_casters:
			_caster(viewport, Vector3(0.0, 0.0, -2.0 * k), "cast")
	_ground(viewport, strips)
	_sun(viewport)
	return scene


func _check_handover() -> void:
	var casting: Dictionary = _handover_scene(true)
	var open: Dictionary = _handover_scene(false)
	var camera: Camera3D = casting["camera"]
	var patches: Array[FeetPatch] = []
	for k: int in LANES.size():
		patches.append(_patch(Vector3(0.0, 0.0, -2.0 * k)))
	_clear()
	var shadow_only: Image = await _grab(casting["viewport"])
	var nothing: Image = await _grab(open["viewport"])
	_write(patches, [])
	var both: Image = await _grab(casting["viewport"])
	_kept["handover"] = both
	if not _compat:
		return
	var line: String = ""
	for k: int in LANES.size():
		var feet: Vector3 = Vector3(0.0, 0.0, -2.0 * k)
		# Under the body (in the shadow) the total against open ground with nothing; on the sun side the
		# patch alone (the body's shadow lies the other way).
		var under: Vector3 = _kept_at(both, nothing, camera, feet + Vector3(0.1, 0.0, 0.0))
		var sun_side: Vector3 = _kept_at(both, shadow_only, camera, feet + Vector3(-0.15, 0.0, 0.0))
		var s: float = LANES[k]
		var patch_share: float = 1.0 - PATCH_STRENGTH * (1.0 - s) * (1.0 - SHADOW_KEEP.x)
		line += " s %.2f: under %.3f, sun side %.3f;" % [s, under.x, sun_side.x]
		_expect(under.x >= SHADOW_KEEP.x - 0.02, "s %.2f: under the body the floor keeps %.3f (red), under shadow_keep %.2f: both shadows at full" % [s, under.x, SHADOW_KEEP.x])
		_expect(under.x <= 0.5, "s %.2f: under the body the floor keeps %.3f (red), over 0.5: the figure floats" % [s, under.x])
		_expect(absf(sun_side.x - patch_share) <= KEEP_TOLERANCE, "s %.2f: the patch on the sun side keeps %.3f (red), its formula %.3f" % [s, sun_side.x, patch_share])
	print("PICTURE info: hand-over (red kept):", line)


# --- Check 6: the skirt ----------------------------------------------------------------------

# The side-on view: s 1 ground, the figure-sized casters at 5 m and 15 m, the sun travelling +x.
func _side_scene(mode: String, ground_s: float = 1.0) -> Dictionary:
	var scene: Dictionary = _scene(SIDE_SIZE, 60.0, EYE, Vector3(0.0, 0.0, -10.0))
	var viewport: SubViewport = scene["viewport"]
	_ground(viewport, [[-30.0, 30.0, 5.0, -40.0, ground_s]])
	for mover: Vector2 in MOVERS:
		_caster(viewport, Vector3(mover.y, 0.0, -mover.x), mode)
	_sun(viewport)
	return scene


func _feet_of(i: int) -> Vector3:
	return Vector3(MOVERS[i].y, 0.0, -MOVERS[i].x)


func _write_skirts(on: bool, centre: float = SKIRT_CENTRE, along: float = SKIRT_ALONG, across: float = SKIRT_ACROSS) -> void:
	var skirts: Array[FeetSkirt] = []
	if on:
		for i: int in MOVERS.size():
			skirts.append(_skirt(_feet_of(i), centre, along, across))
	_write([], skirts)


# The shadow's far end on the ground at mover i's distance: its profile along x in green, light by light.
# Returns the 10 to 90 percent width (cm), whether it is one monotonic ramp, and the darkest point.
func _profile(image: Image, camera: Camera3D, i: int) -> Dictionary:
	var tip: float = MOVERS[i].y + FIGURE.x * 0.5 + FIGURE.y
	var xs: PackedFloat64Array = PackedFloat64Array()
	var lights: PackedFloat64Array = PackedFloat64Array()
	var x: float = tip - 0.8
	while x <= tip + 1.0:
		xs.append(x)
		lights.append(_sample(image, camera.unproject_position(Vector3(x, 0.0, -MOVERS[i].x))).g)
		x += 0.005
	var open: float = lights[lights.size() - 1]
	var inside: float = lights[0]
	var span: float = maxf(open - inside, 0.00001)
	var cross: Array[float] = [0.0, 0.0]
	var levels: Array[float] = [0.1, 0.9]
	for k: int in 2:
		cross[k] = xs[0]
		for j: int in range(1, xs.size()):
			var level: float = inside + span * levels[k]
			if lights[j - 1] < level and lights[j] >= level:
				cross[k] = lerpf(xs[j - 1], xs[j], (level - lights[j - 1]) / (lights[j] - lights[j - 1]))
				break
	var worst_dip: float = 0.0
	for j: int in range(1, lights.size()):
		worst_dip = maxf(worst_dip, lights[j - 1] - lights[j])
	return {"width_cm": (cross[1] - cross[0]) * 100.0, "dip": worst_dip, "inside": _to_light(inside) / _to_light(open), "open": open}


func _edges(skirt: bool, centre: float = SKIRT_CENTRE, along: float = SKIRT_ALONG, across: float = SKIRT_ACROSS) -> Array[Dictionary]:
	var scene: Dictionary = _side_scene("cast")
	_write_skirts(skirt, centre, along, across)
	var image: Image = await _grab(scene["viewport"])
	var found: Array[Dictionary] = []
	for i: int in MOVERS.size():
		found.append(_profile(image, scene["camera"], i))
	(scene["viewport"] as SubViewport).free()
	return found


func _sweep() -> void:
	var plain: Array[Dictionary] = await _edges(false)
	print("PICTURE sweep: look C alone %.1f cm at 5 m, %.1f cm at 15 m" % [plain[0]["width_cm"], plain[1]["width_cm"]])
	for centre: float in [1.4]:
		for along: float in [0.93, 0.96, 0.99, 1.02]:
			for across: float in [0.45]:
				var e: Array[Dictionary] = await _edges(true, centre, along, across)
				print("PICTURE sweep: centre %.1f along %.1f across %.2f: %.1f cm at 5 m, %.1f cm at 15 m, dip %.4f" % [centre, along, across, e[0]["width_cm"], e[1]["width_cm"], e[0]["dip"]])


func _check_skirt() -> void:
	var scene: Dictionary = _side_scene("cast")
	var camera: Camera3D = scene["camera"]
	_write_skirts(false)
	var plain: Image = await _grab(scene["viewport"])
	_write_skirts(true)
	var skirted: Image = await _grab(scene["viewport"])
	_kept["side_plain"] = plain
	_kept["side_skirted"] = skirted
	if not _compat:
		_expect(not PictureMeasure.is_blank(skirted), "the skirt view drew blank")
		return
	var edge_plain: Array[Dictionary] = []
	var edge_skirt: Array[Dictionary] = []
	for i: int in MOVERS.size():
		edge_plain.append(_profile(plain, camera, i))
		edge_skirt.append(_profile(skirted, camera, i))
		print("PICTURE info: %.0f m side-on: look C alone %.1f cm, with the skirt %.1f cm (dip %.4f), darkest %.3f against %.3f" % [
				MOVERS[i].x, edge_plain[i]["width_cm"], edge_skirt[i]["width_cm"], edge_skirt[i]["dip"], edge_skirt[i]["inside"], edge_plain[i]["inside"]])
		_expect(edge_plain[i]["width_cm"] < LOOK_C_MAX_CM, "%.0f m: without a skirt the edge is %.1f cm, wanted look C's alone (under %.0f)" % [MOVERS[i].x, edge_plain[i]["width_cm"], LOOK_C_MAX_CM])
		_expect(edge_skirt[i]["width_cm"] >= EDGE_MIN_CM and edge_skirt[i]["width_cm"] <= EDGE_MAX_CM, "%.0f m: look C plus the skirt measures %.1f cm, wanted %.0f to %.0f" % [MOVERS[i].x, edge_skirt[i]["width_cm"], EDGE_MIN_CM, EDGE_MAX_CM])
		_expect(edge_skirt[i]["width_cm"] > edge_plain[i]["width_cm"] + 1.0, "%.0f m: the skirt did not widen the edge (%.1f against %.1f cm)" % [MOVERS[i].x, edge_skirt[i]["width_cm"], edge_plain[i]["width_cm"]])
		_expect(edge_skirt[i]["dip"] <= 0.012, "%.0f m: the edge is not one ramp (a rise and fall of %.4f in green)" % [MOVERS[i].x, edge_skirt[i]["dip"]])
		_expect(absf(edge_skirt[i]["inside"] - edge_plain[i]["inside"]) <= 0.02, "%.0f m: the darkest point moved from %.3f to %.3f" % [MOVERS[i].x, edge_plain[i]["inside"], edge_skirt[i]["inside"]])
	# The darkened area (below 0.9 of the open ground's light) round the near figure is wider with the skirt.
	var open: float = _to_light((edge_plain[0]["open"] as float))
	var area_plain: int = _area_below(plain, 0.9 * open, Rect2i(0, 300, 480, 160))
	var area_skirt: int = _area_below(skirted, 0.9 * open, Rect2i(0, 300, 480, 160))
	print("PICTURE info: darkened pixels round the near figure: %d without the skirt, %d with" % [area_plain, area_skirt])
	_expect(area_skirt > area_plain, "the darkened area is not wider with the skirt (%d against %d pixels)" % [area_skirt, area_plain])


func _area_below(image: Image, level_light: float, rect: Rect2i) -> int:
	var count: int = 0
	for y: int in range(rect.position.y, rect.end.y):
		for x: int in range(rect.position.x, rect.end.x):
			if _to_light(image.get_pixel(x, y).g) < level_light:
				count += 1
	return count


# --- Check 7: both switches off ---------------------------------------------------------------

# A two-part ground (shade on the left, sun on the right), a figure in each, torch and sun.
func _mixed_scene() -> Dictionary:
	var scene: Dictionary = _scene(Vector2i(480, 270), 60.0, EYE, Vector3(0.0, 0.0, -6.0))
	var viewport: SubViewport = scene["viewport"]
	_ground(viewport, [[-30.0, 0.0, 5.0, -40.0, 0.0], [0.0, 30.0, 5.0, -40.0, 1.0]])
	_caster(viewport, Vector3(-2.0, 0.0, -5.0), "cast")
	_caster(viewport, Vector3(1.5, 0.0, -5.0), "cast")
	_sun(viewport)
	_torch(viewport, Vector3(-2.0, 1.0, -4.0))
	return scene


func _mixed_feet() -> Array:
	var patches: Array[FeetPatch] = [_patch(Vector3(-2.0, 0.0, -5.0)), _patch(Vector3(1.5, 0.0, -5.0))]
	var skirts: Array[FeetSkirt] = [_skirt(Vector3(-2.0, 0.0, -5.0)), _skirt(Vector3(1.5, 0.0, -5.0))]
	return [patches, skirts]


func _check_switches_off() -> void:
	var feet: Array = _mixed_feet()
	# The include's own switches: figures written, patch_on and skirt_on 0 through the globals.
	var scene: Dictionary = _mixed_scene()
	_clear()
	var none: Image = await _grab(scene["viewport"])
	_write(feet[0], feet[1])
	var on: Image = await _grab(scene["viewport"])
	RenderingServer.global_shader_parameter_set("patch_on", 0.0)
	RenderingServer.global_shader_parameter_set("skirt_on", 0.0)
	var off: Image = await _grab(scene["viewport"])
	RenderingServer.global_shader_parameter_set("patch_on", 1.0)
	RenderingServer.global_shader_parameter_set("skirt_on", 1.0)
	_kept["mixed_none"] = none
	_kept["mixed_on"] = on
	var worst_on: int = _changed(none, on)
	var worst_off: int = _changed(none, off)
	print("PICTURE info: figures listed, switches on: up to %d in 255 from the no-figure picture; patch_on and skirt_on 0: up to %d" % [worst_on, worst_off])
	if _compat:
		_expect(worst_on >= 30, "with both on the picture differs by only %d in 255: the check measures nothing" % worst_on)
		_expect(worst_off == 0, "patch_on and skirt_on 0 still change the picture by up to %d in 255" % worst_off)
	# The knobs: shade_patch and shadow_skirt false, so MoverFeet writes nothing and mover_count is 0.
	await _restart({"shade_patch": false, "shadow_skirt": false})
	var knob_scene: Dictionary = _mixed_scene()
	feet = _mixed_feet()
	_write(feet[0], feet[1])
	var knobs_off: Image = await _grab(knob_scene["viewport"])
	var worst_knobs: int = _changed(none, knobs_off)
	print("PICTURE info: shade_patch and shadow_skirt false in the knobs: up to %d in 255 from the no-figure picture" % worst_knobs)
	if _compat:
		_expect(worst_knobs == 0, "both knobs off still change the picture by up to %d in 255" % worst_knobs)
	else:
		_expect(not PictureMeasure.is_blank(knobs_off), "the both-off view drew blank")
	_kept["mixed_knobs_off"] = knobs_off


# --- Stills -------------------------------------------------------------------------------------

func _save(image: Image, name: String, scale: int) -> void:
	var out_dir: String = ProjectSettings.globalize_path(OUT_DIR)
	DirAccess.make_dir_recursive_absolute(out_dir)
	var copy: Image = image.duplicate()
	copy.resize(copy.get_width() * scale, copy.get_height() * scale, Image.INTERPOLATE_NEAREST)
	copy.save_png(out_dir.path_join(name + ".png"))


func _make_stills() -> void:
	await _restart({})
	var party_eye: Vector3 = Vector3(0.0, 1.5, 3.0)
	var notes: String = ""
	# 1. A figure in shade, the party's view, with and without the patch.
	var shade: Dictionary = _scene(Vector2i(480, 270), 60.0, party_eye, Vector3(0.0, 0.6, -3.0))
	_ground(shade["viewport"], [[-30.0, 30.0, 5.0, -40.0, 0.0]])
	_caster(shade["viewport"], Vector3(0.0, 0.0, -3.0), "figure")
	_sun(shade["viewport"])
	_write([_patch(Vector3(0.0, 0.0, -3.0))], [])
	var a: Image = await _grab(shade["viewport"])
	_clear()
	var b: Image = await _grab(shade["viewport"])
	_save(a, "patch_in_shade", 2)
	_save(b, "shade_no_patch", 2)
	# 2. The same figure in shade under the party's torch (at the eye, a little to the left), the patch
	# centred at the feet and not leaning away from the torch.
	_torch(shade["viewport"], Vector3(-0.8, 1.4, 2.5), 0.9)
	_write([_patch(Vector3(0.0, 0.0, -3.0))], [])
	var c: Image = await _grab(shade["viewport"])
	_clear()
	var d: Image = await _grab(shade["viewport"])
	_save(c, "patch_in_shade_under_torch", 2)
	_save(d, "shade_under_torch_no_patch", 2)
	# 3. Side-on in sun at 5 m and 15 m: a figure (skirt) beside a plain thing (none), with and without
	# the skirt; the figure at 5 m left of the plain thing's slot.
	for pair: Array in [[5.0, "5m"], [15.0, "15m"]]:
		var dist: float = pair[0]
		var side: Dictionary = _scene(Vector2i(480, 270), 40.0, Vector3(0.0, 1.6, 0.0), Vector3(1.0, 0.7, -dist))
		_ground(side["viewport"], [[-30.0, 30.0, 5.0, -40.0, 1.0]])
		_caster(side["viewport"], Vector3(-1.0, 0.0, -dist), "figure")
		_caster(side["viewport"], Vector3(2.0, 0.0, -dist), "plain")
		_sun(side["viewport"])
		var creature: Array[FeetSkirt] = [_skirt(Vector3(-1.0, 0.0, -dist))]
		_write([], creature)
		_save(await _grab(side["viewport"]), "skirt_in_sun_%s" % pair[1], 2)
		_clear()
		_save(await _grab(side["viewport"]), "no_skirt_in_sun_%s" % pair[1], 2)
		(side["viewport"] as SubViewport).free()
	# 4. Sun behind the figures: the light travels along +z, toward the party, so the shadows fall toward
	# the eye. At 35 degrees down a 1.8 m figure's shadow is about 2.6 m long, so the skirt's centre and
	# half along are the side-on stand-ins scaled by 1 / tan(35) against 1 / tan(45), along +z.
	var behind: Dictionary = _scene(Vector2i(480, 270), 40.0, Vector3(0.0, 1.6, 0.0), Vector3(0.0, 0.7, -6.0))
	_ground(behind["viewport"], [[-30.0, 30.0, 5.0, -40.0, 1.0]])
	_caster(behind["viewport"], Vector3(-1.0, 0.0, -6.0), "figure")
	_caster(behind["viewport"], Vector3(1.5, 0.0, -6.0), "plain")
	_sun(behind["viewport"], -90.0, -35.0)
	var stretch: float = 1.0 / tan(deg_to_rad(35.0))
	var behind_skirt: FeetSkirt = _skirt(Vector3(-1.0, 0.0, -6.0), SKIRT_CENTRE * stretch, SKIRT_ALONG * stretch,
			SKIRT_ACROSS, Vector2(0.0, 1.0))
	var skirt_list: Array[FeetSkirt] = [behind_skirt]
	_write([], skirt_list)
	_save(await _grab(behind["viewport"]), "skirt_sun_behind", 2)
	# 5. Both off: the mixed scene with figures listed and the switches off in the include.
	var mixed: Dictionary = _mixed_scene()
	var feet: Array = _mixed_feet()
	_write(feet[0], feet[1])
	_save(await _grab(mixed["viewport"]), "figures_listed_switches_on", 2)
	RenderingServer.global_shader_parameter_set("patch_on", 0.0)
	RenderingServer.global_shader_parameter_set("skirt_on", 0.0)
	_save(await _grab(mixed["viewport"]), "both_off", 2)
	RenderingServer.global_shader_parameter_set("patch_on", 1.0)
	RenderingServer.global_shader_parameter_set("skirt_on", 1.0)
	# 6. The hand-over: a figure walking from sun into shade across an s ramp (24 strips, 0.25 m each).
	var ramp: Dictionary = _scene(Vector2i(480, 270), 45.0, Vector3(0.0, 2.2, 4.0), Vector3(0.0, 0.5, -3.0))
	var strips: Array = []
	for k: int in 24:
		strips.append([-3.0 + 0.25 * k, -2.75 + 0.25 * k, 5.0, -10.0, 1.0 - float(k) / 23.0])
	_ground(ramp["viewport"], strips)
	var ramp_patches: Array[FeetPatch] = []
	var ramp_skirts: Array[FeetSkirt] = []
	for x: float in [-2.2, -0.9, 0.5, 1.9]:
		_caster(ramp["viewport"], Vector3(x, 0.0, -3.0), "figure")
		ramp_patches.append(_patch(Vector3(x, 0.0, -3.0)))
		ramp_skirts.append(_skirt(Vector3(x, 0.0, -3.0), 0.9, 1.0, 0.4))
	_sun(ramp["viewport"], 0.0, -50.0)
	_write(ramp_patches, ramp_skirts)
	_save(await _grab(ramp["viewport"]), "handover_ramp_sun_to_shade", 2)
	# The side-on edge crops at both distances, with the measured widths.
	var edge_scene: Dictionary = _side_scene("figure")
	_write_skirts(true)
	var edge_image: Image = await _grab(edge_scene["viewport"])
	var camera: Camera3D = edge_scene["camera"]
	var crops: Array[Rect2i] = []
	for i: int in MOVERS.size():
		var tip: Vector2 = camera.unproject_position(Vector3(MOVERS[i].y + 1.5, 0.0, -MOVERS[i].x))
		crops.append(Rect2i(clampi(int(tip.x) - 120, 0, 840), clampi(int(tip.y) - 40, 0, 460), 120, 80))
		_save(edge_image.get_region(crops[i]), "combined_edge_%dm" % int(MOVERS[i].x), 6)
	var measured: Array[Dictionary] = []
	for i: int in MOVERS.size():
		measured.append(_profile(edge_image, camera, i))
	# The same crops with the skirt off, so the widening can be compared by eye.
	_write_skirts(false)
	var no_skirt_image: Image = await _grab(edge_scene["viewport"])
	for i: int in MOVERS.size():
		_save(no_skirt_image.get_region(crops[i]), "combined_edge_%dm_no_skirt" % int(MOVERS[i].x), 6)
	var plain_scene: Dictionary = _side_scene("cast")
	_write_skirts(false)
	var plain_image: Image = await _grab(plain_scene["viewport"])
	notes = "Measured side-on (sun 45 degrees down, travelling across the view), 10 to 90 percent of the shadow's far end: look C alone %.1f cm at 5 m and %.1f cm at 15 m; look C plus the skirt %.1f cm and %.1f cm.\n" % [
			_profile(plain_image, plain_scene["camera"], 0)["width_cm"], _profile(plain_image, plain_scene["camera"], 1)["width_cm"], measured[0]["width_cm"], measured[1]["width_cm"]]
	var stamp: String = "Story 018 stills. Godot %s, %s, adapter %s, written %s.\nEvery view is drawn by the renderer on the named background %s; figure-sized casters (1.8 m, unshaded grey-green so the dark side takes no black) and a plain lift-sized box (no skirt). Enlarged with nearest filtering.\n%s" % [
			Engine.get_version_info()["string"], RenderingServer.get_current_rendering_method(), RenderingServer.get_video_adapter_name(), Time.get_datetime_string_from_system(), BACKGROUND_NAME, notes]
	var file: FileAccess = FileAccess.open(ProjectSettings.globalize_path(OUT_DIR).path_join("stamp.txt"), FileAccess.WRITE)
	file.store_string(stamp + _stills_list())
	file.close()


func _stills_list() -> String:
	return "patch_in_shade / shade_no_patch: a figure in shade (s 0) from the party's view, with and without the patch.\npatch_in_shade_under_torch / shade_under_torch_no_patch: the same under the party's torch (to the left of the eye); the patch stays centred at the feet.\nskirt_in_sun_5m / 15m and no_skirt_in_sun_*: a figure (skirt) left of a plain box (none), side-on, the skirt on and off.\nskirt_sun_behind: the sun behind the figures, its light travelling toward the party so the shadows fall toward the eye; the skirt's centre and axis lie along that line.\nfigures_listed_switches_on / both_off: two figures listed, the switches on, then patch_on and skirt_on 0 in the include (both-off matches the no-figure picture to 0 in 255, measured).\nhandover_ramp_sun_to_shade: four figures across an s ramp from sun (left) to shade (right).\ncombined_edge_5m / 15m: crops of the shadow's far end, look C plus skirt, enlarged 6 times; combined_edge_5m_no_skirt / 15m_no_skirt: the same crops, look C alone.\n"
