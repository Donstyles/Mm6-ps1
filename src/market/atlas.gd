## Field survey. Four-metre cells persist, the painted sheets are rebuilt locally.
class_name LanternAtlas
extends RefCounted

const PAPER: Color = Color("e6cc98")
const INK: Color = Color("483527")
const RED: Color = Color("9b3024")
const ORIGIN: Vector2i = Vector2i(-16,-128)
const SIZE: Vector2i = Vector2i(464,384)
const RADIUS: int = LanternRite.SURVEY_RADIUS
var page: Image
var texture: ImageTexture
var dirty: bool = false
var previous: Vector2i = Vector2i.MAX
var center: Vector2
var zoom: int = 1
var down: bool = false
var dragging := false
var from_book := false
var note := ""
var surveyed: Dictionary = {}
var pending: Array[Vector2i] = []

func reset(rite: RefCounted) -> void:
	page = Image.create_empty(SIZE.x*2,SIZE.y*2,false,Image.FORMAT_RGBA8)
	page.fill(Color(PAPER,0.))
	texture = ImageTexture.create_from_image(page)
	previous = Vector2i.MAX
	surveyed.clear()
	pending.clear()
	for cell: Vector2i in rite.chart:
		pending.append(cell)

func location(game: Node) -> Vector2:
	var p: Vector3 = game.player.position
	return Vector2(p.x,p.z)

func survey(game: Node) -> void:
	var cell: Vector2i = Vector2i((location(game)/4.).round())
	if cell.x<0 or cell.x>110 or cell.y< -30 or cell.y>64: return
	if cell!=previous:
		previous = cell
		if not game.rite.chart.has(cell):
			game.rite.chart[cell] = true
			pending.append(cell)
		elif not surveyed.has(cell*4):
			pending.erase(cell)
			pending.append(cell)
	# Paint the newest surroundings first. Rebuild the rest over several frames.
	for i: int in mini(3,pending.size()):
		_paint(game,pending.pop_back()*4)
	if dirty:
		texture.update(page)
		dirty = false
		if game.panel in [game.Mode.MAP,game.Mode.BOOK]: game.hud.queue_redraw()

func _paint(game: Node, at: Vector2i) -> void:
	var ray: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.new()
	ray.exclude = [game.player.get_rid()]
	var cellar: bool = at.x>352
	for y: int in range(-RADIUS,RADIUS+1):
		for x: int in range(-RADIUS,RADIUS+1):
			if x*x+y*y>RADIUS*RADIUS: continue
			var point: Vector2i = at+Vector2i(x,y)
			var pos: Vector2i = (point-ORIGIN)*2
			if not Rect2i(Vector2i.ZERO,SIZE*2).has_point(pos) or surveyed.has(point): continue

			var dye: Color
			if cellar:
				var p: Vector2i = point-Vector2i(400,0)
				var hall: bool = absi(p.x)<=30 and absi(p.y)<=7
				var aisle: bool = absi(p.x)<=5 and p.y>=-13 and p.y<=11
				var pier: bool = absi(p.x)==11 and absi(p.y)>=3 and absi(p.y)<=7
				var column: bool = absi(p.x) in [5,17,23,29] and absi(p.y)==6
				var pit: bool = (absi(p.x)<=2 and p.y>=12 and p.y<21) or (absi(p.x)<=12 and p.y>=21 and p.y<=51)
				var span: bool = absi(p.x)<=2 and p.y>= -25 and p.y<= -14
				var tower: bool = p.distance_to(Vector2i(0,-32))<8.
				dye = Color("d6b682") if (hall or aisle or span or tower or pit) and not pier and not column else Color("69513f")
				if p.x>=13 and p.x<=37 and absi(p.y-36)<8:
					dye = Color("d6b682") if absi(p.y-36)<=2 else Color("588389")
				if p.distance_to(Vector2i(0,-32))<2.: dye = RED
			else:
				ray.from = Vector3(point.x+.25,64,point.y+.25)
				ray.to = Vector3(ray.from.x,-2,ray.from.z)
				var hit: Dictionary = WardRays.cast(game,ray)
				if hit.is_empty():
					dye = Color("799693") if point.y<1 and point.y>-26 else Color("80694d")
				else:
					var height: float = hit.position.y
					dye = _wash(point,height)
			surveyed[point] = dye
			var grain: float = sin(point.x*12.32+point.y*8.15)*.024
			page.fill_rect(Rect2i(pos,Vector2i(2,2)),dye.lightened(grain))
			for dir: Vector2i in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
				if not surveyed.has(point+dir): continue
				var adjacent: Color = surveyed[point+dir]
				if absf(dye.get_luminance()-adjacent.get_luminance())<.105: continue
				var origin: Vector2i = pos+Vector2i(maxi(dir.x,0),maxi(dir.y,0))
				page.fill_rect(Rect2i(origin,Vector2i(1+absi(dir.y),1+absi(dir.x))),INK.lerp(dye,.35))
			dirty = true

