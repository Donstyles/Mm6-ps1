## Exercise the project main scene with a throwaway user directory.
extends SceneTree

const APP: String = "res://src/app/app.tscn"
const Rite = preload("res://src/market/rite.gd")
var failures: int = 0

func _initialize() -> void:
	var tmp: String = OS.get_environment("WARD_TEST_DIR")
	if tmp.is_empty() or tmp!=OS.get_environment("XDG_DATA_HOME") or not OS.get_user_data_dir().begins_with(tmp+"/"):
		push_error("Use the temporary directory supplied by the chapter build.")
		quit(1)
		return
	await process_frame
	await _choose(&"new_game",false)
	if not _playing(): return
	_expect(current_scene.panel==current_scene.Mode.PLAY,"new watch starts directly")
	current_scene.rite.accept()
	current_scene.rite.kindle(0)
	current_scene._save()
	await _choose(&"load",true)
	if not _playing(): return
	_expect(current_scene.rite.fires==1 and current_scene.panel==current_scene.Mode.PLAY,"load resumes the previous watch")
	current_scene.rite.kindle(1)
	current_scene._save()
	var broken := ConfigFile.new()
	broken.set_value("ward","version",1)
	broken.save(Rite.SAVE)
	await _choose(&"load",true)
	if not _playing(): return
	_expect(current_scene.rite.recovered and current_scene.rite.fires==1,"project title loads a valid backup when the latest file is incomplete")
	await _choose(&"new_game",true)
	if not _playing(): return
	_expect(current_scene.panel==current_scene.Mode.RESET,"new game asks before replacing progress")
	current_scene._pause()
	var check := Rite.new()
	_expect(check.resume() and check.fires==1 and current_scene.panel==current_scene.Mode.PLAY,"declining preserves the watch")
	await _choose(&"new_game",true)
	if not _playing(): return
	current_scene._use()
	_expect(check.restore() and check.fires==0 and not check.entrusted and current_scene.active,"confirmed restart creates a fresh watch")
	_expect(check.restore(Rite.SAVE+".bak") and check.fires==0,"restarting retires the previous backup")
	var player: AudioStreamPlayer = current_scene.hearth
	current_scene._pause()
	current_scene._reset_request()
	current_scene._pause()
	_expect(current_scene.panel==current_scene.Mode.PAUSED and player==current_scene.hearth,"restart cancellation during play keeps one ambient track")
	# An unsupported watch must survive a cancelled restart, even though
	# there is no playable session for the chapter to resume.
	var unknown: String = "[ward]\nversion=123\n"
	var file := FileAccess.open(Rite.SAVE, FileAccess.WRITE)
	file.store_string(unknown)
	file.close()
	await _choose(&"new_game",false)
	if not _playing(): return
	_expect(current_scene.panel==current_scene.Mode.RESET,"unreadable watch still requires confirmation")
	current_scene._pause()
	for i: int in 16: await process_frame
	_expect(current_scene is App,"cancel returns to title without a playable watch")
	_expect(FileAccess.get_file_as_string(Rite.SAVE)==unknown,"cancel keeps unsupported save intact")
	if current_scene is App:
		current_scene.teardown_modules()
	unload_current_scene()
	for i: int in 10: await process_frame
	quit(1 if failures>0 else 0)

func _playing() -> bool:
	if current_scene==null or current_scene.name!=&"LanternWard" or not current_scene.active:
		_expect(false,"chapter active")
		if current_scene is App: current_scene.teardown_modules()
		quit(1)
		return false
	_expect(auto_accept_quit,"chapter owns window close")
	return true

func _choose(entry: StringName, saved: bool) -> void:
	_expect(change_scene_to_file(APP)==OK,"load the project main scene")
	for i: int in 14: await process_frame
	if not current_scene is App: return
	var services: Services = current_scene.services()
	if services.title_owner==null: return
	var title: KitScreen = services.title_owner.handle().root()
	_expect(not Screens.find_piece(title,&"new_game").is_unavailable(),"new game available")
	_expect(Screens.find_piece(title,&"load").is_unavailable()!=saved,"load reflects save availability")
	services.kit.focus().move_to(Screens.find_piece(title,entry),false)
	for pressed: bool in [true,false]:
		var key := InputEventKey.new()
		key.keycode = KEY_ENTER
		key.physical_keycode = KEY_ENTER
		key.pressed = pressed
		services.input_reader.push_event(key)
	for i: int in 20: await process_frame

func _expect(condition: bool, label: String) -> void:
	if not condition: failures += 1
	print(("PASS " if condition else "FAIL ")+label)
