## Playable hill-town chapter. A separate scene keeps the campaign's boot, input
## ownership and save slots intact. It uses the town bake prepared by tools/market.
extends Node3D

var trade: LanternTrade = LanternTrade.new()
var companions := LanternCompanions.new()
const CHEST: int = 6
const SLUICE: int = 8
const WINCH: int = 9
const SIGN: int = 10
const GATE: int = 11
const ROWAN: int = 13
const BOWER: int = 14
const SMITH := 15
const HERB := 16
const CHOIR := HERB+3
var forge := LanternForge.new()
var choir: LanternHymn
var school: RefCounted = LanternSchool.new()
var pupil: bool = false
const SHRINE: int = 12
var glen: LanternBirch
var mill: LanternMill
var vault: LanternVault
var hunt: LanternHunt
var garlands: LanternGarlands
var weir: LanternWeir
var field_draft: bool = false
var lantern: LanternHandLamp
var arms: LanternArms
const SPAWN: Vector3 = Vector3(94.45,38.14,119.54)
const TOWN: String = "res://assets/baked/night_market.scn"
const TARGET_NONE: int = -1
const MERCHANT: int = 3
const BELL: int = 4
const WELL: int = 5
const PULSE: float = 4.5
enum Mode { PLAY, PAUSED, OFFER, EPILOGUE, RESET, TITLE, VICTORY, FORM, GOODS, SCHOOL, BOOK, MAP, RIDE, WELCOME, SETTINGS, COMPANY, FORGE, SAVED }
var atlas: RefCounted = LanternAtlas.new()
var journal: RefCounted = LanternJournal.new()

var draft: LanternCompany
var editing: int = 0
var ward: LanternWard
var shade: LanternShade
var rite: LanternRite = LanternRite.new()
var hud: LanternDisplay
var player: CharacterBody3D = CharacterBody3D.new()
var refrain: Node
var standing_eye: Transform3D
var eye: WardView = preload("res://src/render/ward_view.tscn").instantiate()
var panel: Mode = Mode.TITLE
var choice_index := 0
var hovered_choice := -1
var current: int = TARGET_NONE
var save_failed := false
var notice: String = ""
var notice_left: float = 0.
var day: float = 0.
var cooldown: float = 0.
var hit: float = 0.
var time: float = 0.
var steps: float = 0.
var bob: float = 0.
var joystick: Vector2 = Vector2.ZERO
var touch: bool = false
var left_finger: int = -1
var right_finger: int = -1
var pad: bool = false
var held: Array[bool] = [false,false]
var active: bool = false
var race: Node
var bells: Node
var hearth: Node
var clips := EngineVoiceOutput.ClipGroup.new()
var sounds: Dictionary = {}
var options := LanternOptions.new()
var pad_test := LanternPadTest.new()
var controls := EngineInputHost.new()
var controller := -1
var footfalls := SceneryChance.stream(827)
var previous_mouse: Input.MouseMode

func _ready() -> void:
	previous_mouse = controls.pointer_mode()
	if not ResourceLoader.exists(TOWN):
		var error: Label = Label.new()
		error.text = "Hill town needs a bake. Run tools/market/build.py from the repository root."
		add_child(error)
		return
	var town: Node3D = load(TOWN).instantiate()
	add_child(town)
	add_child(player)
	var capsule: CapsuleShape3D = CapsuleShape3D.new()
	capsule.height = 1.8
	capsule.radius = .36
	var collider: CollisionShape3D = CollisionShape3D.new()
	collider.shape = capsule
	collider.position.y = .91
	player.add_child(collider)
	player.floor_max_angle = deg_to_rad(46.)
	player.floor_snap_length = .38
	player.floor_constant_speed = true
	player.add_child(eye)
	options.apply(self)
	_home()
	# Wait for the baked collision to enter the physics space before planting props.
	await get_tree().physics_frame
	ward = LanternWard.new(self)
	ward.build(town,eye)
	mill = LanternMill.new(self,ward)
	glen = LanternBirch.new(self,ward)
	choir = LanternHymn.new(self,ward,glen.stream)
	lantern = LanternHandLamp.new(eye,ward._material)
	arms = LanternArms.new(eye)
	shade = LanternShade.new(self,ward.goals[2],ward._material)
	hud = LanternDisplay.new()
	hud.game = self
	add_child(hud)
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	touch = DisplayServer.is_touchscreen_available()
	rite.resume()
	garlands = LanternGarlands.new(self,ward)
	garlands.sync(rite)
	choir.sync(rite,true)
	glen.rowan.move_in(rite.invited)
	glen.bower.unlock(rite.bower)
	atlas.reset(rite)
	hunt = LanternHunt.new(self)
	hunt.prepare(self)
	weir = LanternWeir.new(self)
	weir.prepare(self)
	glen.flame.visible = rite.company.blessed
	mill.apply(rite.mill,true)
	ward.sync_chests(rite.company.bag.claimed,true)
	glen.sync_flowers(rite.company.bag)
	ward.set_beacons(rite.fires)
	ward.jewel.visible = not rite.silver and not rite.lit(2)
	day = 1. if rite.dawn else 0.
	ward.update(eye.global_position,rite.entrusted,day)
	for key: String in ["matins","ignite","night","hearth","step","chime","ward","wail","strike","bolt","race","chain","glen","hunt","invitation","canticle","anvil","peal","veil","scales","resonance","quarry","rattle","bellow","deluge"]:
		sounds[key] = load("res://src/market/audio/"+key+".ogg")
	WardDriver.new().attach(self,_step,receive_input,_resize,_pads_changed)
	_select_pad()
	_resize()
	active = true
	_capture()

