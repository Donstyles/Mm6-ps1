## Period rendering story 035's picture test (ADR-0020 Decision 4, the art director's conditions 4 and
## 5; ADR-0002 amendment 2026-12-14 third): far forms drawn with the plain far shader
## (`spatial_env_far.gdshader`, `FarPicture.far_form_material()`) under the held place's air, measured
## in the composed frame (the world picture, its sky mesh showing the far picture at SCREEN_UV).
## Run: `bash tests/picture/run_picture.sh render_far_forms_one_air`. Retained stills go to
## `production/qa/evidence/period-rendering-story-035-far-forms-one-air/` only with `-- --stills`.
## Checks:
##  1. One form at 1,500 m drawn once in the world picture and once in the far picture: the same
##     value in both, within 1 percent a channel.
##  2. Land layers at 2, 3.5 and 5 km (and 5.3 km, near the reach's far end): each paler than the
##     nearer; each layer's haze share as measured within 0.005 of the one curve
##     (`HazeFormulas.haze_amount`, the art director's fixture table of story 035's evidence.md); none
##     past 92 percent, with `haze_most` 0.92 and again with `haze_most` 0.97 (the ceiling holds).
##  3. A landmark (pale stone) at 2 km differs from its layer by at least 10 percent of the value range; the last
##     land layer sits within 10 percent of the sky at the horizon, both read across the seam.
##  4. A far form at 350 m (nearer than 400 m) is drawn beside its source exterior; both drawn, the
##     outlines within 15 percent in area, and their values within 3 percent of the value range (one
##     air: both take the one curve's 0.608). The look is the art director's to sign (the stills).
extends SceneTree

const OUT_DIR: String = "res://production/qa/evidence/period-rendering-story-035-far-forms-one-air/"
const SETTLE: int = 4
## The held place's air: a lilac far tone, the world curve of an open-air place.
const HAZE_FAR: Color = Color(0.80, 0.78, 0.86)
const HAZE_NEAR: Color = Color(0.70, 0.72, 0.70)
const HAZE_REACH: float = 250.0
const HAZE_CURVE: float = 0.8
const VIEW_FAR: float = 2000.0
const FAR_NEAR: float = 1000.0
const FAR_FAR: float = 5500.0
## Land and landmark colours, as story 071's bake would write them (display values).
## The land is dark so one 8-bit step is about 0.006 of haze share (the 0.005 check needs it); the
## landmark is pale stone, lighter than its land, so it is the one shape in its band.
const LAND: Color = Color(0.16, 0.19, 0.13)
const LANDMARK: Color = Color(0.70, 0.66, 0.60)
const SKY: Color = Color(0.82, 0.81, 0.88)
## The layers: distance (m) and the top's elevation (degrees); each is sampled midway between its
## top and the nearer layer's.
const LAYERS: Array[Vector2] = [Vector2(2000.0, 2.0), Vector2(3500.0, 5.0), Vector2(5000.0, 8.0), Vector2(5300.0, 11.0)]
const LAYER_BOTTOM_DEG: float = -10.0
const FOV: float = 60.0
## The measured haze share against the one curve (the art director's 0.005).
const SHARE_TOLERANCE: float = 0.005
## The 350 m pair's largest value gap: the smallest layer step the art bible allows.
const PAIR_GAP_MAX: float = 0.03
## The art director's table (evidence.md): distance and haze at the fixture's figures.
const TABLE: Dictionary = {2000.0: 0.708, 3500.0: 0.799, 5000.0: 0.890, 5300.0: 0.908}
const SOURCE_SHADER: String = """shader_type spatial;
render_mode unshaded, cull_back;
#include "res://src/render/shaders/screen.gdshaderinc"
#include "res://src/render/shaders/env_haze.gdshaderinc"
uniform sampler2D tex : filter_linear_mipmap, repeat_enable;
uniform float tiles = 6.0;
void fragment() {
	float h;
	ALBEDO = to_screen(apply_haze(texture(tex, UV * tiles).rgb, length(VERTEX), h));
}
"""

