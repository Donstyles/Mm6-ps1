## Reconstruct the book from the same world facts that drive the scenes.
class_name LanternJournal
extends RefCounted

const INK: Color = Color("372621")
const RED: Color = Color("882e21")
const PAPER: Color = Color("e3cb99")
var entries: Array[Dictionary] = []
var page: int = 0
var sections: Array[String] = []
var index: Dictionary = {}
var part := "Watch"

func add(title: String, symbol: String, body: String, foot: String = "") -> void:
	if not index.has(part):
		index[part] = []
		sections.append(part)
	index[part].append(entries.size())
	entries.append({"title":title,"symbol":symbol,"body":body,"foot":foot,"section":part})

func collect(r: RefCounted) -> void:
	var last: String = entries[page].title if not entries.is_empty() else ""
	entries.clear()
	sections.clear()
	index.clear()
	part = "Watch"
	add("Lantern Ward","bell","We came up the hill in the dark. Even the cloth stalls had their lanterns out. Above the roofs a single rope hung from the temple bell.","Hill Town")
	if r.entrusted:
		var burning: Array[String] = []
		for i: int in 3:
			if r.lit(i): burning.append(r.NAMES[i])
		add("Sable’s coal","coal","Blue moths mark three bowls. One by the smith, one up the temple steps, one among the graves to the west. Iven guards the last one." + ("\n\nWe lit the fires at " + ", ".join(burning) + "." if burning else ""),"Watchfires   %d of 3" % burning.size())
	if r.silver or r.lit(2):
		if r.reconciled():
			add("Iven’s ring","ring","Iven knew the silver from the well. He let us come close enough to give it back. The grave fire caught at once.","All attacks gain 4 damage")
		elif r.silver:
			add("Iven’s ring","ring","We drew a ring from the south well. Iven’s name is still legible inside the band. Even after all that cold water the silver feels warm.","South Well")
		else:
			add("The burial fire","coal","We drove the shade back long enough to light the bowl in the graveyard. Sable’s brother vanished into the trees.","Old Burial Ground")
	if r.dawn:
		add("Daybreak","bell","The windows of the hill town opened one by one." + (" A second bell sounded from the graves. Sable laughed." if r.reconciled() else " Sable put out her lantern. For a while she stood there listening."),"The watch is over")
	part = "Roads"
	if r.mill:
		add("Rillbank","wheel","From the top of the wall we sent a stream of water down the wooden channel." + (" The wheel took the strain of the winch and lifted the north gate." if r.mill==2 else " Below us the old wheel began to turn."),"North gate open" if r.mill==2 else "Sluice open")
	if r.company.blessed:
		add("The spring","tree","The bells on the bridge rang in the wind. We slept among the white trunks beyond the ravine and woke with the taste of spring water on our lips.","Each hero gains 8 maximum mana")
	var herbs := PackedStringArray()
	for herb: String in LanternGoods.HERBS:
		if herb in r.company.bag.claimed: herbs.append(herb+" for "+r.company.bag.rewards[herb].label)
	if not herbs.is_empty() or "fieldbook" in r.company.bag.claimed:
		var brew := "Each cup of thorn tea carries the remedies we learned in Amber Glen."
		if "kettle" in r.company.bag.claimed:
			brew = "Sable showed us Iven’s brew. A cup restores up to 60 health."
		elif "fieldbook" in r.company.bag.claimed:
			brew = "Iven drew three flowers of Amber Glen. His book is in our satchel."
			if herbs.size()==3: brew = "All three flowers match Iven’s drawings. Show Sable at her counter."
		add("The herb walk","tree",brew+"\n\n"+"\n".join(herbs),"Remedies   %d of 3" % herbs.size())
	if r.song>=0:
		var verse: String = "Three bells hang over the water east of the spring. There is a piece of green stone beside the entrance."
		if r.heard: verse += "\n\nRain falls into River. Reed bends back to River."
		if r.song==4: verse = "When we struck River for the second time the bars slid up into the stone. The font beyond held a crown just above the water."
		if r.company.chorus: verse += " We lifted it together. For a moment we shared a single heartbeat."
		add("The Drowned Choir","bell",verse,"Each hero gains 12 maximum health" if r.company.chorus else "Hymn   %d of 4" % r.song)
	part = "Company"
	if r.met_rowan:
		var place: String = "West of the temple steps" if r.invited else "East of the spring"
		var reply: String = "Rowan accepted our invitation to teach in Lantern Ward." if r.invited else "“When the hart lowers its head, be the falling leaf or the root.”"
		if r.company.masters!=0:
			reply = "At the new school we learned to hear the space between three blows. Our best pupils can now turn a blade aside with a flick of the wrist."
		add("Rowan of the Ash","tree",reply+"\n\nRowan teaches Fleet Hand and Oak Stance for twelve coins a pupil. A pupil may change styles freely.",place)
	part = "Roads"
	if "veilwing" in r.company.bag.claimed:
		add("The Veilwing","moth","We found the silk fishers’ nets behind the falls. When the old moth fell, the little ones fled through a crack in the vault. There was amber in her nest.","Temple amber and 36 coins")
	elif r.nets==3:
		add("Silkward","moth","Each of us felt a tug on the wrist. The Veilwing had wound a thread around our hands as we cut her young loose. Once, before we sleep, the thread will pull one of us back from death.","Survive one fatal blow each rest")
	elif r.nets!=0 or r.at_weir:
		add("Silk Weir","moth","Behind the waterfall west of the bridge, a great moth circles the silk fishers’ traps. If we can cut both nets, perhaps she will let us near her young.","Watch the shadows of falling scales")
	if "hart" in r.company.bag.claimed:
		add("Cinder Hart","crown","When it lowered its antlers, the earth in front of it glowed. It could outrun any of us but it could never change course. When it fell the drums stopped.","Cinder Ring")
	part = "Below"
	if r.visited_lift:
		add("The Cistern","wheel","The bell rope runs far below the temple. We rode the lift down into a stone crossing where the air tasted of metal.","Seals   %d of 2" % (int(bool(r.seals&1))+int(bool(r.seals&2))))
	if r.seals&1:
		add("Merren","ring","The Tollmaster’s hammer left a hollow in the floor of the western court. We took his copper seal.","West court")
	if r.seals&2:
		add("Orra","ring","The last note of Orra’s choir held long after she fell. It came from the glass seal in our hands.","East court")
	if "stoneleaf" in r.company.bag.claimed or "pit" in r.company.bag.claimed:
		var text := "The old lift crew found a green vein below the last cart track. Even the beasts carry its color."
		if "pit" in r.company.bag.claimed: text += " We scattered the pack once. By the time we rest they will be back."
		if "stoneleaf" in r.company.bag.claimed: text += " The leaf feels like iron beneath our coats."
		add("Stoneleaf Quarry","tree",text,"Two armor for each hero" if "stoneleaf" in r.company.bag.claimed else "South of the lift")
	if "ford" in r.company.bag.claimed:
		var shell: bool = "shell" in r.company.bag.claimed
		var memory := "Whenever it struck the water we could see the light beneath its jaw. Now the only sound on the bridge is the water between the piers."
		if shell: memory += " Hold the river shell to your ear and you can hear it breathe."
		add("The Sunken Ford","ring",memory,"Three extra damage on each hit" if shell else "A shell waits across the bridge")
	if r.bower:
		add("The Bower Lift","wheel","Among the organ pipes we found a chain as thick as a wrist. As the drum turned, a patch of daylight grew above our heads. We stepped out under the birches.","Glass Court to Amber Glen")
	if r.completed:
		add("The Heart","crown","Below the last bell lay another town, folded into the mountain. As we rang the bell, every shutter flew open. For a moment we could hear the market through the rock." + (" Iven sang the last note." if r.reconciled() else " One voice was missing."),"The inner fold")
	elif r.unsealed:
		add("The crossing","crown","The seals ran together like hot wax. Two doors slid into the rock, and there was a town in the darkness beyond them. A single road led out over the roofs.","North of the Cistern")
	part = "Company"
	if r.welcomed:
		var note := "Each cord carries two little bells. One has a voice we know." if r.reconciled() else "A little bell for each year Iven stood watch, she said."
		add("Homecoming","bell","Sable made flags of her best cloth. "+note+" Four places were set at her table. She told us to come back whenever the road wore us down.","Rest at Sable’s counter")
	if not r.company.bag.forged.is_empty():
		var known := PackedStringArray()
		for id: String in r.company.bag.forged:
			known.append(r.company.bag.patterns[id].name)
		add("Tarn’s forge","wheel","Tarn hung our patterns by his anvil. He’ll mark every new piece we bring home.\n\n"+", ".join(known)+".","Look for a + beside worked pieces")
	page = 0
	for i: int in entries.size():
		if entries[i].title==last: page = i

