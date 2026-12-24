## Live input monitor. Samples the same device, response curve and trigger
## thresholds as play. Observations belong to one physical connection only.
class_name LanternPadTest
extends RefCounted

const BUTTONS := {
	JOY_BUTTON_A:"A", JOY_BUTTON_B:"B", JOY_BUTTON_X:"X", JOY_BUTTON_Y:"Y",
	JOY_BUTTON_LEFT_SHOULDER:"LB", JOY_BUTTON_RIGHT_SHOULDER:"RB",
	JOY_BUTTON_LEFT_STICK:"L3", JOY_BUTTON_DPAD_UP:"Up", JOY_BUTTON_DPAD_DOWN:"Down",
	JOY_BUTTON_DPAD_LEFT:"Left", JOY_BUTTON_DPAD_RIGHT:"Right",
	JOY_BUTTON_BACK:"Back", JOY_BUTTON_START:"Start"
}
var opened := false
var device := -1
var seen := {}
var down := {}
var back_time := 0.

func button(c: Vector2) -> Rect2:
	return Rect2(c+Vector2(-126,211),Vector2(252,48))

func reset(id: int) -> void:
	device = id
	seen.clear()
	down.clear()
	back_time = 0.

func handle(game: Node, e: InputEvent) -> bool:
	var tap := e is InputEventScreenTouch or e is InputEventMouseButton
	var hit := false
	if tap and e.is_pressed():
		if e is InputEventMouseButton and (e.device==InputEvent.DEVICE_ID_EMULATION or e.button_index!=MOUSE_BUTTON_LEFT):
			return opened
		hit = button(game.hud.centre).has_point(game.hud.local_point(e.position))
	if not opened:
		if not game.options.keys().has("move_dead") or not e.is_pressed() or e.is_echo(): return false
		if not hit and not (e is InputEventKey and e.physical_keycode==KEY_T) and not (e is InputEventJoypadButton and e.button_index==JOY_BUTTON_Y):
			return false
		game.options.dragging = -1
		reset(game.controller)
		opened = true
	elif hit or (e is InputEventKey and e.is_pressed() and not e.is_echo() and e.physical_keycode in [KEY_ESCAPE,KEY_T]):
		opened = false
	elif e is InputEventJoypadButton:
		if device!=game.controller: reset(game.controller)
		if BUTTONS.has(e.button_index):
			if e.pressed:
				seen[e.button_index] = true
				down[e.button_index] = true
			else:
				down.erase(e.button_index)
				if e.button_index==JOY_BUTTON_B: back_time = 0.
	game.hud.queue_redraw()
	return true

func tick(game: Node, dt: float) -> void:
	if device!=game.controller: reset(game.controller)
	if down.has(JOY_BUTTON_B):
		back_time += dt
		if back_time>=.75: opened = false
	game.hud.queue_redraw()

func draw_button(h: Control, game: Node) -> void:
	var r := button(h.centre)
	h.draw_rect(r,Color("193238"))
	h.draw_rect(r,h.ICE,false,1.)
	var label := "Back   ·   Hold B / Esc" if opened else "Test controller"
	if not opened and not game.touch: label += "   [Y]" if game.pad else "   [T]"
	h._ink(r.get_center()+Vector2(0,6),label,17,h.ICE,h.body)
	if opened and back_time>0.:
		h.draw_rect(Rect2(r.position,Vector2(r.size.x*minf(1.,back_time/.75),4)),h.GOLD)

func draw(h: Control, game: Node) -> void:
	var c: Vector2 = h.centre
	h._ink(c+Vector2(-370,-234),"Controller test",30,h.GOLD,h.FACE,0.)
	var title := "Connect a controller and press A"
	if device>=0:
		var model: String = game.controls.pad_name(device)
		title = "Pad %d   ·   %s" % [device,model.left(30) if model!="" else "Gamepad"]
	h._ink(c+Vector2(370,-236),title,17,h.ICE,h.body,1.)
	h._rule(c+Vector2(0,-211),367.)
	for i: int in 2:
		var right := i==1
		var p := c+Vector2(190 if right else -190,-96)
		var raw := Vector2.ZERO
		var trigger := 0.
		if device>=0:
			raw = game.controls.stick(device,JOY_AXIS_RIGHT_X if right else JOY_AXIS_LEFT_X,JOY_AXIS_RIGHT_Y if right else JOY_AXIS_LEFT_Y)
			trigger = game.controls.trigger(device,right)
		var shaped: Vector2 = game.options.shape(raw,right)
		var dead: float = .01*(game.options.value.look_dead if right else game.options.value.move_dead)
		h.draw_circle(p,77.,Color("161d2a"))
		h.draw_arc(p,77.,0.,TAU,64,h.EDGE,2.,true)
		for dir: Vector2 in [Vector2.RIGHT,Vector2.DOWN]:
			h.draw_line(p-dir*76.,p+dir*76.,h.EDGE,1.)
		h.draw_circle(p,77.*dead,Color("55412b"))
		h.draw_arc(p,77.*dead,0.,TAU,32,h.GOLD,1.,true)
		h._diamond(p+raw.limit_length()*77.,7.,h.ICE)
		var axis := "Look" if right else "Move"
		h._ink(p+Vector2(0,-88),axis+"   %d%%" % roundi(shaped.length()*100.),17,h.IVORY,h.body)
		h._ink(p+Vector2(0,103),"Raw %d%%   ·   Dead zone %d%%" % [roundi(raw.length()*100.),roundi(dead*100.)],16,h.DIM,h.body)
		var bar := p+Vector2(-95,135)
		h.draw_rect(Rect2(bar,Vector2(190,10)),Color("272936"))
		h.draw_rect(Rect2(bar,Vector2(190*trigger,10)),h.ICE if game.held[1-i] else h.EDGE)
		for threshold: float in [game.options.schema.trigger_press,game.options.schema.trigger_release]:
			var mark := bar+Vector2(190*threshold,0)
			h.draw_line(mark-Vector2(0,4),mark+Vector2(0,14),h.GOLD,1.)
		h._ink(bar+Vector2(-28,11),"RT" if right else "LT",16,h.IVORY,h.body)
		h._ink(bar+Vector2(223,11),"%d%%" % roundi(trigger*100.),16,h.IVORY,h.body)
	var index := 0
	for key: int in BUTTONS:
		var row := index>=7
		var x := (index-9.5 if row else index-3.)*99.
		var p := c+Vector2(x,139 if row else 94)
		h.draw_rect(Rect2(p-Vector2(46,18),Vector2(92,36)),Color("6d4a20") if down.has(key) else Color("193238") if seen.has(key) else Color("202330"))
		h._ink(p+Vector2(0,6),BUTTONS[key],16,h.GOLD if down.has(key) else h.ICE if seen.has(key) else h.DIM,h.body)
		index += 1
	h._ink(c+Vector2(0,189),"%d / %d buttons seen   ·   Release both sticks to check for drift." % [seen.size(),BUTTONS.size()],16,h.IVORY,h.body)
	draw_button(h,game)
