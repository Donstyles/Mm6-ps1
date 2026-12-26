## Run via tools/market/build.py --test, with XDG_DATA_HOME set to an empty folder.
## No teleporting between objectives. Movement runs on the shipped town collision.
extends SceneTree

var game: Node
var failures: int = 0

func _initialize() -> void:
	if OS.get_environment("WARD_TEST_DIR")=="" or OS.get_environment("WARD_TEST_DIR")!=OS.get_environment("XDG_DATA_HOME") \
			or not OS.get_user_data_dir().begins_with(OS.get_environment("WARD_TEST_DIR")+"/"):
		push_error("Use the temporary save directory created by tools/market/build.py --test")
		quit(1)
		return
	await process_frame
	await _load()
	_check_saves()
	_check_recovery()
	_check_retry()
	_check_controls()
	_check_options()
	_check_lamp_fade()
	_expect(not game.rite.dawn and game.rite.fires==0,"fresh save")
	_expect(game.rite.chart.size()==1 and not game.atlas.surveyed.has(Vector2i(93,-44)),"unseen glen hidden")
	_trade_key(KEY_G)
	_expect(game.panel==game.Mode.MAP and not game.atlas.down,"open hill chart")
	var focus: Vector2 = game.atlas.center
	_trade_key(KEY_UP)
	_trade_key(KEY_SPACE)
	_expect(game.atlas.center.y<focus.y and game.atlas.zoom==2,"pan and zoom")
	_trade_key(KEY_F)
	var marked_point := Vector2i(game.atlas.center.round())
	_expect(game.rite.crosses.get(false)==marked_point,"mark surveyed ground at the paper cursor")
	var drag := InputEventScreenDrag.new()
	drag.relative = Vector2(50000,-50000)
	game.receive_input(drag)
	_expect(game.atlas.center==Vector2(0,240),"touch pan stays on the hill sheet")
	_trade_key(KEY_F)
	_expect(game.rite.crosses.get(false)==marked_point,"unexplored ground cannot displace the cross")
	_trade_key(KEY_C)
	_trade_key(KEY_TAB)
	_expect(game.atlas.center==focus and not game.atlas.down,"center and hide unseen sheet")
	_map_controls(focus)
	_trade_key(KEY_G)
	_trade_key(KEY_J)
	_expect(game.panel==game.Mode.BOOK and game.journal.entries.size()==1,"journal hides unseen places")
	_trade_key(KEY_ESCAPE)
	_expect(not game.rite.ring() and not game.rite.kindle(0),"no skipping the introduction")
	await _walk(Vector2(94.4,112.0))
	await _walk(Vector2(91.,111.8))
	_face(game.ward.merchant)
	game._use()
	_expect(game.panel==game.Mode.OFFER,"Sable offers the coal")
	game._use()
	_expect(game.rite.entrusted,"coal received")
	game._use()
	_trade_key(KEY_R)
	_expect(game.trade.herbal.opened,"Sable shows her brother’s drawings")
	_trade_key(KEY_ESCAPE)
	_expect(not game.trade.herbal.opened and "fieldbook" not in game.rite.company.bag.claimed,"leave the book at the counter")
	var page_tap := InputEventScreenTouch.new()
	page_tap.pressed = true
	page_tap.position = game.trade.herbal.tab(game.hud.centre).get_center()*game.hud.factor
	game.receive_input(page_tap)
	page_tap.position = game.trade.herbal.button(game.hud.centre,true).get_center()*game.hud.factor
	game.receive_input(page_tap)
	_trade_key(KEY_ENTER)
	_expect("fieldbook" in game.rite.company.bag.claimed and not "kettle" in game.rite.company.bag.claimed,"take the book by touch without learning the brew early")
	_trade_key(KEY_ESCAPE)
	_trade_key(KEY_ESCAPE)
	game.touch = false
	await _walk(Vector2(94.3,111.))
	await _walk(Vector2(97.55,107.3))
	_light(0)
	var flight: RefCounted = game.ward.moths[0]
	await physics_frame
	var wing: Transform3D = flight.bodies[0].transform
	var river: ShaderMaterial = game.glen.stream
	var water_time: float = river.get_shader_parameter("watch_time")
	_expect(water_time>0. and is_equal_approx(water_time,game.time),"river follows the watch clock")
	_trade_key(KEY_P)
	for i: int in 6: await physics_frame
	_expect(river.get_shader_parameter("watch_time")==water_time,"river holds during pause")
	_expect(flight.bodies[0].transform.is_equal_approx(wing) and flight.group.visible,"pause holds the flight above the bowl")
	_trade_key(KEY_P)
	await physics_frame
	await physics_frame
	_expect(river.get_shader_parameter("watch_time")>water_time,"river runs again after resume")
	_expect(not flight.bodies[0].transform.is_equal_approx(wing),"resume flight")
	_expect(not game.rite.kindle(0) and not game.rite.ring(),"cannot duplicate a flame or ring early")
	_expect(game.rite.wounded()==false and game.rite.wounded()==false and game.rite.wounded(),"third hit knocks the keeper out")
	_expect(game.rite.health==3 and game.rite.fires==1,"recovery preserves fire")
	await _walk(Vector2(93.7,108.))
	await _walk(Vector2(93.6,102.))
	await _walk(Vector2(93.5,92.6))
	_light(1)
	_expect(not flight.group.visible and flight.released<0.,"moths have left the lit market fire")
	await _walk(Vector2(93.6,102.))
	await _walk(Vector2(93.7,110.))
	await _walk(Vector2(91.,109.7))
	await _walk(Vector2(85.,109.))
	await _walk(Vector2(82.5,109.))
	game._pulse()
	_expect(game.shade.stagger>0.,"ward repels the shade")
	await _walk(Vector2(79.4,109.))
	_light(2)
	_expect(game.rite.fires==7,"all three fires")
	await _walk(Vector2(86.,109.))
	await _walk(Vector2(91.,109.7))
	await _walk(Vector2(93.8,109.))
	await _walk(Vector2(93.6,102.))
	await _walk(Vector2(92.6,93.))
	await _walk(Vector2(92.25,87.6))
	_face(game.ward.bell)
	game._use()
	_expect(game.rite.dawn and game.panel==game.Mode.EPILOGUE,"ring bell")
	game._pause()
	await _mill_route()
	await _drop()
	await _load()
	_expect(game.rite.dawn and game.rite.fires==7 and game.day==1.,"restore dawn")
	for flight_at_dawn: RefCounted in game.ward.moths:
		_expect(not flight_at_dawn.glow.visible and not flight_at_dawn.group.visible,"reload lit fires without replaying the flight")
	_expect(game.rite.chart.has(Vector2i(22,13)) and game.rite.chart.size()>10,"wall walk persists on map")
	_trade_key(KEY_J)
	_trade_key(KEY_DOWN)
	_expect(game.journal.page==1 and _recorded("The burial fire") and not _recorded("Iven’s ring"),"journal remembers hostile route")
	_trade_key(KEY_G)
	_expect(game.panel==game.Mode.MAP and game.atlas.from_book and game.atlas.center==Vector2(game.ward.merchant.x,game.ward.merchant.z),"view Sable on the survey")
	_trade_key(KEY_ESCAPE)
	_expect(game.panel==game.Mode.BOOK and game.journal.page==1,"back returns to the same entry")
	_trade_key(KEY_TAB)
	_expect(game.journal.entries[game.journal.page].title=="Rillbank","tab to the roads")
	var tab_tap := InputEventScreenTouch.new()
	tab_tap.pressed = true
	tab_tap.position = game.journal.tab(game.hud.centre,0).get_center()*game.hud.factor
	game.receive_input(tab_tap)
	_expect(game.journal.page==0,"touch the Watch tab")
	_trade_key(KEY_J)
	_expect(game.rite.mill==2 and game.mill.gate.position.y>41. and game.mill.fall.visible,"restore running mill and raised gate")
	for point: Vector2 in [Vector2(94.4,112),Vector2(93.7,108),Vector2(93.6,102),Vector2(92.6,93),Vector2(92.25,87.6)]:
		await _walk(point)
	await _gate_approach()
	await _walk(Vector2(100.4,51))
	await _glen_route()
	game._pause()
	game._reset_request()
	_expect(game.rite.dawn,"restart asks first")
	game._use()
	for flower: Node3D in game.glen.flowers: _expect(flower.visible,"new watch restores flowers")
	_expect(not game.glen.rowan.pavilion.visible and game.glen.rowan.body.collision_layer==0 and game.glen.teacher.z<0 and not game.rite.invited,"restart clears terrace and returns Rowan to the glen")
	_expect(not game.rite.entrusted and game.rite.fires==0,"reset clears quest")
	_expect(game.rite.company.bag.coins==0,"reset clears coins")
	_expect(game.rite.nets==0 and game.weir.moth.hp>0 and game.weir.cave.nets[0].visible and not game.rite.at_weir,"restart restores both nets")
	_expect(game.rite.mill==0 and game.mill.gate.position.y<38. and not game.mill.fall.visible,"reset shuts the north gate")
	_expect(game.rite.song== -1 and not game.rite.company.chorus and game.choir.crown.visible and game.choir.gate.position.y<23.,"restart resets the gate and crown")
	_expect(not game.rite.company.blessed and not game.glen.flame.visible,"restart clears blessing")
	await _walk(Vector2(95.2,113.8))
	_face(game.ward.chests[0].latch)
	game._use()
	game._use()
	_expect(game.rite.company.bag.coins==7 and game.rite.company.bag.counts.tea==1,"market chest opens once")
	await _walk(Vector2(94.4,112.0))
	await _walk(Vector2(91.,111.8))
	_face(game.ward.merchant)
	game._use()
	game._seek_ring()
	_expect(game.objective()==game.WELL and game.rite.seeking,"track the well")
	await _walk(Vector2(94.35,112.))
	await _walk(Vector2(94.5,120.))
	await _walk(Vector2(94.5,128.6))
	_face(game.ward.well)
	game._use()
	_expect(game.rite.silver and not game.ward.jewel.visible,"take the ring from the well")
	await _drop()
	await _load()
	_expect(game.ward.chests[0].opened and game.rite.company.bag.coins==7,"market chest stays open")
	_expect(game.rite.silver and game.objective()==2 and not game.ward.jewel.visible,"ring and compass persist on load")
	await _walk(Vector2(94.35,110.))
	await _walk(Vector2(91.,109.7))
	await _walk(Vector2(85.,109.))
	await _walk(Vector2(79.4,109.))
	_expect(not game.shade.awake and game.rite.health==3,"Iven recognises the ring")
	_light(2)
	_expect(game.rite.reconciled(),"return the ring without a fight")
	await _walk(Vector2(86.,109.))
	await _walk(Vector2(91.,109.7))
	await _walk(Vector2(97.55,107.3))
	_light(0)
	await _walk(Vector2(94.4,112.0))
	await _walk(Vector2(91.,111.8))
	_face(game.ward.merchant)
	game._use()
	_expect(game.panel==game.Mode.GOODS and game.trade.counter,"Sable opens her shop")
	_trade_key(KEY_E)
	_expect(game.rite.company.bag.counts.mantle==1 and game.rite.company.bag.coins==1,"paid 22 coins for mantle")
	_trade_key(KEY_E)
	_expect(game.rite.company.bag.counts.mantle==1 and game.rite.company.bag.coins==1,"insufficient funds")
	_trade_key(KEY_ESCAPE)
	await _walk(Vector2(94.4,112.0))
	await _walk(Vector2(93.7,108.))
	await _walk(Vector2(93.6,102.))
	await _walk(Vector2(93.5,92.6))
	_light(1)
	await _walk(Vector2(94.6,93.))
	await _walk(Vector2(96.28,91.18))
	_face(game.ward.chests[1].latch)
	game._use()
	_expect(game.rite.company.bag.counts.amber==1,"temple cache reached")
	await _walk(Vector2(94.6,93.))
	await _walk(Vector2(92.6,93.))
	await _walk(Vector2(92.25,87.6))
	_face(game.ward.bell)
	game._use()
	_expect(game.rite.dawn and game.rite.reconciled(),"peaceful ending")
	game._use()
	_expect(game.panel==game.Mode.FORM and not game.rite.formed,"first descent opens formation")
	game.hud.edit.text = "Not saved"
	_trade_key(KEY_F)
	_expect(game.draft.faces[0]=="corm" and game.draft.callings[0]=="warden","portrait choice independent of calling")
	game._pause()
	_expect(not game.rite.formed and game.rite.company.names[0]=="Aldith" and game.rite.company.faces[0]=="aldith","back discards draft")
	game._use()
	game.hud.edit.text = "Mara"
	var button: InputEventJoypadButton = InputEventJoypadButton.new()
	button.pressed = true
	button.button_index = JOY_BUTTON_X
	game.receive_input(button)
	_expect(game.draft.faces[0]=="corm","controller changes portrait")
	button.button_index = JOY_BUTTON_DPAD_DOWN
	game.receive_input(button)
	_expect(game.editing==1 and game.draft.names[0]=="Mara","controller changes formation slot")
	var tap: InputEventScreenTouch = InputEventScreenTouch.new()
	tap.pressed = true
	tap.position = game.hud.face_rect().get_center()*game.hud.factor
	game.receive_input(tap)
	_expect(game.draft.faces[1]=="wenna","touch changes portrait")
	tap.position = game.hud.job_rect(3).get_center()*game.hud.factor
	game.receive_input(tap)
	_expect(game.draft.callings[1]=="wayfarer","touch selects wayfarer")
	var key: InputEventKey = InputEventKey.new()
	key.pressed = true
	key.physical_keycode = KEY_4
	game.receive_input(key)
	key.physical_keycode = KEY_LEFT
	game.receive_input(key)
	_expect(game.draft.callings[3]=="tender","keyboard selects tender")
	key.physical_keycode = KEY_ENTER
	game.receive_input(key)
	_expect(game.below(),"bell descends to cistern")
	_trade_key(KEY_G)
	_expect(game.atlas.down,"Cistern sheet opens at lift")
	await physics_frame
	_trade_key(KEY_F)
	_expect(game.rite.crosses.has(true),"Cistern cross at the lift")
	_trade_key(KEY_TAB)
	_expect(not game.atlas.down,"switch to surface sheet")
	_expect(game.atlas.center==game.atlas.landing(game,false,false),"follow bell lift to temple")
	_trade_key(KEY_F)
	_expect(game.rite.crosses.size()==2,"the two map sheets have independent crosses")
	var marks_check := LanternRite.new()
	_expect(game._save() and marks_check.restore() and marks_check.crosses==game.rite.crosses,"save and load both crosses together")
	_trade_key(KEY_R)
	_expect(game.rite.crosses.has(true) and not game.rite.crosses.has(false),"erase affects only the open sheet")
	_trade_key(KEY_ESCAPE)
	_expect(game.vault.company.max_mana==[0,19,0,44],"correct class mana")
	_trade_key(KEY_I)
	_expect(game.panel==game.Mode.GOODS and not game.trade.counter,"open satchel at lift")
	_trade_key(KEY_SPACE)
	_expect(game.vault.company.bag.worn[0]=="mantle","equip after forming party")
	_trade_key(KEY_ESCAPE)
	game.vault.company.strike(16)
	_expect(game.vault.company.health[0]==98,"mantle reduces incoming damage")
	_trade_key(KEY_I)
	for i: int in 3:
		_trade_key(KEY_DOWN)
	_trade_key(KEY_ENTER)
	_expect(game.vault.company.health[0]==108 and game.vault.company.bag.counts.tea==0,"drink tea from satchel")
	_trade_key(KEY_ESCAPE)
	await _company_screen()
	game.touch = false
	var trigger: InputEventJoypadMotion = InputEventJoypadMotion.new()
	trigger.axis = JOY_AXIS_TRIGGER_RIGHT
	trigger.axis_value = .95
	game.receive_input(trigger)
	game.receive_input(trigger)
	_expect(game.vault.company.next==1,"held trigger only commits one hero")
	trigger.axis_value = .01
	game.receive_input(trigger)
	button.button_index = JOY_BUTTON_RIGHT_SHOULDER
	game.receive_input(button)
	_expect(game.vault.company.ready_slot()==2,"shoulder skips to next ready hero")
	await _walk(Vector2(400.,0.))
	await _arms()
	await _walk(Vector2(400.,-10.))
	game._use()
	_expect(not game.rite.unsealed and not game.vault.hall.unlocked and not game.rite.completed,"both seals required")
	await _walk(Vector2(398.5,-10.))
	_face(Vector3(398.5,game.eye.global_position.y,-21.))
	game.joystick = Vector2.UP
	for i: int in 120: await physics_frame
	game.joystick = Vector2.ZERO
	_expect(game.player.position.z> -14. and game.player.position.z< -13.,"closed gate bars the span")
	await _walk(Vector2(398.5,-7.))
	await _walk(Vector2(400.,0.))
	await _walk(Vector2(390.,0.))
	await _walk(Vector2(384.,0.))
	await _second_toll()
	await _walk(Vector2(384.,0.))
	await _fight(0)
	await _drop()
	await _load()
	_expect(game.below() and game.vault.seals==1 and game.vault.keepers[0].hp==0,"restore seal at lift")
	await _walk(Vector2(400.,0.))
	_expect(game.vault.company.bag.worn[0]=="mantle" and game.vault.company.bag.counts.amber==2,"equipment and keeper loot persist")
	_expect(game.vault.company.names[0]=="Mara" and game.vault.company.callings[3]=="tender" and game.vault.company.faces==["corm","wenna","wenna","tobin"],"formation and chosen portraits restored")
	await _walk(Vector2(410.,0.))
	await _dodge_note()
	await _walk(Vector2(416.,0.))
	await _fight(1)
	await _bower()
	await _walk(Vector2(406.,0.))
	await _walk(Vector2(400.,0.))
	await _quarry()
	await _walk(Vector2(400.,-10.))
	game._use()
	_expect(game.panel==game.Mode.PLAY and game.rite.unsealed and not game.rite.completed,"placing seals opens the Heart without finishing")
	for frame: int in 63: await physics_frame
	var hall: RefCounted = game.vault.hall
	var opening: float = hall.opening
	_expect(opening>0. and hall.obstacle.collision_layer!=0,"door holds until raised")
	_trade_key(KEY_J)
	_expect(_recorded("The crossing") and not _recorded("The Heart"),"journal distinguishes opening the gate from the ending")
	for frame: int in 18: await physics_frame
	_expect(hall.opening==opening,"gate motion follows the world clock")
	_trade_key(KEY_J)
	for frame: int in 100: await physics_frame
	_expect(hall.obstacle.collision_layer==0 and hall.stand.collision_layer==0 and not hall.dial.visible,"road clear after the seals turn")
	await _walk(Vector2(400.,-16.))
	await _drop()
	await _load()
	hall = game.vault.hall
	_expect(game.below() and hall.unlocked and not game.rite.completed and not hall.dial.visible,"open gate restored at lift")
	for z: int in [0,-9,-18,-24,-28]: await _walk(Vector2(400,z))
	_expect(game.rite.crosses.has(true) and not game.rite.crosses.has(false),"Cistern cross survives the checkpoint and reload")
	_expect(hall.near_bell(game.player.position) and game.atlas.surveyed.has(Vector2i(400,-32)),"reach the bell in the Heart")
	_trade_key(KEY_G)
	_expect(game.atlas.down and game.atlas.center.y< -26.,"survey the final span")
	_trade_key(KEY_ESCAPE)
	game._use()
	_expect(game.panel==game.Mode.VICTORY and game.rite.completed,"ring the last bell")
	for frame: int in 70: await physics_frame
	_expect(hall.daylight.visible and not game.arms.holder.visible and absf(hall.pendulum.rotation.z)>.02,"bell swings and windows light up")
	_trade_key(KEY_ESCAPE)
	_expect(game.panel==game.Mode.PLAY and game.eye.position.length()<2. and hall.near_bell(game.player.position),"close the ending and stand inside the Heart")
	game.options.value.sway = 0
	game._use()
	var still: Transform3D = game.eye.global_transform
	for frame: int in 305: await physics_frame
	_expect(game.eye.global_transform.is_equal_approx(still),"reduced motion holds the final camera still")
	game.options.value.sway = 1
	_expect(hall.end_time>4.8 and game.panel==game.Mode.VICTORY,"replay ending to party roll")
	var leave := InputEventScreenTouch.new()
	leave.position = game.hud.choice(0).get_center()*game.hud.factor
	leave.pressed = true
	game.receive_input(leave)
	_expect(not game.below() and game.player.position==game.SPAWN,"return to town")
	_expect(not game.arms.holder.visible and not game.arms.sleeve.visible,"stow party weapons on return")
	await _drop()
	await _load()
	_expect(game.rite.completed and not game.below(),"completed expedition saves in town")
	_expect(game.garlands.cords.visible and game.garlands.echoes.visible and game.objective()==game.MERCHANT,"two bells for Iven at the homecoming")
	await _walk(Vector2(94.4,112.0))
	await _walk(Vector2(91.,111.8))
	_face(game.ward.merchant)
	game._use()
	_expect(game.panel==game.Mode.WELCOME and not game.rite.welcomed,"Sable remembers the watch")
	_trade_key(KEY_ESCAPE)
	_expect(not game.rite.welcomed and game.panel==game.Mode.PLAY,"declining keeps the table available")
	game.rite.company.health[0] = 0
	game.rite.company.mana[3] = 0
	game._use()
	game._use()
	_expect(game.panel==game.Mode.GOODS and game.rite.welcomed and game.rite.company.health==game.rite.company.maximum and game.rite.company.mana==game.rite.company.max_mana,"rest with Sable and open counter")
	_trade_key(KEY_ESCAPE)
	await _forge()
	await _drop()
	await _load()
	_expect(game.rite.company.bag.forged==["mantle"] and game.rite.company.defense(0)==11,"worked armor and Stoneleaf stack after reload")
	_expect(game.rite.welcomed and game.objective()==game.BELL,"supper persists and trade no longer needs dialogue")
	_trade_key(KEY_J)
	_expect(_recorded("Tarn’s forge"),"smith records the work in the journal")
	_expect(_recorded("Homecoming") and _recorded("Iven’s ring") and _recorded("The Heart") and not _recorded("Rowan of the Ash"),"journal records peaceful ending and clears prior discoveries")
	for i: int in 60:
		if game.atlas.pending.is_empty(): break
		await physics_frame
	var browsed := {}
	var first: int = game.journal.page
	for i: int in game.journal.entries.size():
		var entry: Dictionary = game.journal.entries[game.journal.page]
		browsed[entry.title] = true
		if entry.title=="The Heart":
			_trade_key(KEY_G)
			_expect(game.panel==game.Mode.MAP and game.atlas.down and game.atlas.center==Vector2(400,-32),"journal opens the Heart from the surface")
			_trade_key(KEY_G)
			_expect(game.panel==game.Mode.BOOK and game.journal.entries[game.journal.page].title=="The Heart","return to the same underground memory")
		_trade_key(KEY_DOWN)
	_expect(browsed.size()==game.journal.entries.size() and game.journal.page==first,"every discovered page appears once in a full turn of the book")
	for section: String in game.journal.sections:
		var len_rows: int = game.journal.index[section].size()
		_expect(game.journal.row(game.hud.centre,len_rows-1).end.y<game.hud.centre.y+204,"last title clears the footer on "+section)
	_trade_key(KEY_ESCAPE)
	var path: String = LanternRite.SAVE
	await _drop()
	var future: String = "[ward]\nversion=32\n"
	var file := FileAccess.open(path,FileAccess.WRITE)
	file.store_string(future)
	file.close()
	await _load()
	_expect(game.panel==game.Mode.RESET and game.rite.unreadable,"standalone warns about unsupported saves")
	_trade_key(KEY_ENTER)
	_expect(game.panel==game.Mode.TITLE and FileAccess.get_file_as_string(path)==future,"cancel keeps file and returns to standalone title")
	game._use()
	_trade_key(KEY_UP)
	_trade_key(KEY_ENTER)
	_expect(game.panel==game.Mode.PLAY and game.hearth!=null and not game.rite.unreadable,"explicit replacement starts a new standalone watch")
	_expect(not game.garlands.cords.visible and not game.rite.welcomed and not game.rite.unsealed,"new watch clears homecoming")
	await _drop()
	print("Lantern Ward failures: ",failures)
	quit(0 if failures==0 else 1)

