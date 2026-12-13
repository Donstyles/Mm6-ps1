## The root of the child engine process `title_quit_test.gd` watches (title-screen story 005; boot
## rulings: a real `quit()` is seen from a second process). It adds the real game (`app.tscn`), and
## on the title moves focus to "quit" (scripted) and sends one press of Enter into the real Input
## through `InputReader.push_event`, its test path beside the engine's `_input`. It prints one
## `PROBE` line per fact: each frame, the frame `closing_began` was heard in, and the teardown of a
## marker module.
extends Node

const _PRESS_AT_FRAME: int = 10
const _APP_SCENE: String = "res://src/app/app.tscn"


## A built module that prints when it is torn down.
class Marker:
	extends RefCounted

	func teardown() -> void:
		print("PROBE teardown frame=%d" % Engine.get_process_frames())


var _app: App = null
var _services: Services = null
var _frame: int = 0


func _ready() -> void:
	_app = (load(_APP_SCENE) as PackedScene).instantiate() as App
	add_child(_app)
	_services = _app.services()
	_services.built.insert(0, Marker.new())
	_services.game_flow.closing_began.connect(_on_closing_began)


func _process(_delta: float) -> void:
	_frame += 1
	print("PROBE frame=%d" % Engine.get_process_frames())
	if _frame == _PRESS_AT_FRAME - 1:
		print("PROBE top=%s" % _services.game_flow.top().mode_id)
		var title: KitScreen = _services.kit.screens().handle_of(&"title").root()
		_services.kit.focus().move_to(Screens.find_piece(title, &"quit"), false)
		print("PROBE focus=%s" % _services.kit.focus().focused().piece_id)
		print("PROBE context=%s" % _services.input.live_context())
	if _frame == _PRESS_AT_FRAME:
		_key(true)
	if _frame == _PRESS_AT_FRAME + 1:
		_key(false)
	if _frame > _PRESS_AT_FRAME + 30:
		print("PROBE gave_up")
		get_tree().quit(1)


func _key(pressed: bool) -> void:
	var key: InputEventKey = InputEventKey.new()
	key.keycode = KEY_ENTER
	key.physical_keycode = KEY_ENTER
	key.pressed = pressed
	_services.input_reader.push_event(key)


func _on_closing_began() -> void:
	print("PROBE closing_began frame=%d" % Engine.get_process_frames())


func _exit_tree() -> void:
	print("PROBE exit_tree")
