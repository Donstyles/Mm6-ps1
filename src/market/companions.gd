## A paused inspection of the same four adventurers used in combat.
class_name LanternCompanions
extends RefCounted

var slot := 0
var return_to_bag := false
var note := ""

func open(game: Node, from_bag: bool = false) -> void:
	if not game.rite.formed:
		game._tell("Form your party at the bell, at the hunt or by the falls.")
		return
	return_to_bag = from_bag
	if from_bag: slot = game.trade.hero
	else: slot = 0
	note = ""
	game._show(game.Mode.COMPANY)

func _close(game: Node) -> void:
	game.trade.hero = slot
	game.trade.note = ""
	game._show(game.Mode.GOODS if return_to_bag else game.Mode.PLAY)

func _member(c: Vector2, i: int) -> Rect2:
	return Rect2(c+Vector2(-395,-197+i*99),Vector2(268,92))

func _button(c: Vector2, i: int) -> Rect2:
	return Rect2(c+Vector2(-394+i*272,215),Vector2(246,46))

func can_move(game: Node) -> bool:
	if not game.fighting(): return true
	if not game.below() or game.player.position.distance_to(game.vault.LIFT)>2.49: return false
	var party: RefCounted = game.rite.company
	return party.delay.max()<=0. and party.guard<=0.

func _move(game: Node, direction: int) -> void:
	if not can_move(game):
		note = "Change order in town, on the road or at rest on the lift."
		return
	var dest := slot+direction
	if not game.rite.company.swap(slot,dest): return
	slot = dest
	game.arms.stow()
	game.hud.faces.tick(game,0.)
	game._sound("chime",-18.).pitch_scale = 1.16
	note = "Formation saved." if game._save() else "Could not save this order."

func handle(game: Node, event: InputEvent) -> void:
	if not event.is_pressed() or event.is_echo(): return
	var old := slot
	var action := -1
	if event is InputEventKey:
		game.pad = false
		match event.physical_keycode:
			KEY_1,KEY_2,KEY_3,KEY_4: slot = event.physical_keycode-KEY_1
			KEY_W,KEY_UP,KEY_LEFT: slot -= 1
			KEY_S,KEY_DOWN,KEY_RIGHT: slot += 1
			KEY_Q: action = 0
			KEY_E: action = 1
			KEY_C,KEY_I,KEY_TAB,KEY_ESCAPE,KEY_ENTER,KEY_P: action = 2
	elif event is InputEventJoypadButton:
		game.pad = true
		match event.button_index:
			JOY_BUTTON_DPAD_UP,JOY_BUTTON_DPAD_LEFT: slot -= 1
			JOY_BUTTON_DPAD_DOWN,JOY_BUTTON_DPAD_RIGHT: slot += 1
			JOY_BUTTON_LEFT_SHOULDER: action = 0
			JOY_BUTTON_RIGHT_SHOULDER: action = 1
			JOY_BUTTON_A,JOY_BUTTON_B,JOY_BUTTON_START,JOY_BUTTON_Y: action = 2
	elif event is InputEventScreenTouch or event is InputEventMouseButton:
		if event is InputEventMouseButton:
			if event.device==InputEvent.DEVICE_ID_EMULATION: return
			if event.button_index==MOUSE_BUTTON_WHEEL_UP: slot -= 1
			elif event.button_index==MOUSE_BUTTON_WHEEL_DOWN: slot += 1
			elif event.button_index!=MOUSE_BUTTON_LEFT: return
		else: game.touch = true
		if event is InputEventScreenTouch or event.button_index==MOUSE_BUTTON_LEFT:
			var p: Vector2 = game.hud.local_point(event.position)
			for i: int in 4:
				if _member(game.hud.centre,i).has_point(p): slot = i
			for i: int in 3:
				if _button(game.hud.centre,i).has_point(p): action = i
	slot = posmod(slot,4)
	if slot!=old:
		game._sound("step",-21.).pitch_scale = 1.62
		note = ""
	if action==2: _close(game)
	elif action>=0: _move(game,-1 if action==0 else 1)
	game.hud.queue_redraw()

func _action(h: Control, game: Node, at: Vector2, act: Dictionary) -> void:
	var party: RefCounted = game.rite.company
	var cost: int = party.cost(slot,act)
	var name: String = act.act
	var details: String
	match act.effect:
		"guard": details = "Shield all four for %.2f s" % act.power
		"heal": details = "Mend or revive for %d" % int(act.power)
		_:
			details = "%d damage   ·   %.1f m" % [game.rite.power(slot,act),act.reach]
			if act.effect=="drain": details += "   ·   Drain"
			if act.effect=="sunder": details += "   ·   +%d for %.1f s" % [act.bonus,act.duration]
	h._ink(at,name,21,h.GOLD,h.FACE,0.)
	h._ink(at+Vector2(464,0),"%d mana" % cost if cost>0 else "Free",16,h.ICE if cost<=party.mana[slot] else Color("f39973"),h.body,1.)
	h._ink(at+Vector2(0,23),details,17,h.IVORY,h.body,0.)
	h._ink(at+Vector2(0,44),"Wind-up %.2f s       Recovery %.2f s" % [act.wind,party.recovery(slot,act)],15,h.DIM,h.body,0.)

