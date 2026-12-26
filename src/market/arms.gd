## First-person weapons follow the committed hero through the release.
## A single presentation slot never changes the four independent combat clocks.
class_name LanternArms
extends LanternCraft

const BRONZE := Color("bd7539")
const GOLD := Color("ffc575")
const STEEL := Color("97b3cd")
const EDGE := Color("edf7fa")
const DARK := Color("273143")
const LEATHER := Color("6c3326")
const OAK := Color("af6334")
const ORIGIN := Vector3.ZERO
var camera: WardView
var holder := Node3D.new()
var sleeve := Node3D.new()
var models: Dictionary = {}
var selected: String = ""
var slot: int = -1
var effect: String = ""
var winding: float = 0.
var age: float = 0.
var lower := 0.
var released: bool = false
var material := ShaderMaterial.new()
var fire := ShaderMaterial.new()
var dart := Node3D.new()
var orb := Node3D.new()
var straps: Array[Node3D] = []

func _init(eye: WardView) -> void:
	camera = eye
	eye.add_child(holder)
	eye.add_child(sleeve)
	sleeve.visible = false
	super(holder)
	holder.visible = false
	material.shader = preload("res://src/market/enamel.gdshader")
	fire.shader = material.shader
	fire.set_shader_parameter("shine",1.)
	_sleeve()
	for job: String in ["warden","hewer","outrider","wayfarer","tender","scrivener"]:
		var model := Node3D.new()
		model.name = job
		holder.add_child(model)
		models[job] = model
		model.visible = false
		place(ORIGIN)
		match job:
			"warden": _shield()
			"hewer": _axe()
			"outrider": _bow(model)
			"wayfarer": _pike()
			"tender": _sling(model)
			"scrivener": _wand()
		if job!="warden": _glove()
		finish(model,_surface_style)

func _surface_style(key: String) -> ShaderMaterial:
	return fire if key=="light" else material

func _sleeve() -> void:
	# Local Y spans the distance to the elbow independently of the weapon angle.
	turn(ORIGIN,[0,.084,.085,.098,.25,.108,.41,.126,.75,.17,1.,.165],"arm",LEATHER,8)
	turn(ORIGIN,[.071,.124,.23,.123,.36,.15],"arm",DARK,8)
	for y: float in [.068,.235,.36]:
		var radius: float = .156 if y>.3 else .132
		turn(ORIGIN,[y,radius,y+.026,radius],"arm",GOLD,8)
	for i: int in 8:
		var theta: float = TAU*i/8.
		var v := Vector3(sin(theta),0,cos(theta))*.128
		box(v+Vector3.UP*.16,Vector3(.048,.038,.019),"arm",BRONZE,Basis(Vector3.UP,theta))
	finish(sleeve,_surface_style)

func _glove() -> void:
	box(Vector3(.043,0,.03),Vector3(.156,.196,.164),"arm",LEATHER)
	for i: int in 4:
		var at := Vector3(-.018,.085-i*.054,.084)
		box(at,Vector3(.149,.051,.092),"arm",DARK,Basis(Vector3.BACK,-.08))
		box(at+Vector3(0,.01,.046),Vector3(.115,.025,.013),"arm",BRONZE)
	beam(Vector3(.101,.033,.104),Vector3(-.025,.119,.101),.068,"arm",LEATHER)
	box(Vector3(-.027,.127,.106),Vector3(.07,.059,.067),"arm",GOLD)

func _shaft(h: float) -> void:
	turn(ORIGIN,[-.65,.042,h,.043,h+.01,.001],"arm",OAK,8)
	for y: float in [-.19,.15,h-.055]:
		turn(ORIGIN,[y,.056,y+.029,.056],"arm",GOLD,8)
	for i: int in 6:
		turn(ORIGIN,[.20+i*.032,.045,.22+i*.032,.047],"arm",LEATHER,8)

