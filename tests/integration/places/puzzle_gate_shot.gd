## Run-and-observe for place pipeline story 054 (lead ruling 8): `gate_court`'s lever thrown and its
## gate open, drawn through the production shaders at 960 by 540 under xvfb, as
## `tests/picture/places_gate_court_picture.gd` draws the place (its rig, globals and sun).
##
## The place is the committed bake (`assets/baked/gate_court/`, written by `tools/bake_all.gd`). A
## `PuzzleRunner` owns its parts through a real `MoverRegistry`'s `PartMover`, every part entered at
## rest: `use` throws the lever and frames of step 1 and step 4 run until the gate stands at `open`.
## Nothing in the game draws a moved part yet (system 14, Shortcuts and mechanisms, has no design),
## so this harness stands each part's picture where the mover last moved its body
## (`PartMover.last_move_to`), as a renderer of parts would.
##
## Stills: 01 the court from its south-east corner with the lever at rest and the gate shut; 02 the
## same view after the throw, the lever `on` and the gate risen into its slot; 03 from the court
## through the opened passage to the road; 04 and 05 from the walkway beside the lever, before and
## after the throw, the gate beyond. A STAMP line gives the frames the rise took and the
## puzzle's state.
##
## Example:
## [codeblock]
## XDG_DATA_HOME=<empty dir> xvfb-run -a godot --audio-driver Dummy --fixed-fps 60 --path . \
##     -s res://tests/integration/places/puzzle_gate_shot.gd -- --shot-dir=<abs dir>
## [/codeblock]
extends SceneTree

const MANIFEST: String = "res://assets/baked/gate_court/manifest.res"
const LAYOUT: String = "res://assets/places/gate_court/layout.tscn"
const GATE_ID: StringName = &"gate_court/gate/main"
const LEVER_ID: StringName = &"gate_court/lever/gate"
const PUZZLE_ID: String = "gate_court/puzzle/gate"
## As the picture test draws: size, eye height, near and far, field of view, frames before a grab.
const SIZE: Vector2i = Vector2i(960, 540)
const EYE_HEIGHT: float = 1.6
const VIEW_NEAR: float = 0.1
const VIEW_FAR: float = 1000.0
const FOV: float = 75.0
const SETTLE_FRAMES: int = 12
## One world step, the mover registry's grid (`WalkerBodies.GRID`) and a guard on the rise's frames.
const STEP: float = 1.0 / 60.0
const GRID: float = 4.0
const FRAMES_MAX: int = 2000
## The wide view: the eye stands this far in from the court's south-east corner and this high.
const WIDE_IN: Vector3 = Vector3(-2.0, 3.5, 2.0)
## The doorway view: the eye this far into the court from the passage's inner mouth.
const DOOR_BACK: float = 14.0
## The walkway view: the eye this far from the lever's mark (east of it, on the walkway, at eye
## height), looking west across the court to the gate.
const LEVER_EYE: Vector3 = Vector3(5.0, 1.8, -1.0)

var _failures: Array[String] = []
var _rig: RenderRig = null
var _bridge: RenderBridge = null
var _manifest: PlaceManifest = null
var _layout: PlaceLayout = null
var _bodies: Array[RID] = []


func _initialize() -> void:
	_run()