func _condition(party: RefCounted) -> String:
	if party.health[slot]<=0: return "Fallen"
	var state: RefCounted = party.ailments[slot]
	var tags: PackedStringArray = []
	for key: String in state.active:
		tags.append("%s %ds" % [state.kinds[key].label,ceili(state.active[key])])
	if state.steady>0.: tags.append("Steadied %ds" % ceili(state.steady))
	if not tags.is_empty(): return "    ".join(tags)
	if party.wind[slot]>0.: return party.actions[slot].act+"   ·   Winding up"
	if party.delay[slot]>0.: return "Recovering   %.1f s" % party.delay[slot]
	return "Ready"

func draw(h: Control, game: Node) -> void:
	var party: RefCounted = game.rite.company
	var bag: RefCounted = party.bag
	var c: Vector2 = h.centre
	h.draw_rect(Rect2(0,0,h.width,h.height),Color(.014,.009,.023,.67))
	h._panel(Rect2(c-Vector2(425,290),Vector2(850,580)))
	h._ink(c+Vector2(-393,-235),"The company",31,h.GOLD,h.FACE,0.)
	var hint := "Tap a portrait" if game.touch else "D-pad   Select hero" if game.pad else "1–4   Select hero"
	h._ink(c+Vector2(393,-239),note if note!="" else hint,16,h.ICE if note!="" else h.DIM,h.body,1.)
	h._rule(c+Vector2(0,-216),391.)
	for i: int in 4:
		var r := _member(c,i)
		var job: Dictionary = party.catalogue[party.callings[i]]
		h.draw_rect(r,Color(job.color).darkened(.59) if slot==i else Color("1c1b22"))
		h.draw_rect(r,h.GOLD if slot==i else h.EDGE,false,2. if slot==i else 1.)
		h.faces.draw(h,party,i,Rect2(r.position+Vector2(7,6),Vector2(65,80)),not game.fighting())
		var origin := r.position+Vector2(84,26)
		var px := 19
		var text: String = "%d   %s" % [i+1,party.names[i]]
		while px>11 and h.body.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>175.: px -= 1
		h._ink(origin,text,px,h.GOLD if slot==i else h.IVORY,h.body,0.)
		h._ink(origin+Vector2(0,24),party.callings[i].capitalize(),16,h.DIM,h.body,0.)
		for j: int in 2:
			var meter := Rect2(origin+Vector2(0,34+j*11),Vector2(166,6))
			var value: int = party.health[i] if j==0 else party.mana[i]
			var cap: int = party.maximum[i] if j==0 else party.max_mana[i]
			if cap==0: continue
			h.draw_rect(meter,Color("141118"))
			meter.size.x *= float(value)/cap
			h.draw_rect(meter,Color("db6847") if j==0 else Color("61b9de"))
	var role: Dictionary = party.catalogue[party.callings[slot]]
	h._crest(c+Vector2(-73,-171),party.callings[slot],Color(role.color))
	h._ink(c+Vector2(-35,-172),party.callings[slot].capitalize(),25,h.GOLD,h.FACE,0.)
	h._ink(c+Vector2(-35,-149),_condition(party),15,h.ICE,h.body,0.)
	var stats := "Health  %d / %d      Mana  %d / %d      Armor  %d" % [party.health[slot],party.maximum[slot],party.mana[slot],party.max_mana[slot],party.defense(slot)]
	h._ink(c+Vector2(-91,-112),stats,17,h.IVORY,h.body,0.)
	var gear: String = bag.worn[slot]
	var accessory: String = bag.title(gear) if gear!="" else "No accessory"
	var training: String = party.STYLES[party.lessons[slot]]
	if party.mastered(slot): training += "   ·   Master"
	h._ink(c+Vector2(-91,-82),accessory+"     /     "+training,16,h.DIM,h.body,0.)
	h._rule(c+Vector2(145,-64),219.)
	_action(h,game,c+Vector2(-91,-36),role.attack)
	_action(h,game,c+Vector2(-91,43),role.skill)
	h._rule(c+Vector2(145,106),219.)
	h._ink(c+Vector2(-91,135),role.role,16,h.IVORY,h.body,0.)
	var advice := "The first living hero takes single blows."
	if not can_move(game): advice = "Change order outside combat or at rest on the lift."
	h._ink(c+Vector2(-91,172),advice,16,h.DIM,h.body,0.)
	var actions := ["Move forward","Move back","Satchel" if return_to_bag else "Close"]
	var keys := ["LB","RB","B"] if game.pad else ["Q","E","Esc"]
	for i: int in 3:
		var rect := _button(c,i)
		var enabled := i==2 or (can_move(game) and (slot>0 if i==0 else slot<3))
		h._panel(rect)
		if enabled and rect.has_point(h.local_point(h.get_local_mouse_position())) and not game.touch:
			h.draw_rect(rect.grow(-6),Color("47321d"))
		var text: String = actions[i]+("" if game.touch else "   ["+keys[i]+"]")
		h._ink(rect.get_center()+Vector2(0,6),text,16,h.IVORY if enabled else Color("877567"),h.body)
