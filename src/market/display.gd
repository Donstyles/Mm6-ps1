## Drawn at window resolution. All hit regions use the same coordinates as the ink.
extends Control

const FACE: Font = preload("res://src/market/art/cinzel.ttf")
const INK: Color = Color("10121bf5")
const GOLD: Color = Color("deb66f")
const EDGE: Color = Color("886a40")
const IVORY: Color = Color("fff0d0")
const ICE: Color = Color("94d9d4")
const DIM: Color = Color("bbb4a7")
const SHADOW: Color = Color(.016,.01,.025,.78)
const RITE = preload("res://src/market/rite.gd")
var game: Node
var width: float = 1152.
var height: float = 648.
var factor: float = 1.
var centre: Vector2
var body: Font

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	body = ThemeDB.fallback_font

func local_point(point: Vector2) -> Vector2:
	return point/factor

func menu_at() -> Vector2:
	return Vector2(width-48,46)

func action_at() -> Vector2:
	return Vector2(width-92,height-92)

func pulse_at() -> Vector2:
	return Vector2(width-190,height-145)

func stick_at() -> Vector2:
	return Vector2(115,height-109)

func _menu_centre() -> Vector2:
	if game.panel==game.Mode.PAUSED:
		return centre
	if game.panel==game.Mode.OFFER:
		return centre+Vector2(0,24)
	return centre+Vector2(0,72 if game.panel==game.Mode.EPILOGUE else 48)

func choice(i: int) -> Rect2:
	return Rect2(_menu_centre()+Vector2(-164,-12+i*48),Vector2(328,42))

func _ink(at: Vector2, text: String, px: int, color: Color, font: Font = FACE, align: float = .5) -> void:
	var start: Vector2 = at - Vector2(font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x*align,0)
	draw_string_outline(font,start,text,HORIZONTAL_ALIGNMENT_LEFT,-1,px,4,SHADOW)
	draw_string(font,start,text,HORIZONTAL_ALIGNMENT_LEFT,-1,px,color)

func _diamond(p: Vector2, r: float, color: Color, full: bool = true) -> void:
	var pts: PackedVector2Array = PackedVector2Array([p+Vector2.UP*r,p+Vector2.RIGHT*r*.68,p+Vector2.DOWN*r,p+Vector2.LEFT*r*.68,p+Vector2.UP*r])
	if full:
		draw_colored_polygon(pts,color)
	else:
		draw_polyline(pts,color,1.3,true)

func _rule(at: Vector2, half: float) -> void:
	for s: float in [-1.,1.]:
		draw_line(at+Vector2(7*s,0),at+Vector2(half*s,0),EDGE,1.)
		_diamond(at+Vector2(half*s,0),3.,GOLD)
	_diamond(at,5.,GOLD)

func _panel(r: Rect2) -> void:
	draw_rect(r.grow(5.),SHADOW)
	draw_rect(r,INK)
	draw_rect(r,GOLD,false,1.)
	draw_rect(r.grow(-5.),EDGE,false,1.)
	for corner: Vector2 in [r.position,r.end,Vector2(r.end.x,r.position.y),Vector2(r.position.x,r.end.y)]:
		_diamond(corner,6.,GOLD)

func _draw() -> void:
	if not game.active:
		return
	factor = minf(size.y/648.,size.x/920.)
	if factor<=0.:
		return
	width = size.x/factor
	height = size.y/factor
	centre = Vector2(width,height)*.5
	draw_set_transform(Vector2.ZERO,0.,Vector2.ONE*factor)
	if game.panel==game.Mode.TITLE:
		_title()
		return
	if game.panel!=game.Mode.PLAY:
		_modal()
		return
	# Feather the edges behind the compass and health pips.
	for i: int in 24:
		var alpha: float = .029*(1.-i/24.)
		draw_rect(Rect2(0,0,width,(i+1)*4.),Color(.018,.021,.042,alpha*1.7))
		draw_rect(Rect2(0,height-(i+1)*4.,width,(i+1)*4.),Color(.013,.012,.02,alpha*1.85))
	var target: int = game.objective()
	var goal: String = "Find Sable at the red awning"
	if game.rite.dawn:
		goal = "The watch is over"
	elif target==game.WELL:
		goal = "Find Iven’s ring in the south well"
	elif game.rite.silver and not game.rite.lit(2):
		goal = "Return the ring at the graves"
	elif target==game.BELL:
		goal = "Ring the temple bell"
	elif target!=game.MERCHANT:
		goal = "Light the three watchfires"
	_ink(Vector2(33,38),"The Last Watch",21,GOLD,FACE,0.)
	_ink(Vector2(34,63),goal,16,IVORY,body,0.)
	if game.rite.entrusted:
		for i: int in 3:
			var p: Vector2 = Vector2(41+i*24,84)
			_diamond(p,9.,EDGE,false)
			_diamond(p,6.,GOLD if game.rite.lit(i) else INK)
	_compass(target)
	if not game.touch:
		_ink(Vector2(width-31,39),"Menu   "+("START" if game.pad else "Esc"),15,DIM,body,1.)
	_aim()
	if game.touch:
		_touch_controls()
	else:
		_status(Vector2(45,height-46))
	if game.hit>0.:
		draw_rect(Rect2(0,0,width,height),Color(.66,.035,.01,game.hit*.45))
	if game.cooldown>game.PULSE-.55:
		var fraction: float = (game.PULSE-game.cooldown)/.55
		draw_arc(centre,15.+fraction*width*.65,0,TAU,92,Color(.7,1.,1.,.75*(1.-fraction)),18.,true)
		draw_rect(Rect2(0,0,width,height),Color(.71,1.,.95,.28*(1.-fraction)))
	if game.shade.winding>0.:
		_ink(centre+Vector2(0,-69),"Shade striking",19,Color("ffc1a8"))
	if game.notice_left>0.:
		_ink(Vector2(centre.x,118),game.notice,18,IVORY,body)
	elif game.shade.awake and not game.rite.lit(2):
		_ink(Vector2(centre.x,112),"Repel the shade before it strikes" if game.rite.entrusted else "Danger   ·   Return to Sable",16,ICE,body)

