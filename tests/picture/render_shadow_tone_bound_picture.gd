## Period rendering story 019's picture test (ADR-0002 Validation 25, Decision 7 "Never darker than the
## shadow tone"): a mover, its skirt and its patch together never take a ground point below
## `shadow_keep` of each light's own pass, and two broken copies of the include fail the same check.
## Rendered with the production include (through `spatial_env_baked.gdshader`) under Compatibility, a
## stand-in figure (an unseen 1.8 m caster) with its skirt at strength 0.7 and its patch at 1.0, h 0,
## no ambient light and no emission. Frames: A without the figure, B with it; under the torch also S
## (torch hidden, no figure) and T (torch hidden, figure). Every pixel of the view is ground.
## Run: `bash tests/picture/run_picture.sh render_shadow_tone_bound`. Retained stills and the run's
## figures go to `production/qa/evidence/period-rendering-story-019-shadow-tone-bound/` only with
## `-- --stills` given to the suite itself (run godot directly; the runner passes its trailing
## arguments to the engine).
## Checks (all under Compatibility; under Mobile or Forward+ only that the views draw):
##  1. The sun alone at s 1, 0.5 and 0: every ground pixel of B is at least
##     `to_display(shadow_keep x to_light(A))` within 1 in 255, per channel.
##  2. The torch at s 0: the sun's pass T at least `to_display(shadow_keep x to_light(S))`; the torch's
##     pass B - T at least `to_display(shadow_keep x to_light(A - S))`; within 2 in 255. A pixel with a
##     channel of A at 255 is reported, not judged. The whole-pixel shortfall, B against
##     `to_display(shadow_keep x to_light(A))`, is printed and is no more than Decision 7's worked
##     figure for the run's `shadow_keep` plus 1, per channel.
##  3. The art-director's spot (story 017 evidence): the torch, a mover's shadow and its patch on one
##     spot (s 0.5 under the torch, under the body): both pass lines hold, and that point and the
##     darkest of the view stay above 0.03.
##  4. Fixture (1), `v_patch` without its `(1 - s)`: fails the sun line at s 1 and at s 0.5. Fixture (2),
##     the patch applied twice in the dynamic light's call: fails the torch's pass. Each names the
##     frame and the worst pixel. Each fixture is the production include line for line but for its
##     PLANTED lines (checked first, so a stale copy cannot pass for a fault).
##  6. The corner's own keep (place pipeline story 079; ADR-0001 Decision 6 as revised 2026-12-14): on
##     ground whose corners carry `sun_keep` in `CUSTOM1`, one frame lighter than `shadow_keep`
##     (`LIGHTER_KEEP`) and one darker (`DARKER_KEEP`), each at s 1 and s 0.5, every pixel of B is at
##     least `to_display(k x to_light(A))` within 1 in 255, k the corner's keep at s 1 and the smaller
##     of it and `shadow_keep` at s 0.5; at s 1 B comes within 3 of the line (the full shadow takes the
##     corner's keep). Fixture (3), the cut taking `shadow_keep` in place of the corner's keep, fails
##     the line at s 1 on the lighter frame, naming the frame and the worst pixel. Checks 1 to 5 draw
##     meshes with no `CUSTOM1`, which read 0, so their keep is `shadow_keep` as before.
##  5. The dark bake (lead carry-over from stories 015 and 017): on a dark bake in a hazed room, the
##     patch at full takes what the sun's split worked with `to_light()` says, and the darkening is told
##     apart from the split worked with `engine_light()`.
extends SceneTree