var _failures: Array[String] = []
var _checks: int = 0
var _rig: RenderRig = null
var _camera: Camera3D = null
var _sun: DirectionalLight3D = null
var _clocks: ClockView = ClockView.new()
var _stills: Dictionary = {}


func _initialize() -> void:
	_run()


func _expect(ok: bool, message: String) -> void:
	_checks += 1
	if not ok:
		_failures.append(message)
		print("PICTURE FAIL ", message)


func _settle() -> void:
	for _i: int in SETTLE:
		await RenderingServer.frame_post_draw


func _grab(viewport: SubViewport) -> Image:
	var image: Image = viewport.get_texture().get_image()
	image.convert(Image.FORMAT_RGBA8)
	return image


# A mesh's first surface with every vertex coloured `colour` (a far form's baked colour).
func _coloured(mesh: PrimitiveMesh, colour: Color) -> ArrayMesh:
	var arrays: Array = mesh.get_mesh_arrays()
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var colours: PackedColorArray = PackedColorArray()
	colours.resize(vertices.size())
	colours.fill(colour)
	arrays[Mesh.ARRAY_COLOR] = colours
	var out: ArrayMesh = ArrayMesh.new()
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return out


func _far_form(mesh: PrimitiveMesh, colour: Color, where: Vector3) -> MeshInstance3D:
	var instance: MeshInstance3D = MeshInstance3D.new()
	instance.mesh = _coloured(mesh, colour)
	instance.material_override = _rig.bridge.far_picture().far_form_material()
	instance.position = where
	return instance


func _quad(size: Vector2) -> QuadMesh:
	var mesh: QuadMesh = QuadMesh.new()
	mesh.size = size
	return mesh


# A land layer `d` m off: a wall facing the eye from LAYER_BOTTOM_DEG up to `top_deg`, from x = -1.2 d
# to x = 0.25 d, so the right of the frame shows the sky down to the horizon.
func _layer(d: float, top_deg: float) -> MeshInstance3D:
	var top: float = d * tan(deg_to_rad(top_deg))
	var bottom: float = d * tan(deg_to_rad(LAYER_BOTTOM_DEG))
	var left: float = -1.2 * d
	var right: float = 0.25 * d
	return _far_form(_quad(Vector2(right - left, top - bottom)), LAND,
			Vector3((left + right) * 0.5, (top + bottom) * 0.5, -d))


# The row on the world picture of a point `deg` degrees above the horizon (camera level, keep height).
func _row(image: Image, deg: float) -> int:
	var half: float = image.get_height() * 0.5
	return roundi(half - half / tan(deg_to_rad(FOV * 0.5)) * tan(deg_to_rad(deg)))


func _col(image: Image, x_over_d: float) -> int:
	var half_h: float = image.get_height() * 0.5
	return roundi(image.get_width() * 0.5 + half_h / tan(deg_to_rad(FOV * 0.5)) * x_over_d)


# The mean colour of a rectangle.
func _mean(image: Image, rect: Rect2i) -> Color:
	var sum: Vector3 = Vector3.ZERO
	var n: int = 0
	for y: int in range(rect.position.y, rect.end.y):
		for x: int in range(rect.position.x, rect.end.x):
			var c: Color = image.get_pixel(x, y)
			sum += Vector3(c.r, c.g, c.b)
			n += 1
	sum /= float(maxi(n, 1))
	return Color(sum.x, sum.y, sum.z)


static func _luma(c: Color) -> float:
	return 0.299 * c.r + 0.587 * c.g + 0.114 * c.b


# The haze share a measured colour shows: how far it moved from `base` toward `air`, a channel's
# weight its own distance between the two.
static func _share(measured: Color, base: Color, air: Color) -> float:
	var num: float = 0.0
	var den: float = 0.0
	for i: int in 3:
		var span: float = air[i] - base[i]
		num += (measured[i] - base[i]) * span
		den += span * span
	return num / den


