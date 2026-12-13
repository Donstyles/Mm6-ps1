## Period rendering story 006's pictures (ADR-0002 Decision 8; TR-ui-001's world half, interface
## foundation AC-04: the world picture reaches all four edges, no bars). Builds `WorldDisplay` from
## the shipped render knobs and a `RenderBridge` sized from the real window, puts a plain test scene
## into `WorldViewport` (a grid one world pixel wide every 60 world pixels, a frame on the picture's
## own edges, a filled mark in each corner, a circle and a turned cube in the middle; no world
## shader; the pattern has no ground, so the cube drawn in 3D behind it and the viewport's clear
## colour show through), then resizes the window to each of the story's shapes and saves the window's picture
## after the frames settle, calling the bridge's `present` every frame as F6 would. Prints, per
## shape, the window, the viewport and the colour of each corner pixel. Run under a display (xvfb)
## with the project's renderer: see `.claude/docs/run-and-observe.md` and the story's Test Evidence.
extends Node

const OUT_DIR: String = "res://production/qa/evidence/period-rendering-story-006-world-picture-fills/"
const SETTLE_FRAMES: int = 12
## The shapes pictured, in order: the criterion's four plus 16:9.
const SHAPES: Array[Vector2i] = [Vector2i(1920, 1080), Vector2i(1440, 1080), Vector2i(2560, 1080),
		Vector2i(3840, 1080), Vector2i(1366, 768)]
const SHAPE_NAMES: Array[String] = ["16x9-1920x1080", "4x3-1440x1080", "64x27-2560x1080",
		"32x9-3840x1080", "laptop-1366x768"]


## The window's size as App's adapter reads it: the real window, asked each time.
class CaptureWindowSize:
	extends WindowSize

	var _window: Window

	func _init(window: Window) -> void:
		_window = window

	func pixels() -> Vector2i:
		return _window.size


## The test scene drawn into the world picture, in world-picture pixels; drawn again whenever the
## viewport's size changes.
class TestPattern:
	extends Node2D

	const STEP: int = 60
	const MARK: int = 24
	const GRID: Color = Color(0.45, 0.50, 0.55)
	const EDGE: Color = Color(1.0, 1.0, 1.0)
	const CORNERS: Array[Color] = [Color(1, 0, 0), Color(0, 1, 0), Color(0, 0.4, 1), Color(1, 1, 0)]

	var _drawn_for: Vector2i = Vector2i.ZERO

	func _process(_delta: float) -> void:
		var size_px: Vector2i = (get_viewport() as SubViewport).size
		if size_px != _drawn_for:
			_drawn_for = size_px
			queue_redraw()

	func _draw() -> void:
		var w: float = float(_drawn_for.x)
		var h: float = float(_drawn_for.y)
		var x: int = STEP
		while x < _drawn_for.x:
			draw_rect(Rect2(x, 0, 1, h), GRID)
			x += STEP
		var y: int = STEP
		while y < _drawn_for.y:
			draw_rect(Rect2(0, y, w, 1), GRID)
			y += STEP
		draw_rect(Rect2(0, 0, w, 2), EDGE)
		draw_rect(Rect2(0, h - 2, w, 2), EDGE)
		draw_rect(Rect2(0, 0, 2, h), EDGE)
		draw_rect(Rect2(w - 2, 0, 2, h), EDGE)
		draw_rect(Rect2(0, 0, MARK, MARK), CORNERS[0])
		draw_rect(Rect2(w - MARK, 0, MARK, MARK), CORNERS[1])
		draw_rect(Rect2(0, h - MARK, MARK, MARK), CORNERS[2])
		draw_rect(Rect2(w - MARK, h - MARK, MARK, MARK), CORNERS[3])
		draw_arc(Vector2(w * 0.5, h * 0.5), h * 0.4, 0.0, TAU, 96, EDGE, 2.0)


var _bridge: RenderBridge = null
var _display: WorldDisplay = null
var _clocks: ClockView = ClockView.new()


func _ready() -> void:
	_capture.call_deferred()


func _process(_delta: float) -> void:
	if _bridge != null:
		_bridge.present(_clocks)


func _capture() -> void:
	var services: Services = Services.new()
	services.log_sink = RecordingLogSink.new()
	services.logger = Log.new(services.log_sink)
	BootStages.new().stage_2(services, false)
	var knobs: RenderKnobs = services.data.knobs(&"render_knobs") as RenderKnobs
	_display = WorldDisplay.new()
	_display.setup(knobs)
	add_child(_display)
	_fill_world(_display.world_viewport())
	_bridge = RenderBridge.new(RecordingShaderGlobalWriter.new(), CaptureWindowSize.new(get_window()))
	_bridge.setup(knobs, FixedPartyView.new(), ViewKnobs.from_row(RenderRig.view_knob_values()),
			FakePlaceRenderView.new(), _display.world_viewport(), _display.world_picture(), 0,
			services.logger)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	print("CAPTURE method=%s world_lines=%d msaa=%d faults=%d" % [RenderingServer.get_current_rendering_method(),
			knobs.world_lines, knobs.msaa, (services.log_sink as RecordingLogSink).fault_count()])
	for i: int in SHAPES.size():
		get_window().size = SHAPES[i]
		for f: int in SETTLE_FRAMES:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var image: Image = get_viewport().get_texture().get_image()
		var file: String = "%02d-%s.png" % [i + 1, SHAPE_NAMES[i]]
		image.save_png(OUT_DIR + file)
		var last: Vector2i = Vector2i(image.get_width() - 1, image.get_height() - 1)
		print("CAPTURE %s window=%s image=%dx%d viewport=%s picture=%s corners TL=%s TR=%s BL=%s BR=%s" % [file,
				get_window().size, image.get_width(), image.get_height(), _display.world_viewport().size,
				_display.world_picture().get_global_rect(), _rgb(image, Vector2i(1, 1)),
				_rgb(image, Vector2i(last.x - 1, 1)), _rgb(image, Vector2i(1, last.y - 1)),
				_rgb(image, Vector2i(last.x - 1, last.y - 1))])
	_bridge.teardown()
	_bridge.free()
	_bridge = null
	_display.queue_free()
	await get_tree().process_frame
	get_tree().quit()


# The world: a camera looking at a turned cube, and the flat test pattern over it.
func _fill_world(viewport: SubViewport) -> void:
	var camera: Camera3D = Camera3D.new()
	camera.position = Vector3(0, 0, 4)
	viewport.add_child(camera)
	var cube: MeshInstance3D = MeshInstance3D.new()
	cube.mesh = BoxMesh.new()
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = Color(0.85, 0.55, 0.2)
	cube.material_override = material
	cube.rotation = Vector3(0.5, 0.7, 0.2)
	viewport.add_child(cube)
	var pattern: TestPattern = TestPattern.new()
	viewport.add_child(pattern)


func _rgb(image: Image, at: Vector2i) -> String:
	var c: Color = image.get_pixelv(at)
	return "%d,%d,%d" % [c.r8, c.g8, c.b8]