const BakedMesh = preload("res://tests/fixtures/render/baked_mesh.gd")
const OUT_DIR: String = "res://production/qa/evidence/period-rendering-story-019-shadow-tone-bound/"
const BAKED: String = "res://src/render/shaders/spatial_env_baked.gdshader"
const PRODUCTION_INCLUDE: String = "res://src/render/shaders/env_ground_light.gdshaderinc"
const FIXTURE_NO_ONE_MINUS_S: String = "res://tests/fixtures/render/env_ground_light_patch_without_one_minus_s.gdshaderinc"
const FIXTURE_PATCH_TWICE: String = "res://tests/fixtures/render/env_ground_light_patch_twice.gdshaderinc"
const FIXTURE_PLACE_KEEP: String = "res://tests/fixtures/render/env_ground_light_cut_takes_place_keep.gdshaderinc"
## Check 6 (story 079): the two corner keeps, one lighter and one darker than `SHADOW_KEEP`, each
## carried as the bake packs it, and the shares of sun they are drawn at.
const LIGHTER_KEEP: Vector3 = Vector3(0.45, 0.47, 0.50)
const DARKER_KEEP: Vector3 = Vector3(0.20, 0.21, 0.24)
const KEEP_SHARES: Array[float] = [1.0, 0.5]
const BACKGROUND_NAME: String = "near black (0.04, 0.05, 0.05)"
const BACKGROUND: Color = Color(0.04, 0.05, 0.05)
## The run's shadow tone (ADR-0002 Validation 25; the Spring wood stand-in of stories 015 to 018).
const SHADOW_KEEP: Vector3 = Vector3(0.30, 0.32, 0.36)
## The sun-alone runs, and the torch's (Validation 25) and the art-director's spot (story 017 evidence).
const SUN_SHARES: Array[float] = [1.0, 0.5, 0.0]
const TORCH_SHARE: float = 0.0
const SPOT_SHARE: float = 0.5
## Validation 25's tolerances, in 8-bit steps: one frame pair with the sun alone; four frames each
## rounded under the torch; the whole pixel's slack over Decision 7's worked figure.
const SUN_TOLERANCE: float = 1.0
const PASS_TOLERANCE: float = 2.0
const SHORTFALL_SLACK: float = 1.0
## Art-director note 1 (story 014): Compatibility crushes display values under about this to black.
const CRUSH: float = 0.03
## The stand-in figure: 0.5 by 1.8 by 0.4 m, patch half size 0.55 m at strength 1.0, the skirt of
## story 018 at strength 0.7 (ADR-0014's per-kind figures are Blocked).
const FIGURE: Vector3 = Vector3(0.5, 1.8, 0.4)
const PATCH_HALF: float = 0.55
const PATCH_STRENGTH: float = 1.0
const SKIRT_STRENGTH: float = 0.7
const SKIRT_CENTRE: float = 1.4
const SKIRT_ALONG: float = 0.98
const SKIRT_ACROSS: float = 0.45
## The ground: texture value and bake (0.5 is none) with the sun alone, and under the torch (a darker
## baked shade, so the two passes stay under 255). The torch: 1 m over the feet, warm, no shadow.
const SUN_GROUND: Vector2 = Vector2(0.8, 0.5)
const TORCH_GROUND: Vector2 = Vector2(0.6, 0.25)
const TORCH_AT: Vector3 = Vector3(0.0, 1.0, 0.0)
## The art-director's spot: under the figure's body, in its sun shadow and at the patch's fullest.
const SPOT: Vector3 = Vector3(0.1, 0.0, 0.0)
const TORCH_COLOUR: Color = Color(1.0, 0.86, 0.68)
const TORCH_ENERGY: float = 0.6
const TORCH_RANGE: float = 10.0
## The party's torch in the spot still: dimmer, and over the shadow's side, so its pool lies on the spot
## and does not wash the view out.
const SPOT_TORCH_ENERGY: float = 0.3
const SPOT_TORCH_FROM_FEET: Vector3 = Vector3(0.9, 1.2, 1.0)
## The top-down view: 10 m over the feet, wide enough for the shadow (to +x) and the skirt.
const VIEW_SIZE: Vector2i = Vector2i(256, 256)
const VIEW_HEIGHT: float = 10.0
const VIEW_FOV: float = 30.0
const GROUND_HALF: float = 6.0
const SETTLE_FRAMES: int = 4
## A check that measures something: the figure darkens B by at least this much somewhere, and the
## closest approach to the line is within this of it where the bound is tight (s 0 and s 1).
const DARKENS_AT_LEAST: int = 30
const TIGHT_WITHIN: float = 3.0
## A torch pass worth judging: it adds at least this much under the feet.
const TORCH_ADDS_AT_LEAST: int = 60
## At most this share of the view may be clipped, or the torch line judges too little.
const CLIPPED_SHARE_MAX: float = 0.01
## The dark bake (check 5): a hazed covered room, the bake ramping from dark to darker shade along the
## view, the patch at full over all of it. `DARK_KEEP` is the darkest place tone the record measured
## (ADR-0002 Decision 7, 0.12 green), so the split's share shows most.
const DARK_TEX: float = 0.8
const DARK_BAKE_STEPS: Vector2i = Vector2i(9, 30)
const DARK_HAZE_RGB: Vector3 = Vector3(0.30, 0.30, 0.32)
const DARK_KEEP: Vector3 = Vector3(0.12, 0.12, 0.12)
const DARK_HAZE_REACH: float = 50.0
const DARK_HAZE_CURVE: float = 1.0
const DARK_HAZE_MOST: float = 0.93
const DARK_VIEW_HEIGHT: float = 6.0
const DARK_VIEW_FOV: float = 40.0
const DARK_PATCH_HALF: float = 12.0
## The mean darkening must sit within this of the `to_light()` figure, and the two figures must stand
## at least this far apart, in 8-bit steps, or the check cannot tell them apart.
const DARK_RESIDUAL_MAX: float = 0.3
const DARK_SEPARATION_MIN: float = 0.5
## The renderer's own cubic (ADR-0002 Decision 2), for the `engine_light()` figure.
const CUBIC: Vector3 = Vector3(0.305306011, 0.682171111, 0.012522878)
## The art bible's Lichen grey and the Spring wood's tone in the table (not ruled), for the still.
const LICHEN_GREY: Color = Color("#98A088")
const SPRING_TONE: Color = Color("#486058")

var _failures: Array[String] = []
var _checks: int = 0
var _compat: bool = true
var _stills: bool = false
var _rig: RenderRig = null
var _bridge: RenderBridge = null
## Frames and figures kept for the stills, by name.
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
	_start()
	await _check_production()
	await _check_corner_keeps()
	await _check_fixtures()
	await _check_dark_bake()
	if _stills:
		await _make_stills()
	_stop()
	if _failures.is_empty():
		print("PICTURE PASS render_shadow_tone_bound: %d checks, renderer %s" % [_checks, RenderingServer.get_current_rendering_method()])
		quit(0)
	else:
		print("PICTURE FAIL render_shadow_tone_bound: %d of %d checks failed" % [_failures.size(), _checks])
		quit(1)


# --- Rig ----------------------------------------------------------------------------------------

func _start() -> void:
	_rig = RenderRig.new({"shadow_look": "c"}, null)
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


# The grounded shader with `include_path` in place of the production include: the production shader
# itself for the production include, else a copy of its code built here (never a switch in the include).
func _shader_with(include_path: String) -> Shader:
	var production: Shader = load(BAKED) as Shader
	if include_path == PRODUCTION_INCLUDE:
		return production
	var code: String = production.code
	_expect(code.contains(PRODUCTION_INCLUDE), "spatial_env_baked.gdshader no longer names %s: the fixtures cannot stand in" % PRODUCTION_INCLUDE)
	var shader: Shader = Shader.new()
	shader.code = code.replace(PRODUCTION_INCLUDE, include_path)
	return shader


# --- Scenes -------------------------------------------------------------------------------------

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


func _flat_texture(value: Color) -> ImageTexture:
	var image: Image = Image.create(4, 4, false, Image.FORMAT_RGBA8)
	image.fill(value)
	return ImageTexture.create_from_image(image)


func _add_ground(viewport: SubViewport, shader: Shader, array_mesh: ArrayMesh, tex: Color) -> void:
	var body: MeshInstance3D = MeshInstance3D.new()
	body.mesh = array_mesh
	var material: ShaderMaterial = ShaderMaterial.new()
	material.shader = shader
	material.set_shader_parameter("albedo_tex", _flat_texture(tex))
	body.material_override = material
	body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	viewport.add_child(body)