func _resize() -> void:
	var size: Vector2 = get_viewport().get_visible_rect().size
	get_viewport().scaling_3d_scale = clampf(minf(640./size.x,360./size.y),.25,1.)

func _start() -> void:
	if rite.unreadable:
		_show(Mode.RESET)
		return
	_show(Mode.PLAY)
	_sound("night",-19.,true)
	race = _sound("race",-80.,true)
	bells = _sound("glen",-80.,true)
	hearth = _sound("hearth",-26.,true)
	if rite.underground:
		_descend()
	elif rite.at_weir:
		_land(Transform3D(Basis(Vector3.UP,-PI/2),Vector3(81,22.95,-9)))
		_tell("Silk Weir   ·   Beyond the falls")
	elif rite.at_choir:
		_land(Transform3D(Basis(Vector3.UP,PI/2),LanternHymn.ROOT+Vector3.RIGHT*5.))
	elif rite.at_bower:
		_land(glen.bower.landing)
		_tell("The Bower Lift   ·   Amber Glen")
	elif rite.at_shrine:
		_recover()
	elif rite.entrusted:
		_tell("Dawn over the Fold" if rite.dawn else "The watch resumes")

	if rite.recovered:
		if below(): vault.say("Recovered the previous checkpoint.",6.)
		else: _tell("Recovered the previous checkpoint.",6.)

func _exit_tree() -> void:
	options.restore_audio()
	clips.stop(self)
	controls.set_pointer_mode(previous_mouse)

func _capture() -> void:
	if not touch and panel in [Mode.PLAY,Mode.RIDE]:
		controls.set_pointer_mode(Input.MOUSE_MODE_CAPTURED)
	else:
		controls.set_pointer_mode(Input.MOUSE_MODE_VISIBLE)

func _home() -> void:
	if arms!=null: arms.stow()
	if hunt!=null and hunt.entered:
		hunt.leave(self)
	if weir!=null and weir.entered:
		weir.leave(self)
	player.position = SPAWN
	player.velocity = Vector3.ZERO
	player.rotation = Vector3.ZERO
	eye.position.y = 1.61
	eye.rotation = Vector3(.087,0,0)

func _recover() -> void:
	_home()
	if rite.company.blessed:
		player.position = glen.shrine+Vector3(0,.27,2.)
		rite.at_shrine = true
		rite.company.rest()
		rite.health = 3
		_tell("You wake beneath the birches.")
	else:
		_tell("Sable pulled you from the dark. Your fires still burn.")

func _rest() -> void:
	var first: bool = not rite.company.blessed
	rite.company.blessed = true
	rite.company.rebuild()
	rite.health = 3
	rite.at_shrine = true
	rite.at_bower = false
	glen.flame.visible = true
	cooldown = 0.
	shade.reset()
	_sound("matins" if first else "chime",-11.)
	_tell("Blessing of the birches   ·   +8 maximum mana for each hero" if first else "Rested   ·   Health and mana restored",4.)
	_save()

func _sound(key: String, volume: float, loop: bool = false) -> Node:
	return clips.play(self,sounds[key],volume,loop)

func _tell(words: String, duration: float = 3.) -> void:
	notice = words
	notice_left = duration

func below() -> bool:
	return vault!=null and vault.entered

func fighting() -> bool:
	return below() or hunt.entered or weir.entered

func encounter() -> LanternEncounter:
	return vault if below() else weir if weir.entered else hunt

func _form(field: bool, lesson: bool = false) -> void:
	pupil = lesson
	field_draft = field
	draft = LanternCompany.new()
	draft.blessed = rite.company.blessed
	draft.chorus = rite.company.chorus
	draft.rebuild()
	editing = 0
	_show(Mode.FORM)
	hud.prepare_name()

func _descend() -> void:
	if not rite.formed:
		_form(false)
		return
	_arrive_cistern()
	_show(Mode.PLAY)
	_save()

func _arrive_cistern() -> void:
	if vault==null:
		vault = LanternVault.new(self)
		vault.assemble()
	vault.seals = rite.seals
	vault.finished = rite.completed
	rite.visited_lift = true
	vault.arrive(self)

func _land(at: Transform3D) -> void:
	arms.stow()
	player.position = at*Vector3(0,.085,.38)
	player.rotation = Vector3(0,at.basis.get_euler().y+PI,0)
	player.velocity = Vector3.ZERO
	eye.rotation = Vector3.ZERO
	current = TARGET_NONE

func _cross_bower(rising: bool) -> void:
	if rising:
		vault.clear_effects()
		vault.company.rest()
		vault.entered = false
		vault.rival = -1
		rite.bower = true
		rite.at_bower = true
		glen.bower.unlock(true)
		_land(glen.bower.landing)
		ward.update(eye.global_position,rite.entrusted,day)
		_tell("The Bower Lift   ·   The spring lies east",4.)
	else:
		_arrive_cistern()
		_land(vault.bower.landing)
		vault.update(eye.global_position,true,0.)
		vault.say("The Glass Court   ·   West to the crossing",3.)
	_save()

func _surface() -> void:
	vault.clear_effects()
	vault.company.rest()
	vault.entered = false
	_home()
	_show(Mode.PLAY)
	_save()

