## Rowan moves between two editable markers. The terrace gains collision when the school opens.
class_name LanternRowan
extends LanternCraft

const GOLD: Color = LanternWard.GOLD
const BARK: Color = Color("efe6ce")
const EMBER: Color = Color("ffb657")
const BLUE: Color = Color("20565c")
var actor := Node3D.new()
var pavilion := Node3D.new()
var book := Node3D.new()
var glen: Transform3D
var town: Transform3D
var lamp: int
var ward: LanternWard
var settled: bool = false

func _init(parent: Node3D, lights: LanternWard, origin: Transform3D, destination: Transform3D) -> void:
	ward = lights
	glen = origin
	town = destination
	parent.add_child(actor)
	parent.add_child(pavilion)
	pavilion.transform = town
	super(actor)
	_model()
	finish(actor,ward._material)
	actor.add_child(book)
	_pages()
	finish(book,ward._material)
	body = StaticBody3D.new()
	pavilion.add_child(body)
	_school()
	finish(pavilion,ward._material)
	lamp = ward._light(town*Vector3(0,2.1,1.3),0.)
	move_in(false)

func move_in(arrived: bool) -> void:
	settled = arrived
	actor.transform = town if arrived else glen
	pavilion.visible = arrived
	body.collision_layer = 1 if arrived else 0
	ward.lights[lamp].w = 11. if arrived else 0.
	ward.light_origin = Vector3.INF

func follow(eye: Vector3, time: float, dt: float) -> void:
	if actor.position.distance_squared_to(eye)>360.: return
	var offset: Vector3 = (town if settled else glen).affine_inverse()*eye
	var yaw: float = clampf(atan2(offset.x,maxf(offset.z,.1)),-.62,.62)
	var home: float = (town if settled else glen).basis.get_euler().y
	actor.rotation.y = lerp_angle(actor.rotation.y,home+yaw,1.-exp(-dt*5.))
	book.position.y = .012*sin(time*2.7)

func _model() -> void:
	var cloak: Color = Color("316566")
	var dusk: Color = Color("21202b")
	var p: Vector3 = Vector3.ZERO
	wall(Vector3.UP*.87,Vector3(.66,1.8,.66))
	turn(p,[0.,.39,.14,.42,1.,.24,1.29,.37,1.46,.22],"flat",cloak,12,.81)
	turn(p,[.1,.425,.145,.425],"flat",GOLD,12,.81)
	turn(p,[.86,.31,.98,.305],"timber",Color.WHITE,10,.81)
	turn(p,[1.34,.22,1.55,.29,1.82,.22,1.98,.04],"flat",cloak,10)
	turn(Vector3(0,1.57,.14),[-.19,.13,0,.196,.146,.11,.17,.01],"flat",dusk,10)
	for s: int in [-1,1]:
		var shoulder: Vector3 = Vector3(.3*s,1.32,0)
		var elbow: Vector3 = Vector3(.38*s,1.02,.08)
		var hand: Vector3 = Vector3(.25*s,1.13,.37)
		beam(shoulder,elbow,.2,"flat",cloak)
		beam(elbow,hand,.17,"flat",cloak)
		beam(elbow.lerp(hand,.75),hand,.18,"flat",GOLD)
		beam(shoulder,Vector3(0,1.12,.28),.033,"flat",GOLD)
		box(Vector3(.073*s,1.6,.309),Vector3(.061,.019,.018),"emit",EMBER)
		beam(Vector3(.17*s,1.7,.1),Vector3(.42*s,1.97,-.08),.048,"flat",GOLD)
		beam(Vector3(.33*s,1.88,0),Vector3(.32*s,2.1,0),.029,"flat",GOLD)
		for j: int in 3:
			var palm: Vector3 = Vector3((.185+j*.032)*s,1.098,.524)
			beam(palm,palm+Vector3(0,.067,.033),.022,"flat",BARK)
		var pin := Vector3(.235*s,1.34,.174)
		box(pin,Vector3(.095,.095,.023),"flat",GOLD,Basis(Vector3.BACK,PI/4))
		box(pin+Vector3.BACK*.016,Vector3(.054,.054,.021),"emit",EMBER,Basis(Vector3.BACK,PI/4))
		beam(Vector3(.28*s,.2,.26),Vector3(.163*s,.88,.189),.019,"flat",GOLD)
		beam(Vector3(.163*s,.88,.189),Vector3(.176*s,1.1,.207),.019,"flat",GOLD)
		for j: int in 3:
			var horn: Vector3 = Vector3(.19*s,1.73,.1).lerp(Vector3(.41*s,1.97,-.08),.18+j*.27)
			beam(horn,horn+Vector3(.08*s,.14,.08),.022,"flat",GOLD)
	turn(Vector3.ZERO,[1.34,.249,1.4,.28,1.46,.232],"flat",BLUE,12)
	box(Vector3(0,1.27,.295),Vector3(.118,.118,.032),"flat",GOLD,Basis(Vector3.BACK,PI/4))