# The sun, 45 degrees down, travelling along +x, handed to the bridge so look C applies.
func _sun(viewport: SubViewport, pitch: float = -45.0) -> void:
	var sun: DirectionalLight3D = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(pitch, -90.0, 0.0)
	viewport.add_child(sun)
	_bridge.hand_sun(sun)
	_bridge.present(ClockView.new())


func _torch(viewport: SubViewport, at: Vector3, energy: float = TORCH_ENERGY) -> Light3D:
	var light: OmniLight3D = OmniLight3D.new()
	light.position = at
	light.light_color = TORCH_COLOUR
	light.light_energy = energy
	light.omni_range = TORCH_RANGE
	light.omni_attenuation = 1.0
	light.shadow_enabled = false
	viewport.add_child(light)
	return light


# The stand-in figure at `feet`: unseen, casting only ("cast"), or seen in a flat grey-green whose dark
# side is never black ("figure", for the stills).
func _caster(viewport: SubViewport, feet: Vector3, seen: bool) -> Node3D:
	var body: MeshInstance3D = MeshInstance3D.new()
	var box: BoxMesh = BoxMesh.new()
	box.size = FIGURE
	body.mesh = box
	body.position = feet + Vector3(0.0, FIGURE.y * 0.5, 0.0)
	if seen:
		var material: StandardMaterial3D = StandardMaterial3D.new()
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		material.albedo_color = Color(0.42, 0.48, 0.40)
		body.material_override = material
	else:
		body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	viewport.add_child(body)
	return body


func _grab(viewport: SubViewport) -> Image:
	for _i: int in SETTLE_FRAMES:
		await process_frame
	await RenderingServer.frame_post_draw
	var image: Image = viewport.get_texture().get_image()
	image.convert(Image.FORMAT_RGBA8)
	return image


func _patch(feet: Vector3, half: float = PATCH_HALF) -> FeetPatch:
	var patch: FeetPatch = FeetPatch.new()
	patch.centre = feet
	patch.facing = Vector2(0.0, -1.0)
	patch.half_along = half
	patch.half_across = half
	patch.strength = PATCH_STRENGTH
	return patch


func _skirt(feet: Vector3) -> FeetSkirt:
	var skirt: FeetSkirt = FeetSkirt.new()
	skirt.centre = feet + Vector3(SKIRT_CENTRE, 0.0, 0.0)
	skirt.axis = Vector2(1.0, 0.0)
	skirt.half_along = SKIRT_ALONG
	skirt.half_across = SKIRT_ACROSS
	skirt.strength = SKIRT_STRENGTH
	return skirt


# The figure listed (its patch and skirt written through MoverFeet) or not.
func _list_figure(on: bool, feet: Vector3 = Vector3.ZERO) -> void:
	var patches: Array[FeetPatch] = []
	var skirts: Array[FeetSkirt] = []
	if on:
		patches.append(_patch(feet))
		skirts.append(_skirt(feet))
	_bridge.mover_feet().write(patches, skirts)


# --- The bound's frames ---------------------------------------------------------------------------

# The top-down view of ground at baked share of sun `s`, the unseen figure at the origin, the sun, and
# the torch when `torch`. Returns the frames A and B, and S and T under the torch.
# `keep` (not zero): every corner carries it as its sun_keep in CUSTOM1 (check 6); frames["keep"] is the
# keep as the shader unpacks it.
func _frames(shader: Shader, s: float, torch: bool, keep: Vector3 = Vector3.ZERO) -> Dictionary:
	var scene: Dictionary = _scene(VIEW_SIZE, VIEW_FOV, Vector3(0.0, VIEW_HEIGHT, 0.0), Vector3.ZERO, Vector3.FORWARD)
	var viewport: SubViewport = scene["viewport"]
	var ground: Vector2 = TORCH_GROUND if torch else SUN_GROUND
	var mesh: BakedMesh = BakedMesh.new()
	mesh.floor_quad(-GROUND_HALF, GROUND_HALF, GROUND_HALF, -GROUND_HALF, ground.y, s, Vector3.ZERO)
	var carried: Vector3 = mesh.carry_keep(keep) if keep != Vector3.ZERO else SHADOW_KEEP
	_add_ground(viewport, shader, mesh.build(), Color(ground.x, ground.x, ground.x))
	var figure: Node3D = _caster(viewport, Vector3.ZERO, false)
	_sun(viewport)
	var light: Light3D = _torch(viewport, TORCH_AT) if torch else null
	var camera: Camera3D = scene["camera"]
	var frames: Dictionary = {}
	var order: Array = [["A", false, true], ["B", true, true]]
	if torch:
		order.append_array([["S", false, false], ["T", true, false]])
	for step: Array in order:
		figure.visible = step[1]
		_list_figure(step[1])
		if light != null:
			light.visible = step[2]
		frames[step[0]] = await _grab(viewport)
	_list_figure(false)
	# The pixel 0.15 m before the feet, where the patch is at its fullest and the torch's pool bright
	# (worked out once the view has been drawn, so the camera is in the tree).
	frames["feet"] = Vector2i(camera.unproject_position(Vector3(0.0, 0.0, -0.15)))
	frames["spot"] = Vector2i(camera.unproject_position(SPOT))
	frames["keep"] = carried
	viewport.free()
	return frames


# One line of the check, as a sentence: the frame, the worst pixel and what was judged.
func _describe(label: String, found: Dictionary, tolerance: float) -> String:
	var channel: String = ["red", "green", "blue"][int(found["worst_channel"])]
	var at: Vector2i = found["worst_at"]
	var short: float = found["worst"]
	var verdict: String = "short by %.1f in 255, over the %.1f allowed" % [short, tolerance] if short > tolerance else (
			"short by %.1f, within %.1f" % [short, tolerance] if short > 0.0 else "%.1f above it" % -short)
	return "%s: worst pixel (%d, %d) %s, drawn %d against the line %.1f: %s; %d pixels judged, %d clipped (reported, not judged)" % [
			label, at.x, at.y, channel, found["worst_drawn"], found["worst_line"], verdict, found["judged"], found["clipped"]]