func _save() -> bool:
	ward.sync_chests(rite.company.bag.claimed)
	glen.sync_flowers(rite.company.bag)
	rite.underground = below()
	rite.at_choir = choir.inside(self) and rite.song>=0
	rite.at_weir = rite.formed and not below() and (weir.inside(self) or weir.on_walk(self))
	if rite.at_weir or rite.at_choir:
		rite.at_bower = false
		rite.at_shrine = false
	elif choir.entered and rite.company.blessed and not below() and player.position.z<0.:
		rite.at_shrine = true
	if below() or player.position.z>8.:
		rite.at_shrine = false
	if below() or rite.at_shrine or player.position.z>8.:
		rite.at_bower = false
	if below():
		rite.seals = vault.seals
		rite.unsealed = vault.hall.unlocked
		rite.completed = vault.finished
	garlands.sync(rite)
	ward.set_beacons(rite.fires)
	ward.jewel.visible = not rite.silver and not rite.lit(2)
	save_failed = rite.save_progress()!=OK
	if save_failed:
		if fighting():
			encounter().say("Save failed. Pause and resume to retry.",5.)
		else:
			_tell("Save failed. Pause and resume to retry.",5.)
		return false
	return true

func _save_watch() -> void:
	if panel!=Mode.PAUSED: return
	if _save():
		_show(Mode.SAVED)
	else:
		_show(Mode.PAUSED)

func leave_label() -> String:
	return "Return to title" if OS.has_feature("web") else "Quit game"

func _leave_saved_watch() -> void:
	active = false
	WardDriver.leave(self)

func _show(mode: Mode) -> void:
	if panel==Mode.VICTORY:
		eye.transform = standing_eye
		vault.hall.pendulum.rotation.z = 0.
		vault.hall.daylight.visible = true
	if panel==Mode.FORM:
		hud.edit.hide()
		hud.edit.release_focus()
	panel = mode
	choice_index = 1 if mode==Mode.RESET else 0
	hovered_choice = -1
	if below(): vault.pause_cue(mode!=Mode.PLAY)
	if weir!=null and weir.entered: weir.pause_cue(mode!=Mode.PLAY)
	joystick = Vector2.ZERO
	left_finger = -1
	right_finger = -1
	_capture()
	hud.queue_redraw()

func _resume_play() -> void:
	_show(Mode.PLAY)
	if save_failed and _save():
		if fighting(): encounter().say("Watch saved.",3.)
		else: _tell("Watch saved.")

func _pause() -> void:
	if panel==Mode.TITLE:
		return
	if panel==Mode.FORM and field_draft and not pupil:
		if weir.inside(self):
			player.position = Vector3(72.,22.99,-9.)
		else:
			player.position.z = hunt.border+.65
		player.velocity = Vector3.ZERO
		_show(Mode.PLAY)
	elif panel==Mode.RESET:
		_show(Mode.TITLE if hearth==null else Mode.PAUSED)
	elif panel==Mode.PLAY:
		_show(Mode.PAUSED)
	elif panel==Mode.PAUSED:
		_resume_play()
	else:
		_show(Mode.PLAY)

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and active:
		if panel==Mode.PLAY: _show(Mode.PAUSED)
		if panel==Mode.SCHOOL: school.cancel(self)

func _select_pad() -> void:
	var pads: Array[int] = []
	controls.connected_pads(pads)
	controller = pads[0] if not pads.is_empty() else -1
	held.fill(false)

func _pads_changed(device: int, connected: bool) -> void:
	if connected and controller<0:
		controller = device
	elif not connected and controller==device:
		_select_pad()
		pad = controller>=0
		if active and panel==Mode.PLAY: _show(Mode.PAUSED)

func _choice_count() -> int:
	match panel:
		Mode.PAUSED: return 5
		Mode.OFFER: return 3
		Mode.RESET, Mode.WELCOME, Mode.SAVED: return 2
		Mode.EPILOGUE: return 1
	return 0

func _menu_input(event: InputEvent) -> bool:
	var count := _choice_count()
	if count==0: return false
	if event is InputEventMouseMotion and event.device!=InputEvent.DEVICE_ID_EMULATION:
		# Hover is a preview only. A passing mouse must never arm a restart.
		hovered_choice = -1
		var point := hud.local_point(event.position)
		for i: int in count:
			if hud.choice(i).has_point(point): hovered_choice = i
		hud.queue_redraw()
		return true
	if not event.is_pressed() or event.is_echo(): return false
	var step := 0
	if event is InputEventKey:
		match event.physical_keycode:
			KEY_UP: step = -1
			KEY_DOWN: step = 1
			KEY_E, KEY_ENTER, KEY_KP_ENTER: pass
			_: return false
		pad = false
	elif event is InputEventJoypadButton:
		match event.button_index:
			JOY_BUTTON_DPAD_UP: step = -1
			JOY_BUTTON_DPAD_DOWN: step = 1
			JOY_BUTTON_A: pass
			_: return false
		pad = true
	else:
		return false
	touch = false
	hovered_choice = -1
	if step==0:
		_choose(choice_index)
	else:
		choice_index = posmod(choice_index+step,count)
		hud.queue_redraw()
	return true