func _map_controls(focus: Vector2) -> void:
	var mouse := InputEventMouseButton.new()
	mouse.position = game.atlas.sheet(game.hud.centre).get_center()*game.hud.factor
	mouse.button_index = MOUSE_BUTTON_LEFT
	mouse.pressed = true
	game.receive_input(mouse)
	var motion := InputEventMouseMotion.new()
	motion.relative = Vector2.RIGHT*game.hud.factor*game.atlas.scale_for()*5.
	game.receive_input(motion)
	mouse.pressed = false
	game.receive_input(mouse)
	game.receive_input(motion)
	_expect(game.atlas.center.is_equal_approx(focus-Vector2(5,0)),"mouse drag pans at map scale and stops on release")
	for index: int in [5,4]:
		var tap := InputEventScreenTouch.new()
		tap.position = game.atlas.button(game.hud.centre,index).get_center()*game.hud.factor
		tap.pressed = true
		game.receive_input(tap)
		_expect(game.rite.crosses.has(false)==(index==4),"touch map action "+str(index))
	var mark := Vector2i(game.atlas.center.round())
	var data := LanternRecord.new()
	var path := "user://cross-test.cfg"
	var trial := LanternRite.new()
	var restored := LanternRite.new()
	trial.chart = game.rite.chart.duplicate()
	trial.crosses[false] = mark
	_expect(trial.save_progress(path)==OK and restored.restore(path) and restored.crosses.get(false)==mark,"surface cross round trip")
	data.load(path)
	for bad: Variant in [[400,0], [1,1], [1], ["north",120], "invalid", [4294967385,120]]:
		data.set_value("ward","hill_mark",bad)
		_expect(not restored._decode(data,true) and restored.crosses.get(false)==mark,"reject invalid mark without modifying loaded data "+str(bad))
	data.sections.ward.erase("hill_mark")
	_expect(restored._decode(data,true) and restored.crosses.is_empty(),"older watch starts without crosses")
	_trade_key(KEY_R)