func _wash(p: Vector2i, h: float) -> Color:
	if p.x>=49 and p.x<=71 and absi(p.y+9)<=7:
		if p.x==60 and absi(p.y+9) in [5,6]: return Color("975437")
		return Color("c2b5a4")
	if p.x>=72 and p.x<92 and absi(p.y+9)<2: return Color("d7b884")
	if p.y<1 and p.y>-26 and h<20.: return Color("799693")
	if p.x>=112 and p.x<160 and absi(p.y+44)<=12:
		if h>26.: return Color("63503b")
		if h>23.5 and h<23.9: return Color("799693")
		return Color("d7b884")
	if p.y<0:
		if p.distance_to(Vector2i(93,-44))<4.: return Color("975437")
		if p.distance_to(Vector2i(93,-87))<11.: return Color("d8b484")
		if h>26.: return Color("63503b")
		if p.y<-70: return Color("b99064")
		if p.y>-27 or absi(p.x-93)<2: return Color("d7b884")
		return Color("8c925f")
	if p.y<79:
		if absi(p.x-89)<=1 and p.y>=22 and p.y<=76: return Color("d3af73")
		if h>44. or (p.x>=99 and p.x<=109 and p.y>=20 and p.y<=27): return INK
		if absi(p.y-54)<=1 and absi(p.x-100)>2: return INK
		if absi(p.x-100)<=2 and p.y>30: return Color("d4b481")
		return Color("96925e") if h<42. else Color("837053")
	var baseline: float = clampf(39.-.18*(p.y-110),30.,42.)
	if h>baseline+2.7: return Color("614330")
	if absi(p.x-94)<4 or absi(p.y-110)<3: return Color("e2be86")
	return Color("ac9f68") if h<=baseline+1. else Color("aa7050")

func corner(h: Control) -> Rect2:
	var edge := 118. if h.game.options.value.map_size else 78.
	return Rect2(h.width-edge-19.,17,edge,edge)

func open(game: Node, site := Vector2.INF) -> void:
	from_book = site.is_finite()
	center = site if from_book else location(game)
	down = center.x>352. if from_book else game.below()
	zoom = 1
	note = ""
	dragging = false
	game._show(game.Mode.MAP)

func sheet(c: Vector2) -> Rect2:
	return Rect2(c+Vector2(-393,-249),Vector2(498,498))

func button(c: Vector2, i: int) -> Rect2:
	# The two new ink actions sit between Center and Change sheet.
	return Rect2(c+Vector2(146,-53+[0,1,4,5,2,3][i]*49),Vector2(226,45))

func _mark(game: Node) -> void:
	var point := Vector2i(center.round())
	if not surveyed.has(point):
		note = "Explore this ground first"
		return
	game.rite.crosses[down] = point
	note = "Cross marked in red"

func _pan(game: Node, delta: Vector2) -> void:
	center += delta
	_bound_center()
	note = ""
	game.hud.queue_redraw()

