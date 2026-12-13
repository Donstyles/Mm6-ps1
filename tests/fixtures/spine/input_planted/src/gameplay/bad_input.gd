extends Node
# Story 034 wires the menu to Input. A comment naming the system is fine.  # OK

func _input(event: InputEvent) -> void:  # I01
	pass

func _unhandled_input(event: InputEvent) -> void:  # I02
	pass

func read(event: InputEvent) -> void:
	var names: Array[StringName] = InputMap.get_actions()  # I05
	var a: bool = Input.is_action_pressed(&"use")  # I06
	var v: Vector2 = Input.get_vector(&"l", &"r", &"u", &"d")  # I07
	Input.flush_buffered_events()  # I08
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE  # I09
	var p: Vector2 = Input.get_last_mouse_velocity()  # I10
	var keyboard: bool = event.device == 0  # I12
	Input.use_accumulated_input = false  # I13
	Input.parse_input_event(event)  # I14
	var x: float = Input.get_axis(&"l", &"r")  # I15
	Input.action_press(&"use")  # I16
	var kind: Input.MouseMode = Input.MOUSE_MODE_HIDDEN  # OK
