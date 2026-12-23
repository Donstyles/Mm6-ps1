## Three cuts. Time a parry as each approaching circle meets the brass ring.
class_name LanternDrill
extends RefCounted

const LENGTH: Array[float] = [1.85,1.35,1.05]
const WINDOW: float = .21
const GAP: float = .56
var beat: int = 0
var remaining: float = 0.
var active: bool = false
var result: String = ""

func begin() -> void:
	beat = 0
	active = true
	result = ""
	remaining = LENGTH[0]+GAP

func tick(game: Node, dt: float) -> void:
	var waiting: bool = remaining>LENGTH[beat]
	remaining -= dt
	if waiting and remaining<=LENGTH[beat]:
		game._sound("step",-8.).pitch_scale = 1.+beat*.25
	if remaining< -WINDOW:
		end("Too late. Try again.")
	game.hud.queue_redraw()

func end(message: String) -> void:
	active = false
	result = message

func parry(game: Node, hero: int) -> void:
	if not active: return
	if remaining>WINDOW:
		end("Too soon. Wait for the rings to meet.")
		game._sound("step",-9.)
		return
	game._sound("strike",-12.).pitch_scale = 1.+beat*.22
	beat += 1
	if beat<LENGTH.size():
		remaining = GAP+LENGTH[beat]
		return
	var party: RefCounted = game.rite.company
	party.masters |= 1<<hero
	game._sound("invitation",-9.)
	end(party.names[hero]+" earned mastery.")
	if not game._save(): result = "Mastery lasts until you quit. Save failed."

func back(c: Vector2) -> Rect2:
	return Rect2(c+Vector2(-343,155),Vector2(188,53))

func draw(h: Control, game: Node, hero: int) -> void:
	var c: Vector2 = h.centre
	h.draw_rect(Rect2(0,0,h.width,h.height),Color(.01,.014,.025,.66))
	h._panel(Rect2(c-Vector2(382,252),Vector2(764,504)))
	h._ink(c+Vector2(0,-195),"Three Cuts",30,h.GOLD)
	h._ink(c+Vector2(0,-161),game.rite.company.names[hero]+"    ·    Parry when the rings meet",18,h.IVORY,h.body)
	var ready: bool = absf(remaining)<=WINDOW
	var wait: bool = remaining>LENGTH[beat]
	var ink: Color = h.ICE if ready else h.GOLD
	var mid: Vector2 = c+Vector2(0,-15)
	h.draw_circle(mid,132.,Color("171e2a"))
	for i: int in 48:
		var arm: Vector2 = Vector2.UP.rotated(TAU*i/48.)
		h.draw_line(mid+arm*127.,mid+arm*(115 if i%4==0 else 122),h.EDGE,1.4)
	h.draw_circle(mid,53.,Color("2a5759") if ready else Color("362a29"))
	h.draw_arc(mid,53.,0.,TAU,64,ink,4.)
	var radius: float = 53.+clampf(remaining/LENGTH[beat],-.2,1.)*76.
	if not wait:
		h.draw_arc(mid,radius,0.,TAU,96,h.IVORY,3.)
	for s: int in [-1,1]:
		var dir: Vector2 = Vector2.UP.rotated(s*(.75 if ready else .35))
		var hilt: Vector2 = mid-dir*25.
		var edge: Vector2 = dir.orthogonal()
		h.draw_line(hilt-dir*15.,hilt,h.GOLD,4.)
		h.draw_line(hilt-edge*9.,hilt+edge*9.,h.GOLD,3.)
		h.draw_colored_polygon(PackedVector2Array([hilt+edge*3,mid+dir*37,hilt-edge*3]),h.IVORY)
	for i: int in 3:
		h._diamond(c+Vector2((i-1)*32,133),8.,h.ICE if i<beat else h.EDGE)
	h._panel(back(c))
	h._ink(back(c).get_center()+Vector2(0,6),"Leave",17,h.GOLD)
	var key: String = "Tap" if game.touch else "A" if game.pad else "E / Space"
	h._ink(c+Vector2(0,188),key+("   Parry!" if ready else "   Parry"),19,ink,h.body)
	h._ink(c+Vector2(246,188),"Ready" if wait else "Cut %d of 3" % (beat+1),17,h.DIM,h.body)
