# PROTOTYPE - NOT FOR PRODUCTION
# Spike for The Folded Kingdom. One question: can a surface that carries baked light, and takes
# nothing from the engine's lights, still take the shadow of a thing that moves?
# Run it once under each renderer; it takes its own pictures, measures them and quits.
extends Node3D

const SUN := Vector3(-0.42, 0.74, 0.52)
const SETTLE_FRAMES := 4
const OFF_BY := 12.0 / 255.0

var shot_dir := ""
var plain: ShaderMaterial
var shadowed: ShaderMaterial
var world_parts: Array[MeshInstance3D] = []
var mover: Node3D
var mover_parts: Array[MeshInstance3D] = []
var probe: MeshInstance3D
var images := {}


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	for i in args.size():
		if args[i] == "--shots" and i + 1 < args.size():
			shot_dir = args[i + 1]

	var tile := _tile()
	plain = ShaderMaterial.new()
	plain.shader = load("res://shaders/spatial_env_plain.gdshader")
	plain.set_shader_parameter("tile_tex", tile)
	shadowed = ShaderMaterial.new()
	shadowed.shader = load("res://shaders/spatial_env_shadowed.gdshader")
	shadowed.set_shader_parameter("tile_tex", tile)

	_add_world(_sheet(Vector3(-10, 0, -10), Vector3(20, 0, 0), Vector3(0, 0, 20), Vector3.UP))
	_add_world(_sheet(Vector3(-6, 0, -4), Vector3(12, 0, 0), Vector3(0, 4, 0), Vector3(0, 0, 1)))

	mover = Node3D.new()
	mover.position = Vector3(0.0, 0.0, -3.0)
	add_child(mover)
	var dark := StandardMaterial3D.new()
	dark.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	dark.albedo_color = Color(0.12, 0.1, 0.09)
	var body := CapsuleMesh.new()
	body.radius = 0.35
	body.height = 1.8
	_add_mover_part(body, Vector3(0.0, 0.9, 0.0), dark)
	var arm := BoxMesh.new()
	arm.size = Vector3(0.9, 0.16, 0.16)
	_add_mover_part(arm, Vector3(0.65, 1.55, 0.0), dark)

	var sun := DirectionalLight3D.new()
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance = 40.0
	add_child(sun)
	sun.look_at_from_position(SUN.normalized() * 30.0, Vector3.ZERO)

	var camera := Camera3D.new()
	add_child(camera)
	camera.look_at_from_position(Vector3(3.5, 3.0, 4.0), Vector3(0.3, 0.8, -3.0))
	camera.make_current()

	# A sheet close before the eye that says which renderer compiled its shader.
	probe = MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2(4.0, 4.0)
	probe.mesh = quad
	var asks := ShaderMaterial.new()
	asks.shader = load("res://shaders/spatial_fx_renderer.gdshader")
	probe.material_override = asks
	probe.position = Vector3(0.0, 0.0, -1.0)
	camera.add_child(probe)

	_run()


func _run() -> void:
	print("renderer: ", RenderingServer.get_current_rendering_method(), " on ", RenderingServer.get_video_adapter_name())
	await _shot("0_renderer_probe")
	var c: Color = images["0_renderer_probe"].get_pixel(480, 270)
	var named := "not answered"
	if c.r > 0.9 and c.g < 0.1 and c.b < 0.1:
		named = "Compatibility"
	elif c.g > 0.9 and c.r < 0.1 and c.b < 0.1:
		named = "Mobile"
	elif c.b > 0.9 and c.r < 0.1 and c.g < 0.1:
		named = "Forward+"
	print("the shader language names the renderer as: ", named, " (pixel ", c, ")")
	probe.visible = false

	# The same world four ways, nothing moving in it.
	_show_mover(false, false)
	for way in [["1_plain_as_is", plain, 0.0], ["2_plain_converted", plain, 1.0], ["3_shadowed_as_is", shadowed, 0.0], ["4_shadowed_converted", shadowed, 1.0]]:
		_dress(way[1], way[2])
		await _shot(way[0])
	for pair in [["1_plain_as_is", "3_shadowed_as_is"], ["1_plain_as_is", "4_shadowed_converted"], ["2_plain_converted", "3_shadowed_as_is"], ["2_plain_converted", "4_shadowed_converted"]]:
		var d := _differ(images[pair[0]], images[pair[1]])
		print("%s against %s: mean %.2f in 255, %.2f%% of pixels off by more than 12" % [pair[0], pair[1], d.mean, d.share])

	# The mover, casting and not casting, on each kind of surface.
	for way in [["plain_as_is", plain, 0.0], ["plain_converted", plain, 1.0], ["shadowed_as_is", shadowed, 0.0], ["shadowed_converted", shadowed, 1.0]]:
		_dress(way[1], way[2])
		_show_mover(true, false)
		await _shot("5_%s_mover_no_shadow" % way[0])
		_show_mover(true, true)
		await _shot("6_%s_mover_shadow" % way[0])
		var s := _shadow(images["5_%s_mover_no_shadow" % way[0]], images["6_%s_mover_shadow" % way[0]])
		print("%s: the shadow changes %d pixels (%.2f%%); they keep %.3f, %.3f, %.3f of red, green, blue on average; darkest %.3f" % [way[0], s.count, s.share, s.keep.x, s.keep.y, s.keep.z, s.least])
	get_tree().quit()


