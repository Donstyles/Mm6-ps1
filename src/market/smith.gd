## Tarn works facing local +Z, on the other side of the square from Sable.
class_name LanternSmith
extends LanternCraft

const CLAY := Color("9c5437")
const UMBER := Color("512922")
const IRON := Color("313641")
const COPPER := Color("a9562c")
const LINEN := Color("cab892")
const HAIR := Color("928e82")
const WAX := Color("ffcb69")
const GLASS := Color("388386")
const GREEN := Color("225053")
const FIRE := Color("ff761c")
var head := Node3D.new()
var arm := Node3D.new()
var sparks := Node3D.new()
var bench := Node3D.new()
var target: Vector3
var active := false

func _init(parent: Node3D, at: Transform3D, mat: Callable) -> void:
	super(bench)
	parent.add_child(bench)
	bench.transform = at
	target = at*Vector3(0,1.52,-.38)
	_equipment()
	finish(bench,mat)
	place(Vector3(0,0,-.418))
	turn(Vector3.ZERO,[0,.28,.84,.268,1.02,.282,1.233,.389,1.36,.349,1.436,.102],"flat",GREEN,12,.73)
	turn(Vector3.ZERO,[1.34,.116,1.54,.12],"flat",CLAY,9)
	turn(Vector3.ZERO,[.91,.307,1.02,.309],"flat",UMBER,12,.762)
	box(Vector3(0,1.226,.267),Vector3(.423,.456,.063),"flat",UMBER)
	for s: int in [-1,1]:
		var shoulder := Vector3(s*.326,1.321,.014)
		beam(Vector3(s*.201,1.406,-.16),Vector3(s*.155,1.348,.299),.061,"flat",COPPER)
		box(Vector3(s*.15,1.286,.303),Vector3(.061,.098,.03),"flat",COPPER)
		box(Vector3(s*.15,1.287,.33),Vector3.ONE*.033,"flat",WAX)
		turn(shoulder,[-.159,.103,-.042,.149,.069,.136,.099,.034],"flat",LINEN,10)
		beam(shoulder,Vector3(s*.399,1.16,.272),.174,"flat",LINEN)
	# Tongs, leather gloves and a heated blank.
	beam(Vector3(.399,1.16,.272),Vector3(.286,1.39,.616),.142,"flat",CLAY)
	beam(Vector3(.345,1.258,.42),Vector3(.259,1.386,.657),.163,"flat",UMBER)
	for side: int in [-1,1]:
		var t := Vector3(.316,1.386,.661+.044*side)
		beam(t,Vector3(-.216,1.367,.814-.041*side),.023,"flat",IRON)
	finish(bench,mat)
	place(Vector3.ZERO)
	bench.add_child(head)
	head.position = Vector3(0,1.438,-.421)
	_face()
	finish(head,mat)
	bench.add_child(arm)
	arm.position = Vector3(-.399,1.16,-.146)
	beam(Vector3.ZERO,Vector3(.069,.329,.262),.151,"flat",CLAY)
	beam(Vector3(.052,.227,.162),Vector3(.087,.386,.292),.167,"flat",UMBER)
	beam(Vector3(.054,.206,.15),Vector3(.058,.252,.183),.171,"flat",COPPER)
	var fist := Vector3(.086,.346,.281)
	for k: int in 4:
		box(fist+Vector3(.054,.076-k*.039,.071),Vector3(.117,.032,.066),"flat",COPPER)
	var crown := Vector3(.126,.388,.614)
	beam(fist-Vector3(.064,.046,.16),crown,.054,"timber")
	box(crown,Vector3(.171,.224,.151),"flat",IRON)
	box(crown-Vector3.UP*.113,Vector3(.187,.039,.159),"flat",HAIR)
	box(crown,Vector3(.179,.053,.155),"flat",COPPER)
	finish(arm,mat)
	bench.add_child(sparks)
	for i: int in 17:
		var p := Vector3(rng.randf_range(-.34,.34),rng.randf_range(.07,.49),rng.randf_range(-.28,.21))
		beam(p,p*1.14,.015,"emit",WAX if i%2 else FIRE)
	finish(sparks,mat)
	sparks.position = Vector3(-.266,1.36,.41)
	sparks.visible = false