func _pages() -> void:
	for s: int in [-1,1]:
		box(Vector3(.15*s,1.13,.41),Vector3(.315,.069,.29),"timber",Color.WHITE,Basis(Vector3.BACK,s*.26))
		box(Vector3(.15*s,1.166,.41),Vector3(.309,.023,.278),"flat",BARK,Basis(Vector3.BACK,s*.26))
		for i: int in 5:
			var p := Vector3(.15*s,1.18,.32+i*.037)
			beam(p-Vector3(.1,.026*s,0),p+Vector3(.1,.026*s,0),.006,"flat",LanternWard.BLACK)

func _school() -> void:
	# Sunk foundation and a low, woven practice mat facing the stair landing.
	box(Vector3(0,-.415,0),Vector3(3.55,.8,1.92),"dressed")
	wall(Vector3(0,-.415,0),Vector3(3.55,.8,1.92))
	box(Vector3(0,-.006,0),Vector3(3.41,.016,1.83),"cloth_woad")
	for s: int in [-1,1]:
		for z: float in [.68,.76]:
			box(Vector3(0,.006,z*s),Vector3(3.36,.008,.025),"flat",GOLD)
		var post := Vector3(s*1.59,0,-.62)
		beam(post,post+Vector3.UP*3.23,.155)
		wall(post+Vector3.UP*1.54,Vector3(.18,3.1,.18))
		beam(post+Vector3.UP*2.04,post+Vector3(-s*.65,2.82,0),.106)
		for height: float in [.23,2.19,2.72,3.16]:
			box(post+Vector3.UP*height,Vector3(.18,.072,.18),"flat",GOLD)
		# Sloping canopy with a carved gable, brass finials and lanterns.
		var eave := Vector3(1.95*s,2.72,1.21)
		var peak := Vector3(0,3.59,1.21)
		beam(eave,peak,.14)
		beam(eave,eave+Vector3.FORWARD*2.3,.14)
		for i: int in 8:
			var a: Vector3 = peak.lerp(eave,i/8.)
			var b: Vector3 = peak.lerp(eave,(i+1)/8.)
			var slope := Basis(Vector3.BACK,-s*.42)
			box((a+b)*.5+Vector3(0,.05,-1.15),Vector3(.273,.077,2.31),"cloth_woad" if i%2==0 else "flat",BLUE.lightened(.18) if i%2 else Color.WHITE,slope)
			box(b+Vector3(0,.101,-1.15),Vector3(.024,.024,2.31),"flat",LanternWard.BRASS,slope)
		var lamp_at := eave+Vector3(-.25*s,-.6,-.21)
		beam(lamp_at,lamp_at+Vector3.UP*.66,.024,"flat",LanternWard.BLACK)
		turn(lamp_at,[-.17,.085,-.1,.166,.11,.166,.17,.085],"emit",EMBER,8)
		for t: int in [-1,1]:
			turn(lamp_at+Vector3.UP*.17*t,[-.05,.14,.04,.14,.045,0.],"flat",LanternWard.BRASS,8)
		for i: int in 4:
			var edge := Vector3(sin(i*PI*.5),0,cos(i*PI*.5))*.164
			beam(lamp_at+edge+Vector3.UP*.124,lamp_at+edge-Vector3.UP*.124,.02,"flat",LanternWard.BLACK)
		# Training swords, in pairs beside the reading stand.
		var rack := Vector3(1.11*s,0,.03)
		box(rack+Vector3.UP*.154,Vector3(.76,.29,.49),"timber")
		wall(rack+Vector3.UP*.7,Vector3(.74,1.38,.49))
		for j: int in [-1,1]:
			var hilt := rack+Vector3(j*.2,1.26,.034)
			beam(rack+Vector3.UP*.23,hilt,.09,"timber",BARK)
			beam(hilt-Vector3.RIGHT*.164,hilt+Vector3.RIGHT*.164,.05,"flat",GOLD)
			beam(hilt,hilt+Vector3.UP*.3,.058,"flat",LanternWard.RED)
			turn(hilt+Vector3.UP*.3,[0,.06,.065,.044,.086,0.],"flat",GOLD,6)
	beam(Vector3(-2,2.74,1.18),Vector3(2,2.74,1.18),.13)
	beam(Vector3(-1.85,2.8,-.62),Vector3(1.85,2.8,-.62),.13)
	box(Vector3(0,1.54,-.74),Vector3(2.94,2.46,.048),"cloth_woad")
	wall(Vector3(0,1.54,-.74),Vector3(2.94,2.46,.048))
	for s: int in [-1,1]:
		beam(Vector3(0,2.1,-.69),Vector3(.75*s,2.6,-.69),.045,"flat",GOLD)
		beam(Vector3(.75*s,2.6,-.69),Vector3(1.35*s,1.1,-.69),.045,"flat",GOLD)
		beam(Vector3(0,2.9,1.18),Vector3(s*.36,3.12,1.18),.05,"flat",GOLD)
	box(Vector3(0,2.93,1.18),Vector3(.34,.34,.15),"flat",GOLD,Basis(Vector3.BACK,PI/4))
	box(Vector3(0,2.93,1.27),Vector3(.21,.21,.03),"flat",BLUE,Basis(Vector3.BACK,PI/4))
