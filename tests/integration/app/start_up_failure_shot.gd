## Run-and-observe for boot story 015: the real App over the shipped data with one required file
## broken in memory (never in the repository), windowed; saves one screenshot of the start-up
## failure screen to the path after `--shot=` and quits.
extends Node

const _DATA_ROOT: String = "res://assets/data"
const _BROKEN_DATA: String = "res://assets/data/flow/flow_modes.json"
const _WAIT_FRAMES: int = 10

var _app: App = null


func _ready() -> void:
	var real: ResDataSource = ResDataSource.new()
	var memory: MemoryDataSource = MemoryDataSource.new()
	for root: String in [_DATA_ROOT, Text.TEXT_ROOT]:
		for path: String in real.list_json(root):
			memory.put(path, "{ not json" if path == _BROKEN_DATA else real.read_text(path))
	var prefilled: Services = Services.new()
	prefilled.data_source = memory
	_app = App.new()
	_app.setup(prefilled)
	add_child(_app)
	for frame: int in _WAIT_FRAMES:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var shot: String = _shot_path()
	var saved: int = get_viewport().get_texture().get_image().save_png(shot)
	print("SHOT %s %s focus_on_quit=%s" % [shot, error_string(saved),
			_app.services().start_up_failure.quit_button().has_focus()])
	_app.teardown_modules()
	get_tree().quit()


func _shot_path() -> String:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--shot="):
			return arg.trim_prefix("--shot=")
	return "user://start_up_failure.png"