func receive_input(event: InputEvent) -> void:
	if not active:
		return
	if event is InputEventJoypadMotion or event is InputEventJoypadButton:
		if event.device!=controller:
			var deliberate: bool = event.is_pressed() if event is InputEventJoypadButton else absf(event.axis_value)>.5
			if event is InputEventJoypadMotion and event.axis in [JOY_AXIS_TRIGGER_LEFT,JOY_AXIS_TRIGGER_RIGHT]:
				deliberate = event.axis_value>=options.schema.trigger_press
			if not deliberate: return
			controller = event.device
			held.fill(false)
	# Keep trigger releases in sync while a menu owns the other inputs.
	if event is InputEventJoypadMotion and event.axis in [JOY_AXIS_TRIGGER_LEFT,JOY_AXIS_TRIGGER_RIGHT]:
		var hand: int = 0 if event.axis==JOY_AXIS_TRIGGER_RIGHT else 1
		if event.axis_value<=options.schema.trigger_release:
			held[hand] = false
		elif event.axis_value>=options.schema.trigger_press and not held[hand]:
			held[hand] = true
			if fighting() and panel==Mode.PLAY:
				pad = true
				_act(-1,hand==1)
		return
	if panel==Mode.RIDE: return
	if _menu_input(event): return
	if panel==Mode.SETTINGS:
		if pad_test.handle(self,event): return
		options.handle(self,event)
		return
	if panel==Mode.MAP:
		atlas.handle(self,event)
		return
	if panel==Mode.BOOK:
		journal.handle(self,event)
		return
	if panel==Mode.SCHOOL:
		school.handle(self,event)
		return
	if panel==Mode.FORGE:
		forge.handle(self,event)
		return
	if panel==Mode.COMPANY:
		companions.handle(self,event)
		return
	if panel==Mode.GOODS:
		trade.handle(self,event)
		return
	if panel==Mode.FORM:
		_formation_input(event)
		return
	if event is InputEventScreenTouch:
		var finger: InputEventScreenTouch = event
		touch = true
		if not finger.pressed:
			if finger.index==left_finger:
				left_finger = -1
				joystick = Vector2.ZERO
			if finger.index==right_finger:
				right_finger = -1
			return
		var point: Vector2 = hud.local_point(finger.position)
		if panel!=Mode.PLAY:
			_panel_click(point)
		elif atlas.corner(hud).has_point(point):
			atlas.open(self)
		elif point.distance_to(hud.book_at())<34.:
			journal.open(self)
		elif point.distance_to(hud.bag_at())<34.:
			trade.open(self,false)
		elif fighting() and hud.hero_at(point)>=0:
			_act(hud.hero_at(point),point.y>hud._card(hud.hero_at(point)).get_center().y)
		elif point.distance_to(hud.menu_at())<36.:
			_pause()
		elif point.distance_to(hud.action_at())<49.:
			_use()
		elif point.distance_to(hud.pulse_at())<45.:
			_pulse()
		elif point.x<hud.width*.45:
			left_finger = finger.index
			joystick = ((point-hud.stick_at())/55.).limit_length()
		else:
			right_finger = finger.index
	elif event is InputEventScreenDrag:
		var drag: InputEventScreenDrag = event
		if drag.index==left_finger:
			joystick = ((hud.local_point(drag.position)-hud.stick_at())/55.).limit_length()
		elif drag.index==right_finger:
			_look(options.aim(drag.relative*-.004,"drag"))
	elif event is InputEventMouseMotion and panel==Mode.PLAY and controls.pointer_mode()==Input.MOUSE_MODE_CAPTURED:
		_look(options.aim((event as InputEventMouseMotion).relative*-.0028,"mouse"))
	elif event is InputEventMouseButton and event.is_pressed() and event.device!=InputEvent.DEVICE_ID_EMULATION:
		var click: InputEventMouseButton = event
		if panel!=Mode.PLAY:
			if click.button_index==MOUSE_BUTTON_LEFT:
				_panel_click(hud.local_point(click.position))
		elif controls.pointer_mode()!=Input.MOUSE_MODE_CAPTURED:
			_capture()
		elif fighting() and click.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			encounter().company.step(-1 if click.button_index==MOUSE_BUTTON_WHEEL_UP else 1)
		elif click.button_index==MOUSE_BUTTON_LEFT:
			_use()
		elif click.button_index==MOUSE_BUTTON_RIGHT:
			_pulse()
	elif event is InputEventKey and event.is_pressed() and not event.is_echo():
		pad = false
		match (event as InputEventKey).physical_keycode:
			KEY_1, KEY_2, KEY_3, KEY_4:
				if fighting() and panel==Mode.PLAY:
					_act((event as InputEventKey).physical_keycode-KEY_1,(event as InputEventKey).shift_pressed)
			KEY_C:
				if panel==Mode.PLAY: companions.open(self)
			KEY_G:
				if panel==Mode.PLAY: atlas.open(self)
			KEY_J:
				if panel==Mode.PLAY: journal.open(self)
			KEY_I, KEY_TAB:
				if panel==Mode.PLAY:
					trade.open(self,false)
			KEY_ESCAPE, KEY_P: _pause()
			KEY_E, KEY_ENTER: _use()
			KEY_SPACE: _pulse()
			KEY_R: _reset_request()
			KEY_H: _return_request()
			KEY_F: _seek_ring()
			KEY_M: _toggle_sound()
			KEY_O: options.open(self)
	elif event is InputEventJoypadButton and event.is_pressed():
		pad = true
		match (event as InputEventJoypadButton).button_index:
			JOY_BUTTON_LEFT_SHOULDER, JOY_BUTTON_RIGHT_SHOULDER:
				if fighting() and panel==Mode.PLAY:
					encounter().company.step(-1 if event.button_index==JOY_BUTTON_LEFT_SHOULDER else 1)
			JOY_BUTTON_DPAD_RIGHT:
				if panel==Mode.PLAY: companions.open(self)
			JOY_BUTTON_DPAD_DOWN:
				if panel==Mode.PLAY: atlas.open(self)
			JOY_BUTTON_DPAD_UP:
				if panel==Mode.PLAY: journal.open(self)
			JOY_BUTTON_A: _use()
			JOY_BUTTON_X:
				if panel==Mode.PAUSED: options.open(self)
				else: _pulse()
			JOY_BUTTON_B, JOY_BUTTON_START: _pause()
			JOY_BUTTON_Y:
				if panel==Mode.PLAY:
					trade.open(self,false)
				elif panel==Mode.OFFER:
					_seek_ring()
				else:
					_return_request()
			JOY_BUTTON_BACK: _reset_request()

