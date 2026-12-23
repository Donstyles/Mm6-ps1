## Sable's counter and the party satchel share one inventory. A row click only
## previews an item. Transactions require a separate action on every input device.
class_name LanternTrade
extends RefCounted

var herbal := LanternHerbal.new()
var counter: bool = false
var row: int = 0
var hero: int = 0
var note: String = ""
var success: bool = false

func open(game: Node, shop: bool) -> void:
	counter = shop
	herbal.opened = false
	hero = 0
	row = 0
	if not shop:
		var bag: RefCounted = game.rite.company.bag
		for i: int in bag.order.size():
			if bag.counts[bag.order[i]]>0:
				row = i
				break
	note = ""
	if shop and game.rite.welcomed:
		note = "Rested at Sable’s table. Health and mana restored."
		success = true
	game._show(game.Mode.GOODS)

func _row(c: Vector2, i: int) -> Rect2:
	return Rect2(c+Vector2(-392,-168+56*i),Vector2(333,51))

func _member(c: Vector2, i: int) -> Rect2:
	return Rect2(c+Vector2(-23,6+45*i),Vector2(416,41))

func _button(c: Vector2, i: int) -> Rect2:
	return Rect2(c+Vector2(-393+i*201,207),Vector2(182,51))

func _choose(game: Node, action: int) -> void:
	var party: RefCounted = game.rite.company
	var bag: RefCounted = party.bag
	var id: String = bag.order[row]
	var item: Dictionary = bag.items[id]
	if action==0 and not counter and game.rite.formed:
		game.companions.open(game,true)
		return
	if action==3:
		game._show(game.Mode.PLAY)
		return
	success = false
	match action:
		0:
			if not counter:
				return
			success = bag.buy(id)
			if success:
				note = "Bought "+item.title
			elif item.buy==0:
				note = "Sable only buys this."
			elif bag.carried()>=bag.CAPACITY:
				note = "Satchel full. Sell an item first."
			else:
				note = "You need %d more coins." % (int(item.buy)-bag.coins)
		1:
			if not counter:
				return
			success = bag.sell(id)
			note = "Sold "+item.title if success else "No spare to sell."
		2:
			if not game.rite.formed:
				note = "Form your party first."
			elif bag.gear(id):
				success = bag.wear(id,hero)
				note = "Equipped" if bag.worn[hero]==id else "Removed"
				if not success:
					note = "No spare to equip."
			elif item.type=="loot":
				note = "Sell it or take it to Tarn’s forge."
			elif bag.free_count(id)==0:
				note = "None left."
			elif not game.fighting():
				note = "Use supplies in combat areas."
			else:
				var treated: PackedStringArray = bag.remedies(party.ailments[hero]) if id=="tea" else PackedStringArray()
				success = bag.drink(id,party,hero)
				note = "Used "+item.title if success else "No effect. Kept in satchel."
				if success and not treated.is_empty():
					note = "Cleared "+", ".join(treated)+"."
				if success:
					game.encounter().healing[hero] = .86
	if success:
		game._sound("chime",-17.).pitch_scale = 1.24 if action==0 else .92
		if not game._save():
			note = "Save failed. Changes are local."
			success = false

func handle(game: Node, event: InputEvent) -> void:
	if not event.is_pressed() or event.is_echo():
		return
	if herbal.handle(game,event,counter): return
	var count: int = game.rite.company.bag.order.size()
	var hud: Control = game.hud
	var c: Vector2 = hud.centre
	var action: int = -1
	var old: int = row
	var previous: int = hero
	if event is InputEventKey:
		game.pad = false
		match event.physical_keycode:
			KEY_DOWN,KEY_S: row += 1
			KEY_UP,KEY_W: row -= 1
			KEY_LEFT,KEY_A: hero -= 1
			KEY_RIGHT,KEY_D: hero += 1
			KEY_E,KEY_ENTER: action = 0 if counter else 2
			KEY_C:
				if not counter: action = 0
			KEY_F: action = 1
			KEY_SPACE: action = 2
			KEY_ESCAPE,KEY_TAB,KEY_I,KEY_P: action = 3
	elif event is InputEventJoypadButton:
		game.pad = true
		match event.button_index:
			JOY_BUTTON_DPAD_DOWN: row += 1
			JOY_BUTTON_DPAD_UP: row -= 1
			JOY_BUTTON_DPAD_LEFT: hero -= 1
			JOY_BUTTON_DPAD_RIGHT: hero += 1
			JOY_BUTTON_A: action = 0 if counter else 2
			JOY_BUTTON_X: action = 1 if counter else 0
			JOY_BUTTON_Y: action = 2 if counter else 3
			JOY_BUTTON_B,JOY_BUTTON_START: action = 3
	elif event is InputEventScreenTouch or event is InputEventMouseButton:
		if event is InputEventMouseButton and (event.device==InputEvent.DEVICE_ID_EMULATION or event.button_index!=MOUSE_BUTTON_LEFT):
			return
		if event is InputEventScreenTouch:
			game.touch = true
		var point: Vector2 = hud.local_point(event.position)
		for i: int in count:
			if _row(c,i).has_point(point):
				row = i
		for i: int in 4:
			if _member(c,i).has_point(point):
				hero = i
			if _button(c,i).has_point(point):
				action = i
	row = posmod(row,count)
	hero = posmod(hero,4)
	if row!=old or previous!=hero:
		note = ""
	if action>=0:
		_choose(game,action)
	hud.queue_redraw()