func _dress(material: ShaderMaterial, convert: float) -> void:
	material.set_shader_parameter("convert", convert)
	for part in world_parts:
		part.material_override = material


func _show_mover(shown: bool, casts: bool) -> void:
	mover.visible = shown
	for part in mover_parts:
		part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if casts else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _shot(shot_name: String) -> void:
	for i in SETTLE_FRAMES:
		await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	image.convert(Image.FORMAT_RGB8)
	images[shot_name] = image
	if shot_dir != "":
		image.save_png(shot_dir.path_join(shot_name + ".png"))


# Mean difference in 255 and the share of pixels with a channel off by more than 12.
func _differ(a: Image, b: Image) -> Dictionary:
	var total := 0.0
	var off := 0
	for y in a.get_height():
		for x in a.get_width():
			var p := a.get_pixel(x, y)
			var q := b.get_pixel(x, y)
			var dr := absf(p.r - q.r)
			var dg := absf(p.g - q.g)
			var db := absf(p.b - q.b)
			total += (dr + dg + db) / 3.0
			if maxf(dr, maxf(dg, db)) > OFF_BY:
				off += 1
	var n := float(a.get_width() * a.get_height())
	return {"mean": total / n * 255.0, "share": off / n * 100.0}


# Where the picture with the shadow differs from the picture without: how many pixels, and how
# much of each colour they keep.
func _shadow(without: Image, with_it: Image) -> Dictionary:
	var count := 0
	var keep := Vector3.ZERO
	var least := 1.0
	for y in without.get_height():
		for x in without.get_width():
			var p := without.get_pixel(x, y)
			var q := with_it.get_pixel(x, y)
			if maxf(absf(p.r - q.r), maxf(absf(p.g - q.g), absf(p.b - q.b))) > OFF_BY:
				count += 1
				var k := Vector3(q.r / maxf(p.r, 0.004), q.g / maxf(p.g, 0.004), q.b / maxf(p.b, 0.004))
				keep += k
				least = minf(least, minf(k.x, minf(k.y, k.z)))
	var n := float(without.get_width() * without.get_height())
	if count > 0:
		keep /= float(count)
	return {"count": count, "share": count / n * 100.0, "keep": keep, "least": least}


func _add_world(mesh: ArrayMesh) -> void:
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(part)
	world_parts.append(part)


func _add_mover_part(mesh: Mesh, at: Vector3, material: Material) -> void:
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.position = at
	part.material_override = material
	mover.add_child(part)
	mover_parts.append(part)


# A flat sheet cut every half metre, with a made-up baked light in its vertex colours.
func _sheet(corner: Vector3, along: Vector3, up: Vector3, normal: Vector3) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var na := int(along.length() * 2.0)
	var nu := int(up.length() * 2.0)
	for iu in nu:
		for ia in na:
			for c: Vector2i in [Vector2i(0, 0), Vector2i(0, 1), Vector2i(1, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)]:
				var a := float(ia + c.x) / na
				var u := float(iu + c.y) / nu
				var at := corner + along * a + up * u
				var light := 0.36 + 0.14 * sin(at.x * 0.6 + at.y) * cos(at.z * 0.45 + at.y * 0.7)
				st.set_color(Color(light * 1.04, light, light * 0.92, 0.0))
				st.set_uv(Vector2(along.length() * a, up.length() * u) / 2.0)
				st.set_normal(normal)
				st.add_vertex(at)
	return st.commit()


# A small tile of fixed noise, the same on every run.
func _tile() -> ImageTexture:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var image := Image.create(64, 64, false, Image.FORMAT_RGB8)
	for y in 64:
		for x in 64:
			var v := 0.42 + rng.randf() * 0.25
			image.set_pixel(x, y, Color(v, v * 0.97, v * 0.9))
	image.generate_mipmaps()
	return ImageTexture.create_from_image(image)
