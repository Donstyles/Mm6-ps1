## Run-and-observe for interface kit story 045 (AC-2 to AC-4; Interface foundation rule 10, ADR-0011
## Decisions 2 and 10): the real App through the real Boot on the shipped data, windowed at the size
## the engine was launched with (`--resolution WxH`), to Title. After at least 60 frames it saves the
## window's picture; then, for each size in `--resize=WxH,WxH`, it sets the root window's `size`
## and saves the picture of the very next drawn frame. Before the first resize one `Down` key press
## is sent through the engine's input, so focus is on an entry other than the first and the run
## shows whether a resize keeps it.
##
## For each picture it prints `ui_scale`, the canvas in units, the sheet frame in pixels, the title
## root's and its sheet plate's pixel rects and whether the plate is centred in the frame, the
## focused entry, the count of world clear colour (`4d4d4d`) and black pixels, and the four corner
## pixels. User arguments after `--`: `--shot-dir=<abs dir>` (user:// otherwise), `--names=a,b,c`
## (one file stem per picture, launch first; the window size is appended) and `--resize=`. Then
## the window's close request is sent and App tears down and quits through `close_if_asked`.
##
## Example:
## [codeblock]
## xvfb-run -a -s "-screen 0 3840x2160x24" godot --path . --windowed --resolution 1280x720 \
##     --audio-driver Dummy res://tests/visual/title_ground_capture.tscn -- --shot-dir=<abs dir> \
##     --names=04-resize-run-launch,05-resized,06-resized --resize=1440x1080,2560x1080
## [/codeblock]
extends Node

const FIRST_FRAMES: int = 60
## Frames for the key press to be read and the focus move to land before the first resize.
const KEY_FRAMES: int = 4
const WORLD_CLEAR: Color = Color8(0x4d, 0x4d, 0x4d)
const BLACK: Color = Color8(0, 0, 0)
const SHOT_DIR_ARG: String = "--shot-dir="
const NAMES_ARG: String = "--names="
const RESIZE_ARG: String = "--resize="
const DEFAULT_STEM: String = "launch"
## Within one screen pixel of the frame's centre.
const CENTRE_TOLERANCE_PX: float = 1.0

var _app: App = null


func _ready() -> void:
	_app = App.new()
	add_child(_app)
	var services: Services = _app.services()
	var names: PackedStringArray = _arg_list(NAMES_ARG)
	var sizes: Array[Vector2i] = _resizes()
	for frame: int in FIRST_FRAMES:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	_save(_stem(names, 0), services)
	if not sizes.is_empty():
		_press_down()
		for frame: int in KEY_FRAMES:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		print("SHOT focus_before_resize=%s" % _focused_id(services))
	for index: int in sizes.size():
		get_window().size = sizes[index]
		# The next frame's `f2_input` step reads the new size; its picture is the one after the resize.
		await RenderingServer.frame_post_draw
		_save(_stem(names, index + 1), services)
	_app.notification(NOTIFICATION_WM_CLOSE_REQUEST)


# One `Down` key press and release through the engine's input, as a player's would come.
func _press_down() -> void:
	for pressed: bool in [true, false]:
		var key: InputEventKey = InputEventKey.new()
		key.keycode = KEY_DOWN
		key.physical_keycode = KEY_DOWN
		key.pressed = pressed
		Input.parse_input_event(key)


func _save(stem: String, services: Services) -> void:
	var window: Vector2i = get_window().size
	var path: String = _shot_dir().path_join("%s-%dx%d.png" % [stem, window.x, window.y])
	var image: Image = get_viewport().get_texture().get_image()
	var saved: int = image.save_png(path)
	var units: UiUnits = services.kit.parts().units
	var frame_px: Rect2 = Rect2(units.rect_px(units.sheet_frame()))
	var root: KitScreen = services.kit.screens().handle_of(&"title").root()
	var plate: KitPiece = Screens.find_piece(root, &"sheet")
	var plate_px: Rect2 = plate.get_global_rect()
	var off_centre: Vector2 = plate_px.get_center() - frame_px.get_center()
	var counts: Vector2i = _count(image)
	var w: int = image.get_width() - 1
	var h: int = image.get_height() - 1
	print(("SHOT %s %s window=%s image=%dx%d ui_scale=%.4f canvas_u=%s sheet_frame_px=%s root_px=%s "
			+ "plate_px=%s plate_centred=%s focus=%s px_4d4d4d=%d px_black=%d TL=%s TR=%s BL=%s BR=%s")
			% [path, error_string(saved), window, image.get_width(), image.get_height(),
			units.ui_scale(), units.canvas(), frame_px, root.get_global_rect(), plate_px,
			absf(off_centre.x) <= CENTRE_TOLERANCE_PX and absf(off_centre.y) <= CENTRE_TOLERANCE_PX,
			_focused_id(services), counts.x, counts.y,
			image.get_pixel(0, 0).to_html(false), image.get_pixel(w, 0).to_html(false),
			image.get_pixel(0, h).to_html(false), image.get_pixel(w, h).to_html(false)])


# The world clear colour's pixels (x) and the black ones (y), compared as 8-bit RGB.
func _count(image: Image) -> Vector2i:
	var clear: int = WORLD_CLEAR.to_rgba32() >> 8
	var black: int = BLACK.to_rgba32() >> 8
	var counts: Vector2i = Vector2i.ZERO
	for y: int in image.get_height():
		for x: int in image.get_width():
			var rgb: int = image.get_pixel(x, y).to_rgba32() >> 8
			if rgb == clear:
				counts.x += 1
			elif rgb == black:
				counts.y += 1
	return counts


func _focused_id(services: Services) -> StringName:
	var focused: KitPiece = services.kit.focus().focused()
	return focused.piece_id if focused != null else &""


func _stem(names: PackedStringArray, index: int) -> String:
	return names[index] if index < names.size() else "%s-%d" % [DEFAULT_STEM, index]


func _resizes() -> Array[Vector2i]:
	var sizes: Array[Vector2i] = []
	for text: String in _arg_list(RESIZE_ARG):
		var parts: PackedStringArray = text.split("x")
		if parts.size() == 2:
			sizes.append(Vector2i(parts[0].to_int(), parts[1].to_int()))
	return sizes


func _arg_list(prefix: String) -> PackedStringArray:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with(prefix):
			return arg.trim_prefix(prefix).split(",", false)
	return PackedStringArray()


func _shot_dir() -> String:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with(SHOT_DIR_ARG):
			return arg.trim_prefix(SHOT_DIR_ARG)
	return "user://"
