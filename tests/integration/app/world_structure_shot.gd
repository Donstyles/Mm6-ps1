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
## printed with each shot. App does not place the party yet (Movement's `place_at` joins the launch
## list with its owner's story, and Movement walks over the `NoWorldQuery` stand-in), so the keeper's
## eye starts at the world origin. With `--stand-at-arrival` the script stands the party at
## `gate_court`'s arrival with Movement's unchecked `start_at` (its set-up door for rigs) once the
## load is `DONE`, still in Loading, and saves the Exploring shot under `_EXPLORING_STOOD_SHOT`;
## the camera is still the bridge's, written from the keeper.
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
const _EXPLORING_STOOD_SHOT: String = "03-exploring-first-frame-gate-court-stood-at-arrival-1280x720.png"
const _STAND_FLAG: String = "--stand-at-arrival"
const _ARRIVAL: String = "gate_court/arrival/road"

var _app: App = null


## Torn down last (it is put first in `built`): prints what World structure holds after its own
## teardown ran, in `close_if_asked`.
class RidWatch:
	extends RefCounted

	var _world: WorldStructure

	func _init(world: WorldStructure) -> void:
		_world = world

	func teardown() -> void:
		print("SHOT teardown_ran_from_close_if_asked live_rid_count=%d" % _world.live_rid_count())
		_world = null


func _ready() -> void:
	var prefilled: Services = Services.new()
	prefilled.data_source = _source_without_title()
	_app = App.new()
	_app.setup(prefilled)
	add_child(_app)
	var services: Services = _app.services()
	if services.world == null or services.render_bridge == null:
		print("SHOT no world or bridge; boot failed")
		_app.notification(NOTIFICATION_WM_CLOSE_REQUEST)
		return
	services.built.insert(0, RidWatch.new(services.world))
	var camera: Camera3D = services.render_bridge.party_view_node().get_child(0) as Camera3D
	print("SHOT renderer=%s children=%s party_view_parent=%s viewport_camera_is_party_view=%s" % [
			RenderingServer.get_current_rendering_method(), ", ".join(_child_order()),
			services.render_bridge.party_view_node().get_parent().name,
			services.world_display.world_viewport().get_camera_3d() == camera])
	var loading_saved: bool = false
	var stand: bool = OS.get_cmdline_user_args().has(_STAND_FLAG)
	var stood: bool = false
	var at: Array[Transform3D] = []
	var black_frames: Array[int] = []
	var frame: int = 0
	while frame < _GUARD_FRAMES:
		await RenderingServer.frame_post_draw
		frame += 1
		var top: StringName = services.game_flow.top().mode_id
		if stand and not stood and services.world.arrival(_ARRIVAL, at):
			services.movement.start_at(at[0].origin, at[0].basis.get_euler().y)
			stood = true
			print("SHOT stood at arrival frame=%d feet=%s" % [frame, at[0].origin])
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
			_save(_EXPLORING_STOOD_SHOT if stand else _EXPLORING_SHOT, shown, frame, top)
			print("SHOT exploring camera=%s fov=%.1f near=%.2f far=%.1f cull_mask=%d current=%s" % [
					camera.global_transform, camera.fov, camera.near, camera.far, camera.cull_mask,
					camera.current])
			break
	print("SHOT frames=%d black_frames=%s recorded_place=%s held=%s rids=%d" % [frame, black_frames,
			services.render_bridge.recorded_place(), services.world.held_place_name(),
			services.world.live_rid_count()])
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