func _act(slot: int = -1, skill: bool = false) -> void:
	var party: LanternCompany = encounter().company
	var who: int = party.ready_slot() if slot==-1 else slot
	if who<0:
		return
	if who<party.SIZE and party.dazed(who):
		encounter().say(party.names[who]+" is dazed.",.91)
		return
	if party.begin(who,skill):
		arms.commit(party,who)
	elif party.health[who]>0 and party.delay[who]<=0.:
		encounter().say(party.names[who]+" needs mana. Rest at the "+("lift." if below() else "spring."),1.4)

func _commit_name() -> void:
	var label: String = hud.edit.text.strip_escapes().strip_edges()
	if not label.is_empty():
		draft.names[editing] = label
	hud.edit.release_focus()

func _select_hero(slot: int) -> void:
	_commit_name()
	editing = posmod(slot,4)
	hud.prepare_name()

func _pick_job(index: int) -> void:
	draft.callings[editing] = draft.order[posmod(index,draft.order.size())]
	draft.rebuild()
	_sound("chime",-25.).pitch_scale = .8+.1*draft.order.find(draft.callings[editing])

func _formation_input(event: InputEvent) -> void:
	if not event.is_pressed() or event.is_echo():
		return
	var current_job: int = draft.order.find(draft.callings[editing])
	if event is InputEventKey:
		pad = false
		var key: Key = (event as InputEventKey).physical_keycode
		if hud.edit.has_focus():
			if key in [KEY_ESCAPE,KEY_ENTER,KEY_TAB]:
				_commit_name()
				hud.prepare_name()
				get_viewport().set_input_as_handled()
			return
		match key:
			KEY_UP, KEY_W: _select_hero(editing-1)
			KEY_DOWN, KEY_S: _select_hero(editing+1)
			KEY_LEFT, KEY_A: _pick_job(current_job-1)
			KEY_RIGHT, KEY_D: _pick_job(current_job+1)
			KEY_1, KEY_2, KEY_3, KEY_4: _select_hero(key-KEY_1)
			KEY_ENTER, KEY_E: _use()
			KEY_ESCAPE: _pause()
			KEY_F: _next_face()
			KEY_N:
				hud.edit.grab_focus()
				hud.edit.select_all()
				get_viewport().set_input_as_handled()
	elif event is InputEventJoypadButton:
		pad = true
		match (event as InputEventJoypadButton).button_index:
			JOY_BUTTON_DPAD_UP: _select_hero(editing-1)
			JOY_BUTTON_DPAD_DOWN: _select_hero(editing+1)
			JOY_BUTTON_DPAD_LEFT: _pick_job(current_job-1)
			JOY_BUTTON_DPAD_RIGHT: _pick_job(current_job+1)
			JOY_BUTTON_X: _next_face()
			JOY_BUTTON_A: _use()
			JOY_BUTTON_B: _pause()
	elif event is InputEventScreenTouch or event is InputEventMouseButton:
		if event is InputEventMouseButton and (event.device==InputEvent.DEVICE_ID_EMULATION or event.button_index!=MOUSE_BUTTON_LEFT):
			return
		if event is InputEventScreenTouch:
			touch = true
		var point: Vector2 = hud.local_point(event.position)
		for i: int in 4:
			if hud.member_rect(i).has_point(point):
				_select_hero(i)
				return
		for i: int in draft.order.size():
			if hud.job_rect(i).has_point(point):
				_pick_job(i)
				return
		if hud.face_rect().has_point(point):
			_next_face()
		elif hud.confirm_rect().has_point(point):
			_use()
		elif hud.back_rect().has_point(point):
			_pause()

func _next_face() -> void:
	draft.next_face(editing)
	_sound("step",-19.)
	hud.queue_redraw()

func _panel_click(point: Vector2) -> void:
	if panel==Mode.TITLE or (panel==Mode.VICTORY and hud.choice(0).has_point(point)):
		_use()
		return
	for i: int in _choice_count():
		if hud.choice(i).has_point(point):
			_choose(i)
			return

func _choose(index: int) -> void:
	if index==0:
		_use()
	elif panel==Mode.SAVED and index==1:
		_leave_saved_watch()
	elif panel==Mode.OFFER and index==1:
		_seek_ring()
	elif panel==Mode.PAUSED:
		match index:
			1: _return_request()
			2: _reset_request()
			3: options.open(self)
			4: _save_watch()
	else:
		_pause()

func _toggle_sound() -> void:
	options.value.sound = 1-options.value.sound
	options.apply(self)
	hud.settings_error = options.save_file()!=OK
	var message := "Sound off" if options.value.sound==0 or options.value.volume==0 else "Sound on"
	if fighting(): encounter().say(message,1.3)
	else: _tell(message,1.3)
	hud.queue_redraw()

