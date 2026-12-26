## Exercise the project main scene with a throwaway user directory.
extends SceneTree

const APP: String = "res://src/app/app.tscn"
const Rite = preload("res://src/market/rite.gd")
var failures: int = 0
var chapter: WardEntry
var host: App

func _initialize() -> void:
	var tmp: String = OS.get_environment("WARD_TEST_DIR")
	if tmp.is_empty() or tmp!=OS.get_environment("XDG_DATA_HOME") or not OS.get_user_data_dir().begins_with(tmp+"/"):
		push_error("Use the temporary directory supplied by the chapter build.")
		quit(1)
		return
	await process_frame
	await _choose(&"new_game",false)
	if not _playing(): return
	_expect(chapter.panel==chapter.Mode.PLAY,"new watch starts directly")
	chapter.rite.accept()
	chapter.rite.kindle(0)
	chapter._pause()
	chapter._choose(4)
	_expect(chapter.panel==chapter.Mode.SAVED and chapter.choice_index==0,"save offers keep playing by default")
	_expect(chapter.leave_label()=="Return to title","campaign offers title after checkpoint")
	chapter._choose(1)
	for i: int in 16: await process_frame
	_expect(current_scene==host and not is_instance_valid(chapter) and not auto_accept_quit,"saving returns to the original campaign title")
	await _activate(&"load",true)
	if not _playing(): return
	_expect(chapter.rite.fires==1 and chapter.panel==chapter.Mode.PLAY,"load resumes the previous watch")
	chapter.rite.kindle(1)
	chapter._save()
	var broken := ConfigFile.new()
	broken.set_value("ward","version",1)
	broken.save(Rite.SAVE)
	await _choose(&"load",true)
	if not _playing(): return
	_expect(chapter.rite.recovered and chapter.rite.fires==1,"project title loads a valid backup when the latest file is incomplete")
	await _choose(&"new_game",true)
	if not _playing(): return
	_expect(chapter.panel==chapter.Mode.RESET,"new game asks before replacing progress")
	chapter._pause()
	var check := Rite.new()
	_expect(check.resume() and check.fires==1 and chapter.panel==chapter.Mode.PLAY,"declining preserves the watch")
	await _choose(&"new_game",true)
	if not _playing(): return
	chapter._use()
	_expect(check.restore() and check.fires==0 and not check.entrusted and chapter.active,"confirmed restart creates a fresh watch")
	_expect(check.restore(Rite.SAVE+".bak") and check.fires==0,"restarting retires the previous backup")
	var player: AudioStreamPlayer = chapter.hearth
	chapter._pause()
	chapter._reset_request()
	chapter._pause()
	_expect(chapter.panel==chapter.Mode.PAUSED and player==chapter.hearth,"restart cancellation during play keeps one ambient track")
	# An unsupported watch must survive a cancelled restart, even though
	# there is no playable session for the chapter to resume.
	var unknown: String = "[ward]\nversion=123\n"
	var file := FileAccess.open(Rite.SAVE, FileAccess.WRITE)
	file.store_string(unknown)
	file.close()
	await _choose(&"new_game",false)
	if not _playing(): return
	_expect(chapter.panel==chapter.Mode.RESET,"unreadable watch still requires confirmation")
	chapter._pause()
	for i: int in 16: await process_frame
	_expect(is_instance_valid(host) and current_scene==host and not is_instance_valid(chapter),"cancel keeps the original App and removes the chapter")
	_expect(current_scene is App and current_scene.services().title_owner!=null and not auto_accept_quit,"cancel restores title and close handling")
	_expect(FileAccess.get_file_as_string(Rite.SAVE)==unknown,"cancel keeps unsupported save intact")
	# Re-enter from the restored kit, without loading a new main scene.
	await _activate(&"new_game",false)
	if not _playing(): return
	_expect(chapter.panel==chapter.Mode.RESET,"restored title still protects the unsupported watch")
	chapter._pause()
	for i: int in 16: await process_frame
	_expect(current_scene==host and not is_instance_valid(chapter) and FileAccess.get_file_as_string(Rite.SAVE)==unknown,"repeat cancellation leaves one title and the original file")
	if current_scene is App:
		current_scene.teardown_modules()
	unload_current_scene()
	for i: int in 10: await process_frame
	print("COMPLETE launch")
	quit(1 if failures>0 else 0)

func _playing() -> bool:
	if not is_instance_valid(host) or current_scene!=host or not is_instance_valid(chapter) or not chapter.active:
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
	host = current_scene
	await _activate(entry,saved)

func _activate(entry: StringName, saved: bool) -> void:
	var services: Services = host.services()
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
	chapter = host.get_node_or_null("LanternWard") as WardEntry if is_instance_valid(host) else null

func _expect(condition: bool, label: String) -> void:
	if not condition: failures += 1
	print(("PASS " if condition else "FAIL ")+label)