func open(game: Node) -> void:
	collect(game.rite)
	game._show(game.Mode.BOOK)

func row(c: Vector2, i: int) -> Rect2:
	return Rect2(c+Vector2(-365,-166+44*i),Vector2(314,42))

func close_at(c: Vector2) -> Rect2:
	return Rect2(c+Vector2(222,190),Vector2(142,48))

func map_at(c: Vector2) -> Rect2:
	return Rect2(c+Vector2(39,190),Vector2(172,48))

func tab(c: Vector2, i: int) -> Rect2:
	return Rect2(c+Vector2(374-116*(sections.size()-i),-313),Vector2(112,54))

func _select(section: int) -> void:
	var target: String = sections[posmod(section,sections.size())]
	page = index[target][0]

const SITES := {
	"Sable’s coal":"Sable","Homecoming":"Sable","The burial fire":"Old graves","Daybreak":"Bell lift",
	"The spring":"Spring","The Drowned Choir":"Choir","The Cistern":"Bell lift","The Heart":"The Heart",
	"The Sunken Ford":"Sunken Ford","Merren":"Copper","Orra":"Glass","The Veilwing":"Silk Weir",
	"Silkward":"Silk Weir","Silk Weir":"Silk Weir","Cinder Hart":"Cinder Ring"
}

