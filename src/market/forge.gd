## Learn a pattern in the field. Pay once to improve every copy of a design.
class_name LanternForge
extends RefCounted

var row := 0
var note := ""
var pending := -1
var patterns: Array[String] = []

func open(game: Node) -> void:
	var bag: RefCounted = game.rite.company.bag
	patterns.assign(bag.patterns.keys())
	row = 0
	for i: int in patterns.size():
		if bag.discovered(patterns[i],game.rite.company.chorus) and not patterns[i] in bag.forged:
			row = i
			break
	note = ""
	pending = -1
	game._show(game.Mode.FORGE)

func option(c: Vector2, i: int) -> Rect2:
	return Rect2(c+Vector2(-392,-146+i*94),Vector2(321,84))

func button(c: Vector2, i: int) -> Rect2:
	return Rect2(c+Vector2(-393+i*268,188),Vector2(250,53))

func _choose(game: Node, action: int) -> void:
	var p: RefCounted = game.rite.company
	var bag: RefCounted = p.bag
	var id := patterns[row]
	if action==2:
		if pending>=0:
			pending = -1
			note = ""
		else:
			game._show(game.Mode.PLAY)
		return
	if pending>=0 and pending!=action: return
	if id in bag.forged: return
	if not bag.discovered(id,p.chorus):
		note = "Find the pattern first."
		return
	if bag.counts[id]<1:
		note = "Bring a "+bag.items[id].title.to_lower()+" from Sable’s stall."
		return
	if (action==0 and bag.counts.amber==0) or (action==1 and bag.coins<bag.items.amber.sell):
		note = "Bring temple amber." if action==0 else "You need more coins."
		pending = -1
		return
	if pending!=action:
		pending = action
		note = "Use one amber for this pattern?" if action==0 else "Spend %d coins on this pattern?" % bag.items.amber.sell
		return
	pending = -1
	if bag.forge(id,p.chorus,action==1):
		game._sound("anvil",-11.).pitch_scale = 1.53
		game._sound("chime",-15.)
		note = "Every copy now bears Tarn’s mark." if game._save() else "Could not save this work. It lasts until you quit."

func handle(game: Node, e: InputEvent) -> void:
	if not e.is_pressed() or e.is_echo(): return
	var old := row
	var action := -1
	if e is InputEventKey:
		game.pad = false
		match e.physical_keycode:
			KEY_UP,KEY_W: row -= 1
			KEY_DOWN,KEY_S: row += 1
			KEY_SPACE: action = 0
			KEY_F: action = 1
			KEY_E,KEY_ENTER: action = maxi(pending,0)
			KEY_ESCAPE,KEY_P,KEY_TAB: action = 2
	elif e is InputEventJoypadButton:
		game.pad = true
		match e.button_index:
			JOY_BUTTON_DPAD_UP: row -= 1
			JOY_BUTTON_DPAD_DOWN: row += 1
			JOY_BUTTON_A: action = maxi(pending,0)
			JOY_BUTTON_X: action = 1
			JOY_BUTTON_B,JOY_BUTTON_START: action = 2
	elif e is InputEventScreenTouch or e is InputEventMouseButton:
		if e is InputEventMouseButton and (e.device==InputEvent.DEVICE_ID_EMULATION or e.button_index!=MOUSE_BUTTON_LEFT): return
		if e is InputEventScreenTouch: game.touch = true
		var point: Vector2 = game.hud.local_point(e.position)
		for i: int in 3:
			if option(game.hud.centre,i).has_point(point): row = i
			if button(game.hud.centre,i).has_point(point): action = i
	row = posmod(row,patterns.size())
	if row!=old:
		note = ""
		pending = -1
		game._sound("step",-19.)
	if action>=0: _choose(game,action)
	game.hud.queue_redraw()

func draw(h: Control, game: Node) -> void:
	var p: RefCounted = game.rite.company
	var bag: RefCounted = p.bag
	var c: Vector2 = h.centre
	h.draw_rect(Rect2(0,0,h.width,h.height),Color(.014,.009,.023,.55))
	h._panel(Rect2(c-Vector2(421,269),Vector2(842,538)))
	h._ink(c+Vector2(-392,-210),"Tarn’s forge",32,h.GOLD,h.FACE,0.)
	h._ink(c+Vector2(393,-214),"%d amber     ·     %d coins" % [bag.counts.amber,bag.coins],18,h.IVORY,h.body,1.)
	h._rule(c+Vector2(0,-188),390.)
	h._ink(c+Vector2(-390,-161),"Patterns" if game.touch else "Patterns    ·    Up / Down",15,h.DIM,h.body,0.)
	for i: int in patterns.size():
		var key := patterns[i]
		var item: Dictionary = bag.items[key]
		var r := option(c,i)
		h.draw_rect(r,Color("422e22") if i==row else Color("1f1b23"))
		h.draw_rect(r,h.GOLD if i==row else h.EDGE,false,1.)
		game.trade._icon(h,r.position+Vector2(38,42),key,Color(item.color),1.46)
		h._ink(r.position+Vector2(84,34),bag.patterns[key].name,21,h.IVORY,h.FACE,0.)
		var line: String = "Worked" if key in bag.forged else "Known" if bag.discovered(key,p.chorus) else "Undiscovered"
		h._ink(r.position+Vector2(84,61),line,16,h.ICE if key in bag.forged else h.DIM,h.body,0.)
	var id := patterns[row]
	var design: Dictionary = bag.patterns[id]
	var base: Dictionary = bag.items[id]
	var made: bool = id in bag.forged
	var known: bool = bag.discovered(id,p.chorus)
	var text: String = "Tarn will use this pattern on every copy you own or buy." if known else design.hint
	if made: text = "This pattern is yours. Look for the + beside the item in your satchel."
	h._ink(c+Vector2(-28,-124),bag.title(id),26,h.GOLD,h.FACE,0.)
	h._ink(c+Vector2(-28,-86),"Before    "+base.hint,16,h.DIM,h.body,0.)
	h._ink(c+Vector2(-28,-50),"Forged    "+design.effect,17,h.ICE,h.body,0.)
	h._rule(c+Vector2(180,-26),196.)
	h.draw_multiline_string(h.body,c+Vector2(-28,11),text,HORIZONTAL_ALIGNMENT_LEFT,397,18,-1,h.IVORY)
	h._ink(c+Vector2(-28,107),"%d owned     ·     %d equipped" % [bag.counts[id],bag.worn.count(id)],16,h.DIM,h.body,0.)
	h._ink(c+Vector2(0,162),note if note!="" else "Bring one accessory and pay with amber or coins.",17,h.GOLD if note!="" else h.DIM,h.body)
	var labels := ["Use 1 amber","Pay %d coins" % bag.items.amber.sell,"Cancel" if pending>=0 else "Leave"]
	var keys := ["Space","F","Esc"] if not game.pad else ["A","X","B"]
	for i: int in 3:
		if i!=2 and (made or (pending>=0 and pending!=i)): continue
		var r := button(c,i)
		h._panel(r)
		if pending==i: h.draw_rect(r.grow(-6),Color("5a3720"))
		var action: String = labels[i]
		if pending==i:
			action = "Confirm"
			keys[i] = "A" if game.pad else "E"
		if not game.touch: action += "   ["+keys[i]+"]"
		h._ink(r.get_center()+Vector2(0,6),action,17,h.GOLD if i==pending else h.IVORY,h.body)
