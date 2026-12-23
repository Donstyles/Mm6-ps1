## Field survey. Four-metre cells persist, the painted sheets are rebuilt locally.
class_name LanternAtlas
extends RefCounted

const PAPER: Color = Color("e6cc98")
const INK: Color = Color("483527")
const RED: Color = Color("9b3024")
const ORIGIN: Vector2i = Vector2i(-16,-128)
const SIZE: Vector2i = Vector2i(464,384)
const RADIUS: int = 12
var page: Image
var texture: ImageTexture
var dirty: bool = false
var previous: Vector2i = Vector2i.MAX
var center: Vector2
var zoom: int = 1
var down: bool = false
var surveyed: Dictionary = {}
var pending: Array[Vector2i] = []

func reset(rite: RefCounted) -> void:
	page = Image.create_empty(SIZE.x*2,SIZE.y*2,false,Image.FORMAT_RGBA8)
	page.fill(PAPER)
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
	# Paint the newest surroundings first. Rebuild the rest over several frames.
	for i: int in mini(3,pending.size()):
		_paint(game,pending.pop_back()*4)
	if dirty:
		texture.update(page)
		dirty = false

func _paint(game: Node, at: Vector2i) -> void:
	var space: PhysicsDirectSpaceState3D = game.get_world_3d().direct_space_state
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
				var hit: Dictionary = space.intersect_ray(ray)
				if hit.is_empty():
					dye = Color("799693") if point.y<1 and point.y>-26 else Color("80694d")
				else:
					var height: float = hit.position.y
					dye = _wash(point,height)
			surveyed[point] = dye
			var grain: float = sin(point.x*21.6+point.y*71.)*.042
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

func open(game: Node) -> void:
	center = location(game)
	down = game.below()
	zoom = 1
	game._show(game.Mode.MAP)

func button(c: Vector2, i: int) -> Rect2:
	return Rect2(c+Vector2(161,23+i*62),Vector2(200,50))

func handle(game: Node, event: InputEvent) -> void:
	var action: int = -1
	if event is InputEventScreenDrag:
		center -= event.relative/(game.hud.factor*scale_for())
		_bound_center()
		game.hud.queue_redraw()
		return
	if not event.is_pressed() or event.is_echo(): return
	if event is InputEventKey:
		match event.physical_keycode:
			KEY_ESCAPE,KEY_P,KEY_G: action = 3
			KEY_SPACE,KEY_ENTER: action = 0
			KEY_HOME,KEY_C: action = 1
			KEY_TAB: action = 2
			KEY_UP,KEY_W: center.y -= 12.
			KEY_DOWN,KEY_S: center.y += 12.
			KEY_LEFT,KEY_A: center.x -= 12.
			KEY_RIGHT,KEY_D: center.x += 12.
	elif event is InputEventJoypadButton:
		match event.button_index:
			JOY_BUTTON_A: action = 0
			JOY_BUTTON_X: action = 1
			JOY_BUTTON_Y: action = 2
			JOY_BUTTON_B,JOY_BUTTON_START: action = 3
			JOY_BUTTON_DPAD_UP: center.y -= 12.
			JOY_BUTTON_DPAD_DOWN: center.y += 12.
			JOY_BUTTON_DPAD_LEFT: center.x -= 12.
			JOY_BUTTON_DPAD_RIGHT: center.x += 12.
	elif event is InputEventScreenTouch or event is InputEventMouseButton:
		if event is InputEventMouseButton:
			if event.device==InputEvent.DEVICE_ID_EMULATION: return
			if event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]: action = 0
		var point: Vector2 = game.hud.local_point(event.position)
		for i: int in 4:
			if button(game.hud.centre,i).has_point(point): action = i
	match action:
		0: zoom = (zoom+1)%3
		1:
			down = game.below()
			center = location(game)
		2:
			if game.rite.visited_lift:
				down = not down
				center = Vector2(400,0) if down else Vector2(94,90)
		3: game._show(game.Mode.PLAY)
	_bound_center()
	game.hud.queue_redraw()

func _bound_center() -> void:
	center = center.clamp(Vector2(382,-40),Vector2(418,52)) if down else center.clamp(Vector2(0,-104),Vector2(260,240))

func scale_for() -> float:
	return [2.,5.,9.][zoom]

