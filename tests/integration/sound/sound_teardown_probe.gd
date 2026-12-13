## The root of the child engine process `sound_teardown_leak_test.gd` watches: the real game, one
## interface cue asked for and started, then Sound torn down and the process quit in the same frame
## the voice began. It prints `PROBE` lines; the engine's own exit report is what the test reads.
extends Node

const _APP_SCENE: String = "res://src/app/app.tscn"
const _CUE: StringName = &"options.sample_master"
const _ASK_AT_FRAME: int = 5

var _app: App = null
var _frame: int = 0


func _ready() -> void:
	_app = (load(_APP_SCENE) as PackedScene).instantiate() as App
	add_child(_app)


func _process(_delta: float) -> void:
	_frame += 1
	if _frame == _ASK_AT_FRAME:
		var handle: SoundHandle = _app.services().sound.requests().play(_CUE, SoundRequest.new())
		print("PROBE asked refused=%s" % (handle.state() == SoundHandle.State.REFUSED))
		_app.services().game_flow.quit_game()