func _return_request() -> void:
	if panel==Mode.PAUSED and below():
		_surface()
	elif panel==Mode.PAUSED:
		_home()
		_save()
		_show(Mode.PLAY)

func _reset_request() -> void:
	if panel==Mode.PAUSED:
		_show(Mode.RESET)

func _look(turn: Vector2) -> void:
	player.rotate_y(turn.x)
	eye.rotation.x = clampf(eye.rotation.x+turn.y,-1.23,1.28)

func _seek_ring() -> void:
	if panel!=Mode.OFFER:
		return
	rite.accept()
	rite.seeking = true
	_tell("Follow the south road down to the well.")
	_save()
	_sound("chime",-14.)
	_show(Mode.PLAY)

func _use() -> void:
	match panel:
		Mode.TITLE:
			_start()
			return
		Mode.OFFER:
			rite.accept()
			_tell("Light the three bowls. Sable trades here.")
			_save()
			_sound("chime",-14.)
			_show(Mode.PLAY)
			return
		Mode.FORM:
			_commit_name()
			draft.bag = rite.company.bag
			rite.company = draft
			rite.formed = true
			if field_draft:
				if pupil:
					school.open(self)
				else:
					_show(Mode.PLAY)
				_save()
			else:
				_descend()
			return
		Mode.EPILOGUE:
			_descend()
			return
		Mode.WELCOME:
			rite.welcomed = true
			rite.company.rest()
			rite.health = 3
			var saved := _save()
			_sound("invitation",-12.)
			trade.open(self,true)
			if not saved:
				trade.success = false
				trade.note = "Save failed. Changes last until you quit."
			return
		Mode.VICTORY:
			_show(Mode.PLAY)
			_surface()
			return
		Mode.SAVED:
			_show(Mode.PLAY)
			return
		Mode.PAUSED:
			_resume_play()
			return
		Mode.RESET:
			if below():
				vault.clear_effects()
				vault.entered = false
			rite = LanternRite.new()
			choir.sync(rite,true)
			journal.page = 0
			atlas.reset(rite)
			hunt.leave(self)
			weir.leave(self)
			mill.apply(0,true)
			glen.flame.visible = false
			glen.rowan.move_in(false)
			glen.bower.unlock(false)
			day = 0.
			cooldown = 0.
			time = 0.
			hit = 0.
			shade.reset()
			notice_left = 0.
			_home()
			_save()
			if hearth==null:
				_start()
			else:
				_show(Mode.PLAY)
			return
	if below():
		if vault.bower.nearby(self):
			glen.bower.start(self)
		elif player.position.distance_to(LanternVault.LIFT)<2.8:
			_surface()
		elif vault.near_shell(player.position):
			vault.take_shell(self)
		elif vault.quarry.leaf.visible and player.position.distance_to(LanternQuarry.ALTAR)<2.78:
			vault.take_leaf(self)
		elif vault.hall.near_bell(player.position):
			vault.finished = true
			_save()
			arms.stow()
			standing_eye = eye.transform
			vault.hall.end_time = 0.
			if is_instance_valid(refrain):
				refrain.stop()
				refrain.queue_free()
			refrain = _sound("resonance",-7.)
			_show(Mode.VICTORY)
			vault.reveal(self,0.)
		elif player.position.distance_to(LanternVault.HEART)<3.5:
			if vault.seals!=3:
				vault.say("The Heart waits for copper and glass.")
			elif not vault.hall.unlocked:
				vault.hall.release(self)
				vault.say("The seals turn. Cross the span to the bell.",4.)
				_save()
			else:
				vault.say("Across the span, the last bell waits.")
		else:
			_act()
		return
	if weir.entered:
		if not weir.cut(self): _act()
		return
	if hunt.entered:
		_act()
		return
	current = _target()
	if current>=CHOIR:
		choir.use(self,current-CHOIR)
	elif current>=HERB:
		var herb := LanternGoods.HERBS[current-HERB]
		var bag := rite.company.bag
		if bag.grant(herb):
			_sound("chime",-12.).pitch_scale = 1.+.18*(current-HERB)
			_tell(herb+"   ·   +1 tea   ·   Tea now cures "+bag.rewards[herb].label,4.)
			_save()
	elif current==SMITH:
		forge.open(self)
	elif current==BOWER:
		if rite.bower:
			glen.bower.start(self)
		else:
			_tell("The chain is fastened below, in the Glass Court.",4.)
	elif current==ROWAN:
		if not rite.met_rowan:
			rite.met_rowan = true
			_save()
		if rite.formed:
			school.open(self)
		else:
			_form(true,true)
	elif current==SHRINE:
		_rest()
	elif current>=SLUICE:
		_work_mill()
	elif current>=CHEST:
		var chest: RefCounted = ward.chests[current-CHEST]
		var bag: RefCounted = rite.company.bag
		if bag.grant(chest.source):
			var reward: Dictionary = bag.rewards[chest.source]
			_sound("chime",-9.)
			_tell("+%d coins    ·    %s" % [reward.coins,bag.items[reward.item].title])
			_save()
	elif current==MERCHANT:
		if not rite.entrusted:
			_show(Mode.OFFER)
		elif rite.completed and not rite.welcomed:
			_show(Mode.WELCOME)
		else:
			if rite.welcomed: rite.company.rest()
			rite.health = 3
			trade.open(self,true)
	elif current==WELL:
		if rite.recover_ring():
			_sound("chime",-10.)
			_tell("Iven’s silver ring. Take it to the burial fire.",4.)
			_save()
		else:
			_tell("The silver bears a name. Ask Sable about it.")
	elif current==BELL:
		if rite.dawn:
			_descend()
		elif rite.ring():
			_save()
			_sound("matins",-6.)
			_show(Mode.EPILOGUE)
		else:
			_tell("The bell waits for all three flames.")
	elif current>=0:
		if not rite.entrusted:
			_tell("Ask Sable for a coal at the red awning.")
		elif current==2 and not rite.silver and not rite.lit(2) and shade.stagger<=0.:
			_tell("Repel the shade to break its hold on the fire.",1.6)
		elif rite.kindle(current):
			ward.moths[current].scatter(time)
			_sound("ignite",-5.)
			if current==2 and rite.reconciled():
				_tell("Iven takes his ring. The cold leaves the hill.",4.)
				_sound("chime",-10.)
			else:
				_tell(LanternRite.NAMES[current]+"  ·  +8 coins")
			_save()
		else:
			_tell("This flame is safe.")