func _load_place(most: float) -> void:
	var manifest: PlaceManifest = PlaceManifest.new()
	manifest.sun_direction = Vector3(0.3, 0.8, 0.2).normalized()
	manifest.shadow_keep = Color(0.3, 0.3, 0.3, 1.0)
	manifest.haze = HazeFigures.new()
	manifest.haze.reach = HAZE_REACH
	manifest.haze.curve = HAZE_CURVE
	manifest.haze.most = most
	manifest.haze.tone_span = Vector2(20.0, 260.0)
	manifest.haze.near_colour = HAZE_NEAR
	manifest.haze.far_colour = HAZE_FAR
	manifest.view_far = VIEW_FAR
	manifest.far_near = FAR_NEAR
	manifest.far_far = FAR_FAR
	_rig.place.held_manifest = manifest
	_rig.place.held_suns = [_sun] as Array[DirectionalLight3D]
	_rig.bridge._on_place_loaded(&"fixture")
	_rig.bridge.present(_clocks)
	await _settle()


func _sky_texture() -> ImageTexture:
	var image: Image = Image.create(64, 32, false, Image.FORMAT_RGB8)
	image.fill(SKY)
	return ImageTexture.create_from_image(image)


# A masonry stand-in: two tones in 8 px blocks; its mean is what the far form is coloured.
func _masonry() -> ImageTexture:
	var image: Image = Image.create(64, 64, false, Image.FORMAT_RGB8)
	for y: int in 64:
		for x: int in 64:
			var light: bool = ((x / 8) + (y / 8)) % 2 == 0
			image.set_pixel(x, y, Color(0.55, 0.50, 0.44) if light else Color(0.35, 0.32, 0.28))
	image.generate_mipmaps()
	return ImageTexture.create_from_image(image)


