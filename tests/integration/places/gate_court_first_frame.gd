## Place pipeline story 017's last criterion: `gate_court`'s first frame, drawn at 960 by 540 from
## the arrival's eye with the production shaders, kept in
## `production/qa/evidence/place-pipeline-story-017-gate-court-first-frame/`.
##
## Not a test suite (no `_test.gd` suffix: `tests/run.sh` never runs it) and never headless: a
## headless engine draws nothing. Run it under a display, from the project folder, after a bake:
## `godot --headless --fixed-fps 60 --path . -s res://tools/bake_place.gd -- --place gate_court`
## `xvfb-run -a -s "-screen 0 1280x720x24" godot --path . --rendering-driver opengl3 -s res://tests/integration/places/gate_court_first_frame.gd`
## Options after `--`: `--baked <dir>` (default `res://assets/baked/gate_court`), `--out <dir>`.
##
## What it draws: every cell's `cell.scn` and the part's scene at its rest transform, read from the
## bake; the render bridge's globals set up by `RenderRig` (the bridge's own code), then the
## manifest's haze figures, `shadow_keep` and `sun_toward` written as the bridge writes them when a
## place is held (`RenderBridge._write_manifest_globals`); one `DirectionalLight3D` pointed along the
## manifest's sun; the camera at the arrival's feet plus `eye_height`, facing the arrival's facing,
## cleared to the haze's far colour. Exits 0 with the frame written, 1 otherwise.
extends SceneTree

const BAKED: String = "res://assets/baked/gate_court"
const OUT_DIR: String = "res://production/qa/evidence/place-pipeline-story-017-gate-court-first-frame"
const FRAME_NAME: String = "01-arrival-eye-960x540.png"
const SIZE: Vector2i = Vector2i(960, 540)
## ADR-0017 Decision 9's start values (`movement_view.json` `eye_height`; `RenderRig.view_knob_values`).
const EYE_HEIGHT: float = 1.6
const VIEW_NEAR: float = 0.1
const VIEW_FAR: float = 1000.0
## The camera's vertical field of view, degrees (the engine's default, as the party view's).
const FOV: float = 75.0
## Frames let draw before the picture is taken (shaders compile, shadows settle).
const SETTLE_FRAMES: int = 30

var _rig: RenderRig = null


func _initialize() -> void:
	_run()


func _run() -> void:
	var options: Dictionary = _options()
	var baked: String = options.get("--baked", BAKED)
	var out_dir: String = options.get("--out", OUT_DIR)
	if DisplayServer.get_name() == "headless":
		print("FRAME NOT MADE: the engine runs headless and draws nothing; run it under a display (xvfb-run)")
		quit(1)
		return
	var manifest: PlaceManifest = ResourceLoader.load(baked + "/manifest.res") as PlaceManifest
	if manifest == null:
		print("FRAME NOT MADE: no manifest at %s/manifest.res: bake the place first" % baked)
		quit(1)
		return
	_rig = RenderRig.new()
	_rig.set_up()
	_write_globals(manifest)
	var image: Image = await _draw(manifest)
	var written: bool = image != null and not image.is_empty() and image.get_size() == SIZE
	if written:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out_dir))
		written = image.save_png(ProjectSettings.globalize_path(out_dir.path_join(FRAME_NAME))) == OK
	manifest = null
	for child: Node in root.get_children():
		if child is SubViewport:
			child.free()
	await process_frame
	await process_frame
	_rig.free_all()
	if written:
		print("FRAME MADE: %s, %d by %d, renderer %s, adapter %s" % [out_dir.path_join(FRAME_NAME), SIZE.x, SIZE.y,
				RenderingServer.get_current_rendering_method(), RenderingServer.get_video_adapter_name()])
		quit(0)
	else:
		print("FRAME NOT MADE: the viewport gave no picture")
		quit(1)


# The manifest's figures, written as `RenderBridge._write_manifest_globals` writes them.
func _write_globals(manifest: PlaceManifest) -> void:
	var haze: HazeFigures = manifest.haze
	RenderingServer.global_shader_parameter_set(&"haze_reach", haze.reach)
	RenderingServer.global_shader_parameter_set(&"haze_curve", haze.curve)
	RenderingServer.global_shader_parameter_set(&"haze_most", haze.most)
	RenderingServer.global_shader_parameter_set(&"haze_tone_span", haze.tone_span)
	RenderingServer.global_shader_parameter_set(&"haze_near_rgb", _rgb(haze.near_colour))
	RenderingServer.global_shader_parameter_set(&"haze_far_rgb", _rgb(haze.far_colour))
	RenderingServer.global_shader_parameter_set(&"shadow_keep", _rgb(manifest.shadow_keep))
	RenderingServer.global_shader_parameter_set(&"sun_toward", manifest.sun_direction.normalized())


func _draw(manifest: PlaceManifest) -> Image:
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
	var far: Color = manifest.haze.far_colour
	environment.background_color = Color(far.r, far.g, far.b, 1.0)
	camera.environment = environment
	viewport.add_child(camera)
	var arrival: PlacementInfo = _arrival(manifest)
	var eye: Transform3D = arrival.transform
	eye.origin += Vector3.UP * EYE_HEIGHT
	camera.global_transform = Transform3D(eye.basis.orthonormalized(), eye.origin)
	var sun: DirectionalLight3D = _rig.bridge.make_sun()
	var toward: Vector3 = manifest.sun_direction.normalized()
	sun.basis = Basis.looking_at(-toward, Vector3.UP)
	viewport.add_child(sun)
	for cell: PlaceCell in manifest.cells:
		var scene: PackedScene = ResourceLoader.load(cell.scene_path) as PackedScene
		if scene != null:
			viewport.add_child(scene.instantiate())
	for part: PlacePart in manifest.parts:
		var part_scene: PackedScene = ResourceLoader.load(part.scene_path) as PackedScene
		if part_scene != null:
			var node: Node3D = part_scene.instantiate() as Node3D
			node.transform = part.rest_transform
			viewport.add_child(node)
	for i: int in SETTLE_FRAMES:
		await process_frame
	await RenderingServer.frame_post_draw
	var image: Image = viewport.get_texture().get_image()
	if image != null and not image.is_empty():
		image.convert(Image.FORMAT_RGB8)
	return image


func _arrival(manifest: PlaceManifest) -> PlacementInfo:
	for placement: PlacementInfo in manifest.placements:
		if placement.arrival:
			return placement
	return PlacementInfo.new()


func _options() -> Dictionary:
	var out: Dictionary = {}
	var args: PackedStringArray = OS.get_cmdline_user_args()
	for i: int in args.size() - 1:
		if args[i].begins_with("--"):
			out[args[i]] = args[i + 1]
	return out


static func _rgb(colour: Color) -> Vector3:
	return Vector3(colour.r, colour.g, colour.b)
