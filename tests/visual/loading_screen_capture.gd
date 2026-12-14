## Run-and-observe for interface kit stories 044 and 046 (AC-4; Interface foundation rules 10 and 11, the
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
## Story 046 (AC-4): on each Loading picture it also prints a `CONTRAST` line sampled from the
## picture's own pixels: the vellum slip found as the box of the `vellum` ground's pixels, the
## ground under the letters (the slip's commonest tone), the darkest letter pixel and their WCAG 2.1
## ratio (floor 4.5); the madder pixels on the slip; the brass hand's pixels in the slip's band
## across the window; and the working mark's brass (its commonest tone that is not oak) against the
## oak just outside its box (floor 3).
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
	if top == &"loading":
		print("CONTRAST %s %s" % [file_name, _contrast(image, services, mark_px)])


# Story 046 (AC-4): the line's and the mark's contrast, from the picture's pixels alone.
func _contrast(image: Image, services: Services, mark_px: Rect2) -> String:
	var look: KitLook = services.kit.parts().look
	var vellum: int = _rgb(look.ground(&"vellum"))
	var oak: int = _rgb(look.ground(&"oak"))
	var brass: int = _rgb(look.ground(&"bright_brass"))
	var slip: Rect2i = _box_of(image, vellum)
	if slip.size.x <= 0:
		return "slip=none (no vellum pixel)"
	var ground: int = _commonest(image, slip, -1)
	var darkest: int = ground
	var madder_px: int = 0
	for y: int in range(slip.position.y, slip.end.y):
		for x: int in range(slip.position.x, slip.end.x):
			var rgb: int = _rgb(image.get_pixel(x, y))
			if _luminance(rgb) < _luminance(darkest):
				darkest = rgb
			var c: Color = image.get_pixel(x, y)
			if c.r8 - c.g8 > 60 and c.r8 - c.b8 > 60:
				madder_px += 1
	var band: Rect2i = Rect2i(0, maxi(0, slip.position.y - slip.size.y),
			image.get_width(), mini(image.get_height(), slip.size.y * 3))
	var hand_px: int = _count_in(image, band, brass)
	var mark_box: Rect2i = Rect2i(mark_px)
	var ring: Rect2i = mark_box.grow(4)
	var oak_seen: int = _commonest(image, ring, -1, mark_box)
	var mark_brass: int = _commonest(image, mark_box, oak_seen)
	return ("slip_px=%s ground_under_letters=%s darkest_letter=%s line_ratio=%.2f (floor 4.5) madder_px=%d "
			+ "brass_px_in_line_band=%d mark_brass=%s oak_beside_mark=%s mark_ratio=%.2f (floor 3) "
			+ "oak_is_data_oak=%s") % [slip, _hex(ground), _hex(darkest), _ratio(ground, darkest),
			madder_px, hand_px, _hex(mark_brass), _hex(oak_seen), _ratio(mark_brass, oak_seen), oak_seen == oak]


func _rgb(color: Color) -> int:
	return color.to_rgba32() >> 8


func _hex(rgb: int) -> String:
	return "%06x" % rgb


# The bounding box of every pixel of exactly `rgb`.
func _box_of(image: Image, rgb: int) -> Rect2i:
	var lo: Vector2i = Vector2i(image.get_width(), image.get_height())
	var hi: Vector2i = Vector2i(-1, -1)
	for y: int in image.get_height():
		for x: int in image.get_width():
			if _rgb(image.get_pixel(x, y)) == rgb:
				lo = Vector2i(mini(lo.x, x), mini(lo.y, y))
				hi = Vector2i(maxi(hi.x, x), maxi(hi.y, y))
	return Rect2i(lo, hi - lo + Vector2i.ONE) if hi.x >= 0 else Rect2i()


# The commonest tone in `box`, leaving out `skip` and the pixels inside `hole`.
func _commonest(image: Image, box: Rect2i, skip: int, hole: Rect2i = Rect2i()) -> int:
	var counts: Dictionary = {}
	var area: Rect2i = box.intersection(Rect2i(0, 0, image.get_width(), image.get_height()))
	for y: int in range(area.position.y, area.end.y):
		for x: int in range(area.position.x, area.end.x):
			if hole.has_point(Vector2i(x, y)):
				continue
			var rgb: int = _rgb(image.get_pixel(x, y))
			if rgb != skip:
				counts[rgb] = int(counts.get(rgb, 0)) + 1
	var best: int = -1
	for rgb: int in counts:
		if best < 0 or int(counts[rgb]) > int(counts[best]):
			best = rgb
	return best


func _count_in(image: Image, box: Rect2i, rgb: int) -> int:
	var found: int = 0
	for y: int in range(box.position.y, box.end.y):
		for x: int in range(box.position.x, box.end.x):
			if _rgb(image.get_pixel(x, y)) == rgb:
				found += 1
	return found


# WCAG 2.1 relative luminance of an 8-bit sRGB tone.
func _luminance(rgb: int) -> float:
	var total: float = 0.0
	var weights: Array[float] = [0.2126, 0.7152, 0.0722]
	for i: int in 3:
		var channel: float = float((rgb >> (16 - 8 * i)) & 0xff) / 255.0
		channel = channel / 12.92 if channel <= 0.04045 else pow((channel + 0.055) / 1.055, 2.4)
		total += weights[i] * channel
	return total


# WCAG 2.1 contrast ratio of two tones, the lighter over the darker.
func _ratio(a: int, b: int) -> float:
	var la: float = _luminance(a)
	var lb: float = _luminance(b)
	return (maxf(la, lb) + 0.05) / (minf(la, lb) + 0.05)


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
