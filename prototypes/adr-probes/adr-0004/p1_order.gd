# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
# P1: order of _process among parent, children, siblings; _input against _process.
var log_lines: PackedStringArray = []
var frame := 0
class PNode extends Node:
	var tag := ""
	var sink: Callable
	func _process(_d: float) -> void:
		sink.call("process " + tag)
	func _input(e: InputEvent) -> void:
		if e is InputEventKey:
			sink.call("input " + tag + " key=" + str(e.keycode) + " pressed=" + str(e.pressed))
func mk(t: String) -> PNode:
	var n := PNode.new(); n.tag = t; n.name = t; n.sink = func(s: String) -> void: log_lines.append("f%d %s" % [frame, s])
	return n
func _initialize() -> void:
	var app := mk("App"); root.add_child(app)
	var loop := mk("FrameLoop"); app.add_child(loop)
	var child := mk("LoopChild"); loop.add_child(child)
	var reader := mk("InputReader"); app.add_child(reader)
	var prio := mk("PrioMinus1"); app.add_child(prio)
	prio.process_priority = -1
func _process(_d: float) -> bool:
	frame += 1
	log_lines.append("f%d SceneTree._process (main loop)" % frame)
	if frame == 2:
		var k := InputEventKey.new(); k.keycode = KEY_A; k.physical_keycode = KEY_A; k.pressed = true
		Input.parse_input_event(k)
		log_lines.append("f2 parse_input_event(press A) called from main loop _process")
		var r := InputEventKey.new(); r.keycode = KEY_A; r.physical_keycode = KEY_A; r.pressed = false
		Input.parse_input_event(r)
	if frame >= 5:
		print("\n".join(log_lines)); return true
	return false
