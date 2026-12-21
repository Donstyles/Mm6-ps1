extends RefCounted

const Drill = preload("res://src/market/drill.gd")
var drill := Drill.new()
var hero: int = 0
var style: int = 1
var note: String = ""

func open(game: Node) -> void:
	hero = 0
	style = 1
	note = ""
	game._show(game.Mode.SCHOOL)

func rect(c: Vector2, i: int) -> Rect2:
	if i<4:
		return Rect2(c+Vector2(-365,-93+i*59),Vector2(333,54))
	if i<6:
		return Rect2(c+Vector2(0,-93+(i-4)*89),Vector2(364,80))
	if i==8: return Rect2(c+Vector2(-367,-166),Vector2(734,50))
	return Rect2(c+Vector2(-365+(i-6)*384,168),Vector2(347,54))

func cancel(game: Node) -> void:
	if drill.active:
		drill.end("Practice interrupted.")
		note = drill.result
		game.hud.queue_redraw()

func tick(game: Node, dt: float) -> void:
	if drill.active:
		drill.tick(game,dt)
		if not drill.active: note = drill.result

func _parry(game: Node, event: InputEvent) -> void:
	var strike: bool = false
	var stop: bool = false
	if event is InputEventKey:
		stop = event.physical_keycode in [KEY_ESCAPE,KEY_P]
		strike = event.physical_keycode in [KEY_E,KEY_SPACE,KEY_ENTER]
	elif event is InputEventJoypadButton:
		stop = event.button_index in [JOY_BUTTON_B,JOY_BUTTON_START]
		strike = event.button_index==JOY_BUTTON_A
	elif event is InputEventScreenTouch or event is InputEventMouseButton:
		if event is InputEventMouseButton and (event.device==InputEvent.DEVICE_ID_EMULATION or event.button_index!=MOUSE_BUTTON_LEFT):
			return
		stop = drill.back(game.hud.centre).has_point(game.hud.local_point(event.position))
		strike = not stop
	if stop: cancel(game)
	if strike:
		drill.parry(game,hero)
		note = drill.result
		game.hud.queue_redraw()

func trial_label(game: Node) -> String:
	var party: RefCounted = game.rite.company
	if not game.glen.rowan.settled: return "“Meet me west of the temple steps. Bring your practice blade.”"
	if not "hart" in party.bag.claimed: return "“Face the Cinder Hart before you try the Three Cuts.”"
	if party.lessons[hero]==0: return "Learn a style to attempt the Three Cuts."
	if party.mastered(hero): return "Mastery earned   ·   Both styles strengthened"
	return ""

func handle(game: Node, event: InputEvent) -> void:
	if not event.is_pressed() or event.is_echo(): return
	if drill.active:
		_parry(game,event)
		return
	var choice: int = -1
	if event is InputEventKey:
		game.pad = false
		match event.physical_keycode:
			KEY_UP,KEY_W: choice = posmod(hero-1,4)
			KEY_DOWN,KEY_S: choice = (hero+1)%4
			KEY_LEFT,KEY_RIGHT,KEY_A,KEY_D: choice = 6-style
			KEY_E,KEY_ENTER: choice = 6
			KEY_R: choice = 8
			KEY_ESCAPE,KEY_P: choice = 7
	elif event is InputEventJoypadButton:
		game.pad = true
		match event.button_index:
			JOY_BUTTON_DPAD_UP: choice = posmod(hero-1,4)
			JOY_BUTTON_DPAD_DOWN: choice = (hero+1)%4
			JOY_BUTTON_DPAD_LEFT,JOY_BUTTON_DPAD_RIGHT: choice = 6-style
			JOY_BUTTON_A: choice = 6
			JOY_BUTTON_Y: choice = 8
			JOY_BUTTON_B,JOY_BUTTON_START: choice = 7
	elif event is InputEventScreenTouch or event is InputEventMouseButton:
		if event is InputEventMouseButton and (event.device==InputEvent.DEVICE_ID_EMULATION or event.button_index!=MOUSE_BUTTON_LEFT):
			return
		if event is InputEventScreenTouch: game.touch = true
		for i: int in 9:
			if rect(game.hud.centre,i).has_point(game.hud.local_point(event.position)):
				choice = i
	if choice<0: return
	note = ""
	if choice==8:
		if game.rite.invited:
			if trial_label(game)=="": drill.begin()
			game.hud.queue_redraw()
			return
		game.rite.invited = true
		if game._save():
			game._sound("invitation",-9.)
			note = "Rowan will teach west of the temple steps."
		else:
			game.rite.invited = false
			note = "Could not save the invitation."
	elif choice<4:
		hero = choice
	elif choice<6:
		style = choice-3
	elif choice==6:
		var party: RefCounted = game.rite.company
		if party.learn(hero,style):
			game._sound("chime",-10.)
			note = party.names[hero]+" learned "+party.STYLES[style]+"."
			if not game._save(): note = "Unable to save."
		else:
			note = "Already learned." if party.lessons[hero]==style else "You need 12 coins."
	else:
		game._show(game.Mode.PLAY)
	game.hud.queue_redraw()

