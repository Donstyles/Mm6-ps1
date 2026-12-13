## Period rendering story 006 (ADR-0002 Decision 8 and Key Interfaces; ADR-0011 Decision 1;
## TR-ui-001's world half): `WorldDisplay` is a `CanvasLayer` at layer 0 holding `WorldViewport`
## (a `SubViewport`, `world_lines` high and as wide as the window's shape asks, rounded, never
## capped, multisampled by the `msaa` knob with no other anti-aliasing) and the `TextureRect` that
## draws it across the whole window with linear filtering. `RenderBridge.setup` sizes the viewport,
## and the bridge sizes it again in the frame it finds the window resized. The window's size comes
## through a `FixedWindowSize`; the test also resizes the (headless) root window, so the picture's
## own rect is the window's (probed on 4.7.2: a full-rect `Control` under a `CanvasLayer` follows a
## root resize in the same call).
extends "res://tests/support/test_case.gd"

## The window of the first criterion.
const WINDOW_16_9: Vector2i = Vector2i(1920, 1080)
## The second criterion's windows and the viewport width each asks for (window width x 540 /
## window height, rounded; 4:3, 64:27, 32:9 and the 1366 by 768 laptop).
const RESIZES: Array[Vector2i] = [Vector2i(1440, 1080), Vector2i(2560, 1080), Vector2i(3840, 1080),
		Vector2i(1366, 768)]
const RESIZE_WIDTHS: Array[int] = [720, 1280, 1920, 960]

var _display: WorldDisplay = null
var _bridge: RenderBridge = null
var _window: FixedWindowSize = null
var _sink: RecordingLogSink = null
var _root_size: Vector2i = Vector2i.ZERO


func before_each() -> void:
	_root_size = scene_root.get_tree().root.size


func after_each() -> void:
	if _bridge != null:
		_bridge.teardown()
		_bridge.free()
		_bridge = null
	if _display != null:
		_display.free()
		_display = null
	scene_root.get_tree().root.size = _root_size
	super()


# The display built from `knobs`, set up before add_child, in the tree; and a bridge set up with its
# viewport and picture, reading the window through `_window` (started at `window_px`, as is the root).
func _build(window_px: Vector2i, knob_overrides: Dictionary = {}) -> void:
	var knobs: RenderKnobs = RenderDataFactory.record(knob_overrides)
	_resize(window_px)
	_display = WorldDisplay.new()
	_display.setup(knobs)
	scene_root.add_child(_display)
	_sink = RecordingLogSink.new()
	_bridge = RenderBridge.new(RecordingShaderGlobalWriter.new(), _window)
	_bridge.setup(knobs, FixedPartyView.new(), ViewKnobs.from_row(RenderRig.view_knob_values()),
			FakePlaceRenderView.new(), _display.world_viewport(), _display.world_picture(), 0,
			Log.new(_sink))


# A window resize as the game sees one: the root window and the `WindowSize` both change.
func _resize(window_px: Vector2i) -> void:
	if _window == null:
		_window = FixedWindowSize.new(window_px)
	else:
		_window.set_pixels(window_px)
	scene_root.get_tree().root.size = window_px


func test_at_1920_by_1080_the_display_is_layer_0_with_a_960_by_540_viewport_at_4x_msaa() -> void:
	# Arrange, Act
	_build(WINDOW_16_9, {"world_lines": 540, "msaa": 4})
	# Assert
	assert_true(_display is CanvasLayer, "WorldDisplay is a CanvasLayer")
	assert_eq(_display.layer, 0)
	assert_eq(String(_display.name), "WorldDisplay")
	var viewport: SubViewport = _display.world_viewport()
	assert_not_null(viewport)
	if viewport == null:
		return
	assert_true(viewport.get_parent() == _display, "WorldViewport is under WorldDisplay")
	assert_eq(String(viewport.name), "WorldViewport")
	assert_eq(viewport.size, Vector2i(960, 540))
	assert_eq(viewport.msaa_3d, Viewport.MSAA_4X)
	assert_eq(viewport.msaa_2d, Viewport.MSAA_DISABLED, "no other anti-aliasing: 2D multisampling off")
	assert_eq(viewport.screen_space_aa, Viewport.SCREEN_SPACE_AA_DISABLED, "no screen-space anti-aliasing")
	assert_false(viewport.use_taa, "no TAA")
	assert_eq(viewport.render_target_update_mode, SubViewport.UPDATE_ALWAYS)
	assert_eq(_sink.fault_count(), 0, str(_sink.entries))


func test_the_picture_draws_the_viewport_texture_across_the_whole_window_with_linear_filtering() -> void:
	# Arrange, Act
	_build(WINDOW_16_9)
	# Assert
	var picture: TextureRect = _display.world_picture()
	assert_not_null(picture)
	if picture == null:
		return
	assert_true(picture.get_parent() == _display, "WorldPicture is under WorldDisplay")
	assert_eq(String(picture.name), "WorldPicture")
	assert_true(picture.texture == _display.world_viewport().get_texture(), "the picture draws WorldViewport's texture")
	assert_eq(picture.texture_filter, CanvasItem.TEXTURE_FILTER_LINEAR)
	assert_eq(picture.stretch_mode, TextureRect.STRETCH_SCALE)
	assert_eq(picture.expand_mode, TextureRect.EXPAND_IGNORE_SIZE)
	assert_eq(picture.mouse_filter, Control.MOUSE_FILTER_IGNORE, "the picture takes no pointer event")
	assert_eq(picture.get_global_rect(), Rect2(Vector2.ZERO, Vector2(WINDOW_16_9)))