# Trace a known lift between sheets without moving the party or either cross.
func _passage(game: Node) -> String:
	if not game.rite.visited_lift: return ""
	if game.rite.bower and center.distance_to(landing(game,down,true))<=5.: return "Bower Lift"
	if center.distance_to(landing(game,down,false))<=5.: return "Bell lift"
	return ""

func landing(game: Node, cellar: bool, bower: bool) -> Vector2:
	var target: Vector3
	if bower:
		target = LanternBower.COURT if cellar else game.glen.bower.landing.origin
	else:
		target = LanternVault.LIFT if cellar else game.ward.bell
	return Vector2(target.x,target.z)

func handle(game: Node, event: InputEvent) -> void:
	var action := -1
	if event is InputEventMouseMotion:
		if dragging and event.device!=InputEvent.DEVICE_ID_EMULATION:
			_pan(game,-event.relative/(game.hud.factor*scale_for()))
		return
	if event is InputEventScreenDrag:
		game.touch = true
		_pan(game,-event.relative/(game.hud.factor*scale_for()))
		return
	if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and not event.pressed:
		dragging = false
		return
	if not event.is_pressed() or event.is_echo(): return
	if event is InputEventKey or event is InputEventJoypadButton:
		game.touch = false
		game.pad = event is InputEventJoypadButton
		var code: int = event.button_index if game.pad else event.physical_keycode
		var keys := [JOY_BUTTON_A,JOY_BUTTON_X,JOY_BUTTON_Y,JOY_BUTTON_B,JOY_BUTTON_RIGHT_SHOULDER,JOY_BUTTON_LEFT_SHOULDER] if game.pad else [KEY_SPACE,KEY_C,KEY_TAB,KEY_G,KEY_F,KEY_R]
		action = keys.find(code)
		if game.pad:
			if code==JOY_BUTTON_START: action = 3
			match code:
				JOY_BUTTON_DPAD_UP: _pan(game,Vector2.UP*4.)
				JOY_BUTTON_DPAD_DOWN: _pan(game,Vector2.DOWN*4.)
				JOY_BUTTON_DPAD_LEFT: _pan(game,Vector2.LEFT*4.)
				JOY_BUTTON_DPAD_RIGHT: _pan(game,Vector2.RIGHT*4.)
		else:
			match code:
				KEY_ESCAPE,KEY_P: action = 3
				KEY_ENTER: action = 0
				KEY_HOME: action = 1
				KEY_UP,KEY_W: _pan(game,Vector2.UP*4.)
				KEY_DOWN,KEY_S: _pan(game,Vector2.DOWN*4.)
				KEY_LEFT,KEY_A: _pan(game,Vector2.LEFT*4.)
				KEY_RIGHT,KEY_D: _pan(game,Vector2.RIGHT*4.)
	elif event is InputEventScreenTouch or event is InputEventMouseButton:
		if event.device==InputEvent.DEVICE_ID_EMULATION: return
		var point: Vector2 = game.hud.local_point(event.position)
		game.touch = event is InputEventScreenTouch
		game.pad = false
		if not game.touch:
			if event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
				zoom = clampi(zoom+(1 if event.button_index==MOUSE_BUTTON_WHEEL_UP else -1),0,2)
				game.hud.queue_redraw()
				return
			if event.button_index!=MOUSE_BUTTON_LEFT: return
			dragging = sheet(game.hud.centre).has_point(point)
		for i: int in 6:
			if button(game.hud.centre,i).has_point(point): action = i
	if action>=0: note = ""
	match action:
		0: zoom = (zoom+1)%3
		1:
			down = game.below()
			center = location(game)
		2:
			if game.rite.visited_lift:
				var passage := _passage(game)
				down = not down
				if passage.is_empty():
					center = Vector2(400,0) if down else Vector2(94,90)
				else:
					center = landing(game,down,passage=="Bower Lift")
					note = passage+"   ·   "+("Lower landing" if down else "Upper landing")
		3: game._show(game.Mode.BOOK if from_book else game.Mode.PLAY)
		4: _mark(game)
		5:
			if game.rite.crosses.erase(down): note = "Cross erased"
	_bound_center()
	game.hud.queue_redraw()

