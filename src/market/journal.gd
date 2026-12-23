## Reconstruct the book from the same world facts that drive the scenes.
class_name LanternJournal
extends RefCounted

const INK: Color = Color("372621")
const RED: Color = Color("882e21")
const PAPER: Color = Color("e3cb99")
var entries: Array[Dictionary] = []
var page: int = 0

func add(title: String, symbol: String, body: String, foot: String = "") -> void:
	entries.append({"title":title,"symbol":symbol,"body":body,"foot":foot})

func collect(r: RefCounted) -> void:
	var last: String = entries[page].title if not entries.is_empty() else ""
	entries.clear()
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
	if r.met_rowan:
		var place: String = "West of the temple steps" if r.invited else "East of the spring"
		var reply: String = "Rowan accepted our invitation to teach in Lantern Ward." if r.invited else "“When the hart lowers its head, be the falling leaf or the root.”"
		if r.company.masters!=0:
			reply = "At the new school we learned to hear the space between three blows. Our best pupils can now turn a blade aside with a flick of the wrist."
		add("Rowan of the Ash","tree",reply+"\n\nRowan teaches Fleet Hand and Oak Stance for twelve coins a pupil. A pupil may change styles freely.",place)
	if "veilwing" in r.company.bag.claimed:
		add("The Veilwing","moth","We found the silk fishers’ nets behind the falls. When the old moth fell, the little ones fled through a crack in the vault. There was amber in her nest.","Temple amber and 36 coins")
	elif r.nets==3:
		add("Silkward","moth","Each of us felt a tug on the wrist. The Veilwing had wound a thread around our hands as we cut her young loose. Once, before we sleep, the thread will pull one of us back from death.","Survive one fatal blow each rest")
	elif r.nets!=0 or r.at_weir:
		add("Silk Weir","moth","Behind the waterfall west of the bridge, a great moth circles the silk fishers’ traps. If we can cut both nets, perhaps she will let us near her young.","Watch the shadows of falling scales")
	if "hart" in r.company.bag.claimed:
		add("Cinder Hart","crown","When it lowered its antlers, the earth in front of it glowed. It could outrun any of us but it could never change course. When it fell the drums stopped.","Cinder Ring")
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
	var step := minf(26.,394./maxi(1,entries.size()))
	return Rect2(c+Vector2(-365,-191+step*i),Vector2(314,step))

func close_at(c: Vector2) -> Rect2:
	return Rect2(c+Vector2(108,192),Vector2(198,46))

func handle(game: Node, e: InputEvent) -> void:
	if not e.is_pressed() or e.is_echo(): return
	var old: int = page
	var close: bool = false
	if e is InputEventKey:
		match e.physical_keycode:
			KEY_DOWN,KEY_RIGHT,KEY_S: page += 1
			KEY_UP,KEY_LEFT,KEY_W: page -= 1
			KEY_ESCAPE,KEY_J,KEY_P,KEY_ENTER: close = true
	elif e is InputEventJoypadButton:
		match e.button_index:
			JOY_BUTTON_DPAD_RIGHT,JOY_BUTTON_DPAD_DOWN: page += 1
			JOY_BUTTON_DPAD_LEFT,JOY_BUTTON_DPAD_UP: page -= 1
			JOY_BUTTON_A,JOY_BUTTON_B,JOY_BUTTON_START: close = true
	elif e is InputEventMouseButton or e is InputEventScreenTouch:
		if e is InputEventMouseButton:
			if e.device==InputEvent.DEVICE_ID_EMULATION: return
			if e.button_index==MOUSE_BUTTON_WHEEL_UP: page -= 1
			if e.button_index==MOUSE_BUTTON_WHEEL_DOWN: page += 1
		if e is InputEventScreenTouch or e.button_index==MOUSE_BUTTON_LEFT:
			var p: Vector2 = game.hud.local_point(e.position)
			close = close_at(game.hud.centre).has_point(p)
			for i: int in entries.size():
				if row(game.hud.centre,i).has_point(p): page = i
	if close:
		game._show(game.Mode.PLAY)
		return
	page = posmod(page,entries.size())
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

func draw(h: Control, game: Node) -> void:
	var c: Vector2 = h.centre
	h.draw_rect(Rect2(Vector2.ZERO,Vector2(h.width,h.height)),Color(.015,.01,.025,.55))
	h._panel(Rect2(c-Vector2(415,277),Vector2(830,554)))
	for i: int in 2:
		var r: Rect2 = Rect2(c+Vector2(-401+402*i,-263),Vector2(400,526))
		h.draw_rect(r,PAPER)
		h.draw_rect(r.grow(-10),Color("ae8752"),false,1.)
		for j: int in 32:
			h.draw_rect(Rect2(c+Vector2(-32+j if i==0 else 1+j,-263),Vector2(1,526)),Color(.21,.08,.01,.34*(j if i==0 else 31-j)/32.))
	h.draw_string(h.FACE,c+Vector2(-358,-210),"Party Journal",HORIZONTAL_ALIGNMENT_LEFT,320,28,RED)
	for i: int in entries.size():
		var r: Rect2 = row(c,i)
		if i==page:
			h.draw_rect(r,RED)
			h._diamond(r.position+Vector2(14,11),6.,PAPER)
		h.draw_string(h.body,r.position+Vector2(29,17),entries[i].title,HORIZONTAL_ALIGNMENT_LEFT,270,17,PAPER if i==page else INK)
	var item: Dictionary = entries[page]
	_stamp(h,c+Vector2(201,-178),item.symbol)
	h.draw_string(h.FACE,c+Vector2(28,-86),item.title,HORIZONTAL_ALIGNMENT_CENTER,346,25,RED)
	h.draw_multiline_string(h.body,c+Vector2(48,-38),item.body,HORIZONTAL_ALIGNMENT_LEFT,310,18,-1,INK)
	h.draw_string(h.body,c+Vector2(25,159),item.foot,HORIZONTAL_ALIGNMENT_CENTER,352,16,RED)
	var close: Rect2 = close_at(c)
	h.draw_rect(close,RED)
	h.draw_string(h.FACE,close.position+Vector2(0,29),"Close",HORIZONTAL_ALIGNMENT_CENTER,198,17,PAPER)
	h.draw_string(h.body,c+Vector2(-340,230),"%d   /   %d" % [page+1,entries.size()],HORIZONTAL_ALIGNMENT_LEFT,180,15,RED)
	var hint: String = "Tap a title" if game.touch else ("D-pad   Browse" if game.pad else "Up / Down   Browse")
	h.draw_string(h.body,c+Vector2(-218,230),hint,HORIZONTAL_ALIGNMENT_RIGHT,154,15,RED)