# Every line of Validation 25 for the shader `shader`: keyed by frame label, each keep_line's result.
func _bound_run(shader: Shader, with_spot: bool) -> Dictionary:
	var lines: Dictionary = {}
	for s: float in SUN_SHARES:
		var f: Dictionary = await _frames(shader, s, false)
		var label: String = "sun alone s %.2f, B against A" % s
		lines[label] = PictureMeasure.keep_line(f["B"], null, f["A"], null, SHADOW_KEEP, f["A"])
		lines[label]["darkened"] = int(PictureMeasure.compare(f["A"], f["B"])["worst_diff"])
		lines[label]["tolerance"] = SUN_TOLERANCE
		lines[label]["s"] = s
		_kept["sun_s%03d" % roundi(s * 100.0)] = f
	var shares: Array[float] = [TORCH_SHARE]
	if with_spot:
		shares.append(SPOT_SHARE)
	for s: float in shares:
		var f: Dictionary = await _frames(shader, s, true)
		var feet: Vector2i = f["feet"]
		var adds: int = (f["A"] as Image).get_pixelv(feet).r8 - (f["S"] as Image).get_pixelv(feet).r8
		var sun_pass: String = "torch s %.2f, the sun's pass T against S" % s
		var torch_pass: String = "torch s %.2f, the torch's pass B - T against A - S" % s
		var whole: String = "torch s %.2f, the whole pixel B against A" % s
		lines[sun_pass] = PictureMeasure.keep_line(f["T"], null, f["S"], null, SHADOW_KEEP, f["A"])
		lines[torch_pass] = PictureMeasure.keep_line(f["B"], f["T"], f["A"], f["S"], SHADOW_KEEP, f["A"])
		lines[whole] = PictureMeasure.keep_line(f["B"], null, f["A"], null, SHADOW_KEEP, f["A"])
		for label: String in [sun_pass, torch_pass, whole]:
			lines[label]["tolerance"] = PASS_TOLERANCE
			lines[label]["s"] = s
			lines[label]["torch_adds"] = adds
			lines[label]["darkest"] = _darkest(f["B"])
			lines[label]["spot"] = _darkest_channel((f["B"] as Image).get_pixelv(f["spot"]))
		lines[whole]["whole"] = true
		_kept["torch_s%03d" % roundi(s * 100.0)] = f
	return lines


# The darkest channel of one colour, 0 to 1.
func _darkest_channel(c: Color) -> float:
	return minf(c.r, minf(c.g, c.b))


# The darkest channel value of `image`, 0 to 1.
func _darkest(image: Image) -> float:
	var data: PackedByteArray = image.get_data()
	var low: int = 255
	for i: int in range(0, data.size(), 4):
		low = mini(low, mini(data[i], mini(data[i + 1], data[i + 2])))
	return float(low) / 255.0


# --- Checks 1 to 3: the production include ------------------------------------------------------

func _check_production() -> void:
	var lines: Dictionary = await _bound_run(_shader_with(PRODUCTION_INCLUDE), true)
	if not _compat:
		_expect(not PictureMeasure.is_blank(_kept["sun_s100"]["B"]), "the sun-alone view drew blank")
		return
	var worked: Vector3 = Vector3(PictureMeasure.pass_sum_shortfall(SHADOW_KEEP.x),
			PictureMeasure.pass_sum_shortfall(SHADOW_KEEP.y), PictureMeasure.pass_sum_shortfall(SHADOW_KEEP.z))
	_info("Decision 7's worked figure for shadow_keep %s: %.2f %.2f %.2f in 255 (the whole pixel may fall short by that plus %.0f)" % [
			SHADOW_KEEP, worked.x, worked.y, worked.z, SHORTFALL_SLACK])
	var view_pixels: int = VIEW_SIZE.x * VIEW_SIZE.y
	for label: String in lines:
		var found: Dictionary = lines[label]
		var tolerance: float = found["tolerance"]
		if found.has("whole"):
			tolerance = worked[int(found["worst_channel"])] + SHORTFALL_SLACK
		_info("production, " + _describe(label, found, tolerance))
		_expect(int(found["judged"]) > 0, "%s: no pixel judged" % label)
		_expect(float(found["clipped"]) <= CLIPPED_SHARE_MAX * view_pixels, "%s: %d pixels clipped, too many to judge the line" % [label, found["clipped"]])
		if found.has("whole"):
			var by: Vector3 = found["worst_by_channel"]
			_info("%s: the whole-pixel shortfall is %.2f %.2f %.2f in 255 (Decision 7's worked figure %.2f %.2f %.2f; the kit measured 6.21 at 0.30)" % [
					label, by.x, by.y, by.z, worked.x, worked.y, worked.z])
			for channel: int in 3:
				_expect(by[channel] <= worked[channel] + SHORTFALL_SLACK, "%s: channel %d falls short by %.2f, over Decision 7's worked figure %.2f plus %.0f: its explanation is wrong" % [
						label, channel, by[channel], worked[channel], SHORTFALL_SLACK])
			continue
		_expect(float(found["worst"]) <= tolerance, _describe(label, found, tolerance))
		if found.has("darkened"):
			_expect(int(found["darkened"]) >= DARKENS_AT_LEAST, "%s: the figure darkens B by only %d in 255: the check measures nothing" % [label, found["darkened"]])
			if float(found["s"]) == 0.0 or float(found["s"]) == 1.0:
				_expect(float(found["worst"]) >= -TIGHT_WITHIN, "%s: B never comes within %.0f of the line (closest %.1f above it): the full shadow or patch is missing" % [label, TIGHT_WITHIN, -float(found["worst"])])
		if found.has("torch_adds"):
			_expect(int(found["torch_adds"]) >= TORCH_ADDS_AT_LEAST, "%s: the torch adds only %d in 255 at the feet: its pass is not judged" % [label, found["torch_adds"]])
			if label.contains("torch's pass") and float(found["s"]) == TORCH_SHARE:
				_expect(float(found["worst"]) >= -TIGHT_WITHIN, "%s: the torch's pass never comes within %.0f of its line: the patch is not on the torch" % [label, TIGHT_WITHIN])
			if float(found["s"]) == SPOT_SHARE:
				_expect(float(found["spot"]) >= CRUSH, "%s: where the torch, the shadow and the patch meet B shows %.3f, under the crush %.2f" % [label, found["spot"], CRUSH])
				_expect(float(found["darkest"]) >= CRUSH, "%s: the darkest point of B is %.3f, under the crush %.2f" % [label, found["darkest"], CRUSH])
	var spot_line: Dictionary = lines["torch s %.2f, the whole pixel B against A" % SPOT_SHARE]
	_info("the art-director's spot (torch, shadow and patch at s %.2f, under the body): B shows %.3f in its darkest channel, the darkest point of the view %.3f (the crush is %.2f)" % [
			SPOT_SHARE, spot_line["spot"], spot_line["darkest"], CRUSH])


