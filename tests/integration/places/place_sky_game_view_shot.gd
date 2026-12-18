## Run-and-observe for place pipeline story 037 (lead ruling 11): the game's own view of a place
## with a sky. The real App through the real Boot, windowed under xvfb, on the shipped data with two
## changes made in memory: the Title row is taken out of the mode table (Boot goes straight to the
## launch Loading, as `world_structure_shot.gd` does) and the world knobs' `launch_place` and
## `launch_arrival` name `terrain_proving` and its arrival. Nothing here adds a sky: the place is
## loaded by `LoadPlaceTask`, the render bridge gives its sky to the far picture, and the frame is
## the world picture (`WorldViewport`, 960 by 540) drawn by the bridge's own camera from the
## arrival. Not a test suite (`tests/run.sh` never runs it) and never headless.
##
## Example:
## [codeblock]
## xvfb-run -a -s "-screen 0 1920x1200x24" godot --path . --windowed --resolution 1280x720 \
##     --rendering-driver opengl3 --audio-driver Dummy \
##     res://tests/integration/places/place_sky_game_view_shot.tscn -- --shot-dir=<abs dir>
## [/codeblock]
extends Node

const _MODES_FILE: String = "res://assets/data/flow/flow_modes.json"
const _WORLD_KNOBS_FILE: String = "res://assets/data/world/world_knobs.json"
const _PLACE: String = "terrain_proving"
const _ARRIVAL: String = "terrain_proving/arrival/start"
const _SHOT: String = "story-037-terrain-proving-brown_fog-game-view-960x540.png"
const _GUARD_FRAMES: int = 2400
## Frames drawn in Exploring before the picture is taken (the far picture and shadows settle).
const _SETTLE_FRAMES: int = 20

var _app: App = null


## Prints every log entry, so a fault is a line and not an engine error.
class PrintingSink:
	extends LogSink
	func write(level: int, tag: StringName, text: String) -> void:
		print("LOG %s %s: %s" % [Log.Level.keys()[level], tag, text])


func _ready() -> void:
	var prefilled: Services = Services.new()
	prefilled.log_sink = PrintingSink.new()
	prefilled.data_source = _source()
	_app = App.new()
	_app.setup(prefilled)
	add_child(_app)
	var services: Services = _app.services()
	# Held as `Object` (the leak trap `world_structure_shot.gd` names).
	var world: Object = services.get(&"world")
	if world == null or services.render_bridge == null:
		print("SHOT no world or bridge; boot failed")
		_app.notification(NOTIFICATION_WM_CLOSE_REQUEST)
		return
	var frame: int = 0
	var exploring: int = 0
	while frame < _GUARD_FRAMES and exploring < _SETTLE_FRAMES:
		await RenderingServer.frame_post_draw
		frame += 1
		if services.game_flow.top().mode_id == &"exploring":
			exploring += 1
	if exploring < _SETTLE_FRAMES:
		print("SHOT NOT MADE: Exploring was not reached in %d frames" % frame)
	else:
		var far: FarPicture = services.render_bridge.far_picture()
		var camera: Camera3D = services.render_bridge.party_view_node().get_child(0) as Camera3D
		var image: Image = services.world_display.world_viewport().get_texture().get_image()
		var path: String = _shot_dir().path_join(_SHOT)
		print("SHOT %s %s %dx%d frame=%d held=%s recorded=%s world_sky_shown=%s sky_tex=%s camera=%s far=%.1f" % [
				path, error_string(image.save_png(path)), image.get_width(), image.get_height(), frame,
				world.call(&"held_place_name"), services.render_bridge.recorded_place(), far.is_world_sky_shown(),
				(far.sky().material_override as ShaderMaterial).get_shader_parameter(&"sky_tex"),
				camera.global_transform, camera.far])
	_app.notification(NOTIFICATION_WM_CLOSE_REQUEST)


func _source() -> MemoryDataSource:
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
	var knobs: Dictionary = JSON.parse_string(memory.read_text(_WORLD_KNOBS_FILE))
	knobs["knobs"]["launch_place"] = _PLACE
	knobs["knobs"]["launch_arrival"] = _ARRIVAL
	memory.put(_WORLD_KNOBS_FILE, JSON.stringify(knobs))
	return memory


func _shot_dir() -> String:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--shot-dir="):
			return arg.trim_prefix("--shot-dir=")
	return "user://"
