## Period rendering story 038's picture test (ADR-0002 Validation Criterion 7; amendment 2026-12-14, one
## air, which reads the warm-up's "each card kind" as both forms of each kind): after the `WarmUpTask` has
## run to `DONE` in `WorldViewport`, one more fight card than `instance_uniform_max` spawned in the next
## frame compiles no shader, the cards past the cards' share on their kind's own-values shader.
## Run: `bash tests/picture/run_picture.sh render_warm_up_own_shaders` (it needs a renderer and a fresh
## user folder, which the runner gives each suite). No stills: an Integration story.
##
## The engine's compile count. Under Compatibility `RenderingServer.get_rendering_info()`'s
## `RENDERING_INFO_PIPELINE_COMPILATIONS_*` read 0 whatever is compiled (probed on 4.7.2, llvmpipe:
## 0 before and after a shader's first draw). The engine's own record of a compile there is its shader
## cache: each scene shader it compiles is written, in the frame it is first drawn, to a file under
## `user://shader_cache/SceneShaderGLES3/`, and a new variant of a shader already there (a first light
## reaching it) rewrites that file (probed: a new shader added a file; a second material on the same
## shader changed nothing; a first OmniLight3D grew the file; a second did not). The reading is each
## file's name and MD5. Under Mobile and Forward+ the reading is the pipeline compile counters, printed
## only (the other renderer's run is advisory; each suite checks only that its views draw there).
##
## Checks (under Compatibility):
##  1. The meter moves: a shader never drawn before, drawn once, changes the reading. If it does not (the
##     cache was already filled, as when the suite is run outside the runner), the run is NOT RUN, never
##     a pass.
##  2. The warm-up, handed a source with each card kind's instance form only, runs to DONE a slice a frame.
##  3. In the frame after DONE, `instance_uniform_max` + 1 cards (see-through and added in turn) are
##     spawned: each takes a card slot from an `InstanceSlots` at the start knobs or, refused, its kind's
##     shared material duplicated on the own-values shader. The reading is the same before and after that
##     frame, at least one card of each kind is on its own-values shader, and every card was drawn.
extends SceneTree

const SHADERS: String = "res://src/render/shaders/"
const CARD_ADD: String = SHADERS + "spatial_fx_card_add.gdshader"
const CARD_MIX: String = SHADERS + "spatial_fx_card_mix.gdshader"
const CARD_ADD_OWN: String = SHADERS + "spatial_fx_card_add_own.gdshader"
const CARD_MIX_OWN: String = SHADERS + "spatial_fx_card_mix_own.gdshader"
const CACHE_DIR: String = "user://shader_cache/SceneShaderGLES3"
const PIPELINE_COUNTERS: Array[String] = [
	"RENDERING_INFO_PIPELINE_COMPILATIONS_CANVAS", "RENDERING_INFO_PIPELINE_COMPILATIONS_MESH",
	"RENDERING_INFO_PIPELINE_COMPILATIONS_SURFACE", "RENDERING_INFO_PIPELINE_COMPILATIONS_DRAW",
	"RENDERING_INFO_PIPELINE_COMPILATIONS_SPECIALIZATION",
]
## A shader drawn nowhere else, for check 1. Unshaded and global-free, so it needs nothing from the bridge.
const METER_SHADER_CODE: String = "shader_type spatial;\nrender_mode unshaded;\nvoid fragment() {\n\tALBEDO = vec3(0.25, 0.5, 0.75);\n}\n"
const MAX_SLICES: int = 400
const SETTLE_FRAMES: int = 4
## Frames read after the spawn frame as well, so a compile written a frame late is still seen.
const AFTER_FRAMES: int = 2
const SUN_FROM: Vector3 = Vector3(-0.5, 0.7, 0.5)
## The cards' grid in front of the camera.
const GRID_COLUMNS: int = 21
const GRID_STEP: float = 0.3
const GRID_DEPTH: float = 6.0
const CARD_SIDE: float = 0.25
const MIX_TEXEL: Color = Color(0.85, 0.65, 0.45, 0.80)
const ADD_TEXEL: Color = Color(0.90, 0.70, 0.50, 1.0)

## The source's list: each card kind's shared material in its instance form, as Combat's list will be.
class CardKinds extends WarmUpSource:
	var listed: Array[Material] = []

	func materials() -> Array[Material]:
		return listed

var _failures: Array[String] = []
var _checks: int = 0
var _compat: bool = true
var _rig: RenderRig = null
var _bridge: RenderBridge = null
var _camera: Camera3D = null
var _made: Array[Node] = []


func _initialize() -> void:
	_run()


func _expect(ok: bool, message: String) -> void:
	_checks += 1
	if not ok:
		_failures.append(message)
		print("PICTURE FAIL ", message)


func _info(line: String) -> void:
	print("PICTURE INFO render_warm_up_own_shaders: ", line)


