## Synthetic events travel through the engine and InputReader, including nonzero pad IDs.
extends SceneTree

var failed := 0

func check(ok: bool, label: String) -> void:
	print(("PASS " if ok else "FAIL ")+label)
	if not ok: failed += 1

func button(id: int, code: JoyButton) -> void:
	var event := InputEventJoypadButton.new()
	event.device = id
	event.button_index = code
	for pressed: bool in [true,false]:
		event.pressed = pressed
		Input.parse_input_event(event.duplicate())
		Input.flush_buffered_events()

func axis(id: int, code: JoyAxis, amount: float) -> void:
	var event := InputEventJoypadMotion.new()
	event.device = id
	event.axis = code
	event.axis_value = amount
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func _initialize() -> void:
	var sandbox := OS.get_environment("WARD_TEST_DIR")
	if sandbox.is_empty() or not OS.get_user_data_dir().begins_with(sandbox+"/"):
		quit(1)
		return
	await process_frame
	var game: Node = load("res://src/market/market.tscn").instantiate()
	root.add_child(game)
	for i: int in 10: await process_frame
	button(3,JOY_BUTTON_A)
	check(game.panel==game.Mode.PLAY and game.controller==3,"pad 3 starts the watch through InputReader")
	var start: Vector3 = game.player.position
	var yaw: float = game.player.rotation.y
	axis(3,JOY_AXIS_LEFT_Y,-.96)
	axis(3,JOY_AXIS_RIGHT_X,.8)
	for i: int in 16: await process_frame
	axis(3,JOY_AXIS_LEFT_Y,0.)
	axis(3,JOY_AXIS_RIGHT_X,0.)
	check(game.player.position.z<start.z-.3,"pad 3 moves the party")
	check(absf(game.player.rotation.y-yaw)>.05,"pad 3 turns the view")
	axis(1,JOY_AXIS_LEFT_X,.08)
	check(game.controller==3,"drift on another pad cannot take control")
	button(3,JOY_BUTTON_DPAD_DOWN)
	check(game.panel==game.Mode.MAP,"direction pad opens map")
	button(3,JOY_BUTTON_B)
	axis(3,JOY_AXIS_TRIGGER_RIGHT,.3)
	axis(1,JOY_AXIS_TRIGGER_RIGHT,0.)
	check(game.held[0] and game.controller==3,"foreign release cannot clear a held trigger")
	Input.joy_connection_changed.emit(3,false)
	check(game.panel==game.Mode.PAUSED and not game.held[0],"disconnect pauses and releases triggers")
	Input.joy_connection_changed.emit(5,true)
	button(5,JOY_BUTTON_START)
	check(game.panel==game.Mode.PLAY and game.controller==5,"replacement pad resumes play")
	game.queue_free()
	for i: int in 5: await process_frame
	quit(1 if failed else 0)
