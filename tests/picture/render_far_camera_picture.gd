## Period rendering story 034's picture test (ADR-0020 Validation 10 and Verification Required 3;
## ADR-0017 amendment 2026-12-14): the far camera drawn with the project's renderer and measured.
## (The story lists `tests/picture/render/far_camera_test.gd`; the picture runner globs only
## `tests/picture/*_picture.gd`, so the suite lives here.)
## Run: `bash tests/picture/run_picture.sh render_far_camera`.
## Checks:
##  1. A camera turning 3 degrees a frame for 60 frames: a far marker (wide, 5 km out, in the far
##     picture) and a world marker (narrow, 20 m out) set on one line stay on one line within 1 pixel
##     in every frame, read in the composed world picture's middle row.
##  2. V4's set-up in the far picture (two parallel tilted quads 2 m apart at 5 km, near 1,000 m): the
##     nearer shows over the whole overlap (share at least 0.995, printed to two places as 1.00).
extends SceneTree

const SETTLE: int = 4
const FORM_SHADER: String = "shader_type spatial;\nrender_mode unshaded;\nuniform vec3 c;\nvoid fragment() { ALBEDO = c; }\n"
const FRAMES: int = 60
const TURN_DEG: float = 3.0
const PAIR_STEP_DEG: float = 30.0

var _failures: Array[String] = []
var _checks: int = 0
var _rig: RenderRig = null
var _camera: Camera3D = null
var _sun: DirectionalLight3D = null


func _initialize() -> void:
	_run()


func _expect(ok: bool, message: String) -> void:
	_checks += 1
	if not ok:
		_failures.append(message)
		print("PICTURE FAIL ", message)


func _material(colour: Color) -> ShaderMaterial:
	var material: ShaderMaterial = ShaderMaterial.new()
	var shader: Shader = Shader.new()
	shader.code = FORM_SHADER
	material.shader = shader
	material.set_shader_parameter(&"c", Vector3(colour.r, colour.g, colour.b))
	return material


func _quad(transform: Transform3D, size: Vector2, colour: Color) -> MeshInstance3D:
	var mesh: QuadMesh = QuadMesh.new()
	mesh.size = size
	var instance: MeshInstance3D = MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = _material(colour)
	instance.transform = transform
	return instance


func _grab(viewport: SubViewport) -> Image:
	var image: Image = viewport.get_texture().get_image()
	image.convert(Image.FORMAT_RGBA8)
	return image


func _draw() -> void:
	for _i: int in SETTLE:
		await RenderingServer.frame_post_draw