func _shield() -> void:
	var boss := Vector3(0,.16,.08)
	for i: int in 16:
		var a := Vector3(sin(i*PI/8.),cos(i*PI/8.),0)
		var b := Vector3(sin((i+1)*PI/8.),cos((i+1)*PI/8.),0)
		quad(boss+a*.06,boss+b*.06,boss+b*.445-Vector3.BACK*.13,boss+a*.445-Vector3.BACK*.13,"arm",Color("294670") if i%2 else Color("355f80"))
		beam(boss+a*.442-Vector3.BACK*.13,boss+b*.442-Vector3.BACK*.13,.047,"arm",GOLD)
		beam(boss+a*.378-Vector3.BACK*.101,boss+b*.378-Vector3.BACK*.101,.023,"arm",BRONZE)
		if i%2==0:
			beam(boss+a*.36-Vector3.BACK*.09,boss+a*.06,.023,"arm",GOLD)
			box(boss+a*.414-Vector3.BACK*.1,Vector3.ONE*.029,"arm",EDGE)
	box(boss,Vector3(.244,.244,.092),"arm",GOLD,Basis(Vector3.BACK,PI/4))
	box(boss+Vector3.BACK*.054,Vector3(.174,.174,.031),"arm",DARK,Basis(Vector3.BACK,PI/4))
	box(boss+Vector3.BACK*.077,Vector3(.101,.101,.032),"light",Color("80eaff"),Basis(Vector3.BACK,PI/4))

func _axe() -> void:
	_shaft(.79)
	turn(ORIGIN,[.49,.07,.74,.082,.81,.04,.89,.001],"arm",GOLD,8)
	# Faceted cutting edge and a swept counterweight.
	for j: int in 7:
		var a: float = (j-3.5)*.24
		var b: float = a+.24
		for side: int in [-1,1]:
			var v := Vector3(-cos(a),sin(a),0)
			var w := Vector3(-cos(b),sin(b),0)
			var hub := Vector3(.055,.614,0)
			var p := hub+Vector3.BACK*side*.043
			quad(p+v*.083,p+w*.083,p+w*.348,p+v*.348,"arm",STEEL)
			quad(p+v*.348,p+w*.348,hub+w*.419,hub+v*.419,"arm",EDGE)
			beam(p+v*.18,p+w*.18,.014,"arm",GOLD)
	beam(Vector3(0,.65,0),Vector3(.22,.71,0),.09,"arm",STEEL)
	box(Vector3(0,.64,0),Vector3.ONE*.136,"arm",DARK,Basis(Vector3.BACK,PI/4))
	box(Vector3(0,.64,.071),Vector3(.086,.086,.02),"light",Color("ef7343"),Basis(Vector3.BACK,PI/4))

func _pike() -> void:
	_shaft(.65)
	turn(ORIGIN,[.5,.067,.65,.057,.69,.131,.81,.085,1.14,.001],"arm",STEEL,6,.47)
	turn(ORIGIN,[.49,.079,.55,.079,.57,.066],"arm",GOLD,8)
	beam(Vector3(0,.64,.044),Vector3(0,1.1,.008),.022,"arm",GOLD)
	for i: int in 2:
		var tip := Vector3(-.14,.42-i*.073,.04)
		beam(Vector3.UP*.52,tip,.059,"arm",Color("ad3730"))
		beam(tip,tip+Vector3(-.061,-.106,.02),.043,"arm",Color("d36142"))

func _wand() -> void:
	_shaft(.55)
	var center := Vector3.UP*.7
	for i: int in 12:
		var a := Vector3(sin(i*PI/6),cos(i*PI/6),0)
		var b := Vector3(sin((i+1)*PI/6),cos((i+1)*PI/6),0)
		beam(center+a*.203,center+b*.203,.032,"arm",GOLD)
		if i%3==0:
			beam(center+a*.167,center+a*.245,.062,"arm",BRONZE)
			box(center+a*.263,Vector3.ONE*.043,"light",Color("ff954e"))
	turn(center,[-.158,.001,0,.104,.158,.001],"light",Color("ffae50"),5)
	turn(center,[-.082,.001,0,.115,.08,.001],"light",Color("fffcc1"),5)

