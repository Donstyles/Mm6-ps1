# PROTOTYPE - NOT FOR PRODUCTION
# Question 3: the game's own pointer. Does Control hover follow synthetic motion and warp_mouse; mouse_filter; mouse modes.
class_name Q3
extends RefCounted

var m: Node
var log: Array[String] = []


func _init(p_main: Node) -> void:
	m = p_main


func _ctl(n: String, parent: Node, r: Rect2, filter: int) -> Control:
	var c := Control.new()
	c.name = n
	c.position = r.position
	c.size = r.size
	c.mouse_filter = filter
	c.mouse_entered.connect(func() -> void: log.append(n + ".enter"))
	c.mouse_exited.connect(func() -> void: log.append(n + ".exit"))
	parent.add_child(c)
	return c


func _parse_motion(p: Vector2, rel := Vector2.ZERO) -> void:
	var e := InputEventMouseMotion.new()
	e.position = p
	e.global_position = p
	e.relative = rel
	Input.parse_input_event(e)


func _hov() -> String:
	var h: Control = m.get_viewport().gui_get_hovered_control()
	return str(h.name) if h else "null"


func run() -> void:
	var vp: Viewport = m.get_viewport()
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.add_child(root)
	var stop := _ctl("Stop", root, Rect2(100, 100, 200, 60), Control.MOUSE_FILTER_STOP)
	var pass_ := _ctl("Pass", root, Rect2(100, 200, 200, 60), Control.MOUSE_FILTER_PASS)
	var ign := _ctl("Ignore", root, Rect2(100, 300, 200, 60), Control.MOUSE_FILTER_IGNORE)
	var parent := _ctl("Parent", root, Rect2(400, 100, 300, 200), Control.MOUSE_FILTER_STOP)
	var child := _ctl("Child", parent, Rect2(20, 20, 100, 60), Control.MOUSE_FILTER_STOP)
	# Our pointer picture: a Control on the top layer.
	var layer := CanvasLayer.new()
	layer.layer = 100
	m.add_child(layer)
	var pointer := _ctl("Pointer", layer, Rect2(0, 0, 24, 24), Control.MOUSE_FILTER_IGNORE)
	await m.frames(2)

	for mode in [Input.MOUSE_MODE_VISIBLE, Input.MOUSE_MODE_HIDDEN, Input.MOUSE_MODE_CONFINED_HIDDEN, Input.MOUSE_MODE_CAPTURED]:
		Input.mouse_mode = mode
		await m.frames(2)
		_parse_motion(Vector2(700, 600))
		await m.frames(2)
		log.clear()
		_parse_motion(KitScreen.centre(stop))
		await m.frames(2)
		var parsed := "hover=%s signals=%s" % [_hov(), log]
		log.clear()
		Input.warp_mouse(KitScreen.centre(pass_))
		await m.frames(3)
		var warped := "hover=%s signals=%s vp_mouse=%s" % [_hov(), log, vp.get_mouse_position()]
		log.clear()
		m.obs("Q3.mode%d.synthetic_motion_onto_Stop" % mode, parsed)
		m.obs("Q3.mode%d.warp_mouse_onto_Pass" % mode, warped)
		m.obs("Q3.mode%d.reported_mode" % mode, Input.mouse_mode)
		if mode == Input.MOUSE_MODE_HIDDEN:
			m.check("Q3 hidden system cursor: synthetic motion gives Control hover", parsed.begins_with("hover=Stop") and "Stop.enter" in parsed, parsed)
			m.check("Q3 hidden system cursor: warp_mouse gives Control hover", warped.begins_with("hover=Pass"), warped)
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	await m.frames(1)

	# mouse_filter and nesting
	log.clear()
	_parse_motion(KitScreen.centre(ign))
	await m.frames(2)
	m.check("Q3 MOUSE_FILTER_IGNORE control gets no hover and no mouse_entered", _hov() != "Ignore" and not log.has("Ignore.enter"), "hover=%s signals=%s" % [_hov(), log])
	_parse_motion(Vector2(700, 600))
	await m.frames(2)
	log.clear()
	_parse_motion(KitScreen.centre(child))
	await m.frames(2)
	m.obs("Q3.nest.outside_to_child", "hover=%s signals=%s" % [_hov(), log])
	log.clear()
	_parse_motion(parent.get_global_rect().position + Vector2(250, 150))
	await m.frames(2)
	m.obs("Q3.nest.child_to_parent_empty_area", "hover=%s signals=%s" % [_hov(), log])
	log.clear()

	# A STOP pointer picture on top eats hover; IGNORE does not.
	pointer.mouse_filter = Control.MOUSE_FILTER_STOP
	pointer.position = KitScreen.centre(stop) - Vector2(4, 4)
	_parse_motion(Vector2(700, 600))
	await m.frames(2)
	_parse_motion(KitScreen.centre(stop))
	await m.frames(2)
	m.obs("Q3.pointer_picture_STOP_under_cursor", "hover=%s" % _hov())
	pointer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_parse_motion(KitScreen.centre(stop) + Vector2(1, 0))
	await m.frames(2)
	m.check("Q3 pointer picture with MOUSE_FILTER_IGNORE does not take hover", _hov() == "Stop", _hov())

	# A controller stick drives our pointer: three ways to make the GUI see it.
	var pos := Vector2(120, 400)
	var target := KitScreen.centre(parent) + Vector2(100, 50)  # parent's empty area
	_parse_motion(pos)
	await m.frames(2)
	for how in ["synthetic", "warp", "own_hit_test"]:
		pos = Vector2(120, 400)
		_parse_motion(pos)
		await m.frames(2)
		log.clear()
		var hits := 0
		for i in 30:   # 30 frames of a full stick push toward the target
			pos = pos.move_toward(target, 25.0)
			match how:
				"synthetic":
					_parse_motion(pos, Vector2(25, 0))
				"warp":
					Input.warp_mouse(pos)
				"own_hit_test":
					if parent.get_global_rect().has_point(pos):
						hits += 1
			pointer.position = pos
			await m.frames(1)
		await m.frames(2)
		m.obs("Q3.stick_pointer." + how, "hover=%s signals=%s own_hits=%d final=%s" % [_hov(), log, hits, pos])
	root.queue_free()
	layer.queue_free()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	await m.frames(1)