func _bound_center() -> void:
	center = center.clamp(Vector2(368,-40),Vector2(438,52)) if down else center.clamp(Vector2(0,-104),Vector2(260,240))

func scale_for() -> float:
	return [2.,5.,9.][zoom]

func _sheet(h: Control, game: Node, r: Rect2, focus: Vector2, scale: float, small: bool) -> void:
	h._piece(h.WOOD,r.grow(6.))
	h.draw_rect(r.grow(3.),Color("a37342"),false,1.)
	h._piece(h.PAPER,r.grow(2.))
	var src: Rect2 = Rect2((focus-Vector2(ORIGIN))*2.-r.size/scale,r.size*2./scale)
	var clip: Rect2 = src.intersection(Rect2(Vector2.ZERO,Vector2(SIZE)*2.))
	# Keep the underground survey off the outdoor sheet even at the widest zoom.
	var underground: bool = game.below() if small else down
	var split: float = (352.-ORIGIN.x)*2.
	clip = clip.intersection(Rect2(split if underground else 0.,0.,300. if underground else split,SIZE.y*2.))
	if clip.has_area():
		h.draw_texture_rect_region(texture,Rect2(r.position+(clip.position-src.position)*scale*.5,clip.size*scale*.5),clip,Color(1,1,1,.68))
	_inkwork(h,r,focus,scale,underground,small)
	var mid := r.get_center()
	var foot := mid+(location(game)-focus)*scale
	if not small:
		_labels(h,game,r,focus,scale,foot)
		for dir: Vector2 in [Vector2.UP,Vector2.DOWN,Vector2.LEFT,Vector2.RIGHT]:
			h.draw_line(mid+dir*6.,mid+dir*13.,INK,1.4,true)
	var marked: bool = game.rite.crosses.has(underground)
	var delta := Vector2.ZERO
	var ink_at := mid
	if marked:
		delta = (Vector2(game.rite.crosses[underground])-focus)*scale
		var extent := maxf(absf(delta.x),absf(delta.y))
		ink_at = mid+delta*(minf(1.,(r.size.x*.5-12.)/extent) if extent>0. else 1.)
		if (mid+delta).distance_to(foot)<11.:
			h.draw_arc(foot,11.,0,TAU,32,RED,1.8,true)
		else:
			_cross(h,r,delta)
	if game.below()==underground and r.grow(-11.).has_point(foot):
		var face: Vector2 = Vector2.UP.rotated(-game.player.rotation.y)
		var side: Vector2 = face.orthogonal()
		var arrow := PackedVector2Array([foot+face*10,foot-face*6+side*6,foot-face*3,foot-face*6-side*6])
		arrow.append(arrow[0])
		h.draw_polyline(arrow,PAPER,3.,true)
		h.draw_colored_polygon(arrow,RED)
		h.draw_polyline(arrow,INK,.9,true)
	var rose := r.position+Vector2(14,15)*(1. if small else 2.3)
	if (marked and rose.distance_to(ink_at)<28.) or rose.distance_to(foot)<27.:
		rose.y = r.end.y-(15. if small else 28.)
	_rose(h,rose,8. if small else 18.)
	h.draw_rect(r,INK,false,1.)
	h.draw_rect(r.grow(-3.),Color(INK,.6),false,1.)
	for corner_at: Vector2 in [r.position,r.end,Vector2(r.end.x,r.position.y),Vector2(r.position.x,r.end.y)]:
		_nail(h,corner_at.move_toward(mid,4.),2.5 if small else 4.)