func _forge() -> void:
	await _walk(Vector2(94.4,112.))
	await _walk(Vector2(97.42,112.5))
	_face(game.ward.smith.target)
	game._use()
	_expect(game.panel==game.Mode.FORGE,"visit Tarn across the square from Sable")
	var bag: RefCounted = game.rite.company.bag
	var amber: int = bag.counts.amber
	var coins: int = bag.coins
	_trade_key(KEY_DOWN)
	_trade_key(KEY_F)
	_expect(game.forge.pending==-1 and bag.coins==coins,"an unknown pattern cannot be bought")
	_trade_key(KEY_UP)
	_trade_key(KEY_F)
	_expect(game.forge.pending==1,"quote the coin price")
	_trade_key(KEY_ESCAPE)
	_expect(game.panel==game.Mode.FORGE and game.forge.pending==-1 and bag.coins==coins,"cancel the quote without spending")
	_trade_key(KEY_SPACE)
	_expect(game.forge.pending==0 and bag.counts.amber==amber,"reserve one amber")
	_trade_key(KEY_E)
	_expect(bag.counts.amber==amber-1 and bag.bonus(0,"armor")==9,"Tarn works the equipped mantle")
	_trade_key(KEY_SPACE)
	_trade_key(KEY_E)
	_expect(bag.counts.amber==amber-1 and bag.coins==coins,"no duplicate payment")
	_trade_key(KEY_ESCAPE)

func _trade_key(code: Key) -> void:
	var event: InputEventKey = InputEventKey.new()
	event.physical_keycode = code
	event.pressed = true
	game.receive_input(event)

func _company_screen() -> void:
	var p: RefCounted = game.rite.company
	var ui: RefCounted = game.companions
	var order: Array = p.names.duplicate()
	_trade_key(KEY_C)
	_expect(game.panel==game.Mode.COMPANY and ui.slot==0 and ui.can_move(game),"inspect the first hero at the lift")
	_trade_key(KEY_Q)
	_expect(ui.slot==0 and p.names==order,"moving forward cannot wrap the formation")
	_trade_key(KEY_E)
	_expect(ui.slot==1 and p.names[1]=="Mara" and p.bag.worn[1]=="mantle" and p.callings[1]=="warden","a hero takes equipment and calling when changing places")
	_trade_key(KEY_ESCAPE)
	_expect(game.panel==game.Mode.PLAY,"close the company directly")
	await _drop()
	await _load()
	p = game.rite.company
	ui = game.companions
	_expect(p.names[1]=="Mara" and p.faces[1]=="corm" and p.bag.worn[1]=="mantle" and p.maximum[1]==108,"changed order comes back from save")
	var pad := InputEventJoypadButton.new()
	pad.pressed = true
	pad.button_index = JOY_BUTTON_DPAD_RIGHT
	game.receive_input(pad)
	pad.button_index = JOY_BUTTON_DPAD_DOWN
	game.receive_input(pad)
	_expect(game.panel==game.Mode.COMPANY and ui.slot==1,"controller opens company and selects a hero")
	pad.button_index = JOY_BUTTON_LEFT_SHOULDER
	game.receive_input(pad)
	_expect(p.names==order and p.bag.worn[0]=="mantle" and ui.slot==0,"bumper moves selected hero toward the front")
	pad.button_index = JOY_BUTTON_B
	game.receive_input(pad)
	_trade_key(KEY_I)
	var tap := InputEventScreenTouch.new()
	tap.pressed = true
	tap.position = game.trade._button(game.hud.centre,0).get_center()*game.hud.factor
	game.receive_input(tap)
	tap.position = ui._member(game.hud.centre,3).get_center()*game.hud.factor
	game.receive_input(tap)
	_expect(game.panel==game.Mode.COMPANY and ui.slot==3 and ui.return_to_bag,"satchel and portraits accept touch")
	tap.position = ui._button(game.hud.centre,2).get_center()*game.hud.factor
	game.receive_input(tap)
	_expect(game.panel==game.Mode.GOODS and game.trade.hero==3,"return to satchel keeps the chosen hero")
	_trade_key(KEY_ESCAPE)
	game.touch = false
	game.pad = false

func _arms() -> void:
	# Exercise the six grips in the safe crossing without changing the saved roster.
	var saved: RefCounted = game.vault.company
	var party: RefCounted = LanternCompany.new()
	var arms: RefCounted = game.arms
	game.vault.company = party
	for job: String in party.order:
		party.callings[0] = job
		party.rebuild()
		arms.stow()
		await physics_frame
		_expect(arms.selected==job and arms.models[job].is_visible_in_tree() and arms.sleeve.visible,"ready "+job)
		game._act(0,true)
		var frames: int = roundi(30.*party.wind[0])
		for i: int in frames: await physics_frame
		_expect(arms.slot==0 and not arms.released and arms.holder.transform.is_finite(),"wind up "+job)
		var pose: Transform3D = arms.holder.transform
		game._pause()
		for i: int in 6: await physics_frame
		_expect(arms.holder.transform==pose,"freeze "+job+" when paused")
		game._pause()
		for i: int in 60:
			if party.wind[0]<=0.: break
			await physics_frame
		_expect(arms.released and arms.selected==job and arms.sleeve.transform.is_finite(),"release "+job)
		if job=="outrider": _expect(not arms.dart.visible,"arrow leaves bow on release")
		if job=="warden":
			for i: int in 24: await physics_frame
			_expect(arms.slot==0 and party.guard>0.,"shield held while guarding")
		party.health[0] = 0
		await physics_frame
		_expect(arms.slot== -1 and arms.selected==party.callings[1],"stow fallen hero’s weapon")
	party.rest()
	game._act(0)
	party.strike(10,"dazed")
	await physics_frame
	_expect(arms.slot==-1 and arms.selected==party.callings[1],"daze cancels the weapon before release")
	party.rest()
	var touch_enabled: bool = game.touch
	game.touch = true
	var finger := InputEventScreenTouch.new()
	finger.pressed = true
	finger.position = (game.hud._card(0).get_center()+Vector2(24,-9))*game.hud.factor
	game.receive_input(finger)
	_expect(party.actions[0].act=="Spark","upper touch label commits an attack")
	finger.position = (game.hud._card(1).get_center()+Vector2(24,30))*game.hud.factor
	game.receive_input(finger)
	_expect(party.actions[1].act=="Sunder","lower touch label commits a skill")
	game.touch = touch_enabled
	_expect(arms.slot==1 and party.wind[0]>0. and party.wind[1]>0.,"overlapping attacks retain both release clocks")
	arms.stow()
	game.vault.company = saved

# Exercise the pack's attack geometry independently of the walk. The arena
# remains asleep at the lift until the company crosses the south tunnel.
func _evasion() -> void:
	for i: int in 3:
		var mob: RefCounted = game.vault.pack[i]
		var distance: float = [2.8,12.,6.5][i]
		var foot: Vector3 = mob.home+Vector3.FORWARD*distance
		for frame: int in 150:
			mob.tick(1./60.,foot,0.)
			if mob.winding>0. and mob.winding<=mob.act.lock: break
		_expect(mob.winding>0. and mob.trail.visible and mob.threatened(foot),"danger lane for "+mob.stats.name)
		var aim: Vector3 = mob.direction
		foot += Vector3.RIGHT*2.
		_expect(not mob.threatened(foot),"sidestep clears "+mob.stats.name)
		var harm := 0
		for frame: int in 150:
			harm += mob.tick(1./60.,foot,0.)
			if mob.wait>0.: break
		_expect(harm==0 and mob.direction==aim and not mob.trail.visible and mob.wait>0.,"committed miss and recovery for "+mob.stats.name)
		mob.reset(false)

