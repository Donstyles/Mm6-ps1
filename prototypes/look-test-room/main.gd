# PROTOTYPE - NOT FOR PRODUCTION
# Look test: builds the place, bakes its light, and shows it as a soft picture: 540 lines,
# smoothed, scaled up with linear filtering (second pass, after the owner's word of
# 2026-12-08: "a bit more fidelity ... mushy rather than pixelated").
# Fourth pass (the owner's "More references", 2026-12-12): sun flecks under the leaves and a
# ball of lit air before the gate; both are set up here and drawn by the shaders.
# Fifth pass (the owner's words of 2026-12-12: "a vague comic like feel"; "the flat bottom
# ivy decal doesnt work when its not touching the ground"): a warm grey air in place of the
# mint one, and ivy clumps that are ragged on every side for the patches up a wall.
# Sixth pass (the owner's environment references of 2026-12-12): a second place, a gorge
# with a high bridge (gorge.gd). `--place gorge` builds it in place of the court.
# Run with `-- --shots <folder>` to save the fixed views as PNG files and quit. Add `--bare`
# to leave the leaf sprays out and save two views from straight above as well: that shows
# the baked light on the ground, which the crowns otherwise hide.
# Otherwise walk: W A S D, mouse to look, the number keys jump to the fixed views, Esc frees
# the mouse.
extends Control

const Soup := preload("res://soup.gd")
const Room := preload("res://room.gd")
const Gorge := preload("res://gorge.gd")

const INTERNAL := Vector2i(960, 540)   # the picture the game would draw: 540 lines, 16:9
const UPSCALE := 2                      # how much it is stretched to fill a 1920x1080 window
const SHOT_SUPER := 2                   # saved views are drawn this much larger, then averaged down
const EYE := 1.6
const WALK_SPEED := 3.5
const LOOK_RATE := 0.0025

# Plain surfaces: metres one repeat of the tile covers.
const TILES := {"rubble_kept": 6.0, "dressed": 2.0, "canopy": 9.0, "bark": 1.5, "timber": 1.6, "cloth": 1.0}
# Blended surfaces: base tile, first overlay, second overlay, the metres each covers, how much
# the base tile's joints pull the first overlay in, and (if given) how soft its edge is.
const BLENDS := {
	"ground": [["paving", "grassground", "earth"], Vector3(2.6, 3.2, 3.0), 0.9],
	"wall": [["rubble", "moss", "moss"], Vector3(3.0, 2.0, 2.0), 1.1],
	"rock": [["rock", "moss", "moss"], Vector3(4.0, 2.0, 2.0), 0.7],
	# The gorge: a bedded cliff and the stream's bed. Both end in the same grass, so the two
	# meet each other and the ground above without an edge.
	"cliff": [["cliff", "moss", "grassground"], Vector3(7.0, 2.2, 3.2), 1.5, 0.3],
	"bed": [["rock", "moss", "grassground"], Vector3(4.0, 2.0, 3.2), 0.7],
}
const CARDS := ["ivy", "ivy2", "ivyfree", "ivyfree2", "ivyfree3", "mosshang", "grass", "fern", "lily"]
# Leaf sprays that face the eye: material name, texture, and whether it is read with mipmaps.
const SPRAYS := {"spray": ["leafcard", false], "spray2": ["leafcard2", false], "mass": ["leafmass", true]}
const GLOWS := ["flame", "glow"]

# Spring wood: haze near and far, as display values. Fifth pass: a warm grey. (The art
# bible's mint pair, #B8D0C8 and #D8E8E0, laid a clean green-blue wash over everything.)
const HAZE_NEAR := Vector3(0.690, 0.715, 0.655)   # #B0B6A7
const HAZE_FAR := Vector3(0.830, 0.845, 0.790)    # #D4D7C9

var viewport: SubViewport
var camera: Camera3D
var room: RefCounted                   # the place: a Room or a Gorge
var _dapple: ImageTexture
var yaw := 0.0
var pitch := 0.0


