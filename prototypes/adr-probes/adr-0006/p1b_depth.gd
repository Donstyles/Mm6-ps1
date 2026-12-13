# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
## Probe 1b: where re-entrant emission starts to fail. Run with one argument: the limit.

class Reent extends RefCounted:
	var depth: int = 0
	var max_depth: int = 0
	var limit: int = 0
	var src: ProbeOwnerBase
	func on_pinged() -> void:
		depth += 1
		max_depth = maxi(max_depth, depth)
		if depth < limit:
			src.pinged.emit()
		depth -= 1

class Rec extends RefCounted:
	var max_depth: int = 0
	func down(d: int, limit: int) -> void:
		max_depth = maxi(max_depth, d)
		if d < limit:
			down(d + 1, limit)

func _initialize() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var lim: int = int(args[0])
	var mode: String = args[1]
	if mode == "emit":
		var o := ProbeOwner.new()
		var r := Reent.new()
		r.src = o
		r.limit = lim
		o.pinged.connect(r.on_pinged)
		o.pinged.emit()
		print("P1b.emit limit ", lim, " max depth ", r.max_depth, " depth after ", r.depth)
	else:
		var rc := Rec.new()
		rc.down(1, lim)
		print("P1b.direct limit ", lim, " max depth ", rc.max_depth)
	quit()