func _ford() -> void:
	var v: RefCounted = game.vault
	var monster: RefCounted = v.sentinel
	var party: RefCounted = v.company
	await _walk(Vector2(400.,36.))
	await _walk(Vector2(410.,36.))
	await _walk(Vector2(414.,36.))
	_trade_key(KEY_C)
	var names: Array = party.names.duplicate()
	_trade_key(KEY_E)
	_expect(not game.companions.can_move(game) and names==party.names,"cannot reorder the party during a fight")
	_trade_key(KEY_ESCAPE)
	_expect(v.crossing and not v.digging and v.keepers[v.rival]==monster and monster.phase==0,"enter the ford outside attack range")
	_face(monster.home+Vector3.UP*1.6)
	for i: int in 20: await physics_frame
	_expect(v.viewed==v.rival and monster.heavy==64 and monster.phase==0,"watch a quiet Fordbeast before approaching")
	_face(Vector3(400.,12.,36.))
	for i: int in 45: await physics_frame
	_expect(v.viewed==v.rival,"threat reading lingers briefly")
	game._pause()
	var linger: float = v.linger
	for i: int in 30: await physics_frame
	_expect(v.linger==linger,"reading pauses on the world clock")
	game._pause()
	for i: int in 50: await physics_frame
	_expect(v.viewed<0,"threat reading fades when looking away")
	await _walk(Vector2(419.,36.))
	_expect(monster.stamp and monster.winding>0. and monster.ring.visible and monster.threatened(game.player.position),"stamp marks the bridge")
	_expect(monster.absorb(19)==2 and monster.absorb(52)==22,"mud shell absorbs light attacks")
	var before: Array = party.health.duplicate()
	await _walk(Vector2(414.,36.))
	for i: int in 130:
		if monster.open>0.: break
		await physics_frame
	_expect(party.health==before and monster.absorb(19)==19 and monster.open>0.,"retreat clears the wave and exposes the jaw")
	await _walk(Vector2(419.,36.))
	for i: int in 590:
		if monster.phase>=2 and monster.open>0.: break
		await physics_frame
	var hurt := true
	for i: int in 4:
		if party.health[i]>=before[i]: hurt = false
	_expect(hurt and monster.stamp,"standing in the shockwave hurts all four heroes")
	await _walk(Vector2(422.9,36.))
	_face(monster.home+Vector3.UP*1.62)
	game.joystick = Vector2.UP
	for i: int in 47: await physics_frame
	game.joystick = Vector2.ZERO
	_expect(game.player.position.x<424.5 and game.player.position.x>423.6 and monster.body.collision_layer!=0,"the beast physically bars the road")
	var seen_guard := false
	var seen_hurt := false
	var seen_failing := false
	var attack: int = party.strength(2)
	for frame: int in 4600:
		if monster.hp<=0 or not v.crossing: break
		if monster.winding>0. and monster.winding<1.18 and party.delay[0]<=0.:
			game._act(0,true)
		if party.guard>0. and monster.open>0.: seen_guard = true
		if monster.state()=="Hurt": seen_hurt = true
		if monster.state()=="Failing": seen_failing = true
		if (monster.winding>0. and monster.winding<.25) or monster.open>.36:
			for i: int in [1,2,3]:
				if party.delay[i]<=0.: game._act(i)
		await physics_frame
	_expect(seen_guard and seen_hurt and seen_failing,"guard then strike the open jaw through both wound states")
	_expect(monster.hp==0 and monster.body.collision_layer==0 and "ford" in party.bag.claimed and not "shell" in party.bag.claimed,"beast falls before the shell is taken")
	await _walk(Vector2(434.,36.))
	game._use()
	_expect(not v.ford.shell.visible and party.strength(2)==attack+3 and "shell" in party.bag.claimed,"collect the river shell on the far bank")
	_trade_key(KEY_J)
	_expect(_recorded("The Sunken Ford"),"journal remembers the ford")
	_trade_key(KEY_J)
	for x: float in [425.,416.,407.,400.]: await _walk(Vector2(x,36.))
	_expect(not v.crossing and v.digging and v.opponents().is_empty(),"return to the cleared quarry without a second fight")

func _quarry() -> void:
	_evasion()
	var v: RefCounted = game.vault
	var party: RefCounted = v.company
	var coins: int = party.bag.coins
	var amber: int = party.bag.counts.amber
	await _walk(Vector2(400.,9.))
	await _walk(Vector2(400.,17.))
	await _walk(Vector2(400.,23.))
	_expect(v.digging and v.opponents()==[2,3,4] and v.beat!=null,"all three quarry creatures engage together")
	_face(Vector3(400.,game.eye.global_position.y,0.))
	await physics_frame
	_expect(v.rival==-1 and v.opponents().size()==3,"looking away drops focus without freezing the pack")
	for slot: int in [1,2,0]:
		var aim: RefCounted = v.pack[slot]
		_face(aim.root.position+Vector3.UP*aim.stats.height)
		await physics_frame
		_expect(v.rival==slot+2,"aim selects "+aim.stats.name)
	for frame: int in 220:
		if "hobbled" in party.ailments[0].active: break
		await physics_frame
	_expect(party.pace()<1. and party.health[0]<party.maximum[0],"sling stone hobbles the company")
	var marks: Dictionary = party.ailments[0].active.duplicate()
	game._pause()
	for frame: int in 30: await physics_frame
	_expect(party.ailments[0].active==marks and v.beat.stream_paused,"pause arrests wounds and quarry drums")
	game._pause()
	await _walk(Vector2(400.,18.))
	_expect(v.rival==-1 and v.beat==null and not v.pack[1].pebble.visible and party.afflicted(),"retreat stops attacks but keeps wounds")
	await _walk(Vector2(400.,9.))
	_expect(not party.afflicted() and party.health==party.maximum and not v.quarry.visited,"lift heals wounds and resets the pack")
	await _walk(Vector2(400.,18.))
	await _walk(Vector2(400.,23.))
	for i: int in 3:
		var foe: RefCounted = v.pack[i]
		if i==2:
			await _walk(Vector2(400.,34.))
			for frame: int in 400:
				_face(foe.root.position+Vector3.UP*foe.stats.height)
				if party.dazed(0): break
				await physics_frame
			_expect(party.dazed(0) and not party.begin(0) and party.ready_slot()>0,"Mossback charge interrupts one hand")
		for frame: int in 800:
			if foe.hp==0: break
			_face(foe.root.position+Vector3.UP*foe.stats.height)
			if frame%12==1:
				for slot: int in 4:
					if slot>1 or game.player.position.distance_to(foe.root.position)<3.5:
						game._act(slot)
			await physics_frame
		_expect(foe.hp==0 and not foe.ring.visible and v.opponents().size()==2-i,"aimed attacks bring down "+foe.stats.name)
	_expect("pit" in party.bag.claimed and party.bag.coins==coins+18 and party.bag.counts.amber==amber+1 and v.beat==null,"one bounty for the entire pack")
	await _walk(Vector2(400.,41.))
	await _walk(Vector2(400.,48.))
	game._use()
	_expect("stoneleaf" in party.bag.claimed and not v.quarry.leaf.visible,"take the Stoneleaf separately from the bounty")
	_trade_key(KEY_J)
	_expect(_recorded("Stoneleaf Quarry"),"record quarry in the journal")
	_trade_key(KEY_J)
	await _ford()
	for z: float in [28.,18.,9.]: await _walk(Vector2(400.,z))
	_expect(v.pack[0].hp>0 and v.pack[1].hp>0 and v.pack[2].hp>0 and not party.bag.grant("pit"),"pack returns without duplicating loot")
	await _drop()
	await _load()
	v = game.vault
	_expect(game.below() and v.company.bag.coins==coins+18 and not v.quarry.leaf.visible and v.seals==3,"quarry rewards and seals persist at lift")
	_expect(v.sentinel.hp==0 and not v.ford.shell.visible and "shell" in v.company.bag.claimed,"ford stays open across reload")
	await _walk(Vector2(400.,0.))

func _fight(index: int) -> void:
	var foe: RefCounted = game.vault.keepers[index]
	_expect(game.vault.rival==index,"keeper engaged")
	for i: int in 1200:
		if foe.hp==0:
			break
		_face(foe.root.position+Vector3.UP*1.4)
		if i%10==0:
			if game.vault.company.ready_slot() in [0,3]:
				game._pulse()
			else:
				game._use()
		await physics_frame
	_expect(foe.hp==0 and game.vault.seals & (1<<index),"earned seal in combat")

func _check_controls() -> void:
	var tap: InputEventScreenTouch = InputEventScreenTouch.new()
	tap.index = 3
	tap.pressed = true
	tap.position = (game.hud.stick_at()+Vector2.UP*55.)*game.hud.factor
	game.receive_input(tap)
	_expect(game.joystick.y<-.95,"touch stick moves forward")
	tap.index = 4
	tap.position = game.hud.menu_at()*game.hud.factor
	game.receive_input(tap)
	_expect(game.joystick==Vector2.ZERO and game.panel==game.Mode.PAUSED,"touch pause clears movement")
	tap.position = game.hud.choice(0).get_center()*game.hud.factor
	game.receive_input(tap)
	_expect(game.panel==game.Mode.PLAY,"touch resume")
	game._pause()
	tap.position = game.hud.choice(4).get_center()*game.hud.factor
	game.receive_input(tap)
	_expect(game.panel==game.Mode.SAVED and game.rite.checkpoint_name()=="the market","touch save shows the resume location")
	tap.position = game.hud.choice(0).get_center()*game.hud.factor
	game.receive_input(tap)
	_expect(game.panel==game.Mode.PLAY,"touch keeps playing after a save")
	game.touch = false
	var button: InputEventJoypadButton = InputEventJoypadButton.new()
	button.pressed = true
	button.button_index = JOY_BUTTON_START
	game.receive_input(button)
	_expect(game.panel==game.Mode.PAUSED,"controller pause")
	button.button_index = JOY_BUTTON_A
	game.receive_input(button)
	_expect(game.panel==game.Mode.PLAY,"controller resume")
	game.pad = false