func _run() -> void:
	_rig = RenderRig.new()
	_rig.set_up()
	root.add_child(_rig.viewport)
	_rig.viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	# The bridge's own camera (period-rendering story 007), moved through the rig's view.
	_rig.view.fov = FOV
	_rig.viewport.add_child(_rig.bridge.party_view_node())
	_camera = _rig.bridge.party_view_node().get_child(0) as Camera3D
	_sun = DirectionalLight3D.new()
	var far: FarPicture = _rig.bridge.far_picture()
	far.set_sky_texture(_sky_texture())
	var world_sky: MeshInstance3D = MeshInstance3D.new()
	world_sky.mesh = FarPicture.dome_mesh()
	world_sky.scale = Vector3.ONE * 50.0
	world_sky.material_override = far.world_sky_material()
	_rig.viewport.add_child(world_sky)
	await _load_place(0.92)

	# --- 1: one form, one distance, either picture ----------------------------------------------------
	var pair_mesh: QuadMesh = _quad(Vector2(200.0, 200.0))
	var pair_colour: Color = Color(0.30, 0.40, 0.25)
	var in_world: MeshInstance3D = _far_form(pair_mesh, pair_colour, Vector3(-300.0, 250.0, -1500.0))
	var in_far: MeshInstance3D = _far_form(pair_mesh, pair_colour, Vector3(300.0, 250.0, -1500.0))
	_rig.viewport.add_child(in_world)
	far.forms_root().add_child(in_far)
	_rig.bridge.present(_clocks)
	await _settle()
	var pair_image: Image = _grab(_rig.viewport)
	var row: int = _row(pair_image, rad_to_deg(atan(250.0 / 1500.0)))
	var left: Color = _mean(pair_image, Rect2i(_col(pair_image, -0.2) - 6, row - 6, 12, 12))
	var right: Color = _mean(pair_image, Rect2i(_col(pair_image, 0.2) - 6, row - 6, 12, 12))
	print("PICTURE info: 1,500 m form, world picture %.1f %.1f %.1f, far picture %.1f %.1f %.1f (in 255)" % [
			left.r * 255.0, left.g * 255.0, left.b * 255.0, right.r * 255.0, right.g * 255.0, right.b * 255.0])
	_expect(absf(left.r - pair_colour.r) > 0.05, "the 1,500 m form in the world picture took no haze (%s)" % left)
	for i: int in 3:
		_expect(absf(left[i] - right[i]) <= 0.01, "channel %d differs by %.2f in 255 between the two pictures" % [i, absf(left[i] - right[i]) * 255.0])
	_stills["one_form_both_pictures.png"] = pair_image
	in_world.visible = false
	in_far.visible = false

	# --- 2 and 3: land layers, a landmark, the sky at the horizon ---------------------------------------
	var layers: Array[MeshInstance3D] = []
	for layer: Vector2 in LAYERS:
		var instance: MeshInstance3D = _layer(layer.x, layer.y)
		far.forms_root().add_child(instance)
		layers.append(instance)
	var tower_top: float = 1990.0 * tan(deg_to_rad(4.0))
	var tower: MeshInstance3D = _far_form(_quad(Vector2(40.0, tower_top + 100.0)), LANDMARK,
			Vector3(-0.15 * 1990.0, (tower_top - 100.0) * 0.5, -1990.0))
	far.forms_root().add_child(tower)
	for most: float in [0.92, 0.97]:
		await _load_place(most)
		var image: Image = _grab(_rig.viewport)
		var shares: Array[float] = []
		var values: Array[float] = []
		var below: float = 0.0
		for layer: Vector2 in LAYERS:
			var mid: float = (below + layer.y) * 0.5
			var r: int = _row(image, mid)
			var c: Color = _mean(image, Rect2i(_col(image, -0.03) - 15, r - 2, 30, 5))
			var share: float = _share(c, LAND, HAZE_FAR)
			var dist: float = layer.x / cos(deg_to_rad(mid))
			var expected: float = HazeFormulas.haze_amount(dist, HAZE_REACH, HAZE_CURVE, most, FAR_FAR)
			print("PICTURE info: haze_most %.2f, layer %.0f m (pixel %.0f m): value %.4f, haze %.4f (curve %.4f, table %.3f)" % [most, layer.x, dist, _luma(c), share, expected, TABLE[layer.x]])
			_expect(absf(share - expected) <= SHARE_TOLERANCE, "layer %.0f m shows haze %.4f, the curve %.4f" % [layer.x, share, expected])
			_expect(share <= HazeFormulas.HAZE_CEILING + 0.01, "layer %.0f m shows haze %.3f, past 92 percent" % [layer.x, share])
			shares.append(share)
			values.append(_luma(c))
			below = layer.y
		for i: int in 2:
			_expect(values[i + 1] > values[i] + 1.0 / 255.0, "the %.0f m layer is not paler than the %.0f m one (%.4f, %.4f)" % [LAYERS[i + 1].x, LAYERS[i].x, values[i + 1], values[i]])
		_expect(values[3] >= values[2] - 0.5 / 255.0, "the 5.3 km layer is darker than the 5 km one")
		var steps: String = ""
		for i: int in 3:
			steps += " %.1f" % ((values[i + 1] - values[i]) * 100.0)
		print("PICTURE info: haze_most %.2f, value steps 2 to 3.5 to 5 to 5.3 km, percent of range:%s" % [most, steps])
		# The landmark against its layer, at 1 degree (inside the 2 km band).
		var landmark_row: int = _row(image, 1.0)
		var landmark: Color = _mean(image, Rect2i(_col(image, -0.15) - 3, landmark_row - 2, 6, 5))
		var its_layer: Color = _mean(image, Rect2i(_col(image, -0.03) - 15, landmark_row - 2, 30, 5))
		var landmark_gap: float = absf(_luma(its_layer) - _luma(landmark))
		print("PICTURE info: haze_most %.2f, landmark at 2 km value %.4f, its layer %.4f, gap %.1f percent" % [most, _luma(landmark), _luma(its_layer), landmark_gap * 100.0])
		_expect(landmark_gap >= 0.10, "the landmark is %.1f percent of the value range from its layer, under 10" % (landmark_gap * 100.0))
		# The last land layer against the sky at the horizon, right of the layers (the sky to the ground).
		var horizon_sky: Color = _mean(image, Rect2i(_col(image, 0.6) - 10, _row(image, 0.3) - 1, 20, 2))
		var last_gap: float = absf(_luma(horizon_sky) - values[3])
		print("PICTURE info: haze_most %.2f, sky at the horizon %.4f, last land layer %.4f, gap %.1f percent" % [most, _luma(horizon_sky), values[3], last_gap * 100.0])
		_expect(last_gap <= 0.10, "the last land layer is %.1f percent of the value range from the sky at the horizon" % (last_gap * 100.0))
		_stills["layers_haze_most_%d.png" % roundi(most * 100.0)] = image
	for instance: MeshInstance3D in layers:
		instance.visible = false
	tower.visible = false
	await _load_place(0.92)

	# --- 4: nearer than 400 m, beside its source exterior ----------------------------------------------
	var source_material: ShaderMaterial = ShaderMaterial.new()
	var source_shader: Shader = Shader.new()
	source_shader.code = SOURCE_SHADER
	source_material.shader = source_shader
	source_material.set_shader_parameter(&"tex", _masonry())
	var body: BoxMesh = BoxMesh.new()
	body.size = Vector3(30.0, 18.0, 20.0)
	var keep_tower: BoxMesh = BoxMesh.new()
	keep_tower.size = Vector3(9.0, 40.0, 9.0)
	var mean: Color = Color(0.45, 0.41, 0.36)
	var source_root: Node3D = Node3D.new()
	var form_root: Node3D = Node3D.new()
	source_root.position = Vector3(-28.0, -12.0, -350.0)
	form_root.position = Vector3(28.0, -12.0, -350.0)
	for part: Array in [[body, Vector3(0.0, 9.0, 0.0)], [keep_tower, Vector3(10.0, 20.0, 0.0)]]:
		var source_part: MeshInstance3D = MeshInstance3D.new()
		source_part.mesh = part[0]
		source_part.material_override = source_material
		source_part.position = part[1]
		source_root.add_child(source_part)
		form_root.add_child(_far_form(part[0], mean, part[1]))
	_rig.viewport.add_child(source_root)
	_rig.viewport.add_child(form_root)
	_rig.bridge.present(_clocks)
	await _settle()
	var near_image: Image = _grab(_rig.viewport)
	var half: int = near_image.get_width() / 2
	var source_px: int = _shape_pixels(near_image, Rect2i(0, 0, half, near_image.get_height()))
	var form_px: int = _shape_pixels(near_image, Rect2i(half, 0, half, near_image.get_height()))
	var source_mean: Color = _shape_mean(near_image, Rect2i(0, 0, half, near_image.get_height()))
	var form_mean: Color = _shape_mean(near_image, Rect2i(half, 0, half, near_image.get_height()))
	print("PICTURE info: 350 m source exterior %d px, value %.4f; its far form %d px, value %.4f; gap %.1f percent" % [
			source_px, _luma(source_mean), form_px, _luma(form_mean), absf(_luma(source_mean) - _luma(form_mean)) * 100.0])
	_expect(source_px > 200 and form_px > 200, "the 350 m pair did not both draw (%d, %d px)" % [source_px, form_px])
	_expect(absf(float(source_px - form_px)) <= 0.15 * float(maxi(source_px, 1)), "the far form's outline differs from its source's by more than 15 percent (%d, %d px)" % [source_px, form_px])
	var pair_gap: float = absf(_luma(source_mean) - _luma(form_mean))
	_expect(pair_gap <= PAIR_GAP_MAX, "the 350 m far form is %.1f percent of the value range from its source exterior, over 3" % (pair_gap * 100.0))
	_stills["near_350m_source_beside_far_form.png"] = near_image

	if OS.get_cmdline_user_args().has("--stills"):
		_save_stills()

	# The world picture's materials read the haze globals: free them before the bridge removes them.
	for node: Node3D in [in_world, source_root, form_root, world_sky]:
		_rig.viewport.remove_child(node)
		node.free()
	source_material = null
	_sun.free()
	await process_frame
	_rig.viewport.get_parent().remove_child(_rig.viewport)
	_rig.free_all()
	if _failures.is_empty():
		print("PICTURE PASS render_far_forms_one_air: %d checks, renderer %s" % [_checks, RenderingServer.get_current_rendering_method()])
		quit(0)
	else:
		print("PICTURE FAIL render_far_forms_one_air: %d of %d checks failed" % [_failures.size(), _checks])
		quit(1)