func _run() -> void:
	var dir: String = ""
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--shot-dir="):
			dir = arg.substr("--shot-dir=".length())
	_layout = PlaceLayout.read(LAYOUT)
	_manifest = ResourceLoader.load(MANIFEST, "", ResourceLoader.CACHE_MODE_IGNORE) as PlaceManifest
	if dir == "" or _manifest == null or _layout == null:
		print("SHOT FAIL no --shot-dir, or the manifest or layout did not load")
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(dir)
	_rig = RenderRig.new()
	_bridge = _rig.set_up()
	_write_globals()
	var clocks: ClockView = ClockView.new()
	var writer: ClockWriter = ClockWriter.new(clocks)
	var registry: MoverRegistry = MoverRegistry.new(clocks, GRID)
	var mover: PartMover = registry.take_part_mover()
	for part: PlacePart in _manifest.parts:
		var body: RID = PhysicsServer3D.body_create()
		_bodies.append(body)
		registry.registrar().add_part(part.id, body, part.rest_transform)
	var runner: PuzzleRunner = PuzzleRunner.new(mover, _manifest.parts, _manifest.puzzles, _manifest.placements)
	var hi: Vector3 = _layout.anchor(&"court_ne").origin
	var lo: Vector3 = _layout.anchor(&"court_sw").origin
	var mouth: Vector3 = _layout.anchor(&"gate").origin
	var lever_at: Vector3 = _layout.anchor(&"lever").origin
	var wide_eye: Vector3 = Vector3(hi.x, 0.0, lo.z) + WIDE_IN
	var wide_to: Vector3 = (Vector3(lo.x, 2.0, mouth.z) + lever_at) * 0.5
	var lever_eye: Vector3 = lever_at + LEVER_EYE
	var lever_to: Vector3 = Vector3(mouth.x, 2.0, mouth.z)
	var shut: Image = await _draw(wide_eye, wide_to, mover)
	var lever_rest: Image = await _draw(lever_eye, lever_to, mover)
	# The throw, and the frames until the gate stands open.
	var used: bool = runner.use(LEVER_ID)
	var frames: int = 0
	var rising: int = 0
	var empty: Array[StringName] = []
	while frames < FRAMES_MAX and (runner.pose_of(GATE_ID) != &"open" or runner.is_moving(GATE_ID)
			or runner.is_moving(LEVER_ID)):
		writer.write(STEP, STEP, STEP, 1.0, ClockView.Level.RUNNING, true)
		runner.step_parts(STEP, empty)
		runner.settle()
		frames += 1
		if runner.is_moving(GATE_ID):
			rising += 1
	var eval: PuzzleEval = runner.eval_of(PUZZLE_ID)
	var gate: Transform3D = mover.last_move_to(GATE_ID, Transform3D.IDENTITY)
	_expect(used, "the lever is thrown")
	_expect(runner.pose_of(LEVER_ID) == &"on" and runner.pose_of(GATE_ID) == &"open", "lever on, gate open")
	_expect(eval != null and eval.goal_reached(), "the puzzle's goal holds")
	var open: Image = await _draw(wide_eye, wide_to, mover)
	var inner: Vector3 = Vector3(lo.x, 0.0, mouth.z)
	var door: Image = await _draw(inner + Vector3(DOOR_BACK, EYE_HEIGHT, 0.0), Vector3(mouth.x - 10.0, EYE_HEIGHT, mouth.z), mover)
	var lever_on: Image = await _draw(lever_eye, lever_to, mover)
	for pair: Array in [["01-court-lever-rest-gate-shut", shut], ["02-court-lever-on-gate-open", open],
			["03-doorway-gate-open", door], ["04-walkway-lever-rest-gate-shut", lever_rest],
			["05-walkway-lever-on-gate-open", lever_on]]:
		var image: Image = pair[1]
		_expect(image != null and not image.is_empty(), "%s drew" % pair[0])
		if image != null and not image.is_empty():
			image.save_png(dir.path_join("%s-960x540.png" % pair[0]))
	print("STAMP lever '%s' thrown: %d frames to rest, the gate moving %d frames (move_seconds %.2f s at %.4f s a step); gate at %s; lever %s, gate %s; goal %s; steps %s; blocks %s; renderer %s" % [
			LEVER_ID, frames, rising, _part(GATE_ID).move_seconds, STEP, gate.origin, runner.pose_of(LEVER_ID),
			runner.pose_of(GATE_ID), eval != null and eval.goal_reached(), runner.steps, runner.blocks,
			RenderingServer.get_current_rendering_method()])
	_manifest = null
	await process_frame
	_rig.free_all()
	for body: RID in _bodies:
		PhysicsServer3D.free_rid(body)
	if _failures.is_empty():
		print("SHOT PASS puzzle_gate: 5 stills in %s" % dir)
		quit(0)
	else:
		print("SHOT FAIL puzzle_gate: %s" % [_failures])
		quit(1)


func _expect(ok: bool, message: String) -> void:
	if not ok:
		_failures.append(message)


func _part(id: StringName) -> PlacePart:
	for part: PlacePart in _manifest.parts:
		if part.id == id:
			return part
	return null


# The manifest's figures, as `RenderBridge._write_manifest_globals` writes them for a held place.
func _write_globals() -> void:
	var haze: HazeFigures = _manifest.haze
	RenderingServer.global_shader_parameter_set(&"haze_reach", haze.reach)
	RenderingServer.global_shader_parameter_set(&"haze_curve", haze.curve)
	RenderingServer.global_shader_parameter_set(&"haze_most", haze.most)
	RenderingServer.global_shader_parameter_set(&"haze_end", HazeFormulas.haze_end(_manifest.far_far, _manifest.view_far, VIEW_FAR))
	RenderingServer.global_shader_parameter_set(&"haze_tone_span", haze.tone_span)
	RenderingServer.global_shader_parameter_set(&"haze_near_rgb", _rgb(haze.near_colour))
	RenderingServer.global_shader_parameter_set(&"haze_far_rgb", _rgb(haze.far_colour))
	RenderingServer.global_shader_parameter_set(&"shadow_keep", _rgb(_manifest.shadow_keep))


static func _rgb(colour: Color) -> Vector3:
	return Vector3(colour.r, colour.g, colour.b)


# Draws the place from `from` looking at `to`, each part's picture where `mover` last moved its body.
func _draw(from: Vector3, to: Vector3, mover: PartMover) -> Image:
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
			node.transform = mover.last_move_to(part.id, part.rest_transform)
			viewport.add_child(node)
	for _i: int in SETTLE_FRAMES:
		await process_frame
	await RenderingServer.frame_post_draw
	var image: Image = viewport.get_texture().get_image()
	if image != null and not image.is_empty():
		image.convert(Image.FORMAT_RGB8)
	_bridge.hand_sun(null)
	viewport.free()
	return image
