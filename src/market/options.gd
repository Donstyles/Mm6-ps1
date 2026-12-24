## Local preferences survive a new expedition. All numeric controls store
## integer steps so a round trip through disk never moves a slider.
class_name LanternOptions
extends RefCounted

const PATH := "user://lantern_settings.cfg"
const DATA := "res://src/market/settings.json"
enum Field { LABEL, DEFAULT_VALUE, LOW, HIGH, STEP, FORMAT, HINT }
var schema: Dictionary
var value: Dictionary = {}
var tab := 0
var cursor := 0
var dragging := -1
var note := ""
var previous_db: float
var previous_mute: bool

func _init() -> void:
	schema = LanternTables.read(DATA)
	previous_db = EngineVoiceOutput.master_db()
	previous_mute = EngineVoiceOutput.master_muted()
	load_file()

func load_file(path: String = PATH) -> void:
	var file := LanternRecord.new()
	if FileAccess.file_exists(path) and file.load(path)!=OK: file.clear()
	for key: String in schema.fields:
		var spec: Array = schema.fields[key]
		var fallback := int(spec[Field.DEFAULT_VALUE])
		var stored: Variant = file.get_value("settings",key,fallback)
		if stored is int and stored>=spec[Field.LOW] and stored<=spec[Field.HIGH] and (stored-int(spec[Field.LOW]))%int(spec[Field.STEP])==0:
			value[key] = stored
		else:
			value[key] = fallback

func save_file(path: String = PATH) -> Error:
	var file := LanternRecord.new()
	for key: String in value: file.set_value("settings",key,value[key])
	return LanternCheckpoint.replace(path,file.encode_to_text().to_utf8_buffer())

func apply(game: Node) -> void:
	game.eye.fov = float(value.fov)
	EngineVoiceOutput.set_master(previous_db+linear_to_db(maxf(.001,value.volume*.01)),
			previous_mute or value.sound==0 or value.volume==0)

func restore_audio() -> void:
	EngineVoiceOutput.set_master(previous_db,previous_mute)

func aim(turn: Vector2, device: String) -> Vector2:
	var scale: float = value[device]*.01
	return turn*scale*Vector2(1-2*value[device+"_x"],1-2*value[device+"_y"])

func shape(raw: Vector2, look: bool) -> Vector2:
	var lower: float = (value.look_dead if look else value.move_dead)*.01
	var length := raw.length()
	if length<=lower: return Vector2.ZERO
	var t := minf(1.,(length-lower)/(schema.outer-lower))
	return raw.normalized()*pow(t,schema.look_exponent if look else schema.move_exponent)

func open(game: Node) -> void:
	if game.panel!=game.Mode.PAUSED: return
	note = ""
	dragging = -1
	game._show(game.Mode.SETTINGS)

func _close(game: Node) -> void:
	dragging = -1
	game._show(game.Mode.PAUSED)
	game.hud.settings_error = save_file()!=OK

func _tab(c: Vector2, i: int) -> Rect2:
	var span: float = 752./schema.tabs.size()
	return Rect2(c+Vector2(-374+span*i,-209),Vector2(span-4.,48))

func _row(c: Vector2, i: int) -> Rect2:
	return Rect2(c+Vector2(-374,-144+i*54),Vector2(748,51))

func _rail(c: Vector2, i: int) -> Rect2:
	return Rect2(c+Vector2(-38,-141+i*54),Vector2(224,45))

func _button(c: Vector2, back: bool) -> Rect2:
	return Rect2(c+Vector2(156 if back else -374,211),Vector2(218,48))

func keys() -> Array:
	return schema.tabs[tab]["keys"]

func _change_tab(index: int) -> void:
	tab = posmod(index,schema.tabs.size())
	cursor = 0
	dragging = -1
	note = ""

func _reset(game: Node) -> void:
	for key: String in keys():
		value[key] = int(schema.fields[key][Field.DEFAULT_VALUE])
	apply(game)
	note = "Defaults restored for this page."