func _run() -> void:
	_compat = RenderingServer.get_current_rendering_method() == "gl_compatibility"
	_start()
	await _settle()
	var meter_moved: bool = await _check_meter()
	if _compat and not meter_moved:
		print("PICTURE NOT RUN render_warm_up_own_shaders: the compile meter did not move for a shader never drawn (the shader cache under user:// was already filled; run it with bash tests/picture/run_picture.sh, which gives a fresh user folder)")
		await _stop()
		quit(2)
		return
	await _check_warm_up_then_cards()
	await _stop()
	if _failures.is_empty():
		print("PICTURE PASS render_warm_up_own_shaders: %d checks, renderer %s" % [_checks, RenderingServer.get_current_rendering_method()])
		quit(0)
	else:
		print("PICTURE FAIL render_warm_up_own_shaders: %d of %d checks failed" % [_failures.size(), _checks])
		quit(1)


# --- Rig ----------------------------------------------------------------------------------------

func _start() -> void:
	_rig = RenderRig.new({"shadow_look": "c"}, null)
	_rig.fx_lights_max = 7
	_bridge = _rig.set_up()
	root.add_child(_rig.viewport)
	_rig.viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_camera = Camera3D.new()
	_camera.fov = 70.0
	_camera.far = 200.0
	var environment: Environment = Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0.1, 0.1, 0.1)
	_camera.environment = environment
	_rig.viewport.add_child(_camera)
	_camera.look_at_from_position(Vector3.ZERO, Vector3(0, 0, -1), Vector3.UP)
	var sun: DirectionalLight3D = DirectionalLight3D.new()
	sun.shadow_enabled = true
	_rig.viewport.add_child(sun)
	sun.look_at_from_position(SUN_FROM.normalized() * 30.0, Vector3.ZERO)
	_bridge.hand_sun(sun)
	_bridge.present(ClockView.new())


func _stop() -> void:
	for node: Node in _made:
		if is_instance_valid(node):
			node.free()
	_made.clear()
	if _bridge != null:
		_bridge.set_warm_up_source(null)
	# Two frames, so the engine has dropped the materials before the globals go.
	await process_frame
	await process_frame
	_rig.free_all()
	_rig = null
	_bridge = null


func _settle() -> void:
	for _i: int in SETTLE_FRAMES:
		await RenderingServer.frame_post_draw


# --- The meter ----------------------------------------------------------------------------------

## The engine's record of compiles now: under Compatibility each scene-shader cache file's name and MD5;
## under the other renderers the pipeline compile counters.
func _reading() -> Dictionary:
	var reading: Dictionary = {}
	if not _compat:
		for counter: String in PIPELINE_COUNTERS:
			if ClassDB.class_has_integer_constant("RenderingServer", counter):
				reading[counter] = RenderingServer.get_rendering_info(ClassDB.class_get_integer_constant("RenderingServer", counter) as RenderingServer.RenderingInfo)
		return reading
	if not DirAccess.dir_exists_absolute(CACHE_DIR):
		return reading
	for sub: String in DirAccess.get_directories_at(CACHE_DIR):
		var folder: String = CACHE_DIR + "/" + sub
		for file: String in DirAccess.get_files_at(folder):
			reading[sub + "/" + file] = FileAccess.get_md5(folder + "/" + file)
	return reading


## The entries of `after` that are new or changed since `before`.
func _changed(before: Dictionary, after: Dictionary) -> Array[String]:
	var changed: Array[String] = []
	for key: String in after:
		if not before.has(key) or before[key] != after[key]:
			changed.append("%s (%s)" % [key, "new" if not before.has(key) else "rewritten"])
	return changed


func _quad(material: Material, at: Vector3, side: float) -> MeshInstance3D:
	var body: MeshInstance3D = MeshInstance3D.new()
	var mesh: QuadMesh = QuadMesh.new()
	mesh.size = Vector2(side, side)
	body.mesh = mesh
	body.material_override = material
	body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_rig.viewport.add_child(body)
	body.position = at
	_made.append(body)
	return body


## Check 1: a shader never drawn moves the reading. Answers whether it moved.
func _check_meter() -> bool:
	var shader: Shader = Shader.new()
	shader.code = METER_SHADER_CODE
	var material: ShaderMaterial = ShaderMaterial.new()
	material.shader = shader
	var before: Dictionary = _reading()
	var body: MeshInstance3D = _quad(material, Vector3(0, 0, -3), 0.5)
	await RenderingServer.frame_post_draw
	for _i: int in AFTER_FRAMES:
		await RenderingServer.frame_post_draw
	var moved: Array[String] = _changed(before, _reading())
	_info("meter: a shader never drawn before, drawn once, changed %d entries of the reading %s" % [moved.size(), str(moved)])
	_made.erase(body)
	body.free()
	await RenderingServer.frame_post_draw
	return not moved.is_empty()


# --- Checks 2 and 3 -----------------------------------------------------------------------------

func _flat(value: Color) -> ImageTexture:
	var image: Image = Image.create(4, 4, false, Image.FORMAT_RGBA8)
	image.fill(value)
	return ImageTexture.create_from_image(image)