func _sheet(h: Control, game: Node, r: Rect2, focus: Vector2, scale: float, small: bool) -> void:
	h.draw_rect(r.grow(5.),Color("4c3021"))
	h.draw_rect(r.grow(3.),Color("a37342"),false,1.)
	h.draw_rect(r,PAPER)
	var src: Rect2 = Rect2((focus-Vector2(ORIGIN))*2.-r.size/scale,r.size*2./scale)
	var clip: Rect2 = src.intersection(Rect2(Vector2.ZERO,Vector2(SIZE)*2.))
	# Keep the underground survey off the outdoor sheet even at the widest zoom.
	var underground: bool = game.below() if small else down
	var split: float = (352.-ORIGIN.x)*2.
	clip = clip.intersection(Rect2(split if underground else 0.,0.,300. if underground else split,SIZE.y*2.))
	if clip.has_area():
		h.draw_texture_rect_region(texture,Rect2(r.position+(clip.position-src.position)*scale*.5,clip.size*scale*.5),clip)
	if not small:
		_inkwork(h,r,focus,scale,underground)
	var foot: Vector2 = r.get_center()+(location(game)-focus)*scale
	if game.below()==underground and r.grow(-10.).has_point(foot):
		var face: Vector2 = Vector2.UP.rotated(-game.player.rotation.y)
		var side: Vector2 = face.orthogonal()
		h.draw_circle(foot,8.,PAPER)
		h.draw_colored_polygon(PackedVector2Array([foot+face*10,foot-face*6+side*6,foot-face*3,foot-face*6-side*6]),RED)
	var rose: Vector2 = r.position+Vector2(11,14)*(1. if small else 2.7)
	var size: float = 6. if small else 15.
	h.draw_circle(rose,size*1.35,PAPER)
	for i: int in 4:
		var arm: Vector2 = Vector2.UP.rotated(i*PI*.5)*size
		h.draw_colored_polygon(PackedVector2Array([rose+arm,rose+arm.orthogonal()*.26,rose-arm.orthogonal()*.26]),RED if i==0 else INK)
	h.draw_rect(r,INK,false,1.)
	if not small: h.draw_string(h.FACE,rose+Vector2(-6,-19),"N",HORIZONTAL_ALIGNMENT_LEFT,20,14,INK)

func mini(h: Control, game: Node) -> void:
	_sheet(h,game,corner(h),location(game),2.65,true)

func draw(h: Control, game: Node) -> void:
	var c: Vector2 = h.centre
	h.draw_rect(Rect2(0,0,h.width,h.height),Color(.01,.01,.02,.66))
	h._panel(Rect2(c-Vector2(419,277),Vector2(838,554)))
	_sheet(h,game,Rect2(c+Vector2(-393,-249),Vector2(498,498)),center,scale_for(),false)
	var title: Vector2 = c+Vector2(260,-203)
	h._ink(title,"The Cistern" if down else "Hill Country",24,h.GOLD)
	h._rule(title+Vector2(0,25),102.)
	h._ink(title+Vector2(0,71),"Explored ground",17,h.IVORY,h.body)
	h._ink(title+Vector2(0,99),"Drag to pan" if game.touch else ("D-pad to pan" if game.pad else "Arrow keys to pan"),15,h.DIM,h.body)
	var bar: float = scale_for()*10.
	h.draw_line(title+Vector2(-bar*.5,143),title+Vector2(bar*.5,143),h.GOLD,3.)
	h._ink(title+Vector2(0,169),"10 m",15,h.IVORY,h.body)
	for i: int in 4:
		var b: Rect2 = button(c,i)
		var text: String = ["Zoom","Center","Change sheet","Close"][i]
		var key: String = ["A","X","Y","B"][i] if game.pad else ["Space","C","Tab","G"][i]
		if i==2 and not game.rite.visited_lift: continue
		h._panel(b)
		h._ink(b.get_center()+Vector2(0,5),text+("" if game.touch else "   "+key),16,h.GOLD,h.body)

func _inkwork(h: Control, r: Rect2, focus: Vector2, scale: float, cellar: bool) -> void:
	# Schematic ink washes, always cropped to surveyed ground.
	for i: int in 10:
		h.draw_rect(r.grow(-i),Color(.32,.18,.04,.055-i*.005),false,1.)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 1873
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
			if color==Color("799693"):
				h.draw_line(p-Vector2(4,0),p+Vector2(4,0),PAPER,1.)
			elif color==Color("8c925f") or color==Color("96925e"):
				var size: float = clampf(scale,2.,5.)
				h.draw_line(p,p+Vector2.DOWN*size,INK,1.)
				h.draw_colored_polygon(PackedVector2Array([p+Vector2.UP*size,p+Vector2(size*.66,1),p+Vector2(-size*.66,1)]),Color("435338"))
