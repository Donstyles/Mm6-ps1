## The atlas is the project's 1080p reference sheet. Use only the painted
## 38 by 47 plate cuts, never the gap or printed captions.
class_name LanternPortraits
extends RefCounted

const SHEET: Texture2D = preload("res://src/market/art/portraits.png")
const CELL := Vector2(114,141)
const STEP := Vector2(120,161)
enum Pose { REST, ACTING, HURT, AILING, WEAK, ADDLED, ASLEEP, BATTERED, DOWN, LEFT, RIGHT, BLINK, SHIFT }
const GLANCES := [Pose.LEFT,Pose.RIGHT,Pose.SHIFT]
var clocks: Array[Idle] = []

class Idle:
	var rng := RandomNumberGenerator.new()
	var pose: int = Pose.REST
	var remaining: float = 0.
	var blink: float
	var glance: float
	var resting: bool = false

	func _init(slot: int) -> void:
		rng.seed = slot+1

	func tick(dt: float, state: int) -> void:
		if state!=Pose.REST:
			resting = false
			pose = state
			return
		if not resting:
			resting = true
			pose = Pose.REST
			blink = rng.randf_range(3.,7.)
			glance = rng.randf_range(8.,20.)
		blink -= dt
		glance -= dt
		if pose!=Pose.REST:
			remaining -= dt
			if remaining>0.: return
			if pose==Pose.BLINK: blink = rng.randf_range(3.,7.)
			else: glance = rng.randf_range(8.,20.)
			pose = Pose.REST
		if blink<=0.:
			pose = Pose.BLINK
			remaining = .12
		elif glance<=0.:
			pose = GLANCES[rng.randi_range(0,2)]
			remaining = .9

func _init() -> void:
	for i: int in 4: clocks.append(Idle.new(i))

func state(party: RefCounted, i: int) -> int:
	if party.health[i]<=0: return Pose.DOWN
	if party.hurt[i]>0.: return Pose.HURT
	if party.dazed(i): return Pose.ADDLED
	if party.wind[i]>0.: return Pose.ACTING
	if "poisoned" in party.ailments[i].active: return Pose.AILING
	if "hobbled" in party.ailments[i].active: return Pose.WEAK
	if party.health[i]*4<=party.maximum[i]: return Pose.BATTERED
	return Pose.REST

func tick(game: Node, dt: float) -> void:
	if not game.fighting():
		for clock: Idle in clocks: clock.resting = false
		return
	var party: RefCounted = game.encounter().company
	for i: int in 4: clocks[i].tick(dt,state(party,i))

func draw(h: Control, party: RefCounted, i: int, r: Rect2, preview: bool = false) -> void:
	var pose: int = Pose.REST if preview else clocks[i].pose
	var row: int = party.FACES.find(party.faces[i])
	var source := Rect2(Vector2(6,6)+Vector2(pose,row)*STEP,CELL)
	h.draw_texture_rect_region(SHEET,r,source)
	var edge := Color("95806a") if pose!=Pose.HURT else Color("ff7750")
	h.draw_rect(r,edge,false,1.)
	for corner: Vector2 in [Vector2(1,1),Vector2(-1,1),Vector2(1,-1),Vector2(-1,-1)]:
		var v: Vector2 = r.get_center()-corner*r.size*.5
		var a: Vector2 = v+Vector2.RIGHT*corner.x*5
		var b: Vector2 = v+Vector2.DOWN*corner.y*5
		h.draw_colored_polygon(PackedVector2Array([v,a,b]),h.INK)
		h.draw_line(a,b,edge,2.)