func _ready() -> void:
	var shot_dir := ""
	var bare := false
	var place := "court"
	var export_path := ""
	var load_path := ""
	var layout_path := ""
	var args := OS.get_cmdline_user_args()
	for i in args.size():
		if args[i] == "--shots" and i + 1 < args.size():
			shot_dir = args[i + 1]
		elif args[i] == "--place" and i + 1 < args.size():
			place = args[i + 1]
		elif args[i] == "--bare":
			bare = true
		elif args[i] == "--export" and i + 1 < args.size():
			export_path = args[i + 1]
		elif args[i] == "--load" and i + 1 < args.size():
			load_path = args[i + 1]
		elif args[i] == "--layout" and i + 1 < args.size():
			layout_path = args[i + 1]

	var holder := SubViewportContainer.new()
	holder.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	holder.set_anchors_preset(Control.PRESET_FULL_RECT)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(holder)
	viewport = SubViewport.new()
	viewport.msaa_3d = Viewport.MSAA_4X
	viewport.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	holder.add_child(viewport)
	if shot_dir != "":
		viewport.size = INTERNAL * SHOT_SUPER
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

	if load_path != "":
		# The place as it was saved by --export: no building, no baking.
		var t0 := Time.get_ticks_msec()
		var packed := load(load_path) as PackedScene
		var t1 := Time.get_ticks_msec()
		world.add_child(packed.instantiate())
		print("load test: loaded in %d ms, instanced in %d ms" % [t1 - t0, Time.get_ticks_msec() - t1])
		# The views still come from the place's own list; the throwaway soup is never baked.
		room = Gorge.new(Soup.new()) if place == "gorge" else Room.new(Soup.new())
		if layout_path != "" and place == "gorge":
			room.anchors = _read_layout(layout_path)
		room.build()
	else:
		var started := Time.get_ticks_msec()
		var soup := Soup.new()
		for name: String in TILES.keys() + BLENDS.keys() + CARDS:
			soup.flecked[name] = true
		room = Gorge.new(soup) if place == "gorge" else Room.new(soup)
		if layout_path != "" and place == "gorge":
			room.anchors = _read_layout(layout_path)
		room.build()
		if bare:
			room.shots.append_array(room.bare_shots)

		# The bake asks the physics engine what blocks the light, then lets go of it.
		var body := StaticBody3D.new()
		var shape := ConcavePolygonShape3D.new()
		shape.backface_collision = true
		shape.set_faces(soup.occ)
		var holder_shape := CollisionShape3D.new()
		holder_shape.shape = shape
		body.add_child(holder_shape)
		world.add_child(body)
		# The crowns are a body of their own, so the bake can tell leaf shade from stone shade.
		var crowns := StaticBody3D.new()
		for crown: Array in soup.occ_spheres:
			var ball := SphereShape3D.new()
			ball.radius = crown[1]
			var cs := CollisionShape3D.new()
			cs.shape = ball
			cs.position = crown[0]
			crowns.add_child(cs)
		world.add_child(crowns)
		await get_tree().physics_frame
		await get_tree().physics_frame
		var report := soup.bake(world.get_world_3d().direct_space_state, crowns.get_instance_id())
		# Let go of them now and not at the end of the frame: a place saved by --export in this
		# same frame would otherwise carry both bodies and every shape in them.
		world.remove_child(body)
		body.free()
		world.remove_child(crowns)
		crowns.free()

		var tris := soup.build_nodes(world, _materials())
		world.add_child(_sky())
		if bare:
			for name: String in SPRAYS:
				var leaves := world.get_node_or_null(name)
				if leaves != null:
					leaves.visible = false
		print("look test: %d triangles, %d light samples, built in %d ms" % [tris, report.points, Time.get_ticks_msec() - started])

		if export_path != "":
			_export(world, export_path)
			get_tree().quit()
			return

	_go_to(0)
	if shot_dir != "":
		await _take_shots(shot_dir)
		get_tree().quit()
	else:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


# Saves everything in the world but the camera as one binary scene, and says how big it is.
# A layout is an ordinary scene a person edits in the Godot editor: each Node3D under its root
# is a mark, and its name says what stands there. Only where each mark is gets read.
func _read_layout(path: String) -> Dictionary:
	var marks := {}
	var packed := load(path) as PackedScene
	if packed == null:
		push_error("layout: cannot load " + path)
		return marks
	var root := packed.instantiate()
	for child in root.get_children():
		if child is Node3D:
			marks[String(child.name)] = (child as Node3D).position
	root.free()
	print("layout: %d marks from %s" % [marks.size(), path])
	return marks


func _export(world: Node3D, path: String) -> void:
	var holder_node := Node3D.new()
	holder_node.name = "Place"
	for child in world.get_children():
		if child != camera:
			child.reparent(holder_node, false)
	_own(holder_node, holder_node)
	var packed := PackedScene.new()
	packed.pack(holder_node)
	var err := ResourceSaver.save(packed, path)
	print("export test: saved %s (error %d), %.1f MB" % [path, err, FileAccess.get_file_as_bytes(path).size() / 1048576.0])


func _own(node: Node, owner_node: Node) -> void:
	for child in node.get_children():
		child.owner = owner_node
		_own(child, owner_node)


func _texture(name: String, mipmaps: bool, ext: String = "png") -> ImageTexture:
	var image := Image.load_from_file(ProjectSettings.globalize_path("res://textures/%s.%s" % [name, ext]))
	if mipmaps:
		image.generate_mipmaps()
	return ImageTexture.create_from_image(image)


