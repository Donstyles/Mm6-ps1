# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
# P10: when call_deferred from _process runs against later siblings' _process and the next frame;
# and whether enum-typed returns, members and signal parameters parse and run in 4.7.2.
var f := 0
var log_lines: PackedStringArray = []
class A extends Node:
	var t: SceneTree
	func _process(_d: float) -> void:
		t.call("note", "A._process")
		if int(t.get("f")) == 2: deferred_target.call_deferred()
	func deferred_target() -> void: t.call("note", "A.deferred_target (call_deferred from A in frame 2)")
class B extends Node:
	var t: SceneTree
	func _process(_d: float) -> void: t.call("note", "B._process (sibling after A)")
func note(s: String) -> void: log_lines.append("f%d %s" % [f, s])
func _initialize() -> void:
	var a := A.new(); a.t = self; root.add_child(a)
	var b := B.new(); b.t = self; root.add_child(b)
	var task := ProbeTaskImpl.new()
	task.level_seen.connect(func(l: ClockView.Level) -> void: print("enum signal arg: ", l))
	var st: ProbeTask.Status = task.run_slice(ClockView.new())
	print("enum-typed return: ", st, " (DONE = ", ProbeTask.Status.DONE, ")")
	var k1 := ModeAsker.new(&"interface"); var k2 := ModeAsker.new(&"interface")
	print("two ModeAskers with one label: is_same %s, labels equal %s" % [is_same(k1, k2), k1.label() == k2.label()])
func _process(_d: float) -> bool:
	f += 1
	if f >= 4:
		print("\n".join(log_lines)); return true
	return false
