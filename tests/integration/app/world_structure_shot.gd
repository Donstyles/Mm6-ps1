## Run-and-observe for world-structure story 013 (criteria 3 and 4): the real App through the real
## Boot, windowed (launch at 1280 by 720 under xvfb), on the shipped data with the Title row taken
## out of the mode table in memory, so Boot goes straight to the launch Loading as the combat room
## does (story 013 Implementation Notes). It saves the first Loading frame and the first Exploring
## frame, and reads every frame between them back, printing any that is black (every one of a 9 by 9
## grid of pixels darker than `_BLACK`). The picture is drawn by the game's own camera: the bridge's
## `PartyView`, put under `PlaceRoot` at Boot stage 10 (e) and written last in each frame from the
## party view keeper's shown pose and `view_fov` (period-rendering story 007; until then this script
## handed a stand-in through a `hand_camera` seam, now gone). The bridge makes it current and clears
## it to the place's far haze in the `present` after `place_loaded`. The camera's pose and `fov` are
## printed with each shot. The launch Loading places the party at the world knobs' `launch_arrival`
## through Movement's `place_at` over the real `PhysicsWorldQuery` (world stories 013c and world
## queries 014), so the first Exploring frame is drawn from the arrival point with no option.
## Then the window's close request is sent: `close_if_asked` tears every module down in reverse
## build order and quits, and a watcher torn down last prints World structure's `live_rid_count()`.
##
## Example:
## [codeblock]
## xvfb-run -a -s "-screen 0 1920x1200x24" godot --path . --windowed --resolution 1280x720 \
##     --audio-driver Dummy res://tests/integration/app/world_structure_shot.tscn -- --shot-dir=<abs dir>
## [/codeblock]
extends Node

const _MODES_FILE: String = "res://assets/data/flow/flow_modes.json"
## A frame is black when every sampled pixel's brightest channel is under this.
const _BLACK: float = 0.02
const _GRID: int = 9
const _GUARD_FRAMES: int = 1200
const _LOADING_SHOT: String = "01-loading-first-frame-1280x720.png"
const _EXPLORING_SHOT: String = "02-exploring-first-frame-gate-court-1280x720.png"

var _app: App = null
var _sink: PrintingSink = null


## Prints every log entry to stdout as `LOG <level> <tag>: <text>` and counts faults, so the one
## expected fault (the kit's Title screen refused, as the Title row is taken out) is printed and
## counted, not raised as an engine `ERROR:` line; an `ERROR:` line in the run is then the engine's
## own (world-structure story 013b, criterion 1).
class PrintingSink:
	extends LogSink
	var faults: int = 0
	func write(level: int, tag: StringName, text: String) -> void:
		if level == Log.Level.FAULT:
			faults += 1
		print("LOG %s %s: %s" % [Log.Level.keys()[level], tag, text])


## Torn down last (it is put first in `built`): prints what World structure holds after its own
## teardown ran, in `close_if_asked`. Holds it as `Object` (story 013b, see `_ready`).
class RidWatch:
	extends RefCounted

	var _world: Object

	func _init(world: Object) -> void:
		_world = world

	func teardown() -> void:
		print("SHOT teardown_ran_from_close_if_asked live_rid_count=%d" % int(_world.call(&"live_rid_count")))
		_world = null