## A kind's one shared material (instance form).
func _shared(path: String, texel: Color) -> ShaderMaterial:
	var material: ShaderMaterial = ShaderMaterial.new()
	material.shader = load(path) as Shader
	material.render_priority = RenderPriorities.FIGHT_CARD
	material.set_shader_parameter("card_tex", _flat(texel))
	return material


## What the game does past the cap: the kind's shared material, duplicated, on the own-values shader.
func _duplicated(shared: ShaderMaterial, own_path: String, values: Dictionary) -> ShaderMaterial:
	var copy: ShaderMaterial = shared.duplicate() as ShaderMaterial
	copy.shader = load(own_path) as Shader
	for key: String in values:
		copy.set_shader_parameter(key, values[key])
	return copy


func _card_at(index: int, count: int) -> Vector3:
	var rows: int = ceili(float(count) / GRID_COLUMNS)
	var column: int = index % GRID_COLUMNS
	var row: int = index / GRID_COLUMNS
	return Vector3((column - (GRID_COLUMNS - 1) * 0.5) * GRID_STEP, ((rows - 1) * 0.5 - row) * GRID_STEP, -GRID_DEPTH)


func _check_warm_up_then_cards() -> void:
	var shared_mix: ShaderMaterial = _shared(CARD_MIX, MIX_TEXEL)
	var shared_add: ShaderMaterial = _shared(CARD_ADD, ADD_TEXEL)
	var source: CardKinds = CardKinds.new()
	source.listed.append(shared_mix)
	source.listed.append(shared_add)
	_bridge.set_warm_up_source(source)

	# Check 2: the warm-up, a slice a frame, to DONE.
	var task: LoadingTask = _bridge.warm_up_task()
	task.begin()
	var clocks: ClockView = ClockView.new()
	var slices: int = 0
	var status: LoadingTask.Status = LoadingTask.Status.WORKING
	var warm_before: Dictionary = _reading()
	while slices < MAX_SLICES:
		status = task.run_slice(clocks)
		slices += 1
		await RenderingServer.frame_post_draw
		if status == LoadingTask.Status.DONE:
			break
	_expect(status == LoadingTask.Status.DONE, "the warm-up was not DONE within %d slices" % MAX_SLICES)
	var after_warm_up: Dictionary = _reading()
	_info("the warm-up ran %d slices (a frame each); it changed %d entries of the reading" % [slices, _changed(warm_before, after_warm_up).size()])

	# Check 3: the frame after DONE, instance_uniform_max + 1 cards.
	var knobs: RenderKnobs = _rig.knobs
	var count: int = knobs.instance_uniform_max + 1
	var slots: InstanceSlots = InstanceSlots.new(knobs.instance_uniform_max, knobs.instance_slot_shares, Log.new(RecordingLogSink.new()))
	var own_mix: int = 0
	var own_add: int = 0
	var before: Dictionary = _reading()
	for index: int in count:
		var is_mix: bool = index % 2 == 0
		var shared: ShaderMaterial = shared_mix if is_mix else shared_add
		var values: Dictionary = {"fade": 0.8}
		if is_mix:
			values["haze_colour"] = Vector3(0.3, 0.35, 0.45)
			values["baked_light"] = Vector3(0.4, 0.4, 0.4)
		if slots.take(InstanceSlots.CARDS):
			var body: MeshInstance3D = _quad(shared, _card_at(index, count), CARD_SIDE)
			for key: String in values:
				body.set_instance_shader_parameter(key, values[key])
		else:
			if is_mix:
				own_mix += 1
			else:
				own_add += 1
			_quad(_duplicated(shared, CARD_MIX_OWN if is_mix else CARD_ADD_OWN, values), _card_at(index, count), CARD_SIDE)
	await RenderingServer.frame_post_draw
	var calls: int = RenderingServer.viewport_get_render_info(_rig.viewport.get_viewport_rid(),
			RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE, RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME)
	for _i: int in AFTER_FRAMES:
		await RenderingServer.frame_post_draw
	var after: Dictionary = _reading()
	var changed: Array[String] = _changed(before, after)
	_info("%d cards spawned the frame after DONE (instance_uniform_max %d, cards' share %d): %d see-through and %d added on the own-values shader; %d draw calls in that frame; the reading %s" % [
		count, knobs.instance_uniform_max, knobs.instance_slot_shares.cards, own_mix, own_add, calls,
		("unchanged (%d entries)" % after.size()) if changed.is_empty() else ("changed: " + str(changed))])
	_expect(own_mix >= 1 and own_add >= 1, "past the cards' share at least one card of each kind takes its own-values shader: %d see-through, %d added" % [own_mix, own_add])
	_expect(calls >= count, "every card was drawn in the spawn frame: %d draw calls for %d cards" % [calls, count])
	if _compat:
		_expect(changed.is_empty(), "a shader compiled in the frame the cards spawned, after the warm-up: %s" % str(changed))
