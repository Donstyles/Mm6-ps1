## A burial-ground warden. It drifts through grave markers, but never leaves the yard.
extends "res://src/market/craft.gd"

var puppet: Node3D
var home: Vector3
var stagger: float = 0.
var respite: float = 0.
var winding: float = 0.
var awake: bool = false

func _init(parent: Node3D, at: Vector3, finish_for: Callable) -> void:
	puppet = Node3D.new()
	parent.add_child(puppet)
	super(puppet)
	home = at + Vector3(1.,-.27,2.)
	puppet.position = home
	var soot: Color = Color(.085,.096,.16)
	var eyes: Color = Color(.18,.93,1.)
	turn(Vector3.ZERO,[-.67,.42,-.22,.25,.32,.38,.55,.18,.75,.22,.94,.13,1.05,.001],"flat",soot,10,.78)
	turn(Vector3.ZERO,[.3,.46,.39,.45,.54,.22],"flat",Color(.17,.28,.35),10,.83)
	box(Vector3(0,.68,.144),Vector3(.228,.251,.09),"flat",Color.BLACK)
	for side: int in [-1,1]:
		var arm: Vector3 = Vector3(side*.39,.34,0)
		var hand: Vector3 = Vector3(side*.51,.08,.54)
		beam(arm,hand,.17,"flat",soot)
		beam(hand,hand+Vector3.UP*.17,.08,"emit",eyes)
		box(Vector3(side*.055,.72,.197),Vector3(.047,.022,.03),"emit",eyes)
		beam(Vector3(side*.08,.84,0),Vector3(side*.24,1.3,-.13),.048,"flat",Color(.42,.46,.48))
	for i: int in 10:
		var v: Vector3 = Vector3(cos(i*TAU/10.),0,sin(i*TAU/10.))
		beam(v*.28,v*.43-Vector3.UP*rng.randf_range(.68,1.17),.106,"flat",soot)
	finish(puppet,finish_for)

func reset() -> void:
	puppet.position = home
	puppet.rotation = Vector3.ZERO
	stagger = 0.
	respite = 0.
	winding = 0.
	awake = false

func repel(eye: Vector3) -> bool:
	if not awake or not puppet.visible or puppet.position.distance_to(eye)>6.5:
		return false
	var away: Vector3 = puppet.position-eye
	away.y = 0.
	puppet.position += away.normalized()*2.9
	stagger = 3.8
	winding = 0.
	return true

func tick(delta: float, eye: Vector3, banished: bool, time: float, peaceful: bool) -> bool:
	puppet.visible = not banished
	awake = not peaceful and not banished and eye.distance_to(home)<10.
	if banished:
		return false
	respite = maxf(0.,respite-delta)
	stagger = maxf(0.,stagger-delta)
	var target: Vector3 = eye if awake else home+Vector3(sin(time)*1.8,0,cos(time*.72))
	var offset: Vector3 = target-puppet.position
	offset.y = 0.
	puppet.rotation.y = atan2(offset.x,offset.z)
	puppet.position.y = lerpf(puppet.position.y,target.y-.37+.12*sin(time*3.),minf(1.,delta*5.))
	puppet.rotation.z = .28*sin(time*11.) if stagger>0 else 0.
	if stagger>0.:
		return false
	if not awake or offset.length()>1.32 or respite>0:
		winding = 0.
		if offset.length()>.98:
			puppet.position += offset.normalized()*minf(offset.length(),delta*(2.5 if awake else .85))
		return false
	winding += delta
	if winding < .68:
		return false
	winding = 0.
	respite = 1.6
	return true