func _haze(mat: ShaderMaterial) -> void:
	# A place may bring its own air: {near, far} haze tones, and low mist {top, depth, reach, most}.
	var own = room.get("haze")
	mat.set_shader_parameter("haze_near_rgb", own.near if own != null else HAZE_NEAR)
	mat.set_shader_parameter("haze_far_rgb", own.far if own != null else HAZE_FAR)
	var mist = room.get("mist")
	if mist != null:
		mat.set_shader_parameter("mist_top", mist.top)
		mat.set_shader_parameter("mist_depth", mist.depth)
		mat.set_shader_parameter("mist_reach", mist.reach)
		mat.set_shader_parameter("mist_most", mist.most)
	var air: Dictionary = room.lit_air
	var at: Vector3 = air.at
	mat.set_shader_parameter("air_at", Vector4(at.x, at.y, at.z, air.radius))
	mat.set_shader_parameter("air_rgb", air.rgb)
	mat.set_shader_parameter("air_gain", air.gain)
	mat.set_shader_parameter("air_most", air.most)


# Sun flecks for the surfaces the bake lights: where to find the sun, and the pattern.
func _flecks(mat: ShaderMaterial) -> void:
	if _dapple == null:
		_dapple = ImageTexture.create_from_image(_dapple_image())
	mat.set_shader_parameter("dapple_tex", _dapple)
	mat.set_shader_parameter("sun_dir", room.s.sun)


# The fleck pattern, made here and not kept as a file: it is light, not a surface. Red holds
# soft spots of several sizes and shapes, gathered in clusters and run together where they
# overlap, the way the gaps between leaves throw images of the sun that merge on the ground.
# (Spots kept apart, each a clean disc, read as a pattern of bubbles: first try, thrown out.)
# Green holds slow noise that says where there are no gaps at all. It repeats without a seam.
func _dapple_image() -> Image:
	var side := 256
	var dice := RandomNumberGenerator.new()
	dice.seed = 7741
	var spots := PackedFloat32Array()
	spots.resize(side * side)
	var hubs: Array[Vector2] = []
	for i in 9:
		hubs.append(Vector2(dice.randf(), dice.randf()) * side)
	for i in 250:
		var c := Vector2(dice.randf(), dice.randf()) * side
		if i % 5 != 0:
			var a := dice.randf() * TAU
			c = hubs[i % hubs.size()] + Vector2(cos(a), sin(a)) * pow(dice.randf(), 0.7) * 38.0
		var r := lerpf(5.0, 23.0, pow(dice.randf(), 1.5))
		var gain := dice.randf_range(0.55, 1.0)
		var squash := dice.randf_range(0.6, 1.0)
		var turn := dice.randf() * PI
		var reach := int(ceil(r)) + 1
		for dy in range(-reach, reach + 1):
			for dx in range(-reach, reach + 1):
				var px := floori(c.x) + dx
				var py := floori(c.y) + dy
				var o := Vector2(px + 0.5 - c.x, py + 0.5 - c.y).rotated(turn)
				var d := Vector2(o.x, o.y / squash).length()
				var at := posmod(py, side) * side + posmod(px, side)
				spots[at] += (1.0 - smoothstep(0.0, r, d)) * gain
	var slow := FastNoiseLite.new()
	slow.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	slow.seed = 61
	slow.frequency = 1.0 / 70.0
	slow.fractal_octaves = 1
	var gaps := slow.get_seamless_image(side, side, false, false, 0.3)
	var image := Image.create(side, side, false, Image.FORMAT_RGB8)
	for y in side:
		for x in side:
			image.set_pixel(x, y, Color(smoothstep(0.27, 1.05, spots[y * side + x]), gaps.get_pixel(x, y).r, 0.0))
	return image