func _icon(h: Control, p: Vector2, id: String, dye: Color, size: float) -> void:
	var gold: Color = h.GOLD
	h.draw_set_transform(p*h.factor,0.,Vector2.ONE*h.factor*size)
	match id:
		"tea","ink":
			h.draw_rect(Rect2(-4,-13,8,11),dye)
			h.draw_rect(Rect2(-6,-15,12,4),gold)
			h.draw_circle(Vector2(0,4),11.,dye)
			h.draw_arc(Vector2(0,4),11.,0,TAU,32,gold,1.,true)
			h.draw_arc(Vector2(0,4),7.,PI,PI*1.52,10,h.IVORY,2.,true)
			h.draw_rect(Rect2(-10,4,20,3),gold)
		"mantle":
			var pts: PackedVector2Array = PackedVector2Array([Vector2(-7,-12),Vector2(7,-12),Vector2(14,12),Vector2(0,15),Vector2(-14,12),Vector2(-7,-12)])
			h.draw_colored_polygon(pts,dye)
			h.draw_polyline(pts,gold,1.,true)
			h.draw_line(Vector2.ZERO,Vector2(-4,13),gold,1.3,true)
			h.draw_line(Vector2.ZERO,Vector2(4,13),gold,1.3,true)
			h._diamond(Vector2(0,-6),5.,h.IVORY)
		"glove":
			h.draw_rect(Rect2(-9,-12,18,24),dye)
			for i: int in 3:
				h.draw_rect(Rect2(-11,-13+i*11,22,4),gold)
			h._diamond(Vector2.ZERO,5.,h.IVORY)
		_:
			if id=="brooch":
				h.draw_arc(Vector2.ZERO,13.,0,TAU,30,gold,2.,true)
			h._diamond(Vector2.ZERO,16.,gold)
			h._diamond(Vector2.ZERO,13.,dye)
			h._diamond(Vector2(-2,-4),5.,h.IVORY)
	h.draw_set_transform(Vector2.ZERO,0.,Vector2.ONE*h.factor)