# --- Check 6: the corner's own keep (story 079) ---------------------------------------------------

# The sun-alone frames on ground carrying each corner keep, at each share of KEEP_SHARES: keyed by
# label, each keep_line's result against k (the carried keep at s 1, the smaller of it and
# SHADOW_KEEP per channel below).
func _keep_run(shader: Shader) -> Dictionary:
	var lines: Dictionary = {}
	for named: Array in [["lighter", LIGHTER_KEEP], ["darker", DARKER_KEEP]]:
		for s: float in KEEP_SHARES:
			var f: Dictionary = await _frames(shader, s, false, named[1])
			var carried: Vector3 = f["keep"]
			var k: Vector3 = carried if s == 1.0 else Vector3(minf(carried.x, SHADOW_KEEP.x),
					minf(carried.y, SHADOW_KEEP.y), minf(carried.z, SHADOW_KEEP.z))
			var label: String = "corner keep %s (%.3f, %.3f, %.3f) at s %.2f, B against A, k (%.3f, %.3f, %.3f)" % [
					named[0], carried.x, carried.y, carried.z, s, k.x, k.y, k.z]
			lines[label] = PictureMeasure.keep_line(f["B"], null, f["A"], null, k, f["A"])
			lines[label]["darkened"] = int(PictureMeasure.compare(f["A"], f["B"])["worst_diff"])
			lines[label]["s"] = s
			lines[label]["frame"] = named[0]
	return lines


func _check_corner_keeps() -> void:
	var lines: Dictionary = await _keep_run(_shader_with(PRODUCTION_INCLUDE))
	if not _compat:
		return
	var view_pixels: int = VIEW_SIZE.x * VIEW_SIZE.y
	for label: String in lines:
		var found: Dictionary = lines[label]
		_info("production, " + _describe(label, found, SUN_TOLERANCE))
		_expect(int(found["judged"]) > 0, "%s: no pixel judged" % label)
		_expect(float(found["clipped"]) <= CLIPPED_SHARE_MAX * view_pixels, "%s: %d pixels clipped, too many to judge the line" % [label, found["clipped"]])
		_expect(float(found["worst"]) <= SUN_TOLERANCE, _describe(label, found, SUN_TOLERANCE))
		_expect(int(found["darkened"]) >= DARKENS_AT_LEAST, "%s: the figure darkens B by only %d in 255: the check measures nothing" % [label, found["darkened"]])
		if float(found["s"]) == 1.0:
			_expect(float(found["worst"]) >= -TIGHT_WITHIN, "%s: B never comes within %.0f of the line (closest %.1f above it): the full shadow does not take the corner's keep" % [label, TIGHT_WITHIN, -float(found["worst"])])


# --- Check 4: the fixtures must fail ------------------------------------------------------------

func _check_fixtures() -> void:
	_check_in_step(FIXTURE_NO_ONE_MINUS_S, 2)
	_check_in_step(FIXTURE_PATCH_TWICE, 1)
	_check_in_step(FIXTURE_PLACE_KEEP, 1)
	if not _compat:
		return
	var one: Dictionary = await _bound_run(_shader_with(FIXTURE_NO_ONE_MINUS_S), false)
	for s: float in [1.0, 0.5]:
		var label: String = "sun alone s %.2f, B against A" % s
		var found: Dictionary = one[label]
		_info("fixture (1), v_patch without (1 - s), " + _describe(label, found, SUN_TOLERANCE))
		_expect(float(found["worst"]) > SUN_TOLERANCE, "fixture (1), v_patch without (1 - s), passes the sun line at s %.2f: the check cannot fail (%s)" % [s, _describe(label, found, SUN_TOLERANCE)])
	var two: Dictionary = await _bound_run(_shader_with(FIXTURE_PATCH_TWICE), false)
	var torch_label: String = "torch s %.2f, the torch's pass B - T against A - S" % TORCH_SHARE
	var torch_found: Dictionary = two[torch_label]
	_info("fixture (2), the patch twice in the dynamic light's call, " + _describe(torch_label, torch_found, PASS_TOLERANCE))
	_expect(float(torch_found["worst"]) > PASS_TOLERANCE, "fixture (2), the patch twice in the dynamic light's call, passes the torch's pass: the check cannot fail (%s)" % _describe(torch_label, torch_found, PASS_TOLERANCE))
	var three: Dictionary = await _keep_run(_shader_with(FIXTURE_PLACE_KEEP))
	for label: String in three:
		var found: Dictionary = three[label]
		if found["frame"] != "lighter" or float(found["s"]) != 1.0:
			continue
		_info("fixture (3), the cut taking shadow_keep, " + _describe(label, found, SUN_TOLERANCE))
		_expect(float(found["worst"]) > SUN_TOLERANCE, "fixture (3), the cut taking shadow_keep in place of the corner's keep, passes the line on the lighter frame at s 1: the check cannot fail (%s)" % _describe(label, found, SUN_TOLERANCE))