func _rose(h: Control, at: Vector2, size: float) -> void:
	h.draw_circle(at,size*.81,Color(PAPER,.88))
	h.draw_arc(at,size*.7,0,TAU,32,INK,.95,true)
	for i: int in 8:
		var arm := Vector2.UP.rotated(i*PI*.25)*size*(1. if i%2==0 else .63)
		var side := arm.orthogonal()*.22
		var dye := RED if i==0 else INK
		h.draw_colored_polygon(PackedVector2Array([at+arm,at+side,at]),dye)
		h.draw_polyline(PackedVector2Array([at+arm,at-side,at]),dye,.95,true)
	h.draw_circle(at,size*.13,INK)
	if size>10.: h._letter(at-Vector2(0,size+2),"N",14,RED,h.CAPS)

func _nail(h: Control, at: Vector2, size: float) -> void:
	h.draw_circle(at+Vector2(1,1.5),size*1.16,Color(INK,.52))
	h.draw_circle(at,size,Color("3c271c"))
	h.draw_circle(at-Vector2.ONE*size*.24,size*.68,Color("956732"))
	h.draw_circle(at-Vector2.ONE*size*.35,size*.31,Color("edd497"))

func landmarks(game: Node, cellar: bool) -> Dictionary:
	if cellar:
		return {"Bower Lift":LanternBower.COURT,"Bell lift":LanternVault.LIFT,"The Heart":LanternHearthall.CENTER,
			"Stoneleaf":LanternQuarry.ALTAR,"Sunken Ford":LanternQuarry.BASE+Vector3.RIGHT*24.,
			"Copper":LanternVault.BASE+Vector3.LEFT*23.,"Glass":LanternVault.BASE+Vector3.RIGHT*23.}
	return {"Bower Lift":game.glen.bower.landing.origin,"Market Cross":game.ward.goals[0],"Temple steps":game.ward.goals[1],
		"Old graves":game.ward.goals[2],"Sable":game.ward.merchant,"Bell lift":game.ward.bell,
		"South well":game.ward.well,"North gate":game.mill.goals[3],"Sluice":game.mill.goals[0],
		"Mill":game.mill.goals[1],"Spring":game.glen.focus,"Choir":LanternHymn.ROOT,
		"Silk Weir":Vector3(60,0,-9),"Cinder Ring":Vector3(93,0,-87)}

func _labels(h: Control, game: Node, r: Rect2, focus: Vector2, scale: float, foot: Vector2) -> void:
	var places := landmarks(game,down)
	var occupied: Array[Rect2] = [Rect2(foot-Vector2.ONE*14,Vector2.ONE*28),
		Rect2(r.get_center()-Vector2.ONE*12,Vector2.ONE*24),Rect2(r.position,Vector2(62,68))]
	if game.rite.crosses.has(down):
		var cross: Vector2 = r.get_center()+(Vector2(game.rite.crosses[down])-focus)*scale
		occupied.append(Rect2(cross-Vector2.ONE*11,Vector2.ONE*22))
	var points := {}
	for label: String in places:
		var pos: Vector3 = places[label]
		var point := Vector2(pos.x,pos.z)
		if not surveyed.has(Vector2i(point.round())): continue
		var at := r.get_center()+(point-focus)*scale
		if not r.grow(-13.).has_point(at): continue
		points[label] = at
		occupied.append(Rect2(at-Vector2.ONE*6,Vector2.ONE*12))
	for label: String in points:
		var at: Vector2 = points[label]
		if (label=="Bower Lift" and game.rite.bower) or (label=="Bell lift" and game.rite.visited_lift):
			# Brass diamond with a nib pointing to the other floor.
			var tip := Vector2.DOWN if not down else Vector2.UP
			var side := Vector2.RIGHT
			h.draw_colored_polygon(PackedVector2Array([at-tip*10,at+side*9,at+tip*10,at-side*9]),INK)
			h.draw_colored_polygon(PackedVector2Array([at-tip*8,at+side*7,at+tip*8,at-side*7]),Color("efcb87"))
			h.draw_polyline(PackedVector2Array([at-tip*2-side*4,at+tip*3,at-tip*2+side*4]),RED,2.,true)
		else:
			h.draw_circle(at,5.,INK)
			h.draw_circle(at,3.8,PAPER)
			h.draw_circle(at,2.,RED)
		var width: float = h.NOTE.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x+12.
		for offset: Vector2 in [Vector2(0,-19),Vector2(0,20),Vector2(width*.5+9,0),Vector2(-width*.5-9,0),Vector2(width*.5+8,-21),Vector2(-width*.5-8,20),Vector2(0,-29),Vector2(0,29)]:
			var box := Rect2(at+offset-Vector2(width*.5,11),Vector2(width,22))
			if not r.grow(-10.).encloses(box): continue
			var free := true
			for other: Rect2 in occupied:
				if other.intersects(box):
					free = false
					break
			if not free: continue
			occupied.append(box.grow(2))
			# Feather the wash under the italic legend so roads remain legible.
			for n: int in 5:
				h.draw_rect(box.grow(-n),Color("f7e1b5",.28))
			h._letter(box.get_center()+Vector2(0,6),label,18,INK,h.NOTE)
			break