func _face() -> void:
	turn(Vector3.ZERO,[0,.06,.062,.105,.148,.156,.295,.144,.362,.105,.399,.011],"flat",CLAY,14,.91)
	turn(Vector3(0,.01,.044),[-.196,.012,-.093,.079,.041,.148,.142,.144],"flat",HAIR,10,1.06)
	for j: int in range(-4,5):
		var u := float(j)/4.
		var a := Vector3(u*.118,.076,.172-.05*absf(u))
		var b := Vector3(u*.066,-.153+.094*absf(u),.129-.03*absf(u))
		beam(a,b,.032,"flat",LINEN if j%2 else HAIR)
	beam(Vector3(0,-.131,.134),Vector3(0,-.096,.143),.074,"flat",WAX)
	turn(Vector3(0,.174,.133),[-.059,.028,.004,.033,.066,.005],"flat",CLAY,8,1.94)
	turn(Vector3.ZERO,[.247,.167,.314,.161,.37,.11,.41,.002],"flat",HAIR,12)
	turn(Vector3.ZERO,[.285,.176,.318,.176],"flat",UMBER,12)
	for s: int in [-1,1]:
		turn(Vector3(.156*s,.181,.009),[-.063,.01,0,.033,.061,.006],"flat",CLAY,8)
		var eye := Vector3(s*.064,.211,.12)
		box(eye,Vector3(.064,.022,.031),"flat",LINEN)
		box(eye+Vector3(0,0,.021),Vector3(.023,.026,.008),"flat",IRON)
		beam(eye+Vector3(-s*.041,.031,.013),eye+Vector3(s*.062,.043,-.021),.037,"flat",LINEN)
		beam(Vector3(0,.117,.18),Vector3(s*.113,.058,.191),.046,"flat",LINEN)
		# Thick green glass pushed up on the crown.
		var lens := Vector3(.074*s,.302,.163)
		for j: int in 10:
			var a := TAU*j/10.
			var b := TAU*(j+1)/10.
			beam(lens+Vector3(cos(a),sin(a),0)*.057,lens+Vector3(cos(b),sin(b),0)*.057,.022,"flat",WAX)
		box(lens,Vector3(.087,.087,.033),"flat",GLASS)
		box(lens+Vector3(.017,.019,.019),Vector3(.02,.012,.007),"emit",LINEN)

func _equipment() -> void:
	var p := Vector3(-.254,1.153,.402)
	box(p+Vector3.UP*.04,Vector3(.536,.086,.34),"flat",IRON)
	box(p+Vector3.UP*.104,Vector3(.316,.14,.302),"flat",IRON)
	box(p+Vector3.UP*.18,Vector3(.621,.08,.314),"flat",HAIR)
	box(p+Vector3.UP*.219,Vector3(.426,.047,.089),"emit",FIRE)
	for i: int in 8:
		var tip := Vector3(-1.25+.358*i,1.724,-.827)
		var blade := .381+.34*sin(i*.88)*sin(i*.88)
		box(tip,Vector3(.128,blade,.047),"flat",HAIR)
		box(tip+Vector3(.048,0,.031),Vector3(.016,blade,.012),"flat",LINEN)
		box(tip-Vector3.UP*blade*.5,Vector3(.25,.041,.082),"flat",WAX)
		box(tip-Vector3.UP*(blade*.5+.106),Vector3(.06,.206,.071),"flat",UMBER)
	turn(Vector3(-.926,1.156,.421),[0,.162,.09,.181,.19,.276,.23,.27],"flat",IRON,10)
	for i: int in 24:
		var v := Vector3(-.926+rng.randf_range(-.161,.161),1.365,.421+rng.randf_range(-.146,.146))
		turn(v,[-.039,.061,.03,.063,.055,.014],"emit" if i%3 else "flat",FIRE if i%3 else IRON,6)
	for i: int in 5:
		box(Vector3(.824,1.2+.087*i,.473),Vector3(.426,.079,.186),"flat",COPPER if i%2 else HAIR,Basis(Vector3.UP,.27*i))

func work(game: Node, time: float) -> void:
	var eye: Vector3 = game.eye.global_position
	if eye.distance_squared_to(target)>400.: return
	var v := bench.to_local(eye)-head.position
	var talking := v.z>0. and v.length()<3.
	var phase := fmod(time,2.4)
	head.rotation.y = clampf(atan2(v.x,v.z),-.7,.7) if talking else -.18
	head.rotation.x = -.019 if talking else .31+.054*sin(time*4.)
	var effort := smoothstep(.31,1.13,phase)*(1.-smoothstep(1.13,1.45,phase))
	arm.rotation.x = .06-1.01*effort if not talking else .06
	var striking := not talking and phase>=1.43 and phase<1.73
	if striking and not active:
		game._sound("anvil",-18.-v.length()*1.79).pitch_scale = 1.63
	active = striking
	sparks.visible = striking
	if striking:
		sparks.scale = Vector3.ONE*(.09+(phase-1.43)*3.56)
		sparks.position.y = 1.42-4.1*(phase-1.43)*(phase-1.43)