# A fixture is the production include with its header and `planted` lines marked PLANTED: every other
# line the same, so the fixture tests today's include and not an old copy.
func _check_in_step(fixture: String, planted: int) -> void:
	var production: PackedStringArray = FileAccess.get_file_as_string(PRODUCTION_INCLUDE).split("\n")
	var lines: PackedStringArray = FileAccess.get_file_as_string(fixture).split("\n")
	var start: int = lines.find("")
	var body: PackedStringArray = lines.slice(start + 1)
	var marked: int = 0
	var drift: int = -1
	for i: int in mini(body.size(), production.size()):
		if body[i].contains("PLANTED"):
			marked += 1
			if body[i] == production[i]:
				drift = i
		elif body[i] != production[i] and drift < 0:
			drift = i
	_expect(body.size() == production.size() and drift < 0, "%s is out of step with the production include (first at line %d of %d against %d): copy it again and plant its fault" % [
			fixture.get_file(), drift + 1, body.size(), production.size()])
	_expect(marked == planted, "%s has %d PLANTED lines, wanted %d" % [fixture.get_file(), marked, planted])


# --- Check 5: the dark bake ---------------------------------------------------------------------

func _set_haze(most: float, reach: float, curve: float) -> void:
	RenderingServer.global_shader_parameter_set("haze_reach", reach)
	RenderingServer.global_shader_parameter_set("haze_curve", curve)
	RenderingServer.global_shader_parameter_set("haze_most", most)


func _to_light(c: float) -> float:
	return PictureMeasure.to_light(c)


func _engine_light(c: float) -> float:
	return c * (c * (c * CUBIC.x + CUBIC.y) + CUBIC.z)


# What the patch at full takes from one pixel, in 8-bit steps: the open display value less the patched
# one, the split worked with to_light() (`srgb_split` true, the record's) or with engine_light(), the
# renderer multiplying in its cubic and encoding for the screen.
func _worked_darkening(lit: float, haze: float, h: float, keep: float, srgb_split: bool) -> float:
	var albedo: float = maxf(lerpf(lit, haze, h), 0.004)
	var v_lit: float = (_to_light(lit) / _to_light(albedo) if srgb_split else _engine_light(lit) / _engine_light(albedo)) * (1.0 - h)
	var light: float = _engine_light(albedo)
	var factor: float = 1.0 - v_lit + v_lit * keep
	return (PictureMeasure.to_display(light) - PictureMeasure.to_display(light * factor)) * 255.0


func _check_dark_bake() -> void:
	RenderingServer.global_shader_parameter_set("shadow_keep", DARK_KEEP)
	_set_haze(DARK_HAZE_MOST, DARK_HAZE_REACH, DARK_HAZE_CURVE)
	var scene: Dictionary = _scene(VIEW_SIZE, DARK_VIEW_FOV, Vector3(0.0, DARK_VIEW_HEIGHT, 0.0), Vector3.ZERO, Vector3.FORWARD)
	var viewport: SubViewport = scene["viewport"]
	var camera: Camera3D = scene["camera"]
	var near_bake: float = float(DARK_BAKE_STEPS.x) / 255.0
	var far_bake: float = float(DARK_BAKE_STEPS.y) / 255.0
	var mesh: BakedMesh = BakedMesh.new()
	mesh.quad(Vector3(-GROUND_HALF, 0, GROUND_HALF), Vector3(GROUND_HALF, 0, GROUND_HALF), Vector3(GROUND_HALF, 0, -GROUND_HALF),
			Vector3(-GROUND_HALF, 0, -GROUND_HALF), Vector3.UP, near_bake, far_bake, 0.0, DARK_HAZE_RGB, DARK_HAZE_RGB)
	_add_ground(viewport, _shader_with(PRODUCTION_INCLUDE), mesh.build(), Color(DARK_TEX, DARK_TEX, DARK_TEX))
	_sun(viewport)
	var patches: Array[FeetPatch] = [_patch(Vector3.ZERO, DARK_PATCH_HALF)]
	var skirts: Array[FeetSkirt] = []
	_bridge.mover_feet().write(patches, skirts)
	var patched: Image = await _grab(viewport)
	_list_figure(false)
	var open: Image = await _grab(viewport)
	_kept["dark_bake"] = {"open": open, "patched": patched}
	RenderingServer.global_shader_parameter_set("shadow_keep", SHADOW_KEEP)
	_set_haze(0.0, 1.0, 1.0)
	if not _compat:
		_expect(not PictureMeasure.is_blank(open), "the dark-bake view drew blank")
		viewport.free()
		return
	# Every pixel: where it lies on the ground (the view is straight down, so the depth is the height),
	# its bake, its distance and so its haze share; the measured and the two worked darkenings.
	var measured: float = 0.0
	var worked_srgb: float = 0.0
	var worked_cubic: float = 0.0
	var open_model: float = 0.0
	var count: int = 0
	var darkest_open: float = 1.0
	for y: int in VIEW_SIZE.y:
		for x: int in VIEW_SIZE.x:
			var at: Vector3 = camera.project_position(Vector2(x + 0.5, y + 0.5), DARK_VIEW_HEIGHT)
			var bake: float = lerpf(near_bake, far_bake, (GROUND_HALF - at.z) / (2.0 * GROUND_HALF))
			var lit: float = minf(DARK_TEX * bake * 2.0, 1.0)
			var dist: float = at.distance_to(camera.global_position)
			var h: float = minf(1.0 - exp(-pow(dist / DARK_HAZE_REACH, DARK_HAZE_CURVE)), DARK_HAZE_MOST)
			var o: Color = open.get_pixel(x, y)
			var p: Color = patched.get_pixel(x, y)
			for channel: int in 3:
				measured += (o[channel] - p[channel]) * 255.0
				worked_srgb += _worked_darkening(lit, DARK_HAZE_RGB[channel], h, DARK_KEEP[channel], true)
				worked_cubic += _worked_darkening(lit, DARK_HAZE_RGB[channel], h, DARK_KEEP[channel], false)
				var albedo: float = maxf(lerpf(lit, DARK_HAZE_RGB[channel], h), 0.004)
				open_model += o[channel] * 255.0 - PictureMeasure.to_display(_engine_light(albedo)) * 255.0
				darkest_open = minf(darkest_open, o[channel])
				count += 1
	viewport.free()
	measured /= count
	worked_srgb /= count
	worked_cubic /= count
	open_model /= count
	_info("dark bake (bake %d to %d in 255, texture %.2f, room haze %s, keep %s, patch at full): the patch takes %.2f in 255 on average; worked with to_light() %.2f, with engine_light() %.2f (the open floor sits %.2f off its own worked value; darkest open %.3f)" % [
			DARK_BAKE_STEPS.x, DARK_BAKE_STEPS.y, DARK_TEX, DARK_HAZE_RGB, DARK_KEEP, measured, worked_srgb, worked_cubic, open_model, darkest_open])
	_expect(absf(worked_srgb - worked_cubic) >= DARK_SEPARATION_MIN, "dark bake: the two splits differ by only %.2f in 255 here: the check cannot tell them apart" % absf(worked_srgb - worked_cubic))
	_expect(darkest_open >= CRUSH, "dark bake: the open floor reaches %.3f, under the crush %.2f: the figures are not readable" % [darkest_open, CRUSH])
	_expect(absf(measured - worked_srgb) <= DARK_RESIDUAL_MAX, "dark bake: the patch takes %.2f in 255, the to_light() split says %.2f (engine_light() would give %.2f): the sun's split does not keep to_light()" % [measured, worked_srgb, worked_cubic])
	_expect(absf(measured - worked_srgb) < absf(measured - worked_cubic), "dark bake: the darkening %.2f is nearer the engine_light() split (%.2f) than the to_light() one (%.2f)" % [measured, worked_cubic, worked_srgb])