func _target() -> int:
	var note: int = choir.target(self)
	if note>=0: return CHOIR+note
	var points: Array[Vector3] = ward.goals.duplicate()
	points.append(ward.merchant)
	points.append(ward.bell)
	points.append(ward.well)
	for chest: RefCounted in ward.chests:
		points.append(chest.latch)
	points.append_array(mill.goals)
	points.append(glen.focus)
	points.append(glen.teacher)
	points.append(glen.bower.handle)
	points.append(ward.smith.target)
	for flower: Node3D in glen.flowers:
		points.append(flower.global_position+Vector3.UP)
	if glen.bower.nearby(self):
		return BOWER
	var best: float = .46
	var result: int = TARGET_NONE
	for i: int in points.size():
		if i==BOWER or (i>=HERB and not glen.flowers[i-HERB].visible): continue
		if (i==WELL and not ward.jewel.visible) or (i>=CHEST and i<SLUICE and ward.chests[i-CHEST].opened) or (i==GATE and rite.mill==2):
			continue
		var ray: Vector3 = points[i]-eye.global_position
		if ray.length()>(3.15 if i in [MERCHANT,SMITH] else 2.45):
			continue
		var score: float = ray.normalized().dot(-eye.global_basis.z)
		if score>best:
			best = score
			result = i
	return result

func _work_mill() -> void:
	match current:
		SLUICE:
			if rite.mill==0:
				rite.mill = 1
				mill.apply(1)
				_sound("ward",-11.)
				_tell("Water rushes down the flume. Find the mill winch.",4.)
				_save()
			else:
				_tell("The sluice is open.")
		WINCH:
			if rite.mill==0:
				_tell("Dry wheel. Open the sluice on the wall walk.")
			elif rite.mill==1:
				rite.mill = 2
				mill.apply(2)
				rite.company.bag.grant("mill")
				_sound("chain",-9.)
				_tell("North gate raised   ·   Sapphire pin and 14 coins",5.)
				_save()
			else:
				_tell("The north gate stands open.")
		GATE:
			_tell("Barred from the valley. Cross the timber walk west of here.",4.)
		SIGN:
			_tell("West   ·   Timber walk       East   ·   North gate",4.)

func on_mill_road() -> bool:
	return not below() and player.position.z<(56. if rite.mill==2 else 81.) and absf(player.position.x-97.)<31.

func objective() -> int:
	if on_mill_road():
		return [SLUICE,WINCH,GATE][rite.mill]
	if not rite.entrusted or (rite.completed and not rite.welcomed):
		return MERCHANT
	if rite.dawn:
		return BELL
	if rite.seeking:
		return WELL
	if rite.silver and not rite.lit(2):
		return 2
	var nearest: float = INF
	var choice: int = BELL
	for i: int in ward.goals.size():
		if rite.lit(i):
			continue
		var d: float = ward.goals[i].distance_to(eye.global_position)
		if d<nearest:
			nearest = d
			choice = i
	return choice

func destination(index: int) -> Vector3:
	if index>=SLUICE:
		return mill.goals[index-SLUICE]
	if index==MERCHANT:
		return ward.merchant
	if index==WELL:
		return ward.well
	if index==BELL:
		return ward.bell
	return ward.goals[index]

func _pulse() -> void:
	if fighting() and panel==Mode.PLAY:
		_act(-1,true)
		return
	if panel!=Mode.PLAY or not rite.entrusted or cooldown>0. or rite.dawn:
		return
	cooldown = PULSE
	_sound("ward",-11.)
	if shade.repel(eye.global_position):
		_tell("The shade recoils. Light the burial fire!",1.6)
	elif shade.awake:
		_tell("Too far away. Let the shade approach.",1.5)

func _axis(x: JoyAxis, y: JoyAxis) -> Vector2:
	var raw: Vector2 = controls.stick(controller,x,y) if controller>=0 else Vector2.ZERO
	var look: bool = x==JOY_AXIS_RIGHT_X
	var shaped := options.shape(raw,look)
	if shaped.length()>.12: pad = true
	return options.aim(shaped,"stick") if look else shaped