func _compass(target: int) -> void:
	var anchor: Vector2 = Vector2(centre.x,38)
	_rule(anchor,145.)
	var yaw: float = game.player.rotation.y
	for i: int in 4:
		var f: float = wrapf(yaw+i*PI*.5,-PI,PI)
		if absf(f)<1.32:
			_ink(anchor+Vector2(f*110.,-6.),["N","E","S","W"][i],13,IVORY)
	for k: int in range(-8,9):
		var x: float = wrapf(yaw+k*TAU/16.,-PI,PI)*110.
		if absf(x)<140.:
			draw_line(anchor+Vector2(x,-2.),anchor+Vector2(x,3.),GOLD,1.)
	if target<0:
		return
	var diff: Vector3 = game.destination(target)-game.eye.global_position
	var heading: float = wrapf(yaw+atan2(diff.x,-diff.z),-PI,PI)
	var at: Vector2 = anchor+Vector2(clampf(heading*110.,-146.,146.),0)
	_diamond(at,12.,INK)
	_diamond(at,9.,ICE)
	var name_text: String = "Sable" if target==game.MERCHANT else ("Bell" if target==game.BELL else ("South Well" if target==game.WELL else RITE.NAMES[target]))
	_ink(anchor+Vector2(0,27),"%s   ·   %d m" % [name_text,ceili(diff.length())],15,IVORY,body)
	if absf(heading)>1.33:
		_ink(at+Vector2(signf(heading)*18.,6.),"‹" if heading<0 else "›",23,ICE,body)

func _aim() -> void:
	var action: String = ""
	var target: int = game.current
	if target==game.MERCHANT:
		action = "Speak to Sable"
	elif target==game.WELL:
		action = "Search the well"
	elif target==2 and game.rite.silver and not game.rite.lit(2):
		action = "Offer the ring"
	elif target==game.BELL:
		action = "Ring the bell"
	elif target>=0:
		action = "Tend fire" if game.rite.lit(target) else "Light watchfire"
	_diamond(centre,5.,SHADOW)
	_diamond(centre,3.,IVORY if target<0 else GOLD)
	if action!="":
		var key: String = "Tap Use" if game.touch else ("A" if game.pad else "E")
		var pos: Vector2 = Vector2(centre.x,height-116)
		_panel(Rect2(pos-Vector2(129,24),Vector2(258,48)))
		_ink(pos+Vector2(0,6),key+"   ·   "+action,16,IVORY)
	elif game.time<10. and not game.rite.entrusted and not game.touch:
		var tip: String = "Left stick   Move       Right stick   Look       A   Use" if game.pad else "W A S D   Move      ·      Mouse   Look      ·      E   Use"
		_ink(Vector2(centre.x,height-42),tip,15,DIM,body)

func _status(at: Vector2) -> void:
	for i: int in 3:
		var p: Vector2 = at+Vector2(i*22,0)
		_diamond(p,14.,SHADOW)
		_diamond(p,12.,GOLD,false)
		_diamond(p,9.,Color("c74238") if game.rite.health>i else INK)
	if game.rite.entrusted and not game.rite.dawn and not game.touch:
		var key: String = "X" if game.pad else "Space"
		var text: String = key+"   Repel" if game.cooldown<=0. else "Repel   %.1f" % game.cooldown
		_ink(at+Vector2(76,6),text,16,ICE,body,0.)