func _cross(h: Control, r: Rect2, delta: Vector2) -> void:
	var span := r.size.x*.5-12.
	var edge := maxf(absf(delta.x),absf(delta.y))
	if edge>span:
		var at := r.get_center()+delta*span/edge
		var tip := delta.normalized()*8.
		var wing := tip.orthogonal()*.72
		h.draw_circle(at,9.,PAPER)
		h.draw_colored_polygon(PackedVector2Array([at+tip,at-tip*.7+wing,at-tip*.7-wing]),RED)
		return
	var p := r.get_center()+delta
	for stroke: Vector2 in [Vector2(7,-8),Vector2(6,7)]:
		h.draw_line(p-stroke,p+stroke,PAPER,5.,true)
	for stroke: Vector2 in [Vector2(7,-8),Vector2(6,7)]:
		h.draw_line(p-stroke,p+stroke,RED,2.8,true)

func mini(h: Control, game: Node) -> void:
	_sheet(h,game,corner(h),location(game),2.65,true)

func draw(h: Control, game: Node) -> void:
	var c: Vector2 = h.centre
	h.draw_rect(Rect2(0,0,h.width,h.height),Color(.01,.01,.02,.66))
	h._panel(Rect2(c-Vector2(419,277),Vector2(838,554)))
	_sheet(h,game,sheet(c),center,scale_for(),false)
	var title := c+Vector2(259,-213)
	h._ink(title,"The Cistern" if down else "Hill Country",26,h.GOLD)
	h._rule(title+Vector2(0,21),103.)
	var prompt := "Drag to pan" if game.touch else ("D-pad to pan" if game.pad else "Arrows or drag to pan")
	h._letter(title+Vector2(0,49),prompt,17,INK,h.NOTE)
	var caption := "Mark the centre of the sheet"
	if game.rite.crosses.has(down):
		caption = "Cross on this sheet"
		if game.below()==down: caption = "Cross   ·   %d m away" % ceili(location(game).distance_to(Vector2(game.rite.crosses[down])))
	h._letter(title+Vector2(0,79),caption if note=="" else note,17,RED,h.body)
	var bar := scale_for()*10.
	var ruler := title+Vector2(0,107)
	h.draw_line(ruler-Vector2(bar*.5,0),ruler+Vector2(bar*.5,0),INK,1.8)
	for i: int in 3:
		var tick := ruler+Vector2((i-1)*bar*.5,0)
		h.draw_line(tick-Vector2(0,4),tick+Vector2(0,4),INK,1.4)
	h._letter(ruler+Vector2(0,22),"10 m",16,INK,h.CAPS)
	for i: int in 6:
		var b := button(c,i)
		var text: String = ["Zoom","Center","Change sheet","Journal" if from_book else "Close","Move cross" if game.rite.crosses.has(down) else "Mark cross","Erase cross"][i]
		var key: String = ["A","X","Y","B","RB","LB"][i] if game.pad else ["Space","C","Tab","G","F","R"][i]
		if i==2:
			if not game.rite.visited_lift: continue
			match _passage(game):
				"Bower Lift": text = "View Amber Glen" if down else "View Glass Court"
				"Bell lift": text = "View temple" if down else "View Cistern lift"
		if i==5 and not game.rite.crosses.has(down): continue
		h._panel(b)
		h._action(b,text,key)