func _materials() -> Dictionary:
	var baked: Shader = load("res://shaders/spatial_env_baked.gdshader")
	var blend: Shader = load("res://shaders/spatial_env_blend.gdshader")
	var cutout: Shader = load("res://shaders/spatial_env_cutout.gdshader")
	var glow: Shader = load("res://shaders/spatial_fx_glow.gdshader")
	var out := {}
	var loaded := {}
	for name: String in BLENDS:
		var spec: Array = BLENDS[name]
		var mat := ShaderMaterial.new()
		mat.shader = blend
		var slots := ["base_tex", "over_tex", "second_tex"]
		for i in 3:
			var tile: String = spec[0][i]
			if not loaded.has(tile):
				loaded[tile] = _texture(tile, true)
			mat.set_shader_parameter(slots[i], loaded[tile])
		mat.set_shader_parameter("tile_metres", spec[1])
		mat.set_shader_parameter("joint_pull", spec[2])
		if spec.size() > 3:
			mat.set_shader_parameter("blend_soft", spec[3])
		_haze(mat)
		_flecks(mat)
		out[name] = mat
	var spray: Shader = load("res://shaders/spatial_env_sprite.gdshader")
	for name: String in SPRAYS:
		var mat := ShaderMaterial.new()
		mat.shader = spray
		mat.set_shader_parameter("card_tex", _texture(SPRAYS[name][0], SPRAYS[name][1]))
		mat.set_shader_parameter("cut_threshold", 0.42 if SPRAYS[name][1] else 0.5)
		_haze(mat)
		out[name] = mat
	for name: String in GLOWS:
		var mat := ShaderMaterial.new()
		mat.shader = glow
		mat.set_shader_parameter("glow_tex", _texture(name, false))
		_haze(mat)
		out[name] = mat
	var water := ShaderMaterial.new()
	water.shader = load("res://shaders/spatial_env_water.gdshader")
	water.set_shader_parameter("water_tex", _texture("water", true))
	_haze(water)
	out["water"] = water
	var falling := ShaderMaterial.new()
	falling.shader = load("res://shaders/spatial_env_fall.gdshader")
	falling.set_shader_parameter("fall_tex", _texture("fall", true))
	_haze(falling)
	out["fall"] = falling
	for name: String in TILES:
		var mat := ShaderMaterial.new()
		mat.shader = baked
		mat.set_shader_parameter("tile_tex", _texture(name, true))
		mat.set_shader_parameter("tile_metres", TILES[name])
		_haze(mat)
		_flecks(mat)
		out[name] = mat
	for name: String in CARDS:
		var mat := ShaderMaterial.new()
		mat.shader = cutout
		mat.set_shader_parameter("card_tex", _texture(name, false))
		_haze(mat)
		_flecks(mat)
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
	mat.set_shader_parameter("sky_tex", _texture("sky", false, "jpg"))
	_haze(mat)
	var mi := MeshInstance3D.new()
	mi.mesh = dome
	mi.material_override = mat
	mi.name = "sky"
	return mi


func _go_to(index: int) -> void:
	var shot: Dictionary = room.shots[index]
	camera.position = shot.pos
	if shot.has("ortho"):
		# A map view: straight down, north at the top of the picture.
		camera.projection = Camera3D.PROJECTION_ORTHOGONAL
		camera.size = shot.ortho
		camera.look_at(shot.pos + Vector3.DOWN, Vector3(0, 0, -1))
	else:
		camera.projection = Camera3D.PROJECTION_PERSPECTIVE
		camera.fov = shot.fov
		camera.look_at(shot.look)
	yaw = camera.rotation.y
	pitch = camera.rotation.x


func _take_shots(dir: String) -> void:
	DirAccess.make_dir_recursive_absolute(dir)
	for i in room.shots.size():
		_go_to(i)
		var hide_leaves: bool = room.shots[i].get("bare", false)
		if hide_leaves:
			_show_leaves(false)
		for k in 3:
			await RenderingServer.frame_post_draw
		var image := viewport.get_texture().get_image()
		image.convert(Image.FORMAT_RGB8)
		if hide_leaves:
			_show_leaves(true)
		if room.shots[i].has("ortho"):
			# A map is kept at the size it was drawn, so a grid can be laid over it.
			image.save_png(dir.path_join("%s.png" % room.shots[i].name))
			print("saved ", room.shots[i].name)
			continue
		image.resize(INTERNAL.x, INTERNAL.y, Image.INTERPOLATE_LANCZOS)
		image.save_png(dir.path_join("%s_540.png" % room.shots[i].name))
		image.resize(INTERNAL.x * UPSCALE, INTERNAL.y * UPSCALE, Image.INTERPOLATE_CUBIC)
		image.save_png(dir.path_join("%s.png" % room.shots[i].name))
		print("saved ", room.shots[i].name)


func _show_leaves(shown: bool) -> void:
	for name: String in SPRAYS:
		var leaves := camera.get_parent().get_node_or_null(name)
		if leaves != null:
			leaves.visible = shown


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		yaw -= event.relative.x * LOOK_RATE
		pitch = clampf(pitch - event.relative.y * LOOK_RATE, -1.4, 1.4)
		camera.rotation = Vector3(pitch, yaw, 0.0)
	elif event is InputEventKey and event.pressed:
		if event.keycode == KEY_ESCAPE:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		elif room != null and event.keycode >= KEY_1 and event.keycode - KEY_1 < room.shots.size():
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
		camera.position.y = room.ground_h(camera.position.x, camera.position.z) + EYE
