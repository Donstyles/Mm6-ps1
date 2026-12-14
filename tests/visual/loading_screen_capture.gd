## Run-and-observe for interface kit story 044 (AC-4; Interface foundation rules 10 and 11, the
## pattern library's Working Mark P7, ADR-0011 Decision 10): the real App through the real Boot,
## windowed at the size the engine was launched with (`--resolution WxH`), on the shipped data with
## the Title row taken out of the mode table in memory, so Boot goes straight to the launch Loading
## of `gate_court` (world-structure story 013's launch path). It saves the first Loading frame, then
## (unless `--first-only`) the first Loading frame at least `LATER_S` of interface time later and the
## first Exploring frame. For each picture it prints the top mode, the interface time, the mark's
## position, the count of world clear colour (`4d4d4d`) and black pixels over every pixel, the
## sheet frame in pixels, the mark's pixel box and its gaps to the sheet frame's right and bottom
## edges against `edge_margin` in pixels, the line's words and face, and the hand's pixel box. At
## the end it prints the renderer, the frames Loading ran and the mark's position on each.
## World structure is never read (tests/README.md leak traps). User arguments after `--`:
## `--shot-dir=<abs dir>` (user:// otherwise) and `--first-only`.
##
## Example:
## [codeblock]
## xvfb-run -a -s "-screen 0 3840x2160x24" godot --path . --windowed --resolution 1280x720 \
##     --audio-driver Dummy res://tests/visual/loading_screen_capture.tscn -- --shot-dir=<abs dir>
## [/codeblock]
extends Node

const MODES_FILE: String = "res://assets/data/flow/flow_modes.json"
const WORLD_CLEAR: Color = Color8(0x4d, 0x4d, 0x4d)
const BLACK: Color = Color8(0, 0, 0)
const SHOT_DIR_ARG: String = "--shot-dir="
const FIRST_ONLY_ARG: String = "--first-only"
## Interface seconds between the first Loading picture and the second.
const LATER_S: float = 0.25
const GUARD_FRAMES: int = 1200

var _app: App = null
var _sink: PrintingSink = null


## Prints every log entry as `LOG <level> <tag>: <text>` and counts faults, so the one expected
## fault (the title refused, its mode taken out) is printed and counted, not raised as `ERROR:`.
class PrintingSink:
	extends LogSink
	var faults: int = 0
	func write(level: int, tag: StringName, text: String) -> void:
		if level == Log.Level.FAULT:
			faults += 1
		print("LOG %s %s: %s" % [Log.Level.keys()[level], tag, text])


func _ready() -> void:
	var prefilled: Services = Services.new()
	_sink = PrintingSink.new()
	prefilled.log_sink = _sink
	prefilled.data_source = _source_without_title()
	_app = App.new()
	_app.setup(prefilled)
	add_child(_app)
	var services: Services = _app.services()
	var owner: Object = services.get(&"loading_owner")
	if owner == null or services.game_flow == null:
		print("SHOT no Loading owner; boot failed")
		_app.notification(NOTIFICATION_WM_CLOSE_REQUEST)
		return
	var root: KitScreen = (owner.call(&"handle") as ScreenHandle).root()
	var size: Vector2i = get_window().size
	var first_only: bool = OS.get_cmdline_user_args().has(FIRST_ONLY_ARG)
	print("SHOT renderer=%s window=%s" % [RenderingServer.get_current_rendering_method(), size])
	var positions: Array[int] = []
	var first_at: float = -1.0
	var later_saved: bool = false
	var frame: int = 0
	while frame < GUARD_FRAMES:
		await RenderingServer.frame_post_draw
		frame += 1
		var top: StringName = services.game_flow.top().mode_id
		var now: float = services.clock_view.interface_time()
		if top == &"loading":
			var mark: KitWorkingMark = Screens.find_piece(root, LoadingScreen.MARK_ID) as KitWorkingMark
			positions.append(mark.position())
			if first_at < 0.0:
				first_at = now
				_save("01-loading-first-frame-%dx%d.png" % [size.x, size.y], services, root, top, now - first_at)
				if first_only:
					break
			elif not later_saved and now - first_at >= LATER_S:
				later_saved = true
				_save("02-loading-later-%dx%d.png" % [size.x, size.y], services, root, top, now - first_at)
		elif top == &"exploring":
			_save("03-exploring-first-frame-%dx%d.png" % [size.x, size.y], services, root, top, now - first_at)
			break
	print("SHOT loading_frames=%d positions=%s faults=%d (1 expected: the title refused)"
			% [positions.size(), positions, _sink.faults])
	_app.notification(NOTIFICATION_WM_CLOSE_REQUEST)


func _save(file_name: String, services: Services, root: KitScreen, top: StringName, since: float) -> void:
	var path: String = _shot_dir().path_join(file_name)
	var image: Image = get_viewport().get_texture().get_image()
	var saved: int = image.save_png(path)
	var counts: Vector2i = _count(image)
	var units: UiUnits = services.kit.parts().units
	var frame_px: Rect2i = units.rect_px(units.sheet_frame())
	var margin_px: int = units.origin_px(Vector2(units.knobs().edge_margin, 0.0)).x - units.origin_px(Vector2.ZERO).x
	var mark: KitWorkingMark = Screens.find_piece(root, LoadingScreen.MARK_ID) as KitWorkingMark
	var line: KitStatusLine = Screens.find_piece(root, LoadingScreen.LINE_ID) as KitStatusLine
	var hand: Control = services.kit.focus().hand()
	var in_tree: bool = root.is_inside_tree()
	var mark_px: Rect2 = mark.get_global_rect() if in_tree else Rect2()
	var right_gap: float = float(frame_px.end.x) - mark_px.end.x
	var bottom_gap: float = float(frame_px.end.y) - mark_px.end.y
	print(("SHOT %s %s top=%s since_first_loading=%.4f image=%dx%d px_4d4d4d=%d px_black=%d "
			+ "sheet_frame_px=%s edge_margin_px=%d root_in_tree=%s mark_px=%s mark_right_gap=%.0f "
			+ "mark_bottom_gap=%.0f mark_inside_frame=%s mark_position=%d line_words=\"%s\" line_voice=%s "
			+ "line_face=%s line_px=%s hand_shown=%s hand_px=%s")
			% [path, error_string(saved), top, since, image.get_width(), image.get_height(), counts.x,
			counts.y, frame_px, margin_px, in_tree, mark_px, right_gap, bottom_gap,
			Rect2(frame_px).encloses(mark_px), mark.position(), line.full_words(), line.lettering_voice(),
			line.lettering_font().get_font_name(), line.get_global_rect() if in_tree else Rect2(),
			hand.visible and hand.is_inside_tree(), hand.get_global_rect()])


# The world clear colour's pixels (x) and the black ones (y) over every pixel, as 8-bit RGB.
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


func _source_without_title() -> MemoryDataSource:
	var real: ResDataSource = ResDataSource.new()
	var memory: MemoryDataSource = MemoryDataSource.new()
	for root: String in [BootStages.DATA_ROOT, Text.TEXT_ROOT]:
		for path: String in real.list_json(root):
			memory.put(path, real.read_text(path))
	var modes: Dictionary = JSON.parse_string(memory.read_text(MODES_FILE))
	var kept: Array = []
	for row: Dictionary in modes["rows"]:
		if row["mode_id"] != "title":
			kept.append(row)
	modes["rows"] = kept
	memory.put(MODES_FILE, JSON.stringify(modes))
	return memory


func _shot_dir() -> String:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with(SHOT_DIR_ARG):
			return arg.trim_prefix(SHOT_DIR_ARG)
	return "user://"
