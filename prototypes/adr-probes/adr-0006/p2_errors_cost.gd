# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
## Probe 2: does a failing handler stop later listeners; cost of emit against a direct call.

class Bad extends RefCounted:
	var log_to: Array
	func _init(l: Array) -> void:
		log_to = l
	func on_pinged() -> void:
		log_to.append("bad-start")
		var d: Dictionary = {}
		var o: Object = null
		o.free()            # runtime error inside a handler
		log_to.append("bad-end")

class Sink extends RefCounted:
	var n: int = 0
	func on_changed(slot: int, old: int, new: int, reason: StringName) -> void:
		n += 1

func _initialize() -> void:
	var o := ProbeOwner.new()
	var log: Array = []
	var a := ProbeListener.new("A", log)
	var b := Bad.new(log)
	var c := ProbeListener.new("C", log)
	o.pinged.connect(a.on_pinged)
	o.pinged.connect(b.on_pinged)
	o.pinged.connect(c.on_pinged)
	o.pinged.emit()
	print("P2.after a handler error: ", log)

	# Wrong-typed handler in the middle: does C still run?
	var o2 := ProbeOwner.new()
	var log2: Array = []
	var a2 := ProbeListener.new("A", log2)
	var w2 := ProbeListener.new("W", log2)
	var c2 := ProbeListener.new("C", log2)
	o2.changed.connect(a2.on_changed)
	o2.changed.connect(w2.on_changed_wrong)
	o2.changed.connect(c2.on_changed)
	o2.poke(1)
	print("P2.after a wrong-typed handler: ", log2)

	# Cost: emit with 0, 1, 4, 16 listeners, 4 typed args; direct call for comparison.
	var reps: int = 100000
	for k in [0, 1, 4, 16]:
		var oc := ProbeOwner.new()
		var sinks: Array = []
		for i in k:
			var s := Sink.new()
			sinks.append(s)
			oc.changed.connect(s.on_changed)
		var t0: int = Time.get_ticks_usec()
		for i in reps:
			oc.changed.emit(i, 1, 2, &"r")
		var t1: int = Time.get_ticks_usec()
		print("P2.cost emit with ", k, " listeners: ", snappedf(float(t1 - t0) / reps, 0.001), " us per emit")
	var s1 := Sink.new()
	var t2: int = Time.get_ticks_usec()
	for i in reps:
		s1.on_changed(i, 1, 2, &"r")
	var t3: int = Time.get_ticks_usec()
	print("P2.cost direct call: ", snappedf(float(t3 - t2) / reps, 0.001), " us per call")
	var sarr: Array = []
	for i in 4:
		sarr.append(Sink.new())
	var t4: int = Time.get_ticks_usec()
	for i in reps:
		for s in sarr:
			(s as Sink).on_changed(i, 1, 2, &"r")
	var t5: int = Time.get_ticks_usec()
	print("P2.cost 4 direct calls in a loop: ", snappedf(float(t5 - t4) / reps, 0.001), " us per round")
	var cb: Callable = s1.on_changed
	var t6: int = Time.get_ticks_usec()
	for i in reps:
		cb.call(i, 1, 2, &"r")
	var t7: int = Time.get_ticks_usec()
	print("P2.cost Callable.call: ", snappedf(float(t7 - t6) / reps, 0.001), " us per call")
	quit()