# Pixels in `rect` more than 12 steps from the sky at their own row's left or right edge.
func _shape_pixels(image: Image, rect: Rect2i) -> int:
	var n: int = 0
	for y: int in range(rect.position.y, rect.end.y):
		var sky: Color = image.get_pixel(rect.position.x, y)
		for x: int in range(rect.position.x, rect.end.x):
			if _differs(image.get_pixel(x, y), sky):
				n += 1
	return n


func _shape_mean(image: Image, rect: Rect2i) -> Color:
	var sum: Vector3 = Vector3.ZERO
	var n: int = 0
	for y: int in range(rect.position.y, rect.end.y):
		var sky: Color = image.get_pixel(rect.position.x, y)
		for x: int in range(rect.position.x, rect.end.x):
			var c: Color = image.get_pixel(x, y)
			if _differs(c, sky):
				sum += Vector3(c.r, c.g, c.b)
				n += 1
	sum /= float(maxi(n, 1))
	return Color(sum.x, sum.y, sum.z)


static func _differs(a: Color, b: Color) -> bool:
	return absf(a.r - b.r) * 255.0 > 12.0 or absf(a.g - b.g) * 255.0 > 12.0 or absf(a.b - b.b) * 255.0 > 12.0


func _save_stills() -> void:
	var out_dir: String = ProjectSettings.globalize_path(OUT_DIR)
	DirAccess.make_dir_recursive_absolute(out_dir)
	for still_name: String in _stills:
		(_stills[still_name] as Image).save_png(out_dir.path_join(still_name))
	var file: FileAccess = FileAccess.open(out_dir.path_join("stamp.txt"), FileAccess.WRITE)
	file.store_string("Story 035 stills. Godot %s, %s, adapter %s, written %s.\n" % [
			Engine.get_version_info()["string"], RenderingServer.get_current_rendering_method(),
			RenderingServer.get_video_adapter_name(), Time.get_datetime_string_from_system()]
			+ "Air: haze reach %.0f m, curve %.2f, far tone %s, haze end (far_far) %.0f m, view_far %.0f m. One curve (art bible Section 2, One air, one curve): near curve to the 0.60 knee at %.1f m, even climb to 0.92 at the haze end.\n" % [HAZE_REACH, HAZE_CURVE, HAZE_FAR, FAR_FAR, VIEW_FAR, HazeFormulas.knee_distance(HAZE_REACH, HAZE_CURVE, 0.92)]
			+ "one_form_both_pictures.png: one far form at 1,500 m drawn in the world picture (left) and in the far picture (right).\n"
			+ "layers_haze_most_92.png, layers_haze_most_97.png: land layers at 2, 3.5, 5 and 5.3 km, a pale stone landmark at 2 km, the sky to the horizon at the right; haze_most 0.92 and 0.97 (the ceiling holds at 0.92).\n"
			+ "near_350m_source_beside_far_form.png: a keep at 350 m: its source exterior (left, textured, a world surface) beside its far form (right, its texture's mean, the far shader), one curve.\n")
	file.close()