func _bow(model: Node3D) -> void:
	for s: int in [-1,1]:
		var end := Vector3(0,.86*s,.19)
		beam(Vector3.ZERO,Vector3(0,.39*s,-.106),.073,"arm",LEATHER)
		beam(Vector3(0,.39*s,-.106),Vector3(0,.67*s,-.012),.052,"arm",OAK)
		beam(Vector3(0,.67*s,-.012),end,.036,"arm",GOLD)
		beam(end,end+Vector3(0,.09*s,-.03),.023,"arm",OAK)
		beam(Vector3(0,.29*s,-.079),Vector3(0,.35*s,-.096),.085,"arm",GOLD)
		finish(model,_surface_style)
		var string := Node3D.new()
		straps.append(string)
		model.add_child(string)
		string.position = end
		box(Vector3.UP*.5,Vector3(.009,1.,.009),"arm",EDGE)
		finish(string,_surface_style)
	model.add_child(dart)
	beam(Vector3.ZERO,Vector3.FORWARD*.94,.022,"arm",OAK)
	beam(Vector3.FORWARD*.92,Vector3.FORWARD*1.03,.044,"arm",STEEL)
	for s: int in [-1,1]:
		beam(Vector3(.038*s,0,0),Vector3(0,0,-.17),.025,"arm",Color("e27b44"))
	finish(dart,_surface_style)

func _sling(model: Node3D) -> void:
	_shaft(.44)
	model.add_child(orb)
	orb.position = Vector3.UP*.43
	for s: int in [-1,1]:
		beam(Vector3(s*.024,0,0),Vector3(s*.118,.3,0),.018,"arm",GOLD)
		beam(Vector3(s*.118,.3,0),Vector3(0,.38,0),.046,"arm",LEATHER)
	turn(Vector3.UP*.32,[-.123,.001,-.04,.105,.04,.105,.14,.001],"light",Color("75efc3"),7)
	finish(orb,_surface_style)

func commit(company: RefCounted, who: int) -> void:
	slot = who
	effect = company.actions[who].effect
	winding = company.wind[who]
	age = 0.
	released = false
	_select(company.callings[who])

func _select(job: String) -> void:
	if selected==job: return
	if selected!="": models[selected].visible = false
	selected = job
	models[job].visible = true

func stow() -> void:
	holder.visible = false
	sleeve.visible = false
	slot = -1
	released = false
	effect = ""

# Sample the same lamps as the room once at the bearer’s position.
func _light_gear(game: Node) -> void:
	var room: LanternWard = game.vault if game.below() else game.ward
	var lamps := room.active_lights if room.light_count>20 else room.lights
	var warmth := 0.
	var chill := 0.
	for lamp: Vector4 in lamps:
		if lamp.w==0.: continue
		var d := camera.global_position.distance_squared_to(Vector3(lamp.x,lamp.y,lamp.z))
		var intensity := lamp.w*maxf(0.,1.-d*.024)/(3.4+d*2.85)
		warmth += maxf(0.,intensity)
		chill += maxf(0.,-intensity)
	var light := Vector3(.38,.47,.54)
	light += Vector3(.39,.21,.08)*(minf(warmth,.85)+(0. if game.below() else game.day))
	light += Vector3(.07,.18,.23)*minf(chill,1.)
	material.set_shader_parameter("ambient",light)