func _inkwork(h: Control, r: Rect2, focus: Vector2, scale: float, cellar: bool, small: bool) -> void:
	# Schematic ink washes, always cropped to surveyed ground.
	for i: int in 10:
		h.draw_rect(r.grow(-i),Color(.32,.18,.04,.055-i*.005),false,1.)
	if not small:
		var rng: RandomNumberGenerator = SceneryChance.stream(1873)
		for i: int in 85:
			var y: float = rng.randf_range(r.position.y+7.,r.end.y-7.)
			h.draw_line(Vector2(r.position.x+7,y),Vector2(r.end.x-7,y),Color(.33,.16,.02,.026),1.)
	if cellar: return
	var first: Vector2i = Vector2i((focus-r.size*.5/scale)/4.)
	var count: int = ceili(r.size.x/(4.*scale))+2
	for x: int in count:
		for y: int in count:
			var spot: Vector2i = (first+Vector2i(x,y))*4
			if not surveyed.has(spot): continue
			var p: Vector2 = r.get_center()+(Vector2(spot)-focus)*scale
			if not r.grow(-11.).has_point(p): continue
			var color: Color = surveyed[spot]
			# Anchor each stroke to a world coordinate, so panning never
			# changes the arrangement of a copse or the tilt of a hatch.
			var drift := Vector2(sin(spot.x*5.2+spot.y),cos(spot.y*2.9-spot.x))
			var unit := clampf(scale*.78,1.6,5.)
			p += drift*unit*.65
			if color==Color("799693"):
				h.draw_line(p-Vector2(unit,0),p+Vector2(unit,0),PAPER,1.)
				h.draw_line(p+Vector2(0,2),p+Vector2(unit,2),INK,.7)
			elif color==Color("8c925f") or color==Color("96925e"):
				_copse(h,p,unit)
			elif color==Color("ac9f68") or color==Color("837053"):
				for j: int in 3:
					var root := p+Vector2((j-1)*unit*.8,absf(j-1)*1.5)
					h.draw_line(root,root+Vector2((j-1)*.7,-unit),Color("776534",.67),1.,true)
			elif color==Color("614330") or color==INK:
				for j: int in 3:
					var at := p+Vector2((j-1)*unit*.75,0)
					h.draw_line(at-Vector2(unit*.4,-unit*.78),at+Vector2(unit*.4,-unit*.78),Color(INK,.7),.94,true)
			elif color==Color("e2be86"):
				var road := Vector2.DOWN if absi(spot.x-94)<4 else Vector2.RIGHT
				for signum: int in [-1,1]:
					var rut := p+road.orthogonal()*signum*unit*.6
					h.draw_line(rut-road*unit,rut+road*unit,Color(INK,.36),.9,true)

func _copse(h: Control, at: Vector2, unit: float) -> void:
	for offset: Vector2 in [Vector2(-.66,-.3),Vector2(.58,-.38),Vector2(.05,.46)]:
		var p := at+unit*offset
		h.draw_line(p,p+Vector2.DOWN*unit,INK,1.)
		h.draw_circle(p,unit*.68,INK)
		h.draw_circle(p-Vector2.ONE*.28,unit*.54,Color("858856"))
		h.draw_circle(p-Vector2.ONE*unit*.27,unit*.24,Color("c4b789"))