func _step(clocks: ClockView) -> void:
	clips.collect()
	if panel==Mode.SETTINGS and pad_test.opened: pad_test.tick(self,clocks.interface_step())
	var delta := clocks.world_step()
	if not active:
		return
	if hearth==null or panel==Mode.TITLE:
		return
	if panel==Mode.MAP or panel==Mode.BOOK:
		# Both can open before the first movement tick or during a map rebuild.
		atlas.survey(self)
		return
	if panel==Mode.VICTORY:
		vault.reveal(self,delta)
		return
	if panel==Mode.RIDE:
		glen.bower.tick(self,delta)
		return
	if panel==Mode.SCHOOL:
		school.tick(self,delta)
		return
	if panel==Mode.PLAY:
		time += delta
		notice_left = maxf(0.,notice_left-delta)
		hit = maxf(0.,hit-delta)
		cooldown = maxf(0.,cooldown-delta)
		var look: Vector2 = _axis(JOY_AXIS_RIGHT_X,JOY_AXIS_RIGHT_Y)
		look += Vector2(int(controls.key_down(KEY_RIGHT))-int(controls.key_down(KEY_LEFT)),
				int(controls.key_down(KEY_DOWN))-int(controls.key_down(KEY_UP)))
		_look(-look*delta*2.15)
		var move: Vector2 = Vector2(int(controls.key_down(KEY_D,true))-int(controls.key_down(KEY_A,true)),
				int(controls.key_down(KEY_S,true))-int(controls.key_down(KEY_W,true)))
		move += joystick+_axis(JOY_AXIS_LEFT_X,JOY_AXIS_LEFT_Y)
		_walk(move.limit_length(),delta)
		if rite.invited and not glen.rowan.settled and player.position.z> -25.:
			glen.rowan.move_in(true)
		glen.rowan.follow(eye.global_position,time,delta)
		atlas.survey(self)
		if below():
			vault.animate(time)
			vault.tick(self,delta)
			arms.tick(self,delta)
			hud.faces.tick(self,delta)
			lantern.holder.visible = false
			race.volume_db = -80.
			bells.volume_db = -80.
			hearth.volume_db = -48.
			hud.queue_redraw()
			return
		ward.animate(time)
		if player.position.z<hunt.border:
			if not rite.formed:
				_form(true)
				return
			hunt.tick(self,delta)
		elif hunt.entered:
			hunt.leave(self)
		if weir.inside(self):
			if not rite.formed:
				_form(true)
				return
			weir.tick(self,delta)
		elif weir.entered:
			weir.leave(self)
		arms.tick(self,delta)
		hud.faces.tick(self,delta)
		choir.tick(self,delta)
		mill.tick(delta)
		bells.volume_db = lerpf(-80.,-32. if hunt.rival>=0 or weir.rival>=0 else -14.,1.-smoothstep(4.,27.,player.position.z))
		if choir.entered: bells.volume_db = -42.
		var distance: float = eye.global_position.distance_to(mill.wheel.global_position)
		var gain: float = mill.speed * clampf(1.-distance/32.,0.,1.)
		race.volume_db = linear_to_db(maxf(.0001,gain*gain*.49))
		for chest: RefCounted in ward.chests:
			chest.tick(delta)
		current = _target()
		if shade.tick(delta,eye.global_position,rite.lit(2),time,rite.silver):
			hit = .58
			_sound("wail",-8.)
			if rite.wounded():
				shade.reset()
				_recover()
				_save()
			else:
				_tell("A shade strikes!  Repel it with your light.",1.5)
	if below():
		hud.queue_redraw()
		return
	if rite.dawn:
		day = move_toward(day,1.,delta*.18)
	lantern.swing(rite.entrusted and not rite.dawn and not touch and not fighting(),time,bob,cooldown)
	ward.sable.follow(eye.global_position,time)
	ward.smith.work(self,time)
	for moths: RefCounted in ward.moths: moths.fly(time,eye.global_position)
	garlands.tick(time)
	var ghost: Vector3 = shade.puppet.position
	var radiance: float = 0. if rite.lit(2) else 4.+2.*shade.winding
	ward.update(eye.global_position,rite.entrusted,day,Vector4(ghost.x,ghost.y,ghost.z,radiance))
	hearth.volume_db = clampf(-10.-eye.global_position.distance_to(ward.merchant)*1.45,-51.,-13.)
	hud.queue_redraw()

func _walk(move: Vector2, delta: float) -> void:
	var direction: Vector3 = player.basis * Vector3(move.x,0,move.y)
	var run: bool = controls.key_down(KEY_SHIFT) or (controller>=0 and controls.pad_button_down(controller,JOY_BUTTON_LEFT_STICK if fighting() else JOY_BUTTON_LEFT_SHOULDER))
	var speed: float = 6. if run else 3.7
	if fighting(): speed *= rite.company.pace()
	player.velocity.x = direction.x*speed
	player.velocity.z = direction.z*speed
	player.velocity.y = -1. if player.is_on_floor() else player.velocity.y-19.*delta
	player.move_and_slide()
	if below() and player.position.y<6.:
		vault.arrive(self)
	elif not below() and (player.position.y < -2. or (player.position.z<2. and player.position.y<11.)):
		_recover()
		_save()
	var moved: float = player.get_position_delta().length() if player.is_on_floor() and move.length()>.01 else 0.
	steps += moved
	bob += moved*3.1
	eye.position.y = 1.61+.031*sin(bob)*options.value.sway
	if steps>1.8:
		steps = 0.
		_sound("step",-18.).pitch_scale = footfalls.randf_range(.88,1.1)