func _touch_controls() -> void:
	_status(Vector2(44,125))
	for at: Vector2 in [menu_at(),stick_at(),action_at(),pulse_at()]:
		var radius: float = 53. if at==stick_at() else (29. if at==menu_at() else 42.)
		draw_circle(at,radius,Color(.04,.04,.06,.55))
		draw_arc(at,radius,0,TAU,48,GOLD,1.5,true)
	draw_circle(stick_at()+game.joystick*39.,19.,Color(.94,.81,.56,.52))
	_ink(menu_at()+Vector2(0,6),"II",20,GOLD)
	_ink(action_at()+Vector2(0,5),"Use",18,IVORY)
	_ink(pulse_at()+Vector2(0,5),"Ward" if game.cooldown<=0. else "%.1f" % game.cooldown,15,ICE)

func _title() -> void:
	var anchor: Vector2 = Vector2(centre.x,height*.74)
	for i: int in 48:
		var y: float = height*(.45+i*.01)
		draw_rect(Rect2(0,y,width,height-y),Color(.014,.019,.044,.058))
	for i: int in [-1,1]:
		var x: float = centre.x+i*221.
		draw_line(Vector2(x,anchor.y-63),Vector2(x-i*74,anchor.y-63),EDGE,1.)
		_diamond(Vector2(x,anchor.y-63),4.,GOLD)
	_ink(anchor-Vector2(0,57),"The Folded Kingdom",20,GOLD)
	_ink(anchor+Vector2(0,11),"Lantern Ward",64,IVORY)
	_rule(anchor+Vector2(0,36),217.)
	var verb: String = "Continue watch" if game.rite.entrusted else "Begin watch"
	if game.rite.dawn:
		verb = "Return at dawn"
	var button: Rect2 = Rect2(anchor+Vector2(-144,64),Vector2(288,55))
	_panel(button)
	if button.has_point(local_point(get_local_mouse_position())):
		draw_rect(button.grow(-6.),Color(.67,.4,.18,.27))
	_ink(button.get_center()+Vector2(0,7),verb,21,GOLD)
	var hint: String = "Tap to enter" if game.touch else ("Press A" if game.pad else "Click or press Enter")
	_ink(anchor+Vector2(0,148),hint,14,DIM,body)

func _modal() -> void:
	draw_rect(Rect2(Vector2.ZERO,Vector2(width,height)),Color(.015,.021,.046,.53))
	var title: String = "Lantern Ward"
	var lines: Array[String] = ["Progress is saved at each watchfire.","Move with WASD, turn with the mouse or arrow keys.","E to interact    ·    Space to repel    ·    Shift to run"]
	var choices: Array[String] = ["Resume","Return to the market","Restart watch","Sound   "+("Off" if game.muted else "On")]
	if game.touch:
		lines[1] = "Move with the left pad. Drag on the right to look."
		lines[2] = "Tap Use to interact and Ward to repel."
	elif game.pad:
		lines[1] = "Left stick moves. Right stick turns."
		lines[2] = "A to interact    ·    X to repel    ·    LB to run"
	if game.panel==game.Mode.OFFER:
		title = "Sable, the clothier"
		lines = ["“Take this coal. Light all three fires to wake the bell.","The shade at the graves is my brother, Iven. Ward him off,","or bring him his ring from the well down south.”"]
		choices = ["Take coal and face the shade","Take coal and seek the ring","Leave"]
	elif game.panel==game.Mode.EPILOGUE:
		title = "The first bell"
		lines = ["Across the valley, shutter after shutter opens.","The old road is safe again. Sable douses her lantern.","Your watch is ended."]
		if game.rite.reconciled():
			title = "Two bells"
			lines = ["The tower rings once. A softer note rises from the graves.","Sable cups a hand to her ear.","“He always did have to have the last word.”"]
		choices = ["Walk in the dawn"]
	elif game.panel==game.Mode.RESET:
		title = "Begin again?"
		lines = ["Your saved watchfires will be extinguished.","This only resets Lantern Ward."]
		choices = ["Start a new watch","Keep my progress"]
	var origin: Vector2 = _menu_centre()
	_panel(Rect2(origin-Vector2(300,220),Vector2(600,248+48*choices.size())))
	_ink(origin+Vector2(0,-155),title,30,GOLD)
	_rule(origin-Vector2(0,134),180.)
	for i: int in lines.size():
		_ink(origin+Vector2(0,-102+27*i),lines[i],17,IVORY,body)
	for i: int in choices.size():
		var rect: Rect2 = choice(i)
		var focus: bool = rect.has_point(local_point(get_local_mouse_position()))
		draw_rect(rect,Color("453120") if focus else Color("1c1c24"))
		draw_rect(rect,GOLD if focus else EDGE,false,1.)
		var key: String = ""
		if not game.touch:
			key = (["A","Y","Back",""] if game.pad else ["E","H","R","M"])[i]
			if game.panel==game.Mode.OFFER:
				key = (["A","Y","B"] if game.pad else ["E","F","Esc"])[i]
			elif i==1 and game.panel!=game.Mode.PAUSED:
				key = "B" if game.pad else "Esc"
		_ink(rect.get_center()+Vector2(0,6),choices[i]+("    ["+key+"]" if key!="" else ""),16,GOLD if focus else IVORY)