func _ready() -> void:
	var prefilled: Services = Services.new()
	_sink = PrintingSink.new()
	prefilled.log_sink = _sink
	prefilled.data_source = _source_without_title()
	_app = App.new()
	_app.setup(prefilled)
	add_child(_app)
	var services: Services = _app.services()
	# World structure is read through `get` and held as `Object`, never through the typed
	# `services.world` field: calling its methods through that field left world_tuning.gd,
	# world_state.gd, field_writer.gd, load_result.gd, log.gd and log_sink.gd in use at exit, with 8
	# leaked script objects (world-structure story 013b; tests/README.md "Known leak traps").
	var world: Object = services.get(&"world")
	if world == null or services.render_bridge == null:
		print("SHOT no world or bridge; boot failed")
		_app.notification(NOTIFICATION_WM_CLOSE_REQUEST)
		return
	services.built.insert(0, RidWatch.new(world))
	var camera: Camera3D = services.render_bridge.party_view_node().get_child(0) as Camera3D
	print("SHOT renderer=%s children=%s party_view_parent=%s viewport_camera_is_party_view=%s" % [
			RenderingServer.get_current_rendering_method(), ", ".join(_child_order()),
			services.render_bridge.party_view_node().get_parent().name,
			services.world_display.world_viewport().get_camera_3d() == camera])
	var loading_saved: bool = false
	var black_frames: Array[int] = []
	var frame: int = 0
	while frame < _GUARD_FRAMES:
		await RenderingServer.frame_post_draw
		frame += 1
		var top: StringName = services.game_flow.top().mode_id
		if top == &"loading":
			var image: Image = get_viewport().get_texture().get_image()
			if _is_black(image):
				black_frames.append(frame)
			if not loading_saved:
				_save(_LOADING_SHOT, image, frame, top)
				loading_saved = true
		elif top == &"exploring":
			var shown: Image = get_viewport().get_texture().get_image()
			if _is_black(shown):
				black_frames.append(frame)
			_save(_EXPLORING_SHOT, shown, frame, top)
			print("SHOT exploring camera=%s fov=%.1f near=%.2f far=%.1f cull_mask=%d current=%s" % [
					camera.global_transform, camera.fov, camera.near, camera.far, camera.cull_mask,
					camera.current])
			break
	print("SHOT faults=%d (1 expected: the Title screen refused)" % _sink.faults)
	print("SHOT frames=%d black_frames=%s recorded_place=%s held=%s rids=%d" % [frame, black_frames,
			services.render_bridge.recorded_place(), world.call(&"held_place_name"),
			int(world.call(&"live_rid_count"))])
	_app.notification(NOTIFICATION_WM_CLOSE_REQUEST)


func _source_without_title() -> MemoryDataSource:
	var real: ResDataSource = ResDataSource.new()
	var memory: MemoryDataSource = MemoryDataSource.new()
	for root: String in [BootStages.DATA_ROOT, Text.TEXT_ROOT]:
		for path: String in real.list_json(root):
			memory.put(path, real.read_text(path))
	var modes: Dictionary = JSON.parse_string(memory.read_text(_MODES_FILE))
	var kept: Array = []
	for row: Dictionary in modes["rows"]:
		if row["mode_id"] != "title":
			kept.append(row)
	modes["rows"] = kept
	memory.put(_MODES_FILE, JSON.stringify(modes))
	return memory


func _is_black(image: Image) -> bool:
	for gx: int in _GRID:
		for gy: int in _GRID:
			var x: int = int((gx + 0.5) * image.get_width() / _GRID)
			var y: int = int((gy + 0.5) * image.get_height() / _GRID)
			var pixel: Color = image.get_pixel(x, y)
			if maxf(pixel.r, maxf(pixel.g, pixel.b)) >= _BLACK:
				return false
	return true


# App's children by class (the script's global name, else the node's name), in tree order.
func _child_order() -> PackedStringArray:
	var names: PackedStringArray = PackedStringArray()
	for child: Node in _app.get_children():
		var script: Script = child.get_script() as Script
		if script != null and not String(script.get_global_name()).is_empty():
			names.append(String(script.get_global_name()))
		else:
			names.append(String(child.name))
	return names


func _save(file_name: String, image: Image, frame: int, top: StringName) -> void:
	var path: String = _shot_dir().path_join(file_name)
	var saved: int = image.save_png(path)
	var w: int = image.get_width() - 1
	var h: int = image.get_height() - 1
	print("SHOT %s %s frame=%d top=%s image=%dx%d TL=%s TR=%s BL=%s BR=%s centre=%s"
			% [path, error_string(saved), frame, top, image.get_width(), image.get_height(),
			image.get_pixel(0, 0).to_html(false), image.get_pixel(w, 0).to_html(false),
			image.get_pixel(0, h).to_html(false), image.get_pixel(w, h).to_html(false),
			image.get_pixel(w / 2, h / 2).to_html(false)])


func _shot_dir() -> String:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--shot-dir="):
			return arg.trim_prefix("--shot-dir=")
	return "user://"
