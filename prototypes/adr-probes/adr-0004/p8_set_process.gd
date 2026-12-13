# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
# P8: does set_process(false) called before add_child survive the node's _ready? (FrameLoop.setup
# runs before add_child, § 5.1.) Three ways: before add_child; after add_child; in _ready.
class N extends Node:
	var calls := 0
	var off_in_ready := false
	func _ready() -> void:
		if off_in_ready: set_process(false)
	func _process(_d: float) -> void: calls += 1
var a: N; var b: N; var c: N
var f := 0
func _initialize() -> void:
	a = N.new(); a.set_process(false); root.add_child(a)
	b = N.new(); root.add_child(b); b.set_process(false)
	c = N.new(); c.off_in_ready = true; root.add_child(c)
	print("right after add_child: a is_processing %s, b %s, c %s" % [a.is_processing(), b.is_processing(), c.is_processing()])
func _process(_d: float) -> bool:
	f += 1
	if f == 5:
		print("after 5 frames, _process calls: set before add_child %d; set after add_child %d; set in _ready %d" % [a.calls, b.calls, c.calls])
		var d := N.new(); d.set_process(false); root.add_child(d)
		set_meta("d", d)
	if f == 10:
		var d: N = get_meta("d")
		print("node added later in a running frame, set_process(false) before add_child: %d calls in 5 frames" % d.calls)
		return true
	return false
