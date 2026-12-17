## Run-and-observe for place pipeline story 032 (lead ruling 7): the stand of kit trees in the
## test-only place `terrain_proving`, drawn through the production shaders at 960 by 540 under xvfb,
## as `puzzle_gate_shot.gd` draws its place (its rig, globals and sun). The place is baked first to
## a folder of the caller's (`tools/bake_place.gd --place terrain_proving --out <dir>`).
##
## Stills: 01 the stand from over the arrival, looking east; 02 the great oak and the young birch
## north of the road; 03 the trees south of the road.
##
## Example:
## [codeblock]
## XDG_DATA_HOME=<empty dir> xvfb-run -a godot --audio-driver Dummy --fixed-fps 60 --path . \
##     -s res://tests/integration/places/kit_trees_shot.gd -- --bake-dir=<abs dir> --shot-dir=<abs dir>
## [/codeblock]
extends SceneTree

const SIZE: Vector2i = Vector2i(960, 540)
const VIEW_NEAR: float = 0.1
const VIEW_FAR: float = 1000.0
const FOV: float = 75.0
const SETTLE_FRAMES: int = 12
## Each still's name, its eye and what it looks at, metres (heights over the place's base).
const VIEWS: Array[Array] = [
	["01-stand-from-the-arrival", Vector3(14.0, 3.0, 32.0), Vector3(45.0, 6.0, 30.0)],
	["02-great-oak-and-young-birch", Vector3(27.0, 3.0, 27.0), Vector3(40.0, 8.0, 17.0)],
	["03-south-of-the-road", Vector3(34.0, 4.0, 35.0), Vector3(47.0, 6.0, 45.0)],
]

var _failures: Array[String] = []
var _rig: RenderRig = null
var _bridge: RenderBridge = null
var _manifest: PlaceManifest = null


func _initialize() -> void:
	_run()


func _run() -> void:
	var dir: String = ""
	var bake: String = ""
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--shot-dir="):
			dir = arg.substr("--shot-dir=".length())
		if arg.begins_with("--bake-dir="):
			bake = arg.substr("--bake-dir=".length())
	_manifest = ResourceLoader.load(bake.path_join("manifest.res"), "", ResourceLoader.CACHE_MODE_IGNORE) as PlaceManifest
	if dir == "" or _manifest == null:
		print("SHOT FAIL no --shot-dir, or no manifest in --bake-dir")
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(dir)
	_rig = RenderRig.new()
	_bridge = _rig.set_up()
	_write_globals()
	for view: Array in VIEWS:
		var image: Image = await _draw(view[1], view[2])
		if image == null or image.is_empty():
			_failures.append("%s did not draw" % view[0])
		else:
			image.save_png(dir.path_join("%s-960x540.png" % view[0]))
	print("STAMP kit trees: %d cells; renderer %s" % [_manifest.cells.size(), RenderingServer.get_current_rendering_method()])
	_manifest = null
	await process_frame
	_rig.free_all()
	if _failures.is_empty():
		print("SHOT PASS kit_trees: %d stills in %s" % [VIEWS.size(), dir])
		quit(0)
	else:
		print("SHOT FAIL kit_trees: %s" % [_failures])
		quit(1)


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


# Draws the place's cells from `from` looking at `to`.
func _draw(from: Vector3, to: Vector3) -> Image:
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
	for _i: int in SETTLE_FRAMES:
		await process_frame
	await RenderingServer.frame_post_draw
	var image: Image = viewport.get_texture().get_image()
	if image != null and not image.is_empty():
		image.convert(Image.FORMAT_RGB8)
	_bridge.hand_sun(null)
	viewport.free()
	return image