func _check_options() -> void:
	var settings: RefCounted = game.options
	var original: Dictionary = settings.value.duplicate()
	_trade_key(KEY_O)
	_expect(game.panel==game.Mode.PLAY,"settings shortcut requires pause")
	_trade_key(KEY_P)
	_trade_key(KEY_O)
	_expect(game.panel==game.Mode.SETTINGS and settings.tab==0,"open settings from pause")
	_trade_key(KEY_LEFT)
	_expect(AudioServer.is_bus_mute(0),"sound switch applies immediately")
	_trade_key(KEY_RIGHT)
	_trade_key(KEY_DOWN)
	_trade_key(KEY_LEFT)
	_expect(settings.value.volume==95 and AudioServer.get_bus_volume_db(0)<settings.previous_db,"master slider applies immediately")
	_trade_key(KEY_DOWN)
	_trade_key(KEY_RIGHT)
	_expect(game.eye.fov==69.,"change vertical field of view")
	_trade_key(KEY_DOWN)
	_trade_key(KEY_ENTER)
	_trade_key(KEY_DOWN)
	_trade_key(KEY_SPACE)
	_expect(settings.value.sway==0 and settings.value.flash==0,"disable walking bob and screen flashes independently")
	_trade_key(KEY_E)
	for i: int in 60: _trade_key(KEY_RIGHT)
	_trade_key(KEY_DOWN)
	_trade_key(KEY_RIGHT)
	_expect(settings.aim(Vector2(1,1),"mouse")==Vector2(-5,5),"mouse scale caps at five with horizontal inversion")
	var button := InputEventJoypadButton.new()
	button.button_index = JOY_BUTTON_RIGHT_SHOULDER
	button.pressed = true
	game.receive_input(button)
	_expect(settings.tab==2 and game.pad,"controller selects next settings page")
	button.button_index = JOY_BUTTON_DPAD_RIGHT
	game.receive_input(button)
	_expect(settings.value.stick==110 and settings.aim(Vector2.ONE,"stick").is_equal_approx(Vector2.ONE*1.1),"stick has independent sensitivity and axes")
	_expect(settings.shape(Vector2(.1,.1),true)==Vector2.ZERO,"radial dead zone removes stick drift")
	_expect(settings.shape(Vector2.ONE,false).is_equal_approx(Vector2.ONE.normalized()),"diagonal stays at full speed")
	_expect(is_equal_approx(settings.shape(Vector2(.55,0),true).length(),pow(.5,1.5)),"right stick uses fine aim curve")
	button.button_index = JOY_BUTTON_X
	game.receive_input(button)
	_expect(settings.value.stick==100 and settings.value.mouse==500,"reset affects only the selected page")
	var tap := InputEventScreenTouch.new()
	tap.index = 3
	tap.pressed = true
	var c: Vector2 = game.hud.centre
	tap.position = settings._tab(c,3).get_center()*game.hud.factor
	game.receive_input(tap)
	var rail: Rect2 = settings._rail(c,0)
	tap.position = rail.get_center()*game.hud.factor
	game.receive_input(tap)
	var drag := InputEventScreenDrag.new()
	drag.index = 2
	drag.position = rail.end*game.hud.factor
	game.receive_input(drag)
	_expect(settings.value.drag<300 and settings.dragging==3,"second finger cannot move active slider")
	drag.index = 3
	game.receive_input(drag)
	tap.pressed = false
	game.receive_input(tap)
	_expect(settings.value.drag==300 and settings.dragging== -1,"touch slider reaches maximum and releases")
	_trade_key(KEY_E)
	_expect(settings.tab==4 and not settings.value.guide and settings.value.directions,"explore by landmarks by default")
	_trade_key(KEY_RIGHT)
	_trade_key(KEY_DOWN)
	_trade_key(KEY_LEFT)
	_trade_key(KEY_DOWN)
	_trade_key(KEY_RIGHT)
	var large: Rect2 = game.atlas.corner(game.hud)
	_expect(settings.value.guide and not settings.value.directions and large.size.x==118. and game.hud.menu_at().x+30.<large.position.x,"choose compass, hide hints and enlarge map without covering touch pause")
	tap.position = settings._button(c,true).get_center()*game.hud.factor
	tap.pressed = true
	game.receive_input(tap)
	var copy: RefCounted = LanternOptions.new()
	_expect(game.panel==game.Mode.PAUSED and copy.value==settings.value and not game.hud.settings_error,"all settings survive reopening from disk")
	var altered := ConfigFile.new()
	altered.set_value("settings","mouse",509)
	altered.set_value("settings","volume",39)
	altered.set_value("settings","look_dead","fault")
	altered.set_value("settings","stick",210)
	altered.save("user://altered.cfg")
	copy.load_file("user://altered.cfg")
	_expect(copy.value.mouse==100 and copy.value.volume==100 and copy.value.look_dead==15 and copy.value.stick==210,"reject only invalid fields")
	tap.position = game.hud.choice(3).get_center()*game.hud.factor
	game.receive_input(tap)
	_expect(game.panel==game.Mode.SETTINGS,"tap pause menu to edit preferences")
	for i: int in settings.schema.tabs.size():
		_trade_key(KEY_R)
		_trade_key(KEY_E)
	_trade_key(KEY_ESCAPE)
	_expect(settings.value==original and game.eye.fov==68.,"reset each page independently")
	_trade_key(KEY_ESCAPE)
	_trade_key(KEY_M)
	_expect(AudioServer.is_bus_mute(0) and LanternOptions.new().value.sound==0,"mute shortcut writes preferences")
	_trade_key(KEY_M)
	_expect(game.panel==game.Mode.PLAY and not AudioServer.is_bus_mute(0),"unmute restores original level")
	game.touch = false
	game.pad = false

func _check_retry() -> void:
	var path := LanternRite.SAVE
	var blocked := ProjectSettings.globalize_path(path+".bak.writing")
	_expect(DirAccess.make_dir_absolute(blocked)==OK,"block first backup write")
	_expect(not game._save() and game.save_failed,"failed checkpoint leaves a warning")
	game._pause()
	game._choose(4)
	_expect(game.panel==game.Mode.PAUSED and game.save_failed and game.active,"manual save failure keeps the watch open")
	game._choose(0)
	_expect(game.panel==game.Mode.PLAY and game.save_failed,"retry while blocked preserves warning")
	DirAccess.remove_absolute(blocked)
	game._pause()
	game._pause()
	_expect(not game.save_failed and game.notice=="Watch saved.","resume retries pending checkpoint")
	_expect(LanternRite.new().restore(path) and LanternRite.new().restore(path+".bak"),"retry installs both generations")

func _check_recovery() -> void:
	var path := "user://recovery.cfg"
	var watch: RefCounted = LanternRite.new()
	watch.accept()
	watch.kindle(0)
	_expect(watch.save_progress(path)==OK,"save a first generation")
	watch.kindle(1)
	_expect(watch.save_progress(path)==OK,"replace the checkpoint")
	var check: RefCounted = LanternRite.new()
	_expect(check.restore(path) and check.fires==3,"the new checkpoint wins")
	_expect(check.restore(path+".bak") and check.fires==1,"keep the previous checkpoint")
	var failed: String = ProjectSettings.globalize_path(path+".writing")
	_expect(DirAccess.make_dir_absolute(failed)==OK,"simulate a blocked temporary file")
	watch.kindle(2)
	_expect(watch.save_progress(path)!=OK and check.restore(path) and check.fires==3,"an interrupted save leaves a playable primary")
	DirAccess.remove_absolute(failed)
	var partial := ConfigFile.new()
	partial.load(path)
	partial.erase_section("end")
	partial.save(path)
	_expect(not check.restore(path),"missing final section cannot impersonate a legacy save")
	_expect(check.resume(path) and check.recovered and check.fires==3,"recover the last complete generation")
	_expect(check.save_progress(path)==OK and check.restore(path+".bak") and check.fires==3,"recovery never rotates the broken file into the backup")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	_expect(check.resume(path) and check.recovered and check.fires==3,"missing primary recovers from backup")
	partial.set_value("ward","version",77)
	partial.save(path)
	_expect(not check.resume(path) and check.unreadable and check.save_progress(path)!=OK,"future versions block recovery and autosaving")

	var blocked := ProjectSettings.globalize_path(path+".bak.writing")
	var restart := LanternRite.new()
	_expect(DirAccess.make_dir_absolute(blocked)==OK,"block backup on explicit restart")
	_expect(restart.save_progress(path)!=OK and not FileAccess.file_exists(path+".writing"),"failed restart cleans staged primary")
	_expect(not check.resume(path) and check.unreadable,"failed restart preserves unsupported primary")
	_expect(check.restore(path+".bak") and check.fires==3,"failed restart preserves last playable watch")
	DirAccess.remove_absolute(blocked)
	_expect(restart.save_progress(path)==OK and check.restore(path+".bak") and check.fires==0,"identical retry replaces old recovery file")

func _check_saves() -> void:
	var path: String = "user://invalid.cfg"
	var early: RefCounted = LanternRite.new()
	early.formed = true
	early.company.names[0] = "Garth"
	early.save_progress(path)
	var restored: RefCounted = LanternRite.new()
	_expect(restored.restore(path) and restored.formed and not restored.dawn and restored.company.names[0]=="Garth","roster formed before dawn survives reload")
	var data: ConfigFile = ConfigFile.new()
	data.load(path)
	for key: String in ["fieldbook","pit","stoneleaf","ford","shell"]:
		data.set_value("goods","claimed",[key])
		data.save(path)
		_expect(not restored.restore(path),"reject premature reward "+key)
	data.set_value("goods","claimed",[])
	for work: Variant in [["mantle"],["brooch"],["glove"],["no"],["mantle","mantle"],[1]]:
		data.set_value("goods","forged",work)
		data.save(path)
		_expect(not restored.restore(path),"reject impossible smith work "+str(work))
	data.erase_section_key("goods","forged")
	data.set_value("ward","bower",true)
	data.save(path)
	_expect(not restored.restore(path),"unknown court cannot open the lift")
	data.set_value("ward","bower",false)
	data.set_value("ward","at_bower",true)
	data.save(path)
	_expect(not restored.restore(path),"locked lift cannot become spawn")
	data.erase_section_key("ward","at_bower")
	data.set_value("ward","invited",true)
	data.save(path)
	_expect(not restored.restore(path) and not restored.invited,"cannot recruit an unknown teacher")
	data.set_value("ward","rowan",true)
	for mask: Variant in [1,-1,16,true,"invalid"]:
		data.set_value("party","masters",mask)
		data.save(path)
		_expect(not restored.restore(path) and restored.company.masters==0,"invalid or unearned mastery rejected")
	data.clear()
	data.set_value("ward","version",1)
	data.save(path)
	_expect(not game.rite.restore(path),"missing save fields rejected")
	data.set_value("ward","entrusted",true)
	data.set_value("ward","fires",1)
	data.set_value("ward","dawn",true)
	data.save(path)
	_expect(not game.rite.restore(path),"invalid ending rejected")
	data.set_value("ward","dawn",false)
	data.set_value("ward","fires","seven")
	data.save(path)
	_expect(not game.rite.restore(path),"invalid types rejected")
	data.set_value("ward","fires",1)
	data.save(path)
	var old: RefCounted = LanternRite.new()
	_expect(old.restore(path) and old.lit(0) and not old.silver,"original save remains playable")

	for value: Variant in [3,-1,"raised",2]:
		data.set_value("ward","mill",value)
		data.save(path)
		_expect(not old.restore(path) and old.mill==0,"invalid or unearned gate state rejected %s" % value)
	data.set_value("ward","mill",1)
	data.save(path)
	_expect(old.restore(path) and old.mill==1,"running mill before winch survives reload")
	data.erase_section_key("ward","mill")
	data.set_value("ward","at_shrine",true)
	data.save(path)
	_expect(not old.restore(path),"unknown shrine cannot be a spawn")
	data.set_value("ward","blessed","yes")
	data.save(path)
	_expect(not old.restore(path),"invalid blessing type rejected")
	data.erase_section_key("ward","at_shrine")
	data.erase_section_key("ward","blessed")
	for n: Variant in [-1,1,3,4,"free"]:
		data.set_value("ward","nets",n)
		data.save(path)
		_expect(not old.restore(path),"invalid or unearned net state rejected %s" % n)
	data.erase_section_key("ward","nets")
	data.set_value("ward","chorus",true)
	data.save(path)
	_expect(not old.restore(path),"reject a crown behind a closed gate")
	data.erase_section_key("ward","chorus")
	data.set_value("ward","song",5)
	data.save(path)
	_expect(not old.restore(path),"reject an overlong hymn")
	data.erase_section_key("ward","song")
	data.set_value("ward","fires",7)
	data.set_value("ward","dawn",true)
	data.set_value("ward","underground",true)
	data.save(path)
	_expect(old.restore(path) and old.formed and old.company.names[0]=="Aldith","pre-formation lift save keeps original roster")
	data.set_value("ward","unsealed",true)
	data.save(path)
	_expect(not old.restore(path),"an open gate needs both seals")
	data.erase_section_key("ward","unsealed")
	data.set_value("ward","seals",3)
	data.set_value("ward","completed",true)
	data.save(path)
	_expect(old.restore(path) and old.unsealed and old.completed,"previous endings imply an open gate")
	data.set_value("ward","unsealed",false)
	data.save(path)
	_expect(not old.restore(path),"completed expedition cannot lock the Heart again")
	for key: String in ["unsealed","completed","seals"]: data.erase_section_key("ward",key)
	data.set_value("party","faces",["aldith","missing","wenna","tobin"])
	data.set_value("party","names",["One","Two","Three","Four"])
	data.set_value("party","jobs",["hewer","tender","hewer","warden"])
	data.save(path)
	_expect(not old.restore(path) and old.company.names[0]=="Aldith","unknown portrait rejected without changing party")
	data.erase_section_key("party","faces")
	data.set_value("party","jobs",["hewer","tender","hewer","unknown"])
	data.save(path)
	_expect(not old.restore(path) and old.company.names[0]=="Aldith","unknown calling rejected without changing party")