func tick(game: Node, dt: float) -> void:
	if not game.fighting():
		if holder.visible or slot>=0: stow()
		return
	_light_gear(game)
	var party: RefCounted = game.encounter().company
	holder.visible = true
	sleeve.visible = true
	if slot>=0:
		age += dt
		if party.health[slot]<=0 or party.delay[slot]<=0. or party.dazed(slot):
			slot = -1
		elif party.wind[slot]<=0.:
			if not released:
				age = 0.
				released = true
			if age>.32 and (effect!="guard" or party.guard<=0.):
				slot = -1
	if slot<0:
		var ready: int = party.ready_slot()
		if ready<0:
			holder.visible = false
			sleeve.visible = false
			return
		_select(party.callings[ready])
	var viewport: Vector2 = camera.get_viewport().get_visible_rect().size
	var ratio: float = viewport.x/maxf(1.,viewport.y)
	var scale_factor: float = minf(1.,ratio/1.53)
	var charge: float = 0.
	var swing: float = 0.
	var guard: bool = slot>=0 and effect=="guard"
	if slot>=0:
		if released:
			swing = 1.-smoothstep(.06,.32,age) if not guard else 1.
		else:
			var u: float = 1.-party.wind[slot]/maxf(.001,winding)
			swing = smoothstep(.62,1.,u) if selected!="outrider" else 0.
			charge = smoothstep(0.,.61,u)*(1.-swing)
	var breath: float = sin(game.time*2.)*.002+sin(game.bob)*.004
	var at := Vector3(.093*ratio,-.090+breath,-.24)
	var rot := Vector3(-.29,.34,.19)
	match selected:
		"warden":
			at.y += .017+.038*swing
			at.x -= swing*(.067 if guard else .128)
			at.z += (.019 if guard else -.083)*swing
			rot = Vector3(-.14,.18-.21*swing,.05+.25*charge)
		"hewer":
			rot.z += -.55*charge+1.06*swing
			rot.x -= .41*swing
			at.x -= .058*swing
			at.y += .026*charge+.048*swing
		"wayfarer":
			rot.z = .85+.2*swing
			rot.x = -.62-.48*swing
			at.x -= .063*swing
			at.z += .035*charge-.068*swing
			at.y += .026*swing
		"outrider":
			at.x -= .05*charge
			at.y += .044+.022*charge
			rot = Vector3(-.06,.29,.12-.25*charge+.19*swing)
			_draw_bow(charge,slot>=0 and released)
		"tender":
			orb.rotation.x = charge*TAU*.87-swing*1.6
			rot.z += .53*swing
			at.x -= .059*swing
			at.y += .036*charge
		"scrivener":
			rot.z += .6*swing-.26*charge
			rot.x += .27*charge-.43*swing
			at.x -= .058*swing
			at.y += .036*charge+.015*swing
	if game.touch:
		at.x *= .84
		at.y += .027
		scale_factor *= .82
	# Keep the small quarry attacker in sight past the rim of the shield.
	var close := false
	if game.below() and game.vault.digging:
		var mob: RefCounted = game.vault.pack[0]
		close = mob.hp>0 and game.player.position.distance_to(mob.root.position)<3.5
	lower = move_toward(lower,1. if close and slot<0 else 0.,dt*7.)
	at.x += lower*.043*ratio
	at.y -= lower*.037
	# Keep the hand at the same screen location as the vertical FOV changes.
	var projection := tan(deg_to_rad(camera.fov)*.5)/tan(deg_to_rad(34.))
	at.x *= projection
	at.y *= projection
	scale_factor *= projection
	holder.transform = Transform3D(Basis.from_euler(rot).scaled(Vector3.ONE*.157*scale_factor),at)

	var wrist: Vector3 = holder.transform*Vector3(.064,-.048,.033)
	if selected=="warden":
		wrist = holder.transform*Vector3(.13,-.12,-.16)
	var reach := Vector3(.19*ratio*projection,-.26*projection,-.13)-wrist
	var width: float = .157*scale_factor
	var z: Vector3 = Vector3.RIGHT.cross(reach).normalized()
	sleeve.transform = Transform3D(Basis(reach.normalized().cross(z)*width,reach,z*width),wrist)

func _draw_bow(charge: float, loose: bool) -> void:
	dart.visible = not loose
	dart.position = Vector3(-.042,.16,.28+.36*charge)
	for i: int in 2:
		var strand: Node3D = straps[i]
		var y: Vector3 = dart.position-strand.position
		var z: Vector3 = Vector3.RIGHT.cross(y).normalized()
		strand.basis = Basis(y.normalized().cross(z),y,z)
