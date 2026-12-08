# PROTOTYPE - NOT FOR PRODUCTION
# Look test: builds the place, bakes its light, shows it at 640x360 scaled up with hard pixels.
# Run with `-- --shots <folder>` to save the fixed views as PNG files and quit.
# Otherwise walk: W A S D, mouse to look, 1 to 5 jump to the fixed views, Esc frees the mouse.
extends Control

const Soup := preload("res://soup.gd")
const Room := preload("res://room.gd")

const INTERNAL := Vector2i(640, 360)   # art bible, Section 8: 360 lines, 16:9
const UPSCALE := 3
const EYE := 1.6
const WALK_SPEED := 3.5
const LOOK_RATE := 0.0025

# Metres one repeat of each tile covers: its pixel size at 32 texels per metre.
const TILES := {
	"rubble": 3.0, "rubble_low": 3.0, "rubble_kept": 2.0, "dressed": 2.0, "paving": 2.0, "rock": 3.0,
	"mossground": 2.0, "earth": 3.0, "canopy": 2.0, "mosscap": 2.0, "bark": 1.0, "timber": 2.0, "water": 2.0,
}
const CARDS := ["leafcard", "leafcard2", "ivy", "ivy2", "mosshang", "grass", "fern", "lily", "mossblob", "earthblob", "flame"]

# Spring wood (art bible, Section 4): haze near and far, as display values.
const HAZE_NEAR := Vector3(0.722, 0.816, 0.784)   # #B8D0C8
const HAZE_FAR := Vector3(0.847, 0.910, 0.878)    # #D8E8E0

var viewport: SubViewport
var camera: Camera3D
var room: Room
var yaw := 0.0
var pitch := 0.0


func _ready() -> void:
	var shot_dir := ""
	var args := OS.get_cmdline_user_args()
	for i in args.size():
		if args[i] == "--shots" and i + 1 < args.size():
			shot_dir = args[i + 1]

	var holder := SubViewportContainer.new()
	holder.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	holder.set_anchors_preset(Control.PRESET_FULL_RECT)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(holder)
	viewport = SubViewport.new()
	viewport.msaa_3d = Viewport.MSAA_DISABLED
	viewport.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	holder.add_child(viewport)
	if shot_dir != "":
		viewport.size = INTERNAL
	else:
		holder.stretch = true
		holder.stretch_shrink = UPSCALE

	var world := Node3D.new()
	viewport.add_child(world)
	camera = Camera3D.new()
	camera.near = 0.1
	camera.far = 4000.0
	world.add_child(camera)
	camera.make_current()

	var started := Time.get_ticks_msec()
	var soup := Soup.new()
	room = Room.new(soup)
	room.build()

	# The bake asks the physics engine what blocks the light, then lets go of it.
	var body := StaticBody3D.new()
	var shape := ConcavePolygonShape3D.new()
	shape.backface_collision = true
	shape.set_faces(soup.occ)
	var holder_shape := CollisionShape3D.new()
	holder_shape.shape = shape
	body.add_child(holder_shape)
	for crown: Array in soup.occ_spheres:
		var ball := SphereShape3D.new()
		ball.radius = crown[1]
		var cs := CollisionShape3D.new()
		cs.shape = ball
		cs.position = crown[0]
		body.add_child(cs)
	world.add_child(body)
	await get_tree().physics_frame
	await get_tree().physics_frame
	var report := soup.bake(world.get_world_3d().direct_space_state)
	body.queue_free()

	var tris := soup.build_nodes(world, _materials())
	world.add_child(_sky())
	print("look test: %d triangles, %d light samples, built in %d ms" % [tris, report.points, Time.get_ticks_msec() - started])

	_go_to(0)
	if shot_dir != "":
		await _take_shots(shot_dir)
		get_tree().quit()
	else:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _texture(name: String, mipmaps: bool) -> ImageTexture:
	var image := Image.load_from_file(ProjectSettings.globalize_path("res://textures/%s.png" % name))
	if mipmaps:
		image.generate_mipmaps()
	return ImageTexture.create_from_image(image)


func _haze(mat: ShaderMaterial) -> void:
	mat.set_shader_parameter("haze_near_rgb", HAZE_NEAR)
	mat.set_shader_parameter("haze_far_rgb", HAZE_FAR)


func _materials() -> Dictionary:
	var baked: Shader = load("res://shaders/spatial_env_baked.gdshader")
	var cutout: Shader = load("res://shaders/spatial_env_cutout.gdshader")
	var out := {}
	for name: String in TILES:
		var mat := ShaderMaterial.new()
		mat.shader = baked
		mat.set_shader_parameter("tile_tex", _texture(name, true))
		mat.set_shader_parameter("tile_metres", TILES[name])
		_haze(mat)
		out[name] = mat
	for name: String in CARDS:
		var mat := ShaderMaterial.new()
		mat.shader = cutout
		mat.set_shader_parameter("card_tex", _texture(name, false))
		_haze(mat)
		out[name] = mat
	return out


func _sky() -> MeshInstance3D:
	var dome := SphereMesh.new()
	dome.radius = 1800.0
	dome.height = 3600.0
	dome.radial_segments = 24
	dome.rings = 12
	dome.flip_faces = true
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/spatial_env_sky.gdshader")
	mat.set_shader_parameter("sky_low_rgb", HAZE_FAR)
	var mi := MeshInstance3D.new()
	mi.mesh = dome
	mi.material_override = mat
	mi.name = "sky"
	return mi


func _go_to(index: int) -> void:
	var shot: Dictionary = room.shots[index]
	camera.position = shot.pos
	camera.fov = shot.fov
	camera.look_at(shot.look)
	yaw = camera.rotation.y
	pitch = camera.rotation.x


func _take_shots(dir: String) -> void:
	DirAccess.make_dir_recursive_absolute(dir)
	for i in room.shots.size():
		_go_to(i)
		for k in 3:
			await RenderingServer.frame_post_draw
		var image := viewport.get_texture().get_image()
		image.save_png(dir.path_join("%s_360.png" % room.shots[i].name))
		image.resize(INTERNAL.x * UPSCALE, INTERNAL.y * UPSCALE, Image.INTERPOLATE_NEAREST)
		image.save_png(dir.path_join("%s.png" % room.shots[i].name))
		print("saved ", room.shots[i].name)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		yaw -= event.relative.x * LOOK_RATE
		pitch = clampf(pitch - event.relative.y * LOOK_RATE, -1.4, 1.4)
		camera.rotation = Vector3(pitch, yaw, 0.0)
	elif event is InputEventKey and event.pressed:
		if event.keycode == KEY_ESCAPE:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		elif event.keycode >= KEY_1 and event.keycode <= KEY_5 and room != null:
			_go_to(event.keycode - KEY_1)
	elif event is InputEventMouseButton and event.pressed:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _process(delta: float) -> void:
	if camera == null or Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		return
	var move := Vector3.ZERO
	if Input.is_physical_key_pressed(KEY_W):
		move.z -= 1.0
	if Input.is_physical_key_pressed(KEY_S):
		move.z += 1.0
	if Input.is_physical_key_pressed(KEY_A):
		move.x -= 1.0
	if Input.is_physical_key_pressed(KEY_D):
		move.x += 1.0
	if move != Vector3.ZERO:
		var step := Basis(Vector3.UP, yaw) * move.normalized() * WALK_SPEED * delta
		camera.position += step