func draw(h: Control, game: Node) -> void:
	if drill.active:
		drill.draw(h,game,hero)
		return
	var c: Vector2 = h.centre
	var party: RefCounted = game.rite.company
	h.draw_rect(Rect2(0,0,h.width,h.height),Color(.01,.014,.025,.6))
	h._panel(Rect2(c-Vector2(404,260),Vector2(808,520)))
	h._ink(c+Vector2(-365,-201),"Rowan of the Ash",28,h.GOLD,h.FACE,0.)
	h._ink(c+Vector2(365,-201),"%d coins" % party.bag.coins,18,h.IVORY,h.body,1.)
	h._rule(c+Vector2(0,-181),365.)
	if not game.rite.invited or trial_label(game)=="":
		var invite: Rect2 = rect(c,8)
		h.draw_rect(invite,Color("3c2824"))
		h.draw_rect(invite,h.EDGE,false,1.)
		var key: String = "" if game.touch else "Y   " if game.pad else "R   "
		var action: String = "Three Cuts   ·   Master both styles" if game.rite.invited else "Invite Rowan to teach in Lantern Ward"
		h._ink(invite.get_center()+Vector2(0,6),key+action,18,h.GOLD,h.body)
	else:
		h._ink(c+Vector2(0,-136),trial_label(game),18,h.IVORY,h.body)
	for i: int in 8:
		var r: Rect2 = rect(c,i)
		var selected: bool = i==hero or i==style+3
		h.draw_rect(r,Color("224047") if selected else Color("1d1b25"))
		h.draw_rect(r,h.ICE if selected else h.EDGE,false,1.)
		if i<4:
			h._crest(r.position+Vector2(28,27),party.callings[i],Color(party.catalogue[party.callings[i]].color))
			h._ink(r.position+Vector2(57,23),party.names[i],17,h.IVORY,h.body,0.)
			h._ink(r.position+Vector2(57,43),party.STYLES[party.lessons[i]]+("   ·   Master" if party.mastered(i) else ""),14,h.GOLD,h.body,0.)
		elif i<6:
			h._ink(r.position+Vector2(21,32),party.STYLES[i-3],20,h.GOLD,h.FACE,0.)
			var effect: String = "%d%% shorter recovery after each action." % party.recovery_bonus(hero)
			if i==5: effect = "Absorb %d damage from every hit." % party.armor_bonus(hero)
			h._ink(r.position+Vector2(21,60),effect,16,h.IVORY,h.body,0.)
		else:
			var label: String = "Train   ·   12 coins" if party.lessons[hero]==0 else "Switch   ·   Free"
			if party.lessons[hero]==style: label = "Learned"
			h._ink(r.get_center()+Vector2(0,6),label if i==6 else "Leave",18,h.GOLD)
	var hint: String = "Tap a hero and lesson." if game.touch else "Up/Down  Hero    Left/Right  Style    E  Train"
	if game.pad: hint = "D-pad   Choose     A   Train     B   Back"
	h._ink(c+Vector2(182,121),note if note!="" else hint,15,h.ICE,h.body)