func _load() -> void:
	game = load("res://src/market/market.tscn").instantiate()
	root.add_child(game)
	for i: int in 35:
		await physics_frame

	_expect(game.panel==game.Mode.TITLE,"title waits for a player gesture")
	game._use()
	for i: int in 20:
		await physics_frame

func _drop() -> void:
	# The dummy audio mixer runs on wall time even with fixed physics frames.
	for child: Node in game.get_children():
		if child is AudioStreamPlayer:
			child.stop()
	OS.delay_msec(100)
	game.queue_free()
	for i: int in 6:
		await process_frame

func _expect(condition: bool, label: String) -> void:
	if not condition:
		print("FAIL ",label)
		failures += 1
	else:
		print("PASS ",label)

func _face(point: Vector3) -> void:
	var dir: Vector3 = point-game.eye.global_position
	game.player.rotation.y = atan2(-dir.x,-dir.z)
	game.eye.rotation.x = asin(dir.normalized().y)

func _walk(at: Vector2) -> void:
	for i: int in 240:
		var pos: Vector3 = game.player.position
		var distance: Vector2 = at-Vector2(pos.x,pos.z)
		if distance.length()<.22:
			break
		_face(Vector3(at.x,game.eye.global_position.y,at.y))
		game.joystick = Vector2.UP
		await physics_frame
	game.joystick = Vector2.ZERO
	await physics_frame
	var end: Vector3 = game.player.position
	_expect(at.distance_to(Vector2(end.x,end.z))<.32,"walk to %s, ended at %s" % [at,end])

func _light(index: int) -> void:
	var insects: RefCounted = game.ward.moths[index]
	var lamp: int = game.ward.torch_slots[index]
	_expect(insects.glow.visible and insects.group.visible and game.ward.lights[lamp].w<0.,"cold blue light on bowl "+str(index))
	_face(game.ward.goals[index])
	game._use()
	_expect(game.rite.lit(index) and game.ward.goals_fx[index].visible,"fire %d" % index)
	_expect(insects.released==game.time and not insects.glow.visible and game.ward.lights[lamp].w>0.,"ignition releases moths and switches to firelight")

func _gate_approach() -> void:
	for point: Vector2 in [Vector2(91.4,87.6),Vector2(91.4,79),Vector2(93,72),Vector2(94,63),Vector2(96,59),Vector2(100,58)]:
		await _walk(point)

func _mill_route() -> void:
	await _gate_approach()
	_face(Vector3(100.4,game.eye.global_position.y,51.))
	game.joystick = Vector2.UP
	for i: int in 115:
		await physics_frame
	game.joystick = Vector2.ZERO
	_expect(game.player.position.z>54.4 and game.player.position.z<55.,"closed gate stops shortcut")
	game.current = game.WINCH
	game._work_mill()
	_expect(game.rite.mill==0,"dry wheel cannot lift the gate")
	for point: Vector2 in [Vector2(100,58),Vector2(96,59),Vector2(94,63),Vector2(93,72),Vector2(91.4,79),
			Vector2(89,77),Vector2(89,70),Vector2(89,60),Vector2(89,52)]:
		await _walk(point)
	_face(game.mill.goals[0])
	game._use()
	_expect(game.rite.mill==1,"sluice releases water")
	for point: Vector2 in [Vector2(89,46),Vector2(89,38),Vector2(89,28),Vector2(89,20),Vector2(93,20),Vector2(94,25),Vector2(98,29)]:
		await _walk(point)
	_expect(game.mill.speed==1. and game.mill.fall.visible,"wheel running")
	var purse: int = game.rite.company.bag.coins
	_face(game.mill.goals[1])
	game._use()
	game._use()
	_expect(game.rite.mill==2 and game.rite.company.bag.coins==purse+14 and game.rite.company.bag.counts.brooch==1,"winch pays once")
	for point: Vector2 in [Vector2(100,39),Vector2(100,46),Vector2(100,51),Vector2(100,58)]:
		await _walk(point)

func _glen_route() -> void:
	for point: Vector2 in [Vector2(100,43),Vector2(100,36),Vector2(98,29),Vector2(94,25),Vector2(93,20)]:
		await _walk(point)
	for z: int in [12,6,-3,-9,-12,-21,-29,-38,-42]:
		if z==-12:
			for x: int in [85,78,71]:
				await _walk(Vector2(x,-9))
			_face(Vector3(60,24.5,-9))
			game.joystick = Vector2.UP
			for i: int in 15:
				await physics_frame
				if game.panel==game.Mode.FORM: break
			_expect(game.panel==game.Mode.FORM and game.field_draft,"cave offers formation")
			game._pause()
			_expect(not game.rite.formed and not game.weir.inside(game),"cancel on the safe side of the nets")
			for x: int in [79,86,93]:
				await _walk(Vector2(x,-9))
		await _walk(Vector2(93,z))
	var company: RefCounted = game.rite.company
	var base: int = company.max_mana[0]
	company.health[1] = 0
	company.mana[2] = 0
	game.rite.health = 1
	_face(game.glen.focus)
	game._use()
	game._use()
	_expect(company.blessed and company.max_mana[0]==base+8 and game.glen.flame.visible,"spring blessing applies once")
	_expect(company.health==company.maximum and company.mana==company.max_mana and game.rite.health==3,"rest revives and replenishes")
	await _drop()
	await _load()
	_expect(game.player.position.distance_to(game.glen.focus)<3. and game.rite.company.max_mana[0]==base+8,"reload at spring with blessing")
	await _herbs()
	await _choir()
	await _hunt(base)
	await _lessons()
	for z: int in [-35,-27,-18,-9,0,9,18]:
		await _walk(Vector2(93,z))
		if z== -9: await _rescue()
	game._recover()
	_expect(game.player.position.distance_to(game.glen.focus)<3.,"surface defeat returns to last shrine")
	game._pause()
	game._return_request()
	await _drop()
	await _load()
	_expect(game.player.position.z>90 and game.rite.company.blessed,"return to town preserves blessing and changes spawn")
	_trade_key(KEY_J)
	_expect(_recorded("Rowan of the Ash") and _recorded("Cinder Hart") and _recorded("The spring"),"glen records survive reload")
	_trade_key(KEY_J)
	await _walk(Vector2(94.4,112))
	await _walk(Vector2(91.,111.8))
	_face(game.ward.merchant)
	game._use()
	_trade_key(KEY_R)
	var cups: int = game.rite.company.bag.counts.tea
	_trade_key(KEY_E)
	_trade_key(KEY_E)
	_expect("kettle" in game.rite.company.bag.claimed and game.rite.company.bag.counts.tea==cups,"show Sable the completed book without spending tea")
	await _drop()
	await _load()
	_expect(game.rite.company.bag.power("tea")==60,"Iven’s brew survives a return to the market")
	await _terrace()
	game._descend()
	_expect(game.below() and game.vault.company.chorus and game.vault.company.max_mana[0]==base+8,"Cistern party inherits blessing")
	var p: LanternCompany = game.rite.company
	var tea: int = p.bag.counts.tea
	p.ailments[1].lay("poisoned")
	p.ailments[1].lay("hobbled")
	_trade_key(KEY_I)
	for step: int in p.bag.order.size():
		if p.bag.order[game.trade.row]=="tea": break
		_trade_key(KEY_DOWN)
	_trade_key(KEY_RIGHT)
	_trade_key(KEY_ENTER)
	_expect(game.trade.success and not p.afflicted() and p.bag.counts.tea==tea-1,"use a single tea on a full-health ally with two conditions")
	_trade_key(KEY_ENTER)
	_expect(not game.trade.success and p.bag.counts.tea==tea-1,"keep a second dose when no cure is needed")
	_trade_key(KEY_ESCAPE)
	game._surface()

func _rescue() -> void:
	for x: int in [84,75,68]:
		await _walk(Vector2(x,-9))
	var moth: RefCounted = game.weir.moth
	_expect(game.weir.rival==0 and game.weir.music.playing,"Veilwing defends the nets")
	for i: int in 100:
		if moth.winding>0.: break
		await physics_frame
	_expect(moth.phase==1 and moth.threatened(game.player.position),"first volley locks on to the party")
	var mark: Vector3 = moth.mark
	var clock: float = moth.winding
	game._pause()
	_trade_key(KEY_O)
	var trigger := InputEventJoypadMotion.new()
	trigger.axis = JOY_AXIS_TRIGGER_RIGHT
	trigger.axis_value = .31
	game.receive_input(trigger)
	_expect(game.held[0] and game.rite.company.wind.max()==0.,"trigger press cannot attack through settings")
	trigger.axis_value = .19
	game.receive_input(trigger)
	_expect(game.held[0],"trigger stays held between thresholds")
	trigger.axis_value = .12
	game.receive_input(trigger)
	_expect(not game.held[0],"menu receives trigger release")
	for i: int in 25: await physics_frame
	_trade_key(KEY_ESCAPE)
	_expect(moth.winding==clock and game.weir.cue.stream_paused,"pause freezes flight and sound")
	game._pause()
	await _walk(Vector2(68,-12.5))
	_expect(moth.mark==mark and not moth.threatened(game.player.position),"leave falling scales behind")
	await _walk(Vector2(60,-12.5))
	_expect(game.rite.company.health==game.rite.company.maximum,"dodge takes no damage")
	_face(game.weir.cave.young[0].global_position)
	game._use()
	_expect(game.rite.nets==1 and not game.weir.cave.nets[0].visible,"cut the north net")
	_expect(not game.weir.cut(game) and game.weir.rival==0,"cannot cut the same net twice")
	for i: int in 160:
		if moth.phase>=2: break
		await physics_frame
	_expect(moth.phase==2 and moth.wide and moth.shadows[2].visible,"volley rotates to the north-south axis")
	await _drop()
	await _load()
	_expect(game.rite.at_weir and not game.fighting() and absf(game.player.position.x-81.)<1.,"safe reload outside the falls")
	_expect(game.rite.nets==1 and not game.weir.cave.nets[0].visible and game.weir.cave.nets[1].visible,"only one captive after reload")
	await _walk(Vector2(74,-9))
	await _walk(Vector2(68,-9))
	for i: int in 215:
		await physics_frame
		if game.rite.company.health[0]<game.rite.company.maximum[0]: break
	_expect(game.rite.company.health[0]<game.rite.company.maximum[0],"holding still under the scales costs health")
	await _walk(Vector2(72,-9))
	_expect(not game.fighting() and game.weir.music==null and game.rite.nets==1,"retreat clears danger but keeps the freed young")
	for x: int in [74,66]:
		await _walk(Vector2(x,-9))
	await _walk(Vector2(60,-5.5))
	_face(game.weir.cave.young[1].global_position)
	var party: RefCounted = game.rite.company
	var coins: int = party.bag.coins
	var button := InputEventJoypadButton.new()
	button.pressed = true
	button.button_index = JOY_BUTTON_A
	game.receive_input(button)
	_expect(game.weir.rival<0 and game.weir.moth.together and game.weir.music==null,"both young calm the Veilwing")
	_expect(game.rite.nets==3 and "silk" in party.bag.claimed and not "veilwing" in party.bag.claimed and party.bag.coins==coins,"silk replaces the bounty")
	_expect(party.strike(999) and party.health[0]==1,"Silkward saves a hero")
	_expect(not party.strike(999) and party.health[0]==0 and not party.strike(999) and party.health[1]==0,"one thread shared by the party")
	party.rest()
	_expect(party.strike(999) and party.health[0]==1,"rest renews Silkward")
	await _drop()
	await _load()
	_expect(game.weir.moth.together and game.rite.nets==3 and "silk" in game.rite.company.bag.claimed,"rescue persists")
	var copy: RefCounted = LanternRite.new()
	_expect(copy.restore(LanternRite.SAVE),"copy the rescue")
	copy.company.bag.grant("veilwing")
	_expect(copy.save_progress("user://badsilk.cfg")==ERR_INVALID_DATA,"cannot save both outcomes")
	_trade_key(KEY_J)
	_expect(_recorded("Silkward") and not _recorded("The Veilwing"),"record rescue in journal")
	_trade_key(KEY_J)
	for x: int in [74,66,60]:
		await _walk(Vector2(x,-9))
	_expect(game.weir.rival<0 and game.weir.moth.root.visible and game.weir.cave.young[0].visible,"peaceful return")
	for x: int in [68,76,84,93]:
		await _walk(Vector2(x,-9))