func draw(h: Control, game: Node) -> void:
	var party: RefCounted = game.rite.company
	var bag: RefCounted = party.bag
	var c: Vector2 = h.centre
	h.draw_rect(Rect2(0,0,h.width,h.height),Color(.02,.012,.04,.62))
	h._panel(Rect2(c-Vector2(421,285),Vector2(842,570)))
	h._ink(c+Vector2(-392,-226),"Sable’s counter" if counter else "Party satchel",31,h.GOLD,h.FACE,0.)
	h._ink(c+Vector2(393,-230),"%d coins     ·     %d / %d carried" % [bag.coins,bag.carried(),bag.CAPACITY],18,h.IVORY,h.body,1.)
	h._rule(c-Vector2(0,205),390.)
	if herbal.opened:
		herbal.draw(h,game,counter)
		return
	if counter or "fieldbook" in bag.claimed: herbal.draw_tab(h,game)
	h._ink(c+Vector2(-390,-180),"Goods",15,h.DIM,h.body,0.)
	h._ink(c+Vector2(-75,-180),"Owned",15,h.DIM,h.body,1.)
	for i: int in bag.order.size():
		var id: String = bag.order[i]
		var item: Dictionary = bag.items[id]
		var r: Rect2 = _row(c,i)
		h.draw_rect(r,Color("443422") if i==row else Color("1d1d28"))
		if row==i:
			h.draw_rect(r,h.GOLD,false,1.)
		_icon(h,r.position+Vector2(27,25),id,Color(item.color),1.)
		h._ink(r.position+Vector2(55,32),bag.title(id),17,h.IVORY,h.body,0.)
		h._ink(r.end-Vector2(18,19),str(bag.counts[id]),18,h.GOLD,h.body,1.)
	var key: String = bag.order[row]
	var chosen: Dictionary = bag.items[key]
	_icon(h,c+Vector2(21,-128),key,Color(chosen.color),2.42)
	h._ink(c+Vector2(82,-136),bag.title(key),22,h.GOLD,h.FACE,0.)
	var desc: String = "%d spare     ·     %d equipped" % [bag.free_count(key),bag.worn.count(key)]
	if chosen.type=="loot":
		desc = "Trade good"
	elif not bag.gear(key):
		desc = "Single use"
		if key=="tea" and not bag.remedies().is_empty():
			desc = "Cures "+", ".join(bag.remedies())
	h._ink(c+Vector2(82,-106),desc,16,h.DIM,h.body,0.)
	h._ink(c+Vector2(-20,-53),bag.hint(key),17,h.IVORY,h.body,0.)
	var detail := "Party    ·    One accessory per hero"
	if key=="tea" and game.rite.formed:
		var cures: PackedStringArray = bag.remedies(party.ailments[hero])
		detail = "No treatable conditions" if cures.is_empty() else "Relieves "+", ".join(cures)
		if party.health[hero]==0: detail = "Revive this hero first."
	elif chosen.type=="mana": detail = "Party    ·    Mana"
	h._ink(c+Vector2(-20,-11),detail,16,h.ICE,h.body,0.)
	if game.rite.formed:
		for i: int in 4:
			var r: Rect2 = _member(c,i)
			h.draw_rect(r,Color("263b42") if i==hero else Color("1c1c25"))
			if i==hero:
				h.draw_rect(r,h.ICE,false,1.)
			h._ink(r.position+Vector2(11,26),party.names[i],15,h.IVORY,h.body,0.)
			var equipped: String = bag.title(bag.worn[i]) if bag.worn[i]!="" else "Empty"
			if chosen.type=="mana":
				equipped = "%d / %d mana" % [party.mana[i],party.max_mana[i]]
			elif chosen.type=="health":
				equipped = "%d / %d health" % [party.health[i],party.maximum[i]]
			h._ink(r.end-Vector2(11,15),equipped,15,h.DIM,h.body,1.)
	else:
		h._ink(c+Vector2(-20,49),"Gear travels with you.",18,h.IVORY,h.body,0.)
		h._ink(c+Vector2(-20,79),"Equip it after forming your party.",16,h.DIM,h.body,0.)
	var use: String = ("Remove" if bag.worn[hero]==key else "Equip") if bag.gear(key) else "Drink"
	var labels: Array = ["Buy   %d" % chosen.buy,"Sell   %d" % chosen.sell,use,"Leave" if counter else "Close"]
	var buttons: Array = ["A","X","Y" if counter else "A","B"] if game.pad else ["E","F","Space","Esc"]
	if not counter:
		labels[0] = "Company"
		buttons[0] = "X" if game.pad else "C"
	for i: int in 4:
		if (i==1 and not counter) or (i==0 and (chosen.buy==0 if counter else not game.rite.formed)) or (i==2 and (not game.rite.formed or chosen.type=="loot" or (not bag.gear(key) and not game.fighting()))):
			continue
		var r: Rect2 = _button(c,i)
		h._panel(r)
		var focus: bool = r.has_point(h.local_point(h.get_local_mouse_position()))
		if focus:
			h.draw_rect(r.grow(-6),Color("47321d"))
		h._ink(r.get_center()+Vector2(0,6),labels[i]+("" if game.touch else "   ["+buttons[i]+"]"),16,h.GOLD if focus else h.IVORY,h.body)
	var help: String = "Up/Down   Goods      Left/Right   Hero" if not game.touch else "Tap a row to select"
	h._ink(c+Vector2(-392,186),note if note!="" else help,15,(h.ICE if success else h.GOLD) if note!="" else h.DIM,h.body,0.)