func _site(game: Node) -> Vector2:
	var title: String = entries[page].title
	var location: Vector3
	match title:
		"Lantern Ward": location = game.SPAWN
		"Iven’s ring": location = game.ward.goals[2] if game.rite.reconciled() else game.ward.well
		"Rillbank": location = game.mill.goals[1 if game.rite.mill==2 else 0]
		"Rowan of the Ash": location = game.glen.teacher
		"The crossing": location = LanternVault.HEART
		"The Bower Lift": location = LanternBower.COURT if game.below() else game.glen.bower.landing.origin
		"Stoneleaf Quarry": location = LanternQuarry.BASE
		"Tarn’s forge": location = game.ward.smith.target
		_:
			if not SITES.has(title): return Vector2.INF
			location = game.atlas.landmarks(game,entries[page].section=="Below")[SITES[title]]
	var point := Vector2(location.x,location.z)
	if not game.atlas.surveyed.has(Vector2i(point.round())): return Vector2.INF
	return point

func handle(game: Node, e: InputEvent) -> void:
	if not e.is_pressed() or e.is_echo(): return
	var old := page
	var step := 0
	var close := false
	var map := false
	var current: String = entries[page].section
	var section := sections.find(current)
	var c: Vector2 = game.hud.centre
	if e is InputEventKey:
		game.touch = false
		game.pad = false
		match e.physical_keycode:
			KEY_DOWN,KEY_RIGHT,KEY_S: step = 1
			KEY_UP,KEY_LEFT,KEY_W: step = -1
			KEY_TAB: _select(section+(-1 if e.shift_pressed else 1))
			KEY_G: map = true
			KEY_ESCAPE,KEY_J,KEY_P,KEY_ENTER: close = true
	elif e is InputEventJoypadButton:
		game.touch = false
		game.pad = true
		match e.button_index:
			JOY_BUTTON_DPAD_RIGHT,JOY_BUTTON_DPAD_DOWN: step = 1
			JOY_BUTTON_DPAD_LEFT,JOY_BUTTON_DPAD_UP: step = -1
			JOY_BUTTON_LEFT_SHOULDER: _select(section-1)
			JOY_BUTTON_RIGHT_SHOULDER: _select(section+1)
			JOY_BUTTON_X: map = true
			JOY_BUTTON_A,JOY_BUTTON_B,JOY_BUTTON_START: close = true
	elif e is InputEventMouseButton or e is InputEventScreenTouch:
		if e.device==InputEvent.DEVICE_ID_EMULATION: return
		game.touch = e is InputEventScreenTouch
		game.pad = false
		if e is InputEventMouseButton:
			if e.button_index==MOUSE_BUTTON_WHEEL_UP: step = -1
			if e.button_index==MOUSE_BUTTON_WHEEL_DOWN: step = 1
		if game.touch or e.button_index==MOUSE_BUTTON_LEFT:
			var p: Vector2 = game.hud.local_point(e.position)
			close = close_at(c).has_point(p)
			map = map_at(c).has_point(p)
			for i: int in sections.size():
				if tab(c,i).has_point(p): _select(i)
			for i: int in index[current].size():
				if row(c,i).has_point(p): page = index[current][i]
	if close:
		game._show(game.Mode.PLAY)
		return
	if map:
		var site := _site(game)
		if site.is_finite():
			game.atlas.open(game,site)
			return
	if step!=0:
		var line: int = index[current].find(page)+step
		if line<0:
			page = index[sections[posmod(section-1,sections.size())]].back()
		elif line>=index[current].size(): _select(section+1)
		else: page = index[current][line]
	if old!=page: game._sound("step",-21.).pitch_scale = 1.65
	game.hud.queue_redraw()