func _run() -> void:
	_rig = RenderRig.new()
	_rig.set_up()
	root.add_child(_rig.viewport)
	_rig.viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	# The bridge's own camera (period-rendering story 007), moved through the rig's view.
	_rig.view.fov = 75.0
	_rig.viewport.add_child(_rig.bridge.party_view_node())
	_camera = _rig.bridge.party_view_node().get_child(0) as Camera3D
	_sun = DirectionalLight3D.new()
	var manifest: PlaceManifest = PlaceManifest.new()
	manifest.sun_direction = Vector3(0.3, 0.8, 0.2).normalized()
	manifest.shadow_keep = Color(0.3, 0.3, 0.3, 1.0)
	manifest.haze = HazeFigures.new()
	manifest.haze.reach = 125.0
	manifest.haze.curve = 1.15
	manifest.haze.most = 0.93
	manifest.haze.tone_span = Vector2(20.0, 260.0)
	manifest.haze.near_colour = Color(0.69, 0.715, 0.655)
	manifest.haze.far_colour = Color(0.83, 0.845, 0.79)
	manifest.view_far = 300.0
	manifest.far_near = 1000.0
	manifest.far_far = 8000.0
	_rig.place.held_manifest = manifest
	_rig.place.held_suns = [_sun] as Array[DirectionalLight3D]
	_rig.bridge._on_place_loaded(&"fixture")
	var clocks: ClockView = ClockView.new()
	var far: FarPicture = _rig.bridge.far_picture()

	# --- 1: marker pairs every 30 degrees on one line each, a far red and a world green -------------
	var world_sky: MeshInstance3D = MeshInstance3D.new()
	world_sky.mesh = FarPicture.dome_mesh()
	world_sky.scale = Vector3.ONE * 50.0
	world_sky.material_override = far.world_sky_material()
	_rig.viewport.add_child(world_sky)
	var pairs: Array[Node3D] = []
	for i: int in int(360.0 / PAIR_STEP_DEG):
		var basis: Basis = Basis(Vector3.UP, deg_to_rad(PAIR_STEP_DEG * i))
		var far_marker: MeshInstance3D = _quad(Transform3D(basis, basis * Vector3(0.0, 0.0, -5000.0)), Vector2(150.0, 6000.0), Color(1, 0, 0))
		var near_marker: MeshInstance3D = _quad(Transform3D(basis, basis * Vector3(0.0, 0.0, -20.0)), Vector2(0.3, 40.0), Color(0, 1, 0))
		far.forms_root().add_child(far_marker)
		_rig.viewport.add_child(near_marker)
		pairs.append(far_marker)
		pairs.append(near_marker)
	var worst: float = 0.0
	var measured: int = 0
	for frame: int in FRAMES:
		var yaw_deg: float = -90.0 + TURN_DEG * float(frame)
		# The view turns; `present` writes the world camera, then the far camera.
		_rig.view.pose.yaw = deg_to_rad(yaw_deg)
		_rig.bridge.present(clocks)
		await RenderingServer.frame_post_draw
		var image: Image = _grab(_rig.viewport)
		var offset: float = _pair_offset(image)
		if is_nan(offset):
			_expect(false, "frame %d: no marker pair found in the middle row" % frame)
			continue
		measured += 1
		worst = maxf(worst, absf(offset))
		if absf(offset) > 1.0:
			_expect(false, "frame %d (yaw %.0f): the far marker is %.2f px off the world marker" % [frame, yaw_deg, offset])
	print("PICTURE info: %d frames measured, the worst far-to-world offset %.2f px" % [measured, worst])
	_expect(measured == FRAMES, "only %d of %d frames measured" % [measured, FRAMES])
	_expect(worst <= 1.0, "the worst offset is %.2f px" % worst)

	# --- 2: V4 in the far picture --------------------------------------------------------------------
	for node: Node in pairs:
		node.visible = false
	world_sky.visible = false
	far.sky().visible = false
	_rig.view.pose.yaw = 0.0
	var tilt: Basis = Basis(Vector3.UP, deg_to_rad(50.0))
	var back: MeshInstance3D = _quad(Transform3D(tilt, Vector3(0.0, 0.0, -5002.0)), Vector2(1200.0, 1200.0), Color(0, 0, 1))
	var front: MeshInstance3D = _quad(Transform3D(tilt, Vector3(0.0, 0.0, -5000.0)), Vector2(1200.0, 1200.0), Color(1, 0, 0))
	far.forms_root().add_child(back)
	_rig.bridge.present(clocks)
	await _draw()
	var only_back: Image = _grab(far.viewport())
	far.forms_root().add_child(front)
	await _draw()
	var both: Image = _grab(far.viewport())
	var overlap: int = 0
	var red: int = 0
	for y: int in only_back.get_height():
		for x: int in only_back.get_width():
			var b: Color = only_back.get_pixel(x, y)
			if b.b > 0.9 and b.r < 0.1:
				overlap += 1
				var c: Color = both.get_pixel(x, y)
				if c.r > 0.9 and c.b < 0.1:
					red += 1
	var share: float = float(red) / maxf(1.0, float(overlap))
	print("PICTURE info: V4 at 5 km, 2 m apart, near %.0f: overlap %d px, nearer shows over %.3f" % [_rig.bridge.far_camera().near, overlap, share])
	_expect(overlap > 1000, "the quads barely overlap (%d px)" % overlap)
	_expect(share >= 0.995, "the nearer quad shows over %.3f of the overlap" % share)

	world_sky.free()
	for node: Node in pairs:
		node.free()
	_sun.free()
	await process_frame
	_rig.viewport.get_parent().remove_child(_rig.viewport)
	_rig.free_all()
	if _failures.is_empty():
		print("PICTURE PASS render_far_camera: %d checks, renderer %s" % [_checks, RenderingServer.get_current_rendering_method()])
		quit(0)
	else:
		print("PICTURE FAIL render_far_camera: %d of %d checks failed" % [_failures.size(), _checks])
		quit(1)


# The middle row's green centre less the centre of the red run that holds it (NAN when no pair stands
# nearest the middle). A red run broken by the green bar is one run: the world marker is in front.
func _pair_offset(image: Image) -> float:
	var y: int = image.get_height() / 2
	var width: int = image.get_width()
	var runs: Array[Vector2i] = []
	var start: int = -1
	for x: int in width + 1:
		var inside: bool = false
		if x < width:
			var c: Color = image.get_pixel(x, y)
			inside = (c.r > 0.8 and c.g < 0.3 and c.b < 0.3) or (c.g > 0.8 and c.r < 0.3 and c.b < 0.3)
		if inside and start < 0:
			start = x
		elif not inside and start >= 0:
			runs.append(Vector2i(start, x - 1))
			start = -1
	var best: Vector2i = Vector2i(-1, -1)
	var best_gap: float = 1e9
	for run: Vector2i in runs:
		var gap: float = absf(0.5 * float(run.x + run.y) - 0.5 * float(width))
		if gap < best_gap and run.y - run.x > 6:
			best_gap = gap
			best = run
	if best.x < 0:
		return NAN
	var gmin: int = 1 << 30
	var gmax: int = -1
	for x: int in range(best.x, best.y + 1):
		var c: Color = image.get_pixel(x, y)
		if c.g > 0.8 and c.r < 0.3 and c.b < 0.3:
			gmin = mini(gmin, x)
			gmax = maxi(gmax, x)
	if gmax < 0:
		return NAN
	return 0.5 * float(gmin + gmax) - 0.5 * float(best.x + best.y)