func _bounty() -> void:
	for p: Vector2 in [Vector2(93,-51),Vector2(93,-46),Vector2(95,-46),Vector2(95,-42),Vector2(93,-42),Vector2(93,-39)]:
		await _walk(p)
	for z: int in [-31,-24,-17,-9]:
		await _walk(Vector2(93,z))
	for x: int in [85,77,69,64]:
		await _walk(Vector2(x,-9))
	var foe: RefCounted = game.weir.moth
	var party: RefCounted = game.rite.company
	var coins: int = party.bag.coins
	var amber: int = party.bag.counts.amber
	for i: int in 1800:
		if foe.hp==0 or not game.weir.entered: break
		_face(foe.root.position+Vector3.UP*1.4)
		if i%10==0: game._use()
		await physics_frame
	_expect(foe.hp==0 and not foe.together and not foe.root.visible,"defeat Veilwing with party attacks")
	_expect(party.bag.counts.amber==amber+1 and party.bag.coins==coins+36 and not "silk" in party.bag.claimed,"Veilwing bounty is exclusive")
	await _drop()
	await _load()
	_expect(not game.weir.moth.root.visible and not game.weir.cave.nets[0].visible and not game.rite.company.bag.grant("veilwing"),"cannot reclaim the bounty")
	_trade_key(KEY_J)
	_expect(_recorded("The Veilwing") and not _recorded("Silkward"),"journal remembers the hunt")
	_trade_key(KEY_J)
	for x: int in [87,93]: await _walk(Vector2(x,-9))
	for z: int in [-17,-24,-31,-39]: await _walk(Vector2(93,z))
	for p: Vector2 in [Vector2(95,-42),Vector2(95,-46),Vector2(93,-46),Vector2(93,-51)]:
		await _walk(p)

func _herbs() -> void:
	var bag: LanternGoods = game.rite.company.bag
	var initial: int = bag.counts.tea
	var routes := [
		[Vector2(93,-35),Vector2(94.12,-33)],
		[Vector2(93,-35),Vector2(93,-42),Vector2(95,-42),Vector2(95,-44),Vector2(101,-44)],
		[Vector2(95,-44),Vector2(95,-48),Vector2(93,-51),Vector2(91.9,-49.7)]
	]
	for i: int in routes.size():
		for point: Vector2 in routes[i]: await _walk(point)
		var bloom: Node3D = game.glen.flowers[i]
		_face(bloom.global_position+Vector3.UP)
		_expect(bloom.visible and game._target()==game.HERB+i,"approach "+LanternGoods.HERBS[i])
		game._use()
		_expect(not bloom.visible and game._target()!=game.HERB+i and bag.counts.tea==initial+i+1,"gather one dose and leave the roots")
	await _drop()
	await _load()
	bag = game.rite.company.bag
	_expect(bag.remedies().size()==3 and bag.counts.tea==initial+3,"all remedies survive a trip back to the spring")
	for bloom: Node3D in game.glen.flowers: _expect(not bloom.visible,"no duplicate harvest after reload")
	_trade_key(KEY_I)
	var button := InputEventJoypadButton.new()
	button.button_index = JOY_BUTTON_RIGHT_SHOULDER
	button.pressed = true
	game.receive_input(button)
	_expect(game.trade.herbal.opened,"read the field book from the satchel using RB")
	button.button_index = JOY_BUTTON_A
	game.receive_input(button)
	_expect("kettle" not in bag.claimed,"only Sable can teach the brew")
	button.button_index = JOY_BUTTON_B
	game.receive_input(button)
	_expect(game.panel==game.Mode.GOODS and not game.trade.herbal.opened,"back returns to the satchel")
	_trade_key(KEY_ESCAPE)
	_trade_key(KEY_J)
	_expect(_recorded("The herb walk"),"journal remembers the tea recipes")
	_trade_key(KEY_ESCAPE)

func _choir() -> void:
	var hp: int = game.rite.company.maximum[0]
	for point: Vector2 in [Vector2(95,-42),Vector2(95,-44),Vector2(105,-44),Vector2(114,-44),Vector2(120,-44)]:
		await _walk(point)
	_expect(game.choir.entered and game.rite.at_choir,"seamless entry to the Drowned Choir")
	_ring(3)
	_expect(game.rite.heard and game.choir.playing==0,"stone plays the hymn")
	for i: int in 60: await physics_frame
	_expect(game.choir.pendulums[0]>0. and game.choir.pendulums[1]>0.,"bells swing along with hymn")
	game._pause()
	var beat: float = game.choir.tune_time
	for i: int in 8: await physics_frame
	_expect(game.choir.tune_time==beat,"pause freezes musical cue")
	game._pause()
	await _walk(Vector2(130,-44))
	await _walk(Vector2(134,-44))
	# Walk against the closed portcullis.
	_face(Vector3(150,24.56,-44))
	game.joystick = Vector2.UP
	for i: int in 185: await physics_frame
	game.joystick = Vector2.ZERO
	_expect(game.player.position.x>143. and game.player.position.x<144.,"closed gate bars the crown")
	await _walk(Vector2(142,-42.))
	_ring(1)
	_expect(game.rite.song==0,"wrong bell leaves the gate shut")
	await _walk(Vector2(142,-44))
	await _walk(Vector2(134,-44))
	await _walk(Vector2(134,-51))
	_ring(0)
	_expect(game.rite.song==1 and game.choir.inlays[0].visible,"Rain starts the verse")
	await _drop()
	await _load()
	_expect(game.choir.entered and game.rite.heard and game.rite.song==1,"save the hymn and resume in the aqueduct")
	for x: int in [127,134,142]: await _walk(Vector2(x,-44))
	await _walk(Vector2(142,-42))
	_ring(1)
	await _walk(Vector2(142,-44))
	await _walk(Vector2(134,-44))
	await _walk(Vector2(134,-37))
	_ring(2)
	await _walk(Vector2(134,-44))
	await _walk(Vector2(142,-44))
	await _walk(Vector2(142,-42))
	_ring(1)
	_expect(game.rite.song==4 and game.choir.inlays[3].visible,"complete the hymn")
	await _walk(Vector2(142,-44))
	for i: int in 96: await physics_frame
	await _walk(Vector2(152,-44))
	_ring(4)
	_expect(game.rite.company.maximum[0]==hp+12 and not game.choir.crown.visible,"crown grants twelve health")
	_ring(4)
	for i: int in 3: await physics_frame
	_expect(game.rite.at_shrine and not game.rite.at_choir,"font shortcut returns to spring")
	await _drop()
	await _load()
	_expect(game.rite.company.maximum[0]==hp+12 and game.choir.gate.position.y>26. and not game.choir.crown.visible,"saved health bonus and open gate")
	_trade_key(KEY_J)
	_expect(_recorded("The Drowned Choir"),"journal remembers the hymn")
	_trade_key(KEY_J)

func _ring(index: int) -> void:
	_face(LanternHymn.ROOT+LanternHymn.SITES[index])
	_expect(game._target()==game.CHOIR+index,"reach instrument %d" % index)
	game._use()

func _trail() -> void:
	for point: Vector2 in [Vector2(95,-42),Vector2(95,-46),Vector2(93,-46),Vector2(93,-54),Vector2(93,-63),Vector2(93,-71)]:
		await _walk(point)

func _hunt(base: int) -> void:
	await _trail()
	await _walk(Vector2(93,-72.25))
	_expect(game.panel==game.Mode.FORM and game.field_draft,"choose party at hunting ground")
	game._pause()
	_expect(not game.rite.formed and game.panel==game.Mode.PLAY,"cancel hunt")
	await _walk(Vector2(93,-72.25))
	_expect(game.draft.chorus and game.draft.maximum==game.rite.company.maximum,"formation retains the crown")
	_expect(game.draft.max_mana[0]==base+8,"formation inherits blessing")
	game._use()
	await _walk(Vector2(93,-76))
	var foe: RefCounted = game.hunt.stag
	var party: RefCounted = game.rite.company
	var coins: int = party.bag.coins
	_expect(game.hunt.rival==0 and foe.winding>0. and foe.lane.visible,"hart marks charge lane")
	await _walk(Vector2(96,-76))
	for i: int in 85:
		await physics_frame
	_expect(party.health==party.maximum and not foe.lane.visible,"sidestep charge")
	await _walk(Vector2(93,-71))
	_expect(not game.fighting() and foe.hp==foe.stats.health,"retreat south")
	await _walk(Vector2(93,-78))
	game._act(0,true)
	for i: int in 97:
		await physics_frame
	_expect(party.health==party.maximum and foe.struck,"guard absorbs a charge")
	for i: int in 2000:
		if not game.hunt.entered: break
		await physics_frame
	_expect(not game.fighting() and game.player.position.distance_to(game.glen.focus)<3. and party.health==party.maximum,"hart defeat restores party at spring")
	await _trail()
	await _walk(Vector2(93,-78))
	for i: int in 1800:
		if foe.hp==0 or not game.hunt.entered: break
		_face(foe.root.position+Vector3.UP*1.4)
		if i%10==0:
			if party.ready_slot() in [0,3]:
				game._pulse()
			else:
				game._use()
		await physics_frame
	_expect(foe.hp==0 and party.bag.counts.glove==1 and party.bag.coins==coins+30,"hart drops bracer and coins")
	await _drop()
	await _load()
	_expect(not game.hunt.stag.root.visible and game.rite.company.bag.coins==coins+30 and game.rite.formed,"slain hart and field roster persist")

func _lessons() -> void:
	for point: Vector2 in [Vector2(95,-42),Vector2(95,-46),Vector2(93,-46),Vector2(93,-51),Vector2(88,-51),Vector2(83,-51)]:
		await _walk(point)
	_face(game.glen.bower.handle)
	game._use()
	_expect(not game.rite.bower and game.glen.bower.locked.visible and game.notice.contains("Glass Court"),"chain must be released below")
	_trade_key(KEY_G)
	_expect(game.panel==game.Mode.MAP and game.atlas._passage(game).is_empty(),"locked Bower has no map crossing")
	_trade_key(KEY_G)
	for point: Vector2 in [Vector2(83,-53.5),Vector2(79,-53.5),Vector2(79,-51)]:
		await _walk(point)
	_face(game.glen.bower.handle)
	_expect(game._target()!=game.BOWER,"cannot operate lift through back wall")
	for point: Vector2 in [Vector2(79,-53.5),Vector2(83,-53.5),Vector2(83,-51)]:
		await _walk(point)
	for point: Vector2 in [Vector2(88,-51),Vector2(93,-51),Vector2(98,-51),Vector2(103,-51)]:
		await _walk(point)
	_face(game.glen.teacher)
	game._use()
	_expect(game.panel==game.Mode.SCHOOL,"find Rowan off the shrine trail")
	_expect(not game.glen.rowan.settled and not game.rite.invited,"school starts empty")
	_trade_key(KEY_R)
	_expect(game.rite.invited and not game.glen.rowan.settled,"invitation accepted without interrupting lesson")
	_trade_key(KEY_R)
	_expect(not game.school.drill.active,"trial only available at the terrace")
	var party: RefCounted = game.rite.company
	var coins: int = party.bag.coins
	_trade_key(KEY_E)
	_trade_key(KEY_E)
	_expect(party.lessons[0]==1 and party.bag.coins==coins-12,"one tuition per hero")
	party.begin(0)
	var act: Dictionary = party.actions[0]
	_expect(is_equal_approx(party.delay[0],act.wind+act.recover*.75),"fleet hand shortens recovery")
	party.rest()
	_trade_key(KEY_RIGHT)
	_trade_key(KEY_E)
	party.strike(20)
	_expect(party.health[0]==party.maximum[0]-13 and party.bag.coins==coins-12,"free switch to oak stance")
	_trade_key(KEY_DOWN)
	_trade_key(KEY_LEFT)
	_trade_key(KEY_E)
	_trade_key(KEY_ESCAPE)
	await _drop()
	await _load()
	_expect(game.rite.invited and game.glen.rowan.pavilion.visible and game.glen.teacher.z>100,"Rowan has moved since the save")
	_expect(game.rite.company.lessons==[2,1,0,0] and game.rite.company.bag.coins==coins-24,"lessons saved independently")
	_expect(not game.rite.company.restore_lessons([0,-1,2,1]) and game.rite.company.lessons[0]==2,"invalid training leaves roster intact")

