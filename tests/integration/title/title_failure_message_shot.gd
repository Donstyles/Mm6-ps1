## Run-and-observe for title story 006: the real game, then a launch whose one task fails; when the
## title is back with the kit's notice of the message, saves one screenshot to the path after
## `--shot=` and quits.
extends Node

const _WAIT_FRAMES: int = 10
const _FRAMES_MAX: int = 120

var _app: App = null
var _log: Array[String] = []


func _ready() -> void:
	_app = App.new()
	add_child(_app)
	for frame: int in _WAIT_FRAMES:
		await get_tree().process_frame
	var services: Services = _app.services()
	var tasks: Array[LoadingTask] = [FailingOnceLoadingTask.new(&"launch", _log, &"")]
	var none: Array[LoadingTask] = []
	services.game_flow.request_loading(none, tasks, &"exploring", ModeAsker.new(&"shot"))
	for frame: int in _FRAMES_MAX:
		await get_tree().process_frame
		if services.kit.notices().showing() != null:
			break
	for frame: int in _WAIT_FRAMES:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var shot: String = _shot_path()
	var saved: int = get_viewport().get_texture().get_image().save_png(shot)
	var focused: KitPiece = services.kit.focus().focused()
	print("SHOT %s %s notice=%s focus=%s" % [shot, error_string(saved),
			services.kit.notices().showing() != null, focused.piece_id if focused != null else &""])
	_app.teardown_modules()
	get_tree().quit()


func _shot_path() -> String:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--shot="):
			return arg.trim_prefix("--shot=")
	return "user://title_failure_message.png"