func _change(game: Node, direction: int, fraction: float = -1.) -> void:
	var key: String = keys()[cursor]
	var spec: Array = schema.fields[key]
	var low := int(spec[Field.LOW])
	var high := int(spec[Field.HIGH])
	var step := int(spec[Field.STEP])
	if spec[Field.FORMAT]=="switch":
		value[key] = 1-value[key] if direction==0 else int(direction>0)
	elif fraction>=0.:
		value[key] = low+step*roundi(fraction*(high-low)/step)
	else:
		value[key] = clampi(value[key]+direction*step,low,high)
	note = ""
	apply(game)

func _drag(game: Node, pos: Vector2) -> void:
	var rail := _rail(game.hud.centre,cursor)
	_change(game,0,clampf((pos.x-rail.position.x)/rail.size.x,0.,1.))

func _point(game: Node, p: Vector2, finger: int) -> void:
	var c: Vector2 = game.hud.centre
	if _button(c,true).has_point(p):
		_close(game)
		return
	if _button(c,false).has_point(p):
		_reset(game)
		return
	for i: int in schema.tabs.size():
		if _tab(c,i).has_point(p):
			_change_tab(i)
			return
	for i: int in keys().size():
		if not _row(c,i).has_point(p): continue
		cursor = i
		note = ""
		var spec: Array = schema.fields[keys()[i]]
		var rail := _rail(c,i)
		if spec[Field.FORMAT]=="switch":
			var desired := int(p.x>=rail.get_center().x)
			if not rail.has_point(p) or value[keys()[i]]!=desired: _change(game,0)
		elif rail.has_point(p):
			dragging = finger
			_drag(game,p)
		elif p.x>=rail.position.x-58.:
			_change(game,-1 if p.x<rail.position.x else 1)
		return

func handle(game: Node, e: InputEvent) -> void:
	if e is InputEventMouseMotion or e is InputEventScreenDrag:
		var finger: int = -2 if e is InputEventMouseMotion else e.index
		if dragging!=finger: return
		_drag(game,game.hud.local_point(e.position))
	elif e is InputEventMouseButton or e is InputEventScreenTouch:
		var finger: int = -2
		if e is InputEventMouseButton:
			if e.device==InputEvent.DEVICE_ID_EMULATION or e.button_index!=MOUSE_BUTTON_LEFT: return
		else:
			game.touch = true
			finger = e.index
		if not e.is_pressed():
			if finger==dragging: dragging = -1
			return
		if dragging!=-1: return
		_point(game,game.hud.local_point(e.position),finger)
	elif e is InputEventKey or e is InputEventJoypadButton:
		if not e.is_pressed(): return
		dragging = -1
		game.pad = e is InputEventJoypadButton
		var code: int = e.physical_keycode if not game.pad else {
			JOY_BUTTON_DPAD_DOWN:KEY_DOWN,JOY_BUTTON_DPAD_UP:KEY_UP,JOY_BUTTON_DPAD_LEFT:KEY_LEFT,
			JOY_BUTTON_DPAD_RIGHT:KEY_RIGHT,JOY_BUTTON_LEFT_SHOULDER:KEY_Q,JOY_BUTTON_RIGHT_SHOULDER:KEY_E,
			JOY_BUTTON_B:KEY_ESCAPE,JOY_BUTTON_START:KEY_ESCAPE,JOY_BUTTON_X:KEY_R,JOY_BUTTON_A:KEY_ENTER
		}.get(e.button_index,KEY_NONE)
		if e.is_echo() and (code not in [KEY_LEFT,KEY_RIGHT] or schema.fields[keys()[cursor]][Field.FORMAT]=="switch"): return
		note = ""
		match code:
			KEY_ESCAPE,KEY_P,KEY_O: _close(game)
			KEY_Q: _change_tab(tab-1)
			KEY_E,KEY_TAB: _change_tab(tab+1)
			KEY_UP,KEY_W: cursor = posmod(cursor-1,keys().size())
			KEY_DOWN,KEY_S: cursor = posmod(cursor+1,keys().size())
			KEY_LEFT,KEY_A: _change(game,-1)
			KEY_RIGHT,KEY_D: _change(game,1)
			KEY_ENTER,KEY_SPACE: _change(game,0 if schema.fields[keys()[cursor]][Field.FORMAT]=="switch" else 1)
			KEY_R: _reset(game)
	game.hud.queue_redraw()

