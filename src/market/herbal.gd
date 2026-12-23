## Sable's field book can travel with the party. Only her counter can grant the reward.
class_name LanternHerbal
extends RefCounted

const PAPER := Color("e6c997")
const INK := Color("3c2826")
const SEAL := Color("882d24")
const STEM := Color("425638")
var opened := false
var failed := false

func tab(c: Vector2) -> Rect2:
	return Rect2(c+Vector2(-94,-265),Vector2(185,46))

func button(c: Vector2, accept: bool) -> Rect2:
	return Rect2(c+Vector2(-384 if accept else 124,204),Vector2(260,49))

func _offer(bag: LanternGoods, counter: bool) -> String:
	if not counter or "kettle" in bag.claimed: return ""
	if not "fieldbook" in bag.claimed: return "fieldbook"
	return "kettle" if bag.remedies().size()==LanternGoods.HERBS.size() else ""

func handle(game: Node, e: InputEvent, counter: bool) -> bool:
	var bag: LanternGoods = game.rite.company.bag
	if not counter and not "fieldbook" in bag.claimed: return false
	var toggle := false
	var accept := false
	var close := false
	if e is InputEventKey:
		toggle = e.physical_keycode==KEY_R
		close = e.physical_keycode in [KEY_ESCAPE,KEY_I,KEY_TAB,KEY_P]
		accept = e.physical_keycode in [KEY_E,KEY_ENTER]
	elif e is InputEventJoypadButton:
		toggle = e.button_index==JOY_BUTTON_RIGHT_SHOULDER
		close = e.button_index in [JOY_BUTTON_B,JOY_BUTTON_START]
		accept = e.button_index==JOY_BUTTON_A
	elif e is InputEventScreenTouch or e is InputEventMouseButton:
		if e is InputEventMouseButton and (e.device==InputEvent.DEVICE_ID_EMULATION or e.button_index!=MOUSE_BUTTON_LEFT): return opened
		var point: Vector2 = game.hud.local_point(e.position)
		var c: Vector2 = game.hud.centre
		toggle = not opened and tab(c).has_point(point)
		close = button(c,false).has_point(point)
		accept = button(c,true).has_point(point)
	if not opened and not toggle: return false
	if e is InputEventScreenTouch: game.touch = true
	if e is InputEventKey or e is InputEventJoypadButton: game.pad = e is InputEventJoypadButton
	if toggle or close:
		opened = not opened
		failed = false
		game._sound("step",-18.)
	elif accept:
		var offer := _offer(bag,counter)
		if offer!="" and bag.grant(offer):
			failed = not game._save()
			game._sound("chime",-11.)
	game.hud.queue_redraw()
	return true

func draw_tab(h: Control, game: Node) -> void:
	var r := tab(h.centre)
	h.draw_rect(r,Color("422e22"))
	h.draw_rect(r,h.GOLD,false,1.)
	var key := "" if game.touch else "   [RB]" if game.pad else "   [R]"
	h._ink(r.get_center()+Vector2(0,6),"Herb book"+key,17,h.GOLD,h.body)