func test_each_resize_sizes_the_viewport_in_the_same_frame_and_the_picture_fills_the_window() -> void:
	# Arrange
	_build(WINDOW_16_9)
	var clocks: ClockView = ClockView.new()
	for i: int in RESIZES.size():
		var window_px: Vector2i = RESIZES[i]
		# Act: the window resizes, and the same frame's F6 runs; no frame passes in between.
		_resize(window_px)
		_bridge.present(clocks)
		# Assert
		assert_eq(_display.world_viewport().size, Vector2i(RESIZE_WIDTHS[i], 540), "at %s" % window_px)
		assert_eq(_display.world_picture().get_global_rect(), Rect2(Vector2.ZERO, Vector2(window_px)),
				"the picture fills %s with no bar" % window_px)
	assert_eq(_sink.fault_count(), 0, str(_sink.entries))


func test_a_window_wider_than_32_9_is_never_capped() -> void:
	# Arrange
	_build(WINDOW_16_9)
	# Act: 48:9, past view_aspect_max's 4.0, which caps nothing (ruling 33).
	_resize(Vector2i(5760, 1080))
	_bridge.present(ClockView.new())
	# Assert
	assert_eq(_display.world_viewport().size, Vector2i(2880, 540))


func test_world_lines_sets_the_height_and_the_width_follows_the_shape() -> void:
	# Arrange, Act
	_build(Vector2i(1440, 1080), {"world_lines": 720})
	# Assert
	assert_eq(_display.world_viewport().size, Vector2i(960, 720))


func test_the_msaa_knob_sets_the_viewport_multisampling() -> void:
	# Arrange, Act, Assert: 1 is none, 2 is two-times.
	_build(WINDOW_16_9, {"msaa": 2})
	assert_eq(_display.world_viewport().msaa_3d, Viewport.MSAA_2X)
	assert_eq(WorldDisplay.msaa_mode(1), Viewport.MSAA_DISABLED)
	assert_eq(WorldDisplay.msaa_mode(2), Viewport.MSAA_2X)
	assert_eq(WorldDisplay.msaa_mode(4), Viewport.MSAA_4X)


func test_the_size_formula_rounds_the_width() -> void:
	# Arrange, Act, Assert: 1366 x 540 / 768 = 960.47; 1280 x 540 / 1024 = 675; 1600 x 540 / 900 = 960.
	assert_eq(RenderBridge.world_picture_size(Vector2i(1366, 768), 540), Vector2i(960, 540))
	assert_eq(RenderBridge.world_picture_size(Vector2i(1280, 1024), 540), Vector2i(675, 540))
	assert_eq(RenderBridge.world_picture_size(Vector2i(1600, 900), 540), Vector2i(960, 540))
	assert_eq(RenderBridge.world_picture_size(Vector2i(1366, 0), 540), Vector2i.ZERO, "no window, no size")


func test_an_empty_window_keeps_the_last_size() -> void:
	# Arrange
	_build(WINDOW_16_9)
	# Act: a minimised window can report 0 by 0.
	_window.set_pixels(Vector2i.ZERO)
	_bridge.present(ClockView.new())
	# Assert
	assert_eq(_display.world_viewport().size, Vector2i(960, 540))
	assert_eq(_sink.fault_count(), 0, str(_sink.entries))


func test_a_present_with_no_resize_leaves_the_viewport_alone() -> void:
	# Arrange
	_build(WINDOW_16_9)
	var viewport: SubViewport = _display.world_viewport()
	viewport.size = Vector2i(17, 9)
	# Act: nothing resized since setup, so present must not write the size again.
	_bridge.present(ClockView.new())
	# Assert
	assert_eq(viewport.size, Vector2i(17, 9), "sized only on a change of the window")


func test_setup_with_no_window_size_is_one_fault_and_sizes_nothing() -> void:
	# Arrange
	var knobs: RenderKnobs = RenderDataFactory.record({})
	_display = WorldDisplay.new()
	_display.setup(knobs)
	scene_root.add_child(_display)
	var before: Vector2i = _display.world_viewport().size
	_sink = RecordingLogSink.new()
	_bridge = RenderBridge.new(RecordingShaderGlobalWriter.new())
	# Act
	_bridge.setup(knobs, FixedPartyView.new(), ViewKnobs.from_row(RenderRig.view_knob_values()),
			FakePlaceRenderView.new(), _display.world_viewport(), _display.world_picture(), 0,
			Log.new(_sink))
	_bridge.present(ClockView.new())
	# Assert
	assert_eq(_sink.fault_count(), 1, str(_sink.entries))
	assert_eq(_display.world_viewport().size, before)


func test_in_the_tree_the_viewport_finds_the_world_3d_world_queries_is_handed() -> void:
	# Arrange, Act
	_build(WINDOW_16_9)
	# Assert: ADR-0010 amendment 2026-12-13: App reads WorldViewport.find_world_3d() at stage 9.
	var world: World3D = _display.world_viewport().find_world_3d()
	assert_not_null(world)
	assert_true(_display.world_viewport().world_3d == null, "ADR-0002 sets no world of the viewport's own")