func _recorded(title: String) -> bool:
	for entry: Dictionary in game.journal.entries:
		if entry.title==title: return true
	return false

func _terrace() -> void:
	for point: Vector2 in [Vector2(94.4,112),Vector2(93.7,108),Vector2(93.6,101.4),Vector2(90.35,101.45)]:
		await _walk(point)
	_face(game.glen.teacher)
	game._use()
	_expect(game.panel==game.Mode.SCHOOL,"reach the school on the temple landing")
	if game.panel!=game.Mode.SCHOOL: return
	var drill: RefCounted = game.school.drill
	var party: RefCounted = game.rite.company
	var purse: int = party.bag.coins
	_trade_key(KEY_DOWN)
	_trade_key(KEY_DOWN)
	_trade_key(KEY_R)
	_expect(not drill.active,"untrained hero cannot attempt mastery")
	_trade_key(KEY_UP)
	_trade_key(KEY_UP)
	_trade_key(KEY_R)
	_expect(drill.active,"Three Cuts begins")
	if not drill.active: return
	_trade_key(KEY_E)
	_expect(not drill.active and party.masters==0,"early parry fails safely")
	_trade_key(KEY_R)
	game.school.tick(game,3.)
	_expect(not drill.active and party.masters==0,"missed parry ends trial")
	_trade_key(KEY_R)
	_trade_key(KEY_ESCAPE)
	_expect(game.panel==game.Mode.SCHOOL and not drill.active,"cancel trial")
	_trade_key(KEY_R)
	for j: int in 3:
		for i: int in 180:
			if drill.remaining<.06 or not drill.active: break
			await physics_frame
		if j==0:
			_trade_key(KEY_SPACE)
		elif j==1:
			var button := InputEventJoypadButton.new()
			button.pressed = true
			button.button_index = JOY_BUTTON_A
			game.receive_input(button)
		else:
			var tap := InputEventScreenTouch.new()
			tap.pressed = true
			tap.position = game.hud.centre*game.hud.factor
			game.receive_input(tap)
		_expect(drill.beat==j+1,"timed parry %d" % (j+1))
	_expect(not drill.active and party.masters==1 and party.bag.coins==purse,"mastery for one pupil without extra tuition")
	party.rest()
	party.strike(20)
	_expect(party.health[0]==party.maximum[0]-10,"mastered oak stance absorbs ten")
	_trade_key(KEY_E)
	party.rest()
	party.begin(0)
	var act: Dictionary = party.actions[0]
	_expect(is_equal_approx(party.delay[0],act.wind+act.recover*.65),"mastered fleet hand recovery")
	_trade_key(KEY_R)
	_expect(not drill.active,"master cannot claim rank twice")
	_trade_key(KEY_ESCAPE)
	await _drop()
	await _load()
	_expect(game.rite.company.masters==1 and game.rite.company.lessons[0]==1 and game.rite.invited,"mastery and school persist through a reload")
	var config := ConfigFile.new()
	var copy: RefCounted = LanternRite.new()
	config.load(LanternRite.SAVE)
	config.set_value("party","masters",4)
	var path := "user://badmaster.cfg"
	config.save(path)
	_expect(not copy.restore(path),"rank must belong to a trained hero")

func _bower() -> void:
	await _walk(Vector2(423,0))
	await _walk(Vector2(426.1,0))
	_face(game.vault.bower.handle)
	game._use()
	_expect(game.panel==game.Mode.RIDE,"release Bower Lift in the east court")
	if game.panel!=game.Mode.RIDE: return
	_trade_key(KEY_G)
	_expect(game.panel==game.Mode.RIDE,"ride ignores menu inputs")
	for i: int in 155: await physics_frame
	_expect(not game.below() and game.panel==game.Mode.PLAY and game.rite.at_bower and game.rite.bower,"arrive under the birches")
	_expect(game.glen.bower.petals.visible and not game.glen.bower.locked.visible,"chain removed from upper landing")
	_expect(not game.rite.company.blessed and game.rite.seals==3,"shortcut preserves seals without granting blessing")
	await _drop()
	await _load()
	_expect(not game.below() and game.rite.at_bower and game.player.position.distance_to(game.glen.bower.landing.origin)<1.,"restore at upper landing")
	_trade_key(KEY_J)
	_expect(_recorded("The Bower Lift"),"journal remembers the new passage")
	for i: int in game.journal.entries.size():
		if game.journal.entries[i].title=="The Bower Lift": game.journal.page = i
	while not game.atlas.pending.is_empty(): game.atlas.survey(game)
	_trade_key(KEY_G)
	var upper: Vector2 = game.atlas.landing(game,false,true)
	var before: Vector3 = game.player.position
	var marks: Dictionary = game.rite.crosses.duplicate()
	_expect(game.panel==game.Mode.MAP and not game.atlas.down and game.atlas.center==upper and game.atlas._passage(game)=="Bower Lift","journal shows the local Bower landing")
	_trade_key(KEY_SPACE)
	var scale: int = game.atlas.zoom
	var pad := InputEventJoypadButton.new()
	pad.button_index = JOY_BUTTON_Y
	pad.pressed = true
	game.receive_input(pad)
	_expect(game.atlas.down and game.atlas.center==game.atlas.landing(game,true,true),"Y follows Bower to Glass Court")
	var tap := InputEventScreenTouch.new()
	tap.pressed = true
	tap.position = game.atlas.button(game.hud.centre,2).get_center()*game.hud.factor
	game.receive_input(tap)
	_expect(not game.atlas.down and game.atlas.center==upper,"touch returns to Amber Glen")
	_expect(game.player.position==before and game.rite.crosses==marks and game.atlas.zoom==scale,"tracing keeps position, crosses and scale")
	_trade_key(KEY_G)
	_expect(game.panel==game.Mode.BOOK,"return to Bower journal")
	_trade_key(KEY_J)
	await _bounty()
	await _walk(Vector2(87,-51))
	await _walk(Vector2(83,-51))
	_face(game.glen.bower.handle)
	game._use()
	_expect(game.panel==game.Mode.RIDE,"board from above after reload")
	for i: int in 155: await physics_frame
	_expect(game.below() and not game.rite.at_bower and game.player.position.x>425 and game.vault.seals==3,"return to a cleared glass court")
	await _walk(Vector2(418,0))
	await _walk(Vector2(412,0))

func _dodge_note() -> void:
	var singer: RefCounted = game.vault.keepers[1]
	var party: RefCounted = game.rite.company
	var full: int = party.health[0]
	await _walk(Vector2(413.,0.))
	_expect(singer.note and singer.echo.visible and singer.threatened(game.player.position),"first note targets the party")
	var mark: Vector3 = singer.mark
	_trade_key(KEY_J)
	var wind: float = singer.winding
	for i: int in 10: await physics_frame
	_expect(singer.winding==wind,"journal holds the note")
	_expect(is_instance_valid(game.vault.cue) and game.vault.cue.stream_paused,"the organ cue pauses with the journal")
	game.journal.page = game.journal.index["Below"][0]
	_trade_key(KEY_G)
	for i: int in 6: await physics_frame
	_expect(game.panel==game.Mode.MAP and singer.winding==wind and game.vault.cue.stream_paused,"linked survey keeps the enemy wind-up and cue paused")
	_trade_key(KEY_ESCAPE)
	_expect(game.panel==game.Mode.BOOK and game.vault.cue.stream_paused,"returning from the survey keeps combat paused")
	_trade_key(KEY_ESCAPE)
	await _walk(Vector2(413.,3.45))
	_expect(not singer.threatened(game.player.position) and singer.mark==mark,"sidestep the stationary note")
	for i: int in 42: await physics_frame
	_expect(not singer.echo.visible and party.health[0]==full,"glass misses outside the ring")
	for i: int in 210:
		if singer.winding>0.: break
		await physics_frame
	_expect(singer.phase==2 and not singer.note and singer.threatened(game.player.position),"second attack closes to chorus range")
	await _walk(Vector2(413.,0.))
	await _walk(Vector2(410.,0.))
	_expect(singer.phase==0 and not singer.ring.visible and not singer.echo.visible,"retreat resets both attacks")
	_expect(game.vault.cue==null,"retreat cancels the organ cue")
	await _walk(Vector2(413.,0.))
	for i: int in 92: await physics_frame
	_expect(party.health[0]==full-26,"standing in a glass note takes damage through the mantle")

func _second_toll() -> void:
	var boss: RefCounted = game.vault.keepers[0]
	var party: RefCounted = game.vault.company
	for i: int in 420:
		if boss.aftershock: break
		if i%10==0 and boss.hp*2>boss.stats.health:
			_face(boss.root.position+Vector3.UP*1.35)
			for slot: int in 3: game._act(slot,false)
		await physics_frame
	_expect(boss.hp>0 and boss.aftershock and boss.winding>0. and boss.threatened(game.player.position),"hammer at half health warns of a second toll")
	var health: int = party.health[0]
	await _walk(Vector2(387.5,0))
	for i: int in 12: await physics_frame
	_expect(not boss.ring.visible and party.health[0]==health,"backpedal out of the larger shockwave")
	await _walk(Vector2(390.,0.))
	_expect(boss.hp==boss.stats.health and not boss.aftershock,"crossing resets the wounded tollmaster")
	await _walk(Vector2(400.,0.))
	await _walk(Vector2(400.,8.))
	_expect(party.health==party.maximum,"return for a rest between tolls")
	await _walk(Vector2(400.,0.))
	await _walk(Vector2(390.,0.))

func _check_lamp_fade() -> void:
	var scene := Node3D.new()
	var street := LanternWard.new(scene)
	for i: int in 19: street._light(Vector3.UP*(.1*i),1.)
	street._light(Vector3.LEFT*6.,-6.)
	street._light(Vector3.RIGHT*6.,8.)
	street._choose_lights(Vector3.LEFT*.5)
	_expect(is_equal_approx(street.active_lights[19].w,-3.),"cold lamp fades before leaving the street light budget")
	street._choose_lights(Vector3.ZERO)
	_expect(street.active_lights[19].w==0.,"equidistant boundary lamps exchange at zero brightness")
	street._choose_lights(Vector3.RIGHT*.5)
	_expect(is_equal_approx(street.active_lights[19].w,4.),"warm lamp brightens after entering the budget")
	street._choose_lights(Vector3.LEFT*2.)
	_expect(street.active_lights[19].w==-6.,"returning restores full cold light")
	scene.free()
