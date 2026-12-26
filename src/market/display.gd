## Drawn at window resolution. All hit regions use the same coordinates as the ink.
class_name LanternDisplay
extends Control

const FACE: Font = preload("res://src/market/art/cinzel.ttf")
const INK: Color = Color("10121bf5")
const GOLD: Color = Color("deb66f")
const EDGE: Color = Color("886a40")
const IVORY: Color = Color("fff0d0")
const ICE: Color = Color("94d9d4")
const DIM: Color = Color("bbb4a7")
const SHADOW: Color = Color(.016,.01,.025,.78)
var faces: LanternPortraits = LanternPortraits.new()
var game: Node
var width: float = 1152.
var height: float = 648.
var factor: float = 1.
var centre: Vector2
var body: Font
var settings_error := false
var edit: LineEdit = LineEdit.new()

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var font := FontVariation.new()
	font.base_font = READING
	font.fallbacks = [ThemeDB.fallback_font]
	body = font
	edit.add_theme_font_override("font",body)
	edit.hide()
	edit.max_length = LanternCompany.MAX_NAME
	edit.select_all_on_focus = true
	edit.add_theme_font_size_override("font_size",19)
	edit.add_theme_color_override("font_color",BLACK)
	edit.add_theme_color_override("caret_color",RED)
	var field: StyleBoxFlat = StyleBoxFlat.new()
	field.bg_color = Color("cbb48e")
	field.border_width_bottom = 1
	field.border_color = GOLD
	field.content_margin_left = 10
	edit.add_theme_stylebox_override("normal",field)
	add_child(edit)

func local_point(point: Vector2) -> Vector2:
	return point/factor

func book_at() -> Vector2:
	return menu_at()-Vector2(152,0)

func bag_at() -> Vector2:
	return menu_at()-Vector2(76,0)