# --- Stills -------------------------------------------------------------------------------------

func _save(image: Image, name: String, scale: int) -> void:
	var out_dir: String = ProjectSettings.globalize_path(OUT_DIR)
	DirAccess.make_dir_recursive_absolute(out_dir)
	var copy: Image = image.duplicate()
	copy.resize(copy.get_width() * scale, copy.get_height() * scale, Image.INTERPOLATE_NEAREST)
	copy.save_png(out_dir.path_join(name + ".png"))


func _make_stills() -> void:
	for key: String in ["sun_s100", "sun_s050", "sun_s000", "torch_s000", "torch_s050"]:
		var frames: Dictionary = _kept[key]
		for frame: String in ["A", "B", "S", "T"]:
			if frames.has(frame):
				_save(frames[frame], "%s_%s" % [key, frame], 2)
	_save(_kept["dark_bake"]["open"], "dark_bake_open", 2)
	_save(_kept["dark_bake"]["patched"], "dark_bake_patch_at_full", 2)
	await _lichen_still()
	await _shadow_tone_floor_stills()
	await _spot_still()
	var stamp: String = "Story 019 stills. Godot %s, %s, adapter %s, written %s.\nEvery view is drawn by the renderer on the named background %s, enlarged 2 times with nearest filtering. The bound's frames look straight down from 10 m on ground with no haze; the figure is an unseen 1.8 m caster (it throws the shadow only), its patch at 1.0 and its skirt at 0.7 written through MoverFeet; shadow_keep %s.\n%s\nThe run's figures:\n%s\n" % [
			Engine.get_version_info()["string"], RenderingServer.get_current_rendering_method(), RenderingServer.get_video_adapter_name(),
			Time.get_datetime_string_from_system(), BACKGROUND_NAME, SHADOW_KEEP, _stills_list(), "\n".join(_figures)]
	var file: FileAccess = FileAccess.open(ProjectSettings.globalize_path(OUT_DIR).path_join("stamp.txt"), FileAccess.WRITE)
	file.store_string(stamp)
	file.close()


# A full shadow on Lichen grey under the run's keep (the Spring wood stand-in), from the party's eye,
# beside a strip of the table's Spring wood tone (#486058, not ruled) drawn plain (s 0, no figure near).
func _lichen_still() -> void:
	var scene: Dictionary = _scene(Vector2i(480, 270), 60.0, Vector3(0.0, 1.5, 2.0), Vector3(0.0, 0.3, -3.0))
	var viewport: SubViewport = scene["viewport"]
	var camera: Camera3D = scene["camera"]
	var shader: Shader = _shader_with(PRODUCTION_INCLUDE)
	var lichen: BakedMesh = BakedMesh.new()
	lichen.floor_quad(-30.0, 0.6, 5.0, -40.0, 0.5, 1.0, Vector3.ZERO)
	_add_ground(viewport, shader, lichen.build(), LICHEN_GREY)
	var tone: BakedMesh = BakedMesh.new()
	tone.floor_quad(0.6, 30.0, 5.0, -40.0, 0.5, 0.0, Vector3.ZERO)
	_add_ground(viewport, shader, tone.build(), SPRING_TONE)
	var feet: Vector3 = Vector3(-1.6, 0.0, -3.0)
	_caster(viewport, feet, true)
	_sun(viewport)
	_list_figure(true, feet)
	var image: Image = await _grab(viewport)
	_save(image, "lichen_grey_full_shadow_beside_spring_tone", 2)
	var core: Color = image.get_pixelv(Vector2i(camera.unproject_position(feet + Vector3(1.0, 0.0, 0.0))))
	var lit: Color = image.get_pixelv(Vector2i(camera.unproject_position(feet + Vector3(-0.8, 0.0, 0.6))))
	_info("Lichen grey (%s) in full shadow under keep %s shows %s (open Lichen grey shows %s); the table's Spring wood tone is %s" % [
			LICHEN_GREY.to_html(false), SHADOW_KEEP, core.to_html(false), lit.to_html(false), SPRING_TONE.to_html(false)])
	_list_figure(false)
	viewport.free()