func draw(h: Control, game: Node, counter: bool) -> void:
	var bag: LanternGoods = game.rite.company.bag
	var c: Vector2 = h.centre
	var offer := _offer(bag,counter)
	var complete: bool = "kettle" in bag.claimed
	var ready := bag.remedies().size()==LanternGoods.HERBS.size()
	var caption := "Find all three flowers beyond the high bridge. Bring your notes back to Sable."
	if offer=="fieldbook":
		caption = "“My brother drew these for me. Find them in Amber Glen and I’ll teach you his brew.”"
	elif complete:
		caption = "Iven’s brew   ·   Each cup of thorn tea now restores up to %d health." % bag.power("tea")
	elif ready:
		caption = "“That’s his hand in the margins. Here, I’ll show you how he brewed it.”" if counter else "Return to Sable at the red awning to learn Iven’s brew."
	h.draw_rect(Rect2(c-Vector2(402,268),Vector2(804,536)),PAPER)
	h.draw_rect(Rect2(c-Vector2(394,260),Vector2(788,520)),SEAL,false,1.)
	h.draw_string(h.FACE,c+Vector2(-380,-207),"Flowers of Amber Glen",HORIZONTAL_ALIGNMENT_CENTER,760,31,SEAL)
	h.draw_string(h.body,c+Vector2(-380,-170),caption,HORIZONTAL_ALIGNMENT_CENTER,760,17,INK)
	for i: int in LanternGoods.HERBS.size():
		var id := LanternGoods.HERBS[i]
		var item: Dictionary = bag.rewards[id]
		var p := c+Vector2((i-1)*252,0)
		if i>0: h.draw_line(p+Vector2(-126,-142),p+Vector2(-126,142),Color("aa8151"),1.)
		_specimen(h,p,i)
		h.draw_string(h.FACE,p+Vector2(-120,46),id,HORIZONTAL_ALIGNMENT_CENTER,240,23,INK)
		h.draw_string(h.body,p+Vector2(-120,77),item.site,HORIZONTAL_ALIGNMENT_CENTER,240,16,INK)
		var text: String = "Cures "+item.label if id in bag.claimed else "Uncollected"
		h.draw_string(h.body,p+Vector2(-120,116),text,HORIZONTAL_ALIGNMENT_CENTER,240,17,STEM if id in bag.claimed else SEAL)
	h.draw_line(c+Vector2(-369,149),c+Vector2(369,149),Color("aa8151"),1.)
	var line := "Iven’s brew   ·   40 → 60 health per cup" if not complete else "All three remedies learned"
	if failed: line = "Could not save. This change lasts until you quit."
	h.draw_string(h.body,c+Vector2(-380,184),line,HORIZONTAL_ALIGNMENT_CENTER,760,18,SEAL)
	for ok: bool in [true,false]:
		if ok and offer=="": continue
		var r := button(c,ok)
		h.draw_rect(r,SEAL if ok else INK)
		var label := ("Take the book" if offer=="fieldbook" else "Learn the brew") if ok else ("Counter" if counter else "Satchel")
		if not game.touch: label += ("   [A]" if ok else "   [B]") if game.pad else ("   [E]" if ok else "   [Esc]")
		h.draw_string(h.body,r.position+Vector2(0,31),label,HORIZONTAL_ALIGNMENT_CENTER,r.size.x,17,PAPER)

func _specimen(h: Control, p: Vector2, kind: int) -> void:
	var base := p+Vector2(0,11)
	for i: int in 7:
		var v := Vector2.UP.rotated((i-3)*.35)*(46.+14.*sin(i*4.))
		var w := v.orthogonal()*.14
		h.draw_colored_polygon(PackedVector2Array([base,base+v*.48-w,base+v,base+v*.57+w]),STEM.lightened(.08*(i%3)))
		h.draw_line(base,base+v,Color("9c995e"),1.,true)
	for i: int in [-1,0,1]:
		var tip := p+Vector2(i*44,-105+abs(i)*31+i*8)
		h.draw_polyline(PackedVector2Array([base,base+Vector2(i*14,-48),tip]),STEM,3.,true)
		if kind==0:
			var reed := PackedVector2Array([tip+Vector2(0,-29),tip+Vector2(11,-5),tip+Vector2(7,20),tip+Vector2(0,26),tip+Vector2(-8,18),tip+Vector2(-11,-5),tip+Vector2(0,-29)])
			h.draw_colored_polygon(reed,Color("268982"))
			h.draw_polyline(reed,STEM,1.5,true)
			h.draw_line(tip+Vector2(-9,6),tip+Vector2(9,6),PAPER,3.,true)
			h.draw_line(tip+Vector2(0,-21),tip+Vector2(-5,-4),Color("b1dbb6"),2.,true)
		elif kind==1:
			for k: int in 9:
				var v := Vector2.RIGHT.rotated(TAU*k/9.)*16.
				h.draw_circle(tip+v,7.,SEAL)
				h.draw_circle(tip+v,6.,Color("ce6455"))
				h.draw_line(tip,tip+v,SEAL,1.,true)
			h.draw_circle(tip,10.,Color("c38025"))
			h.draw_circle(tip,6.,Color("f7c655"))
		else:
			var bell := tip+Vector2(15,-3)
			h.draw_arc(tip+Vector2(8,0),8.,PI,TAU,12,STEM,2.,true)
			h.draw_circle(bell+Vector2(0,27),5.,Color("b57320"))
			var petals := PackedVector2Array([bell+Vector2(-7,1),bell+Vector2(6,0),bell+Vector2(18,26),bell+Vector2(4,22),bell+Vector2(-2,27),bell+Vector2(-18,26),bell+Vector2(-7,1)])
			h.draw_colored_polygon(petals,Color("8462a1"))
			h.draw_polyline(petals,Color("492f57"),1.5,true)
