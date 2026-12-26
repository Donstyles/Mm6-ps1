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
	button(3,JOY_BUTTON_DPAD_DOWN)
	for i: int in 2: await process_frame
	check(not game.atlas.surveyed.is_empty(),"map opened on first input paints the market")
	button(3,JOY_BUTTON_DPAD_UP)
	button(3,JOY_BUTTON_RIGHT_SHOULDER)
	check(game.rite.crosses.get(false)==Vector2i(game.atlas.center.round()),"right bumper inks the cross under the map cursor")
	button(3,JOY_BUTTON_LEFT_SHOULDER)
	check(game.rite.crosses.is_empty(),"left bumper erases the cross")
	button(3,JOY_BUTTON_B)
	button(3,JOY_BUTTON_DPAD_UP)
	button(3,JOY_BUTTON_X)
	check(game.panel==game.Mode.MAP and game.atlas.from_book,"X shows a surveyed journal site")
	button(3,JOY_BUTTON_B)
	check(game.panel==game.Mode.BOOK,"map returns to the journal")
	button(3,JOY_BUTTON_B)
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
	button(5,JOY_BUTTON_START)
	button(5,JOY_BUTTON_DPAD_DOWN)
	button(5,JOY_BUTTON_DPAD_DOWN)
	button(5,JOY_BUTTON_A)
	check(game.panel==game.Mode.RESET and game.choice_index==1,"D-pad opens restart with keep selected")
	var hover := InputEventMouseMotion.new()
	hover.position = game.hud.choice(0).get_center()*game.hud.factor
	game.receive_input(hover)
	check(game.hovered_choice==0 and game.choice_index==1,"mouse hover cannot arm a restart for A")
	button(5,JOY_BUTTON_A)
	check(game.panel==game.Mode.PAUSED and game.choice_index==0,"A keeps progress by default")
	button(5,JOY_BUTTON_DPAD_UP)
	button(5,JOY_BUTTON_A)
	check(game.panel==game.Mode.SAVED and game.choice_index==0,"Up wraps to Save watch and A saves")
	button(5,JOY_BUTTON_A)
	check(game.panel==game.Mode.PLAY,"A keeps playing after save")
	button(5,JOY_BUTTON_START)
	button(5,JOY_BUTTON_DPAD_UP)
	button(5,JOY_BUTTON_DPAD_UP)
	button(5,JOY_BUTTON_A)
	check(game.panel==game.Mode.SETTINGS,"D-pad reaches Preferences and A opens it")
	button(5,JOY_BUTTON_B)
	button(5,JOY_BUTTON_X)
	check(game.panel==game.Mode.SETTINGS,"X still opens Preferences directly")
	button(5,JOY_BUTTON_RIGHT_SHOULDER)
	button(5,JOY_BUTTON_RIGHT_SHOULDER)
	var original: Dictionary = game.options.value.duplicate()
	button(5,JOY_BUTTON_Y)
	check(game.pad_test.opened and game.pad_test.device==5,"open live controller test from Gamepad")
	button(5,JOY_BUTTON_X)
	button(5,JOY_BUTTON_DPAD_RIGHT)
	button(5,JOY_BUTTON_B)
	axis(5,JOY_AXIS_LEFT_X,.57)
	axis(5,JOY_AXIS_RIGHT_Y,-.4)
	axis(5,JOY_AXIS_TRIGGER_LEFT,.82)
	await process_frame
	check(game.pad_test.seen.size()==3 and game.held[1],"monitor reads buttons and trigger")
	check(game.options.value==original and game.panel==game.Mode.SETTINGS,"testing cannot reset or change preferences")
	axis(5,JOY_AXIS_LEFT_X,0.)
	axis(5,JOY_AXIS_RIGHT_Y,0.)
	axis(5,JOY_AXIS_TRIGGER_LEFT,0.)
	Input.joy_connection_changed.emit(5,false)
	for i: int in 2: await process_frame
	check(game.pad_test.seen.is_empty() and not game.held[1],"unplug clears readings")
	Input.joy_connection_changed.emit(6,true)
	var back := InputEventJoypadButton.new()
	back.device = 6
	back.button_index = JOY_BUTTON_B
	back.pressed = true
	Input.parse_input_event(back)
	Input.flush_buffered_events()
	for i: int in 52: await process_frame
	check(not game.pad_test.opened and game.panel==game.Mode.SETTINGS,"hold B returns to gamepad preferences")
	back.pressed = false
	Input.parse_input_event(back)
	Input.flush_buffered_events()
	game._show(game.Mode.OFFER)
	button(6,JOY_BUTTON_DPAD_UP)
	button(6,JOY_BUTTON_A)
	check(game.panel==game.Mode.PLAY and not game.rite.entrusted,"wrap to Leave without accepting the coal")
	game._show(game.Mode.OFFER)
	button(6,JOY_BUTTON_DPAD_DOWN)
	button(6,JOY_BUTTON_A)
	check(game.panel==game.Mode.PLAY and game.rite.seeking,"accept the ring route through dialogue focus")
	# A recorded visit with no survey must not disclose a position on the map.
	game.rite.mill = 1
	button(6,JOY_BUTTON_DPAD_UP)
	button(6,JOY_BUTTON_RIGHT_SHOULDER)
	check(game.journal.entries[game.journal.page].title=="Rillbank","RB opens the next discovered section")
	button(6,JOY_BUTTON_X)
	check(game.panel==game.Mode.BOOK,"X cannot reveal unexplored terrain")
	button(6,JOY_BUTTON_LEFT_SHOULDER)
	check(game.journal.page==0,"LB returns to the first section")
	button(6,JOY_BUTTON_B)
	game.clips.stop(game)
	# The dummy mixer drains on wall time even with fixed engine frames.
	OS.delay_msec(120)
	game.queue_free()
	for i: int in 5: await process_frame
	print("Lantern controller failures: ",failed)
	quit(1 if failed else 0)