func _purse() -> void:
	game.atlas.mini(self,game)
	var coins: int = game.rite.company.bag.coins
	if game.touch:
		for at: Vector2 in [book_at(),bag_at(),menu_at()]:
			_stamp(Rect2(at-Vector2(29,24),Vector2(58,48)))
			_letter(at+Vector2(0,6),"Log" if at==book_at() else "Bag" if at==bag_at() else "II",19,BLACK,CAPS)
	else:
		var words := "%d coins    ·    " % coins+("Log Up    Bag Y" if game.pad else "Log J    Bag I")
		var keys := "Map Down    Menu Start" if game.pad else "Map G    Menu Esc"
		var span := maxf(CAPS.get_string_size(words,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x,CAPS.get_string_size(keys,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x)
		var at := Vector2(game.atlas.corner(self).position.x-33.-span*.5,39)
		_slip(Rect2(at-Vector2(span*.5+24,28),Vector2(span+48,63)))
		_letter(at,keys,17,BLACK,CAPS)
		_letter(at+Vector2(0,22),words,17,BROWN,CAPS)

func menu_at() -> Vector2:
	return Vector2(game.atlas.corner(self).position.x-46.,46)

func action_at() -> Vector2:
	return Vector2(width-92,height-92)

func pulse_at() -> Vector2:
	return Vector2(width-190,height-145)

func stick_at() -> Vector2:
	return Vector2(115,height-109)

func _menu_centre() -> Vector2:
	if game.panel==game.Mode.PAUSED:
		return centre-Vector2(0,24)
	if game.panel==game.Mode.OFFER:
		return centre+Vector2(0,24)
	return centre+Vector2(0,72 if game.panel==game.Mode.EPILOGUE else 48)

func choice(i: int) -> Rect2:
	if game.panel==game.Mode.VICTORY:
		return Rect2(centre.x-164,height-65+i*48,328,42)
	return Rect2(_menu_centre()+Vector2(-164,-12+i*48),Vector2(328,42))

const TITLE_FACE = preload("res://src/market/art/EagleLake.ttf")
const HAND = preload("res://src/market/art/Quintessential.ttf")
const READING = preload("res://src/market/art/Fell-rm.ttf")
const NOTE = preload("res://src/market/art/Fell-it.ttf")
const CAPS = preload("res://src/market/art/Fell-sc.ttf")
const PAPER = preload("res://src/market/art/vellum.png")
const WOOD = preload("res://src/market/art/oak.png")
const METAL = preload("res://src/market/art/brass.png")
const SLIP = preload("res://src/market/art/slip.png")
const CORNER = preload("res://src/market/art/mount.png")
const BLACK := Color("2b1d13")
const BROWN := Color("503925")
const RED := Color("882019")
const RULE := Color("907047")
var writing := false
var pieces := {}

func _piece(tex: Texture2D, r: Rect2) -> void:
	if not pieces.has(tex):
		var style := StyleBoxTexture.new()
		style.texture = tex
		style.set_texture_margin_all(15 if tex==SLIP else 8)
		pieces[tex] = style
	draw_style_box(pieces[tex],r)

func _board(r: Rect2) -> void:
	for i: int in 6:
		draw_rect(Rect2(r.position+Vector2(3,6),r.size).grow(i*1.6),Color(0,0,0,.15))
	_piece(WOOD,r)
	_piece(PAPER,r.grow(-14.))
	for i: int in 4:
		var x := r.position.x if i%2==0 else r.end.x
		var y := r.position.y if i<2 else r.end.y
		var flip := Vector2(1 if i%2==0 else -1,1 if i<2 else -1)
		draw_set_transform(Vector2(x,y)*factor,0.,flip*factor)
		draw_texture_rect(CORNER,Rect2(0,0,39,39),false)
	draw_set_transform(Vector2.ZERO,0.,Vector2.ONE*factor)

func _slip(r: Rect2) -> void:
	draw_texture_rect(SLIP,Rect2(r.position+Vector2(2,4),r.size),false,Color(0,0,0,.56))
	_piece(SLIP,r)

func _stamp(r: Rect2) -> void:
	draw_rect(Rect2(r.position+Vector2(1,2),r.size).grow(-2.),Color(.12,.06,.025,.5))
	_piece(METAL,r)

func _key(at: Vector2, text: String) -> void:
	var w := maxf(27.,CAPS.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,16).x+15.)
	_stamp(Rect2(at-Vector2(w*.5,14),Vector2(w,28)))
	draw_string(CAPS,at+Vector2(-w*.5,5),text,HORIZONTAL_ALIGNMENT_CENTER,w,16,BLACK)

func _pointer(p: Vector2) -> void:
	var a := p+Vector2(-9,-7)
	var b := p+Vector2(9,0)
	var c := p+Vector2(-9,7)
	draw_colored_polygon(PackedVector2Array([a,b,c]),Color("97501d"))
	draw_colored_polygon(PackedVector2Array([a,b,p+Vector2(-6,0)]),Color("ffc960"))
	draw_polyline(PackedVector2Array([a,b,c,a]),BLACK,1.,true)

func _stroke(r: Rect2, focus: bool) -> void:
	var y := r.end.y-2.
	var x := r.position.x+6.
	draw_line(Vector2(x,y),Vector2(r.end.x-6.,y-.6),RED if focus else Color(RULE,.5),1.,true)
	if focus:
		draw_rect(r.grow(-3.),Color(.61,.32,.11,.11))
		_pointer(Vector2(r.position.x-6,r.get_center().y))

func _letter(at: Vector2, text: String, px: int, dye: Color, font: Font, align: float = .5) -> void:
	var start := at-Vector2(font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x*align,0)
	if font==TITLE_FACE:
		draw_string(font,start,text.left(1),HORIZONTAL_ALIGNMENT_LEFT,-1,px,RED)
		start.x += font.get_string_size(text.left(1),HORIZONTAL_ALIGNMENT_LEFT,-1,px).x
		text = text.substr(1)
	draw_string(font,start,text,HORIZONTAL_ALIGNMENT_LEFT,-1,px,dye)

func _ink(at: Vector2, text: String, px: int, color: Color, font: Font = FACE, align: float = .5) -> void:
	if writing:
		var dye := BLACK
		if color==DIM or color==Color("877567"): dye = BROWN
		if color==GOLD or color==ICE or color==Color("f39973"): dye = RED
		if font==FACE and px>=24:
			_letter(at,text,roundi(px*.86),BLACK,TITLE_FACE,align)
		elif font==FACE:
			_letter(at,text,px+2,dye,HAND,align)
		else:
			_letter(at,text,px+1,dye,NOTE if color==DIM else font,align)
		return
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
	if writing:
		draw_line(at-Vector2(half,0),at+Vector2(half,0),RULE,1.,true)
		_diamond(at,4.,BROWN)
		return
	for s: float in [-1.,1.]:
		draw_line(at+Vector2(7*s,0),at+Vector2(half*s,0),EDGE,1.)
		_diamond(at+Vector2(half*s,0),3.,GOLD)
	_diamond(at,5.,GOLD)

func _panel(r: Rect2) -> void:
	if r.size.y>160.:
		writing = true
		_board(r)
		return
	_stroke(r,r.has_point(local_point(get_local_mouse_position())) and not game.touch)

func _action(r: Rect2, label: String, key: String, enabled: bool = true) -> void:
	var focus: bool = enabled and not game.touch and r.has_point(local_point(get_local_mouse_position()))
	var cap := 0. if game.touch else maxf(27.,CAPS.get_string_size(key,HORIZONTAL_ALIGNMENT_LEFT,-1,16).x+15.)+10.
	var px := 19
	while px>13 and HAND.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x+cap>r.size.x-16: px -= 1
	var span := HAND.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x
	var at := r.get_center()
	if not game.touch: _key(at-Vector2(span*.5+5,0),key)
	_letter(at+Vector2(cap*.5,6),label,px,RED if focus else BLACK if enabled else BROWN,HAND)
	if not enabled:
		draw_line(at+Vector2((cap-span)*.5,-1),at+Vector2((cap+span)*.5,-2),BROWN,1.)

func _draw() -> void:
	writing = false
	if not game.active:
		return
	factor = minf(size.y/648.,size.x/920.)
	if factor<=0.:
		return
	width = size.x/factor
	height = size.y/factor
	centre = Vector2(width,height)*.5
	draw_set_transform(Vector2.ZERO,0.,Vector2.ONE*factor)
	if game.panel==game.Mode.VICTORY:
		_finale()
		return
	if game.panel==game.Mode.TITLE:
		_title()
		return
	if game.panel==game.Mode.RIDE:
		game.glen.bower.draw(self)
		return
	if game.panel==game.Mode.SETTINGS:
		game.options.draw(self,game)
		return
	if game.panel==game.Mode.MAP:
		game.atlas.draw(self,game)
		return
	if game.panel==game.Mode.BOOK:
		game.journal.draw(self,game)
		return
	if game.panel==game.Mode.SCHOOL:
		game.school.draw(self,game)
		return
	if game.panel==game.Mode.FORGE:
		game.forge.draw(self,game)
		return
	if game.panel==game.Mode.COMPANY:
		game.companions.draw(self,game)
		return
	if game.panel==game.Mode.GOODS:
		game.trade.draw(self,game)
		return
	if game.panel==game.Mode.FORM:
		_formation()
		return
	if game.panel!=game.Mode.PLAY:
		_modal()
		return
	if game.fighting():
		_battle()
		return
	# Feather the edges behind the compass and health pips.
	for i: int in 24:
		var alpha: float = .029*(1.-i/24.)
		draw_rect(Rect2(0,0,width,(i+1)*4.),Color(.018,.021,.042,alpha*1.7))
		draw_rect(Rect2(0,height-(i+1)*4.,width,(i+1)*4.),Color(.013,.012,.02,alpha*1.85))
	var target: int = game.objective()
	var goal: String = "Find Sable at the red awning"
	if game.rite.dawn:
		goal = "Return to the bell lift" if game.rite.completed else "Descend at the temple bell"
	elif target==game.WELL:
		goal = "Find Iven’s ring in the south well"
	elif game.rite.silver and not game.rite.lit(2):
		goal = "Take the ring west to the graves"
	elif target==game.BELL:
		goal = "Ring the bell atop the steps"
	elif target>=0 and target<game.MERCHANT:
		goal = ["Market Cross   ·   By the smith","Temple Steps   ·   Uphill","Old Burial Ground   ·   West"][target]
	if game.rite.completed and not game.rite.welcomed: goal = "Sable has kept a place for you"
	var district: String = "Lantern Ward" if game.rite.completed else "The Last Watch"
	if game.choir.inside(game):
		district = "The Drowned Choir"
		goal = game.choir.goal(game.rite)
	elif game.player.position.z<9.:
		district = "Amber Glen"
		goal = "Blessing of the birches" if game.rite.company.blessed else "Follow the lamps to shelter"
		if game.rite.company.blessed and not game.rite.company.chorus:
			goal = "Drowned Choir   ·   East"
		if absf(game.player.position.z+9.)<4.2:
			goal = "Silk Weir   ·   West through the falls"
		if game.player.position.z<-49.:
			goal = "Cinder Ring   ·   North" if not "hart" in game.rite.company.bag.claimed else "The hart is slain"
	elif game.on_mill_road():
		district = "Rillbank"
		goal = ["Cross the wall and open the sluice","Turn the winch beside the mill","North gate open"][game.rite.mill]
	var directions: bool = game.options.value.directions
	var span := TITLE_FACE.get_string_size(district,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x
	if directions: span = maxf(span,NOTE.get_string_size(goal,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x)
	_slip(Rect2(10,11,span+52.,63. if directions else 39.))
	_letter(Vector2(35,38),district,18,BLACK,TITLE_FACE,0.)
	if directions: _letter(Vector2(35,61),goal,17,BROWN,NOTE,0.)
	if game.choir.inside(game):
		# The engraved diamonds mirror the melody during playback, then show
		# the player's correct prefix. Names carry the same cue with sound off.
		for i: int in LanternHymn.TUNE.size():
			var note: int = LanternHymn.TUNE[i]
			var p := Vector2(57+i*53,84)
			var playing: bool = game.choir.playing>=0
			var filled: bool = i<(game.choir.playing if playing else game.rite.song)
			_diamond(p,10.,EDGE,false)
			_diamond(p,7.,LanternHymn.COLOR[note] if filled else INK)
			if filled: _ink(p+Vector2(0,24),LanternHymn.NOTE[note],13,IVORY,body)
	elif game.rite.entrusted:
		for i: int in 3:
			var p: Vector2 = Vector2(41+i*24,84)
			_diamond(p,9.,EDGE,false)
			_diamond(p,6.,GOLD if game.rite.lit(i) else INK)
	if game.options.value.guide and game.player.position.z>=9.:
		_compass(target)
	_purse()
	_aim()
	if game.touch:
		_touch_controls()
	else:
		_status(Vector2(45,height-46))
	if game.hit>0. and game.options.value.flash:
		draw_rect(Rect2(0,0,width,height),Color(.66,.035,.01,game.hit*.45))
	if game.cooldown>game.PULSE-.55:
		var fraction: float = (game.PULSE-game.cooldown)/.55
		draw_arc(centre,15.+fraction*width*.65,0,TAU,92,Color(.7,1.,1.,.75*(1.-fraction)),18.,true)
		draw_rect(Rect2(0,0,width,height),Color(.71,1.,.95,.28*(1.-fraction)))
	if game.shade.winding>0.:
		_slip(Rect2(centre-Vector2(98,92),Vector2(196,42)))
		_letter(centre-Vector2(0,65),"Shade striking",20,RED,HAND)
	if game.notice_left>0.:
		_ribbon(Vector2(centre.x,113),game.notice,19)
	elif game.shade.awake and not game.rite.lit(2):
		_ribbon(Vector2(centre.x,112),"Repel the shade before it strikes" if game.rite.entrusted else "Danger   ·   Return to Sable",18)

func _compass(target: int) -> void:
	if target<0: return
	var diff: Vector3 = game.destination(target)-game.eye.global_position
	var heading: float = wrapf(game.player.rotation.y+atan2(diff.x,-diff.z),-PI,PI)
	var names: Array[String] = ["Sable","Bell","South Well","","","Sluice","Mill winch","Sign","North gate"]
	var label: String = names[target-game.MERCHANT] if target>=game.MERCHANT else LanternRite.NAMES[target]
	var words := "%s   ·   %d m" % [label,ceili(diff.length())]
	var span := NOTE.get_string_size(words,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x+88.
	var right: float = book_at().x-42. if game.touch else game.atlas.corner(self).position.x-255.
	var at := Vector2(minf(centre.x,right-span*.5),42)
	_slip(Rect2(at-Vector2(span*.5,23),Vector2(span,46)))
	var pin := at+Vector2(36.-span*.5,0)
	var shaft := Vector2.UP.rotated(heading)*13.
	var wing := shaft.orthogonal()*.44
	draw_colored_polygon(PackedVector2Array([pin+shaft,pin+wing,pin-shaft]),RED)
	draw_colored_polygon(PackedVector2Array([pin+shaft,pin-wing,pin-shaft]),BROWN)
	draw_colored_polygon(PackedVector2Array([pin-shaft,pin+wing,pin-wing]),Color("b49764"))
	draw_circle(pin,2.4,BLACK)
	draw_circle(pin-Vector2(.6,.6),1.2,GOLD)
	_letter(at+Vector2(14,6),words,18,BLACK,NOTE)

func _aim() -> void:
	var action: String = ""
	var target: int = game.current
	if target>=game.CHOIR:
		action = game.choir.action(target-game.CHOIR,game.rite)
	elif target>=game.HERB:
		action = "Gather "+LanternGoods.HERBS[target-game.HERB]
	elif target==game.SMITH:
		action = "Visit Tarn’s forge"
	elif target==game.BOWER:
		action = "Ride to the Cistern" if game.rite.bower else "Inspect lift"
	elif target==game.ROWAN:
		action = "Speak to Rowan"
	elif target==game.SHRINE:
		action = "Rest at the spring"
	elif target>=game.SLUICE:
		action = ["Open sluice" if game.rite.mill==0 else "Inspect sluice","Turn winch" if game.rite.mill<2 else "Inspect winch","Read sign","Inspect gate"][target-game.SLUICE]
	elif target>=game.CHEST:
		action = "Open chest"
	elif target==game.MERCHANT:
		action = "Trade with Sable" if game.rite.entrusted else "Speak to Sable"
		if game.rite.completed: action = "Rest and trade" if game.rite.welcomed else "Come home to Sable"
	elif target==game.WELL:
		action = "Search the well"
	elif target==2 and game.rite.silver and not game.rite.lit(2):
		action = "Offer the ring"
	elif target==game.BELL:
		action = "Take the lift" if game.rite.dawn else "Ring the bell"
	elif target>=0:
		action = "Tend fire" if game.rite.lit(target) else "Light watchfire"
	_diamond(centre,5.,SHADOW)
	_diamond(centre,3.,IVORY if target<0 else GOLD)
	if action!="":
		var key: String = "Use" if game.touch else ("A" if game.pad else "E")
		var pos: Vector2 = Vector2(centre.x,height-116)
		var extent := HAND.get_string_size(action,HORIZONTAL_ALIGNMENT_LEFT,-1,20).x*.5+58.
		_slip(Rect2(pos-Vector2(extent,24),Vector2(extent*2,48)))
		_key(pos+Vector2(38-extent,0),key)
		_letter(pos+Vector2(22,7),action,20,BLACK,HAND)
	elif game.time<10. and not game.rite.entrusted and not game.touch:
		var tip: String = "Left stick   Move       Right stick   Look       A   Use" if game.pad else "W A S D   Move      ·      Mouse   Look      ·      E   Use"
		_ribbon(Vector2(centre.x,height-46),tip,17)

func _vial(r: Rect2, fraction: float, mana: bool) -> void:
	draw_rect(r.grow(1.),BLACK)
	draw_rect(r,Color("534238"))
	var level := Rect2(r.position,Vector2(r.size.x*clampf(fraction,0.,1.),r.size.y))
	draw_rect(level,Color("28518e") if mana else Color("a32921"))
	draw_rect(Rect2(level.position,Vector2(level.size.x,level.size.y*.48)),Color("548dd6") if mana else Color("e45b42"))
	draw_line(r.position,r.position+Vector2(r.size.x,0),Color(1.,.92,.76,.53),1.)
	for end: Vector2 in [r.position+Vector2(0,r.size.y*.5),r.end-Vector2(0,r.size.y*.5)]:
		if mana:
			_diamond(end,7.,BLACK)
			_diamond(end,6.,GOLD)
		else:
			draw_circle(end,5.5,BLACK)
			draw_circle(end,4.7,Color("ba762d"))
		draw_circle(end-Vector2(1,1),2.,Color("ffdb88"))

func _ribbon(at: Vector2, text: String, px: int = 18) -> void:
	if text.is_empty(): return
	var span := NOTE.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x+58.
	_slip(Rect2(at-Vector2(span*.5,19),Vector2(span,38)))
	_letter(at+Vector2(0,6),text,px,BLACK,NOTE)

func _status(at: Vector2) -> void:
	for i: int in 3:
		var p: Vector2 = at+Vector2(i*22,0)
		_diamond(p,14.,SHADOW)
		_diamond(p,12.,GOLD,false)
		_diamond(p,9.,Color("c74238") if game.rite.health>i else INK)
	if game.rite.entrusted and not game.rite.dawn and not game.touch:
		var key: String = "X" if game.pad else "Space"
		var text: String = key+"   Repel" if game.cooldown<=0. else "Repel   %.1f" % game.cooldown
		_ribbon(at+Vector2(138,0),text,17)

func _touch_controls() -> void:
	if not game.fighting():
		_status(Vector2(44,125))
	for at: Vector2 in [stick_at(),action_at(),pulse_at()]:
		var radius: float = 53. if at==stick_at() else 42.
		draw_circle(at,radius,Color(.04,.04,.06,.55))
		draw_arc(at,radius,0,TAU,48,GOLD,1.5,true)
	draw_circle(stick_at()+game.joystick*39.,19.,Color(.94,.81,.56,.52))
	for at: Vector2 in [action_at(),pulse_at()]:
		var label := "Use"
		if at==pulse_at():
			label = ("Act" if game.fighting() else "Ward") if game.cooldown<=0. else "%.1f" % game.cooldown
		_stamp(Rect2(at-Vector2(33,16),Vector2(66,32)))
		_letter(at+Vector2(0,6),label,19,BLACK,HAND)

func _title() -> void:
	var anchor: Vector2 = Vector2(centre.x,height*.74)
	for i: int in 48:
		var y: float = height*(.45+i*.01)
		draw_rect(Rect2(0,y,width,height-y),Color(.014,.019,.044,.058))
	_board(Rect2(anchor-Vector2(260,104),Vector2(520,235)))
	_letter(anchor-Vector2(0,54),"The Folded Kingdom",20,RED,CAPS)
	_letter(anchor+Vector2(0,7),"Lantern Ward",46,BLACK,TITLE_FACE)
	writing = true
	_rule(anchor+Vector2(0,30),196.)
	var verb: String = "Continue watch" if game.rite.entrusted else "Begin watch"
	if game.rite.at_shrine:
		verb = "Wake at the spring"
	elif game.rite.dawn:
		verb = "Continue below" if game.rite.underground else "Return at dawn"
	if game.rite.at_choir: verb = "At the aqueduct"
	if game.rite.at_bower: verb = "At the Bower Lift"
	if game.rite.recovered: verb = "Recover watch"
	if game.rite.unreadable: verb = "Review save"
	_letter(anchor+Vector2(0,66),verb,26,RED,HAND)
	var span := HAND.get_string_size(verb,HORIZONTAL_ALIGNMENT_LEFT,-1,26).x*.5
	_pointer(anchor+Vector2(-span-21,57))
	draw_line(anchor+Vector2(-span,73),anchor+Vector2(span,72),RED,1.,true)
	var hint: String = "Tap to enter" if game.touch else ("Press A" if game.pad else "Click or press Enter")
	_letter(anchor+Vector2(0,99),hint,17,BROWN,NOTE)

func _finale() -> void:
	var t: float = game.vault.hall.end_time
	var r: RefCounted = game.rite
	var x := centre.x
	if t<1.:
		if game.options.value.flash:
			draw_rect(Rect2(0,0,width,height),Color(1.,.86,.49,.59*(1.-t)))
		return
	# Keep the illuminated bell in view between the heading and the company roll.
	var head := Vector2(x,46)
	_slip(Rect2(head-Vector2(185,34),Vector2(370,68)))
	_letter(head+Vector2(0,8),"The Heart answers",26,BLACK,TITLE_FACE)
	if t<4.8:
		_ribbon(Vector2(x,height-46),"Below the streets of Lantern Ward, a second town wakes.",21)
		return
	var foot := Vector2(x,height)
	_board(Rect2(foot-Vector2(366,208),Vector2(732,205)))
	writing = true
	var line := "One voice is missing. Sable listens until the iron cools."
	if r.reconciled(): line = "Iven sings the last note. In the market, his sister answers."
	_letter(foot-Vector2(0,159),line,21,RED,NOTE)
	_rule(foot-Vector2(0,147),308.)
	for i: int in 4:
		var col: float = x+(i-1.5)*163.
		var rect := Rect2(col-74,height-135,46,57)
		faces.draw(self,r.company,i,rect,true)
		var label: String = r.company.names[i]
		var px := 19
		while px>9 and body.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>102.: px -= 1
		_letter(Vector2(col+32,height-110),label,px,BLACK,body)
		_letter(Vector2(col+32,height-89),r.company.callings[i].capitalize(),16,BROWN,NOTE)
	_rule(foot-Vector2(0,67),308.)
	var button := choice(0)
	_stroke(button,not game.touch)
	_action(button,"Return to the market","A" if game.pad else "E")

func _modal() -> void:
	draw_rect(Rect2(Vector2.ZERO,Vector2(width,height)),Color(.015,.021,.046,.53))
	var title: String = "Lantern Ward"
	var lines: Array[String] = ["Progress is saved at each watchfire.","Move with WASD, turn with the mouse or arrow keys.","E to interact    ·    Space to repel    ·    Shift to run"]
	var choices: Array[String] = ["Resume","Return to the market","Restart watch","Preferences","Save watch"]
	if game.touch:
		lines[1] = "Move with the left pad. Drag on the right to look."
		lines[2] = "Tap Use to interact and Ward to repel."
	elif game.pad:
		lines[1] = "Left stick moves. Right stick turns."
		lines[2] = "A to interact    ·    X to repel    ·    LB to run"
	if game.fighting() and game.panel==game.Mode.PAUSED:
		title = "The Cistern"
		lines = ["Copper in the west. Glass in the east. Heart to the north.","Step outside the red ring or guard before impact.","Use attacks. Act uses the next skill."]
		if not game.touch:
			lines[2] = "A attacks. X uses the next skill." if game.pad else "1–4 attack. Shift + 1–4 use skills. Space uses the next skill."
	if game.below() and game.vault.digging and game.panel==game.Mode.PAUSED:
		title = "Stoneleaf Quarry"
		lines[0] = "Aim at a creature to choose your target."
		lines[1] = "Rest at the lift to cure ailments. The pack returns too."
	if game.weir.entered and game.panel==game.Mode.PAUSED:
		title = "Silk Weir"
		lines[0] = "Fight or use both nets to free the young."
		lines[1] = "Avoid the falling scales. Retreat east to the bridge."
		if game.weir.rival<0:
			lines[0] = "The nets hang empty."
			lines[1] = "Leave through the falls in the east."
	if game.hunt.entered and game.panel==game.Mode.PAUSED:
		title = "Cinder Ring"
		lines[0] = "Retreat south to the spring to rest."
		lines[1] = "Sidestep the red lane or guard against the charge."
	if game.panel==game.Mode.OFFER:
		title = "Sable, the clothier"
		lines = ["“Take a coal. Light the three bowls where blue moths fly.","The bell will wake. My brother guards the graves to the west.","Ward Iven off or fetch his ring from the well downhill.”"]
		choices = ["Take coal and face the shade","Take coal and seek the ring","Leave"]
	elif game.panel==game.Mode.WELCOME:
		title = "Sable’s table"
		lines = ["“I cut up my best cloth to hang above the street.","One little bell for each year he stood watch.","Sit down. There’s always a place here for the four of you.”"]
		if game.rite.reconciled():
			lines[1] = "Two bells on every cord. Hear how he answers me?"
		choices = ["Rest and trade","Leave"]
	elif game.panel==game.Mode.EPILOGUE:
		title = "The first bell"
		lines = ["Across the valley, shutter after shutter opens.","The old road is safe again. Sable douses her lantern.","Your watch is ended."]
		if game.rite.reconciled():
			title = "Two bells"
			lines = ["The tower rings once. A softer note rises from the graves.","Sable cups a hand to her ear.","“He always did have to have the last word.”"]
		choices = ["Take the lift" if game.rite.formed else "Form your party"]
	elif game.panel==game.Mode.RESET:
		title = "Begin again?"
		lines = ["All watchfires, seals and ending progress will be lost.","This resets the whole expedition."]
		choices = ["Start a new watch","Keep my progress"]
		if game.rite.unreadable:
			title = "Cannot read this watch"
			lines = ["The save is damaged or from another version.","Starting again will replace it on this device."]
			choices = ["Replace and restart","Keep file and go back"]
	elif game.panel==game.Mode.SAVED:
		title = "Watch saved"
		lines = ["You will resume at "+game.rite.checkpoint_name()+".","Unfinished fights begin again when you return."]
		if OS.has_feature("web") and not OS.is_userfs_persistent():
			title = "Temporary watch"
			lines = ["This browser cannot keep your watch after closing.","Keep this tab open to continue playing."]
		choices = ["Keep playing",game.leave_label()]
	if game.panel==game.Mode.PAUSED and settings_error:
		lines[0] = "Preferences could not be saved. They will last until you quit."
	if game.panel==game.Mode.PAUSED and game.save_failed:
		title = "Watch not saved"
		lines[0] = "Keep the game open. Check free space and write access."
		lines[1] = "Resume to retry. Quitting may lose recent progress."
		lines[2] = "Preferences could not be saved either." if settings_error else "Watch for the confirmation before closing."
		choices[0] = "Resume and retry save"
	var origin: Vector2 = _menu_centre()
	_panel(Rect2(origin-Vector2(300,220),Vector2(600,248+48*choices.size())))
	_ink(origin+Vector2(0,-155),title,30,GOLD)
	_rule(origin-Vector2(0,134),180.)
	for i: int in lines.size():
		_letter(origin+Vector2(0,-102+27*i),lines[i],19,BROWN,NOTE)
	if game.panel==game.Mode.RESET and not game.touch:
		var prompt := "D-pad to choose   ·   A to confirm" if game.pad else "Up / Down to choose   ·   Enter to confirm"
		_letter(origin-Vector2(0,32),prompt,16,BROWN,NOTE)
	for i: int in choices.size():
		var rect: Rect2 = choice(i)
		var focus: bool = not game.touch and i==game.choice_index
		if i==game.hovered_choice and not focus:
			draw_rect(rect.grow(-2),Color(.61,.32,.11,.11))
		if focus:
			_pointer(rect.position+Vector2(0,21))
			draw_line(rect.position+Vector2(15,38),rect.end-Vector2(63,5),RED,1.,true)
		var key: String = ""
		if not game.touch:
			key = (["A","Y","Back","X",""] if game.pad else ["E","H","R","O",""])[i]
			if game.panel==game.Mode.OFFER:
				key = (["A","Y","B"] if game.pad else ["E","F","Esc"])[i]
			elif game.panel==game.Mode.SAVED:
				key = ""
			elif i==1 and game.panel!=game.Mode.PAUSED:
				key = "B" if game.pad else "Esc"
			if focus: key = "A" if game.pad else "E"
			elif i==0: key = ""
		_letter(rect.position+Vector2(18,28),choices[i],20,RED if focus else BLACK,HAND,0.)
		if key!="": _key(rect.end-Vector2(25,21),key)

func _card(slot: int) -> Rect2:
	var span: float = minf(211.,(width-(450. if game.touch else 60.))/4.)
	return Rect2(centre.x+(slot-2)*span+4,height-122,span-8,100)

func hero_at(point: Vector2) -> int:
	for i: int in 4:
		if _card(i).has_point(point):
			return i
	return -1

func _pack_warning(vault: RefCounted, top: Vector2) -> void:
	var y := 38.
	for foe: RefCounted in vault.pack:
		if foe.hp==0 or (foe.winding<=0. and not foe.flying and not foe.leaping): continue
		var text: String = foe.act.text
		var safe: bool = not foe.threatened(game.player.position)
		if safe: text = text.get_slice("   ·",0)+"   ·   Clear"
		if foe.winding>0.: text += "   %.1f" % foe.winding
		var w := body.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x+56.
		var rect := Rect2(top+Vector2(-w*.5,y),Vector2(w,32.))
		_slip(rect)
		_diamond(rect.position+Vector2(20,16),5.,foe.tint)
		_letter(rect.get_center()+Vector2(5,6),text,17,BLACK if safe else RED,body)
		y += 32.

func _read(vault: RefCounted, top: Vector2) -> void:
	if vault.viewed<0:
		if not game.options.value.guide: return
		var index: int = roundi(-game.player.rotation.y/(PI*.25))
		_slip(Rect2(top-Vector2(54,24),Vector2(108,48)))
		_letter(top+Vector2(0,7),["N","NE","E","SE","S","SW","W","NW"][posmod(index,8)],21,RED,CAPS)
		return
	var foe: RefCounted = vault.keepers[vault.viewed]
	var words: String = vault.company.standing(foe.heavy)
	var state: String = foe.state()
	if state!="": words += "   ·   "+state
	var shift := body.get_string_size(words,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x*.5+14.
	var px := 21
	while px>12 and CAPS.get_string_size(foe.stats.name,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>215.: px -= 1
	_slip(Rect2(top-Vector2(132,30),Vector2(264,65)))
	_letter(top,foe.stats.name,px,BLACK,CAPS)
	_letter(top+Vector2(0,21),words,17,RED if words.begins_with("Not today") else BROWN,body)
	for side: int in [-1,1]: _diamond(top+Vector2(side*shift,15),5.,foe.tint)

func _battle() -> void:
	var vault: RefCounted = game.encounter()
	var party: RefCounted = vault.company
	_purse()
	_slip(Rect2(6,10,251,68))
	writing = true
	if game.weir.entered:
		_ink(Vector2(29,38),"Silk Weir",24,GOLD,FACE,0.)
		var objective := "East   ·   Bridge"
		if vault.rival>=0:
			objective = "Fight or cut both nets" if game.rite.nets==0 else "One net   ·   "+("South" if game.rite.nets==1 else "North")
		_ink(Vector2(30,65),objective,16,IVORY,body,0.)
	elif game.hunt.entered:
		_ink(Vector2(29,38),"Cinder Ring",24,GOLD,FACE,0.)
		_ink(Vector2(30,65),"South   ·   Spring",16,IVORY,body,0.)
	elif vault.crossing:
		_ink(Vector2(29,38),"The Sunken Ford",21,GOLD,FACE,0.)
		_ink(Vector2(30,65),"West   ·   Quarry",16,IVORY,body,0.)
	elif game.player.position.z>12.:
		_ink(Vector2(29,38),"Stoneleaf Quarry",21,GOLD,FACE,0.)
		_ink(Vector2(30,65),"N   Lift     ·     E   Sunken Ford",16,IVORY,body,0.)
	elif game.player.position.z< -14.:
		_ink(Vector2(29,38),"The Heart",24,GOLD,FACE,0.)
		_ink(Vector2(30,65),"South   ·   Cistern",16,IVORY,body,0.)
	else:
		_ink(Vector2(29,38),"The Cistern",24,GOLD,FACE,0.)
		_ink(Vector2(30,65),("Copper   " if vault.seals&1 else "West   ·   ")+("Glass" if vault.seals&2 else "East"),16,IVORY,body,0.)
	writing = false
	if "silk" in party.bag.claimed:
		var tint := DIM if party.silk_spent else ICE
		_diamond(Vector2(38,89),7.,tint,not party.silk_spent)
		_ink(Vector2(53,94),"Silkward spent" if party.silk_spent else "Silkward ready",15,tint,body,0.)
	var top: Vector2 = Vector2(minf(centre.x,width-(498. if game.touch else 340.)),40)
	_read(vault,top)
	if vault.rival>=0:
		var foe: RefCounted = vault.keepers[vault.rival]
		if vault.sunder>0. and vault.broken==vault.rival:
			_ink(Vector2(width-32,game.atlas.corner(self).end.y+23.),"Armor broken   %.1f" % vault.sunder,15,GOLD,body,1.)
		if game.below() and vault.crossing and foe.open>0.:
			_ribbon(top+Vector2(0,56),"Jaw open   ·   Strike now",21)
		elif foe.winding>0. and not (game.below() and vault.digging):
			var warning: String = "Move or guard"
			var ink := Color("ffb890")
			if game.weir.entered:
				warning = "Scales   ·   Move east or west" if foe.wide else "Scales   ·   Move north or south"
				if not foe.threatened(game.player.position):
					warning = "Clear of the scales"
					ink = ICE
			elif game.below():
				if vault.crossing:
					warning = "Stamp   ·   Retreat or guard" if foe.stamp else "Tusks   ·   Back away"
				elif vault.rival==1:
					warning = "Glass note   ·   Sidestep" if foe.note else "Chorus   ·   Back away"
				else:
					warning = "Second toll   ·   Back away" if foe.aftershock else "Hammer   ·   Move or guard"
				if not foe.threatened(game.player.position):
					warning = "Clear of the ford" if vault.crossing else "Outside the ring"
					ink = ICE
			var tell: String = warning+"   %.1f" % foe.winding
			var w := body.get_string_size(tell,HORIZONTAL_ALIGNMENT_LEFT,-1,21).x+54.
			_slip(Rect2(top+Vector2(-w*.5,37),Vector2(w,36)))
			_letter(top+Vector2(0,61),tell,21,BLACK if ink==ICE else RED,body)
	var pit: bool = game.below() and vault.digging
	if pit: _pack_warning(vault,top)
	var advice: bool = pit or (game.below() and vault.crossing) or vault.message.begins_with("Unable")
	if vault.duration>0. and (vault.rival<0 or vault.duration<1.7 or advice):
		_ribbon(Vector2(centre.x,198 if pit else 136),vault.message)
	_diamond(centre,4.,GOLD)
	var hint: String = "A   Attack      ·      X   Skill"
	if game.weir.entered and game.weir.nearby(game)>=0:
		hint = ("Use" if game.touch else "A" if game.pad else "E")+"   ·   Cut the net"
	elif game.below() and vault.near_shell(game.player.position):
		hint = "Use   ·   Take the river shell"
	elif game.below() and vault.quarry.leaf.visible and game.player.position.distance_to(LanternQuarry.ALTAR)<2.78:
		hint = "Use   ·   Take the Stoneleaf"
	elif game.below() and vault.bower.nearby(game):
		hint = "Use   ·   Ride to Amber Glen" if game.rite.bower else "Use   ·   Release chain and ride to Amber Glen"
	elif game.below() and game.player.position.distance_to(vault.LIFT)<2.8:
		hint = "Use   ·   Ride back to town      Quarry   ·   South"
	elif game.below() and vault.hall.near_bell(game.player.position):
		hint = "Use   ·   Ring the last bell"
	elif game.below() and game.player.position.distance_to(vault.HEART)<3.5 and not vault.hall.unlocked:
		hint = "Use   ·   Set both seals" if vault.seals==3 else "The Heart needs copper and glass"
	elif game.below() and game.player.position.z< -9. and vault.hall.unlocked:
		hint = "Approach the bell" if not vault.finished else "South to the crossing"
	elif party.guard>0.:
		hint = "Guard raised   %.1f" % party.guard
	elif not game.touch and not game.pad:
		hint = "E   Attack     ·     Space   Skill     ·     1–4   Attack by hero     ·     Shift + 1–4   Skill"
	if game.touch:
		hint = hint.replace("A   Attack      ·      X   Skill","Use   Attack    ·    Act   Skill")
	var stack := 0
	for condition: RefCounted in party.ailments:
		stack = maxi(stack,condition.active.size()+int(condition.steady>0.))
	_ribbon(Vector2(centre.x,height-149-stack*22),hint,17)
	for i: int in 4:
		var rect: Rect2 = _card(i)
		var middle: Vector2 = rect.get_center()
		draw_rect(rect.grow(3.),SHADOW)
		_piece(WOOD,rect)
		var statuses: RefCounted = party.ailments[i]
		var line := 0
		for effect: String in statuses.active:
			var kind: Dictionary = statuses.kinds[effect]
			var tag: String = "%s  %ds" % [kind.label,ceili(statuses.active[effect])]
			var badge := Rect2(rect.position.x,rect.position.y-31-line*22,rect.size.x,21)
			_piece(PAPER,badge)
			_diamond(badge.position+Vector2(10,10),5.,Color(kind.color))
			_letter(badge.get_center()+Vector2(4,5),tag,14,RED,body)
			line += 1
		if statuses.steady>0.:
			var badge := Rect2(rect.position.x,rect.position.y-31-line*22,rect.size.x,21)
			_piece(PAPER,badge)
			_letter(badge.get_center()+Vector2(0,5),"Steadied  %ds" % ceili(statuses.steady),14,BLACK,body)
		var job: Dictionary = party.catalogue[party.callings[i]]
		var ready: bool = party.ready_slot()==i
		if ready:
			draw_rect(rect.grow(-6),Color(job.color,.26))
			_diamond(middle-Vector2(0,51),7.,GOLD)
		if vault.healing[i]>0.:
			draw_rect(rect.grow(-6),Color(.14,.72,.44,vault.healing[i]*.55))
			for j: int in 5:
				_diamond(rect.position+Vector2(12+j*(rect.size.x-24.)/4.,-25.+vault.healing[i]*40.+8.*sin(j*3.)),5.,Color(ICE,vault.healing[i]))
		var narrow: bool = rect.size.x<175.
		var pw: float = 39. if narrow else 62.
		var face := Rect2(rect.position+Vector2(10,36 if narrow else 12),Vector2(pw,pw*47./38.))
		faces.draw(self,party,i,face)
		var left: float = face.end.x+8.
		var full: float = rect.end.x-left-10.
		var axis: float = left+full*.5
		var title: float = middle.x if narrow else axis
		var label: String = str(i+1)+"  "+party.names[i]
		var px: int = 15 if narrow else 16
		var available: float = rect.size.x-16 if narrow else full
		while px>9 and CAPS.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>available-6:
			px -= 1
		_stamp(Rect2(title-available*.5,rect.position.y+6,available,23))
		_letter(Vector2(title,rect.position.y+23),label,px,BLACK,CAPS)
		var hp: int = party.health[i]
		var cap: int = party.maximum[i]
		var bar_y: float = rect.position.y+(51 if game.touch else 34)
		var bar := Rect2(left,bar_y,full,7)
		_vial(bar,float(hp)/cap,false)
		if party.max_mana[i]>0:
			bar.position.y += 10
			bar.size = Vector2(full,4)
			_vial(bar,float(party.mana[i])/party.max_mana[i],true)
		# Notches remain visible without red-green discrimination.
		var notches: int = int(hp*2<=cap)+int(hp*4<=cap)
		for j: int in notches:
			var p := Vector2(left+5.+11.*j,bar_y)
			draw_colored_polygon(PackedVector2Array([p-Vector2(4,0),p+Vector2(4,0),p+Vector2(0,6)]),IVORY)
		if party.hurt[i]>0. and hp>0:
			draw_rect(rect.grow(-3),Color(1.,.32,.19,party.hurt[i]*2.),false,3.)
		var action_px: int = 12 if narrow else 14
		var longest: String = job.skill.act+"…" if job.skill.act.length()>job.attack.act.length() else job.attack.act+"…"
		while action_px>9 and body.get_string_size(longest,HORIZONTAL_ALIGNMENT_LEFT,-1,action_px).x>full+6:
			action_px -= 1
		if hp<=0:
			_ink(Vector2(axis,middle.y+24),"Fallen",action_px,DIM,body)
		elif party.dazed(i):
			_ink(Vector2(axis,middle.y+24),"Dazed",action_px,GOLD,body)
		elif party.delay[i]>0.:
			var status: String = party.actions[i].act+"…" if party.wind[i]>0. else "%.1f" % party.delay[i]
			_ink(Vector2(axis,middle.y+24),status,action_px,ICE,body)
		else:
			_ink(Vector2(axis,middle.y+(-5 if game.touch else 15)),job.attack.act,action_px,IVORY,body)
			_ink(Vector2(axis,middle.y+34),job.skill.act,action_px,ICE if party.mana[i]+party.bag.bonus(i,"focus")>=job.skill.cost else DIM,body)
	if game.touch:
		_touch_controls()
	if game.hit>0. and game.options.value.flash:
		draw_rect(Rect2(0,0,width,height),Color(.66,.035,.01,game.hit*.45))

func member_rect(i: int) -> Rect2:
	return Rect2(centre+Vector2(-395,-156+92*i),Vector2(255,81))

func job_rect(i: int) -> Rect2:
	return Rect2(centre+Vector2(-94+166*(i%3),-98+92*floori(i/3.)),Vector2(154,81))

func face_rect() -> Rect2:
	return Rect2(centre+Vector2(-94,221),Vector2(188,50))

func confirm_rect() -> Rect2:
	return Rect2(centre+Vector2(122,221),Vector2(272,50))

func back_rect() -> Rect2:
	return Rect2(centre+Vector2(-394,221),Vector2(255,50))

func prepare_name() -> void:
	edit.text = game.draft.names[game.editing]
	edit.show()

## A separate seal for each trade, drawn at the same scale as the text.
func _crest(p: Vector2, calling: String, color: Color) -> void:
	var shape: PackedVector2Array = PackedVector2Array()
	for v: Vector2 in [Vector2(-20,-20),Vector2(0,-24),Vector2(20,-20),Vector2(18,9),Vector2(0,24),Vector2(-18,9),Vector2(-20,-20)]:
		shape.append(v+p)
	draw_colored_polygon(shape,color.darkened(.36))
	draw_polyline(shape,GOLD,1.3,true)
	match calling:
		"warden":
			_diamond(p,15.,IVORY,false)
			_diamond(p,8.,GOLD)
		"hewer":
			draw_line(p+Vector2(-8,10),p+Vector2(7,-13),GOLD,3.,true)
			draw_colored_polygon(PackedVector2Array([p+Vector2(-7,-12),p+Vector2(7,-10),p+Vector2(13,1),p+Vector2(5,-3),p+Vector2(-10,-5)]),IVORY)
		"outrider":
			draw_arc(p+Vector2(-8,-2),15.,-1.3,1.3,18,IVORY,2.,true)
			draw_line(p+Vector2(-4,-16),p+Vector2(-4,12),GOLD,1.,true)
			draw_line(p+Vector2(-12,-2),p+Vector2(13,-2),GOLD,2.,true)
		"wayfarer":
			draw_circle(p,12.,IVORY,false,1.6,true)
			draw_line(p+Vector2(-6,11),p+Vector2(7,-14),GOLD,3.,true)
			_diamond(p,6.,IVORY)
		"tender":
			for i: int in 6:
				_diamond(p+Vector2.UP.rotated(i*TAU/6)*9,5.,IVORY)
			_diamond(p,6.,GOLD)
		"scrivener":
			for i: int in 8:
				draw_line(p+Vector2.UP.rotated(i*PI/4)*6,p+Vector2.UP.rotated(i*PI/4)*14,IVORY,1.5,true)
			draw_circle(p,4.,GOLD)

func _formation() -> void:
	var party: RefCounted = game.draft
	draw_rect(Rect2(0,0,width,height),Color(.02,.015,.04,.62))
	_panel(Rect2(centre-Vector2(420,293),Vector2(840,586)))
	_ink(centre-Vector2(0,241),"Rowan’s pupils" if game.pupil else "Silk Weir" if game.weir.inside(game) else "The Hunt" if game.field_draft else "The Four at the Bell",32,GOLD)
	_rule(centre-Vector2(0,222),258.)
	var hint: String = "Choose a hero and a calling. The front hero takes the first blow."
	if game.pad:
		hint = "D-pad up or down selects a hero. Left or right changes the calling."
	elif not game.touch:
		hint = "1–4   Select hero      ·      Left / Right   Calling      ·      N   Rename"
	_ink(centre-Vector2(0,188),hint,16,IVORY,body)
	for i: int in 4:
		var r: Rect2 = member_rect(i)
		var job: String = party.callings[i]
		_stroke(r,game.editing==i)
		faces.draw(self,party,i,Rect2(r.position+Vector2(7,6),Vector2(55,68)),true)
		var label: String = str(i+1)+"   "+party.names[i]
		var px: int = 18
		while px>10 and body.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>176:
			px -= 1
		_ink(r.position+Vector2(69,34),label,px,IVORY,body,0.)
		_ink(r.position+Vector2(69,59),job.capitalize(),16,GOLD,FACE,0.)
	_ink(centre+Vector2(-92,-128),"Name",18,GOLD,FACE,0.)
	edit.position = (centre+Vector2(-13,-158))*factor
	edit.scale = Vector2.ONE*factor
	edit.size = Vector2(405,40)
	var pick: String = party.callings[game.editing]
	for i: int in party.order.size():
		var job: String = party.order[i]
		var r: Rect2 = job_rect(i)
		var color: Color = Color(party.catalogue[job].color)
		_stroke(r,job==pick)
		_crest(r.position+Vector2(29,40),job,color)
		_ink(r.position+Vector2(58,46),job.capitalize(),15,IVORY,body,0.)
	var entry: Dictionary = party.catalogue[pick]
	_ink(centre+Vector2(-92,107),"%d health    ·    %d mana" % [party.maximum[game.editing],party.max_mana[game.editing]],18,GOLD,body,0.)
	_ink(centre+Vector2(-92,135),entry.role,16,IVORY,body,0.)
	var cost: String = "   (%d mana)" % entry.skill.cost if entry.skill.cost>0 else ""
	_ink(centre+Vector2(-92,164),"Attack   "+entry.attack.act+"       Skill   "+entry.skill.act+cost,16,ICE,body,0.)
	_ink(centre+Vector2(-92,194),"The first living hero takes the blow. Confirm to lock choices.",15,DIM,body,0.)
	_panel(back_rect())
	_panel(confirm_rect())
	_panel(face_rect())
	_action(face_rect(),"Next face","X" if game.pad else "F")
	_action(back_rect(),"Back","B" if game.pad else "Esc")
	_action(confirm_rect(),"Enter" if game.field_draft else "Descend","A" if game.pad else "Enter")