func _label(key: String) -> String:
	var n: int = value[key]
	match schema.fields[key][Field.FORMAT]:
		"factor": return "%.1f×" % (n*.01)
		"degrees": return "%d°" % n
		"switch": return "On" if n else "Off"
	return "%d%%" % n

func draw(h: Control, game: Node) -> void:
	var c: Vector2 = h.centre
	h.draw_rect(Rect2(Vector2.ZERO,Vector2(h.width,h.height)),Color(.015,.01,.025,.59))
	h._panel(Rect2(c-Vector2(402,287),Vector2(804,574)))
	if game.pad_test.opened:
		game.pad_test.draw(h,game)
		return
	if keys().has("move_dead"): game.pad_test.draw_button(h,game)
	h._ink(c+Vector2(-374,-234),"Preferences",31,h.GOLD,h.FACE,0.)
	var controls := "Tap a page or drag a slider" if game.touch else "LB / RB   Page      D-pad   Adjust" if game.pad else "Q / E   Page      Arrows   Adjust"
	h._ink(c+Vector2(374,-238),controls,16,h.DIM,h.body,1.)
	for i: int in schema.tabs.size():
		var rect := _tab(c,i)
		h.draw_rect(rect,Color("48301e") if i==tab else Color("1b202e"))
		h.draw_rect(rect,h.GOLD if i==tab else h.EDGE,false,1.)
		h._ink(rect.get_center()+Vector2(0,6),schema.tabs[i].title,17,h.GOLD if i==tab else h.IVORY,h.body)
	for i: int in keys().size():
		var key: String = keys()[i]
		var spec: Array = schema.fields[key]
		var rect := _row(c,i)
		var focus := i==cursor
		var hue: Color = h.GOLD if focus else h.IVORY
		var at := rect.position+Vector2(31,32)
		if focus:
			h.draw_rect(rect,Color("302832"))
			h._diamond(at-Vector2(15,6),6.,h.GOLD)
		h._ink(at,spec[Field.LABEL],18,hue,h.body,0.)
		var rail := _rail(c,i)
		var y := rail.get_center().y
		var t := inverse_lerp(float(spec[Field.LOW]),float(spec[Field.HIGH]),float(value[key]))
		if spec[Field.FORMAT]=="switch":
			for j: int in 2:
				var active: bool = value[key]==j
				var half := Rect2(rail.position+Vector2(j*114,5),Vector2(109,35))
				h.draw_rect(half,Color("255054") if active else Color("191b24"))
				h.draw_rect(half,h.ICE if active else h.EDGE,false,1.)
				h._ink(half.get_center()+Vector2(0,6),"Off" if j==0 else "On",16,h.IVORY if active else h.DIM,h.body)
		else:
			var start := Vector2(rail.position.x,y)
			var end := Vector2(rail.end.x,y)
			var p := start.lerp(end,t)
			h.draw_line(start,end,h.EDGE,4.)
			h.draw_line(start,p,h.ICE,4.)
			for k: int in 11:
				var pos := start.lerp(end,k*.1)
				h.draw_line(pos-Vector2(0,5),pos+Vector2(0,5),h.EDGE,1.)
			h._diamond(p,12.,h.ICE if not focus else h.GOLD)
			h._ink(start+Vector2(-32,7),"−",22,hue,h.body)
			h._ink(end+Vector2(32,7),"+",22,hue,h.body)
			h._ink(Vector2(rect.end.x-17,y+6),_label(key),18,hue,h.body,1.)
	h._rule(c+Vector2(0,145),365.)
	var hint: String = schema.fields[keys()[cursor]][Field.HINT]
	h._ink(c+Vector2(0,181),note if note!="" else hint,16,h.ICE,h.body)
	for back: bool in [true,false]:
		var rect := _button(c,back)
		h.draw_rect(rect,Color("493124") if rect.has_point(h.local_point(h.get_local_mouse_position())) else Color("251f29"))
		h.draw_rect(rect,h.GOLD if back else h.EDGE,false,1.)
		var text := "Save & back" if back else "Reset page"
		if not game.touch:
			text += ("   [B]" if back else "   [X]") if game.pad else ("   [Esc]" if back else "   [R]")
		h._ink(rect.get_center()+Vector2(0,6),text,17,h.GOLD if back else h.IVORY,h.body)