func _stamp(h: Control, p: Vector2, symbol: String) -> void:
	h.draw_arc(p,41.,0,TAU,48,RED,1.3,true)
	h.draw_arc(p,37.,0,TAU,48,RED,.8,true)
	for i: int in 12:
		var a: Vector2 = Vector2.UP.rotated(i*TAU/12.)
		h.draw_line(p+a*42,p+a*(49 if i%3==0 else 44),RED,1.4)
	match symbol:
		"moth":
			h.draw_line(p+Vector2.UP*13,p+Vector2.DOWN*16,RED,4.)
			for s: int in [-1,1]:
				h.draw_colored_polygon(PackedVector2Array([p,p+Vector2(s*24,-22),p+Vector2(s*22,-4),p+Vector2(s*9,3),p+Vector2(s*17,9),p+Vector2(s*10,22)]),RED)
				h.draw_circle(p+Vector2(s*15,-8),3.,PAPER)
				h.draw_line(p+Vector2.UP*12,p+Vector2(s*7,-20),RED,1.8)
		"bell":
			h.draw_circle(p+Vector2.DOWN*18,5.,RED)
			h.draw_circle(p+Vector2.UP*18,5.,RED)
			h.draw_colored_polygon(PackedVector2Array([p+Vector2(-22,15),p+Vector2(-14,4),p+Vector2(-11,-13),p+Vector2(0,-20),p+Vector2(11,-13),p+Vector2(14,4),p+Vector2(22,15)]),RED)
			h.draw_line(p+Vector2(-15,10),p+Vector2(15,10),PAPER,2.)
		"ring","wheel":
			h.draw_arc(p,21.,0,TAU,36,RED,4.,true)
			if symbol=="wheel":
				for i: int in 8: h.draw_line(p,p+Vector2.UP.rotated(i*PI/4)*24.,RED,2.)
			else: h._diamond(p+Vector2.UP*20.,10.,RED)
		"tree","crown":
			h.draw_line(p+Vector2.UP*21,p+Vector2.DOWN*26,RED,3.)
			for s: int in [-1,1]:
				for i: int in 3:
					var v: Vector2 = p+Vector2.DOWN*(i*10-6)
					h.draw_line(v,v+Vector2(s*(10+5*i),-15),RED,3.)
		_:
			for i: int in [-1,0,1]: h._diamond(p+Vector2(i*13,6*abs(i)),25.-abs(i)*10.,RED)

func _tasks(game: Node, title: String) -> Dictionary:
	var r: RefCounted = game.rite
	var tasks := {}
	match title:
		"Sable’s coal":
			for i: int in 3: tasks[r.NAMES[i]] = r.lit(i)
		"The Cistern":
			tasks["Copper from the west court"] = bool(r.seals&1)
			tasks["Glass from the east court"] = bool(r.seals&2)
	return tasks

func _ribbon(h: Control, c: Vector2) -> void:
	var tail := c+Vector2(7,298)
	h.draw_line(c-Vector2(0,272),tail,Color("3a1614"),10.,true)
	h.draw_line(c-Vector2(1,272),tail-Vector2(1,0),RED,7.,true)
	h.draw_line(c-Vector2(3,272),tail-Vector2(3,0),Color("cc5940"),1.,true)
	h.draw_colored_polygon(PackedVector2Array([tail+Vector2(-5,-1),tail+Vector2(5,-1),tail+Vector2(6,10),tail,tail+Vector2(-5,9)]),RED)