# The art-director's story 018 note: the patch drawn on a floor at the place's shadow tone (Lichen grey
# under the run's keep, worked per channel, as a shaded floor's bake would leave it), s 0, from the
# party's eye, with and without the patch.
func _shadow_tone_floor_stills() -> void:
	var tone: Color = Color(0.0, 0.0, 0.0)
	for channel: int in 3:
		tone[channel] = PictureMeasure.to_display(SHADOW_KEEP[channel] * PictureMeasure.to_light(LICHEN_GREY[channel]))
	var scene: Dictionary = _scene(Vector2i(480, 270), 60.0, Vector3(0.0, 1.5, 0.0), Vector3(0.0, 0.3, -3.0))
	var viewport: SubViewport = scene["viewport"]
	var camera: Camera3D = scene["camera"]
	var floor_mesh: BakedMesh = BakedMesh.new()
	floor_mesh.floor_quad(-30.0, 30.0, 5.0, -40.0, 0.5, 0.0, Vector3.ZERO)
	_add_ground(viewport, _shader_with(PRODUCTION_INCLUDE), floor_mesh.build(), tone)
	var feet: Vector3 = Vector3(0.0, 0.0, -3.0)
	_caster(viewport, feet, true)
	_sun(viewport)
	_list_figure(true, feet)
	var with: Image = await _grab(viewport)
	_list_figure(false)
	var without: Image = await _grab(viewport)
	_save(with, "patch_on_shadow_tone_floor", 2)
	_save(without, "shadow_tone_floor_no_patch", 2)
	var at: Vector2i = Vector2i(camera.unproject_position(feet + Vector3(0.0, 0.0, 0.3)))
	var a: Color = with.get_pixelv(at)
	var b: Color = without.get_pixelv(at)
	_info("patch on the shadow-tone floor (Lichen grey under keep %s shows %s): 0.3 m before the feet (toward the eye) the floor shows %s with the patch, %s without; darkest channel %.3f (the crush is %.2f)" % [
			SHADOW_KEEP, tone.to_html(false), a.to_html(false), b.to_html(false), _darkest_channel(a), CRUSH])
	viewport.free()


# The art-director's story 017 and 018 note: the torch, a mover's shadow and its patch on one spot,
# from the party's eye: Lichen grey at s 0.5, a seen figure, the party's torch to its left. Measures the
# spot beside the body in its shadow against the whole-pixel line and the crush.
func _spot_still() -> void:
	var scene: Dictionary = _scene(Vector2i(480, 270), 60.0, Vector3(0.0, 1.5, 0.0), Vector3(0.3, 0.3, -3.0))
	var viewport: SubViewport = scene["viewport"]
	var camera: Camera3D = scene["camera"]
	var floor_mesh: BakedMesh = BakedMesh.new()
	floor_mesh.floor_quad(-30.0, 30.0, 5.0, -40.0, 0.5, SPOT_SHARE, Vector3.ZERO)
	_add_ground(viewport, _shader_with(PRODUCTION_INCLUDE), floor_mesh.build(), LICHEN_GREY)
	var feet: Vector3 = Vector3(0.0, 0.0, -3.0)
	var figure: Node3D = _caster(viewport, feet, true)
	_sun(viewport)
	_torch(viewport, feet + SPOT_TORCH_FROM_FEET, SPOT_TORCH_ENERGY)
	figure.visible = false
	_list_figure(false)
	var open: Image = await _grab(viewport)
	figure.visible = true
	_list_figure(true, feet)
	var meet: Image = await _grab(viewport)
	_list_figure(false)
	_save(meet, "torch_shadow_patch_one_spot", 2)
	_save(open, "torch_shadow_patch_one_spot_no_figure", 2)
	var spot: Vector2i = Vector2i(camera.unproject_position(feet + Vector3(0.45, 0.0, 0.0)))
	var a: Color = open.get_pixelv(spot)
	var b: Color = meet.get_pixelv(spot)
	var line: Color = Color(0.0, 0.0, 0.0)
	for channel: int in 3:
		line[channel] = PictureMeasure.to_display(SHADOW_KEEP[channel] * PictureMeasure.to_light(a[channel]))
	_info("the spot beside the body in its shadow, under the torch at s %.2f (party's eye): %s without the figure, %s with it, the whole-pixel line %s; darkest channel %.3f (the crush is %.2f)" % [
			SPOT_SHARE, a.to_html(false), b.to_html(false), line.to_html(false), _darkest_channel(b), CRUSH])
	viewport.free()


func _stills_list() -> String:
	return "sun_s100_A / _B, sun_s050_A / _B, sun_s000_A / _B: Validation 25's frames with the sun alone at s 1, 0.5 and 0 (A without the figure, B with it).\ntorch_s000_A / _B / _S / _T: the torch 1 m over the feet at s 0 (S and T with the torch hidden), on a darker baked shade so no channel reaches 255.\ntorch_s050_A / _B / _S / _T: the art-director's spot, the torch, the sun's shadow and the patch on one spot (s 0.5).\ndark_bake_open / dark_bake_patch_at_full: a hazed covered floor on a dark bake, the patch at full over all of it (lead carry-over from stories 015 and 017: the sun's split keeps to_light()).\nlichen_grey_full_shadow_beside_spring_tone: a seen figure's full shadow on Lichen grey (#98A088) under the run's keep, beside a plain strip of the table's Spring wood tone (#486058, not ruled), from the party's eye.\npatch_on_shadow_tone_floor / shadow_tone_floor_no_patch: a seen figure in shade (s 0) on a floor at the shadow tone (Lichen grey under the run's keep), with and without its patch, from the party's eye.\ntorch_shadow_patch_one_spot / _no_figure: Lichen grey at s 0.5, a seen figure, the party's torch over the shadow's side (strength 0.3): the torch, the sun's shadow and the patch meet beside the body; the same without the figure.\n"