func draw(h: Control, game: Node) -> void:
	var c: Vector2 = h.centre
	var item: Dictionary = entries[page]
	var leaves: Array = index[item.section]
	h.draw_rect(Rect2(Vector2.ZERO,Vector2(h.width,h.height)),Color(.015,.01,.025,.55))
	for i: int in sections.size():
		var tab_rect := tab(c,i)
		h._piece(h.WOOD,tab_rect.grow(2))
		h._piece(h.PAPER,tab_rect)
		if sections[i]!=item.section: h.draw_rect(tab_rect,Color(.25,.1,.03,.21))
		h._letter(tab_rect.position+Vector2(56,24),sections[i],18,RED if sections[i]==item.section else INK,h.CAPS)
	h._panel(Rect2(c-Vector2(415,277),Vector2(830,554)))
	for i: int in 2:
		var r := Rect2(c+Vector2(-401+402*i,-263),Vector2(400,526))
		h._piece(h.PAPER,r)
		h.draw_rect(r.grow(-10),Color("ae8752"),false,1.)
		for j: int in 32:
			h.draw_rect(Rect2(c+Vector2(-32+j if i==0 else 1+j,-263),Vector2(1,526)),Color(.21,.08,.01,.34*(j if i==0 else 31-j)/32.))
	_ribbon(h,c)
	h._letter(c+Vector2(-354,-204),"Party Journal",26,INK,h.TITLE_FACE,0.)
	h._rule(c+Vector2(-202,-185),153.)
	for i: int in leaves.size():
		var r := row(c,i)
		var selected: bool = leaves[i]==page
		if selected:
			h._pointer(r.position+Vector2(10,21))
			h.draw_line(r.position+Vector2(28,38),r.end-Vector2(16,6),RED,1.,true)
		h._letter(r.position+Vector2(30,28),entries[leaves[i]].title,21,RED if selected else INK,h.HAND,0.)
	var axis := c+Vector2(202,0)
	var px := 24
	while px>16 and h.TITLE_FACE.get_string_size(item.title,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>318.: px -= 1
	h._letter(axis-Vector2(0,204),item.title,px,INK,h.TITLE_FACE)
	h._rule(axis-Vector2(0,185),154.)
	var tasks := _tasks(game,item.title)
	var text: String = item.body
	var y := -144.
	if tasks.is_empty():
		_stamp(h,axis-Vector2(0,122),item.symbol)
		y = -46.
	else:
		text = text.get_slice("\n\n",0)
	var origin := axis+Vector2(-151,y)
	var size := 19
	var room := 192. if tasks.is_empty() else 119.
	while size>15 and h.body.get_multiline_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,305,size).y>room:
		size -= 1
	h.draw_multiline_string(h.body,origin,text,HORIZONTAL_ALIGNMENT_LEFT,305,size,-1,INK)
	if not tasks.is_empty():
		h._letter(axis+Vector2(-151,-18),"Watchfires" if item.symbol=="coal" else "Seals",18,RED,h.CAPS,0.)
		var line := 0
		for task: String in tasks:
			var at := axis+Vector2(-139,14+line*38)
			h.draw_arc(at,6.,0,TAU,24,INK,1.,true)
			if tasks[task]:
				h.draw_polyline(PackedVector2Array([at+Vector2(-5,0),at+Vector2(0,6),at+Vector2(12,-10)]),RED,2.4,true)
			h._letter(at+Vector2(21,6),task,19,RED if tasks[task] else INK,h.HAND,0.)
			line += 1
	h._letter(axis+Vector2(0,151),item.foot,17,RED,h.NOTE)
	h._rule(axis+Vector2(0,177),148.)
	if _site(game).is_finite():
		h._action(map_at(c),"View map","X" if game.pad else "G")
	h._action(close_at(c),"Close","B" if game.pad else "Esc")
	var hint: String = "Tap a title" if game.touch else ("D-pad   Browse" if game.pad else "Up / Down   Browse")
	if sections.size()>1:
		hint = "Tap a tab" if game.touch else ("LB / RB   Section" if game.pad else "Tab   Next section")
	h._letter(c+Vector2(-351,221),"%d   /   %d" % [leaves.find(page)+1,leaves.size()],16,RED,h.body,0.)
	h._letter(c+Vector2(-52,221),hint,17,INK,h.NOTE,1.)
