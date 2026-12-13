# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
## Probe 4: the Deferrer prototype against rules 2, 4, 5, 6, 7; bind() and reference counts;
## an answer deferred inside an emission runs after it.

class Rec extends RefCounted:
	var log_to: Array
	var d: ProbeDeferrer
	var flag: bool = false
	func _init(l: Array, dd: ProbeDeferrer) -> void:
		log_to = l
		d = dd
	func a() -> void:
		log_to.append("A")
		d.defer(c)
	func b() -> void:
		log_to.append("B")
	func c() -> void:
		log_to.append("C")
	func set_flag() -> void:
		flag = true
	func again() -> void:
		log_to.append("x")
		d.defer(again)
	func with_arg(v: int) -> void:
		log_to.append("arg%d" % v)
	func keep(r: RefCounted) -> void:
		log_to.append("kept")

class Answering extends RefCounted:
	var owner_ref: ProbeOwner
	var d: ProbeDeferrer
	var seen_announcing: Array = []
	func on_changed(slot: int, old: int, new: int, reason: StringName) -> void:
		d.defer(answer)
	func answer() -> void:
		seen_announcing.append(owner_ref.announcing)

func _initialize() -> void:
	var log: Array = []
	var d := ProbeDeferrer.new(1000)
	var r := Rec.new(log, d)

	# Rule 2: always queues.
	d.defer(r.set_flag)
	print("P4.r2 flag before drain: ", r.flag, " pending ", d.pending())
	d.drain()
	print("P4.r2 flag after drain: ", r.flag)
	d.defer(func() -> void: pass)
	print("P4.r2 lambda: pending ", d.pending(), " faults ", d.faults)
	d.faults.clear()
	d.defer(r.with_arg.bind(7))
	print("P4.r2 bind: pending ", d.pending(), " method ", r.with_arg.bind(7).get_method())
	d.drain()
	d.defer(Callable())
	print("P4.r2 null: pending ", d.pending(), " faults ", d.faults)
	d.faults.clear()

	# Rule 4: FIFO with nested defers joining the same drain.
	log.clear()
	d.defer(r.a)
	d.defer(r.b)
	d.drain()
	print("P4.r4 order: ", log, " pending after ", d.pending())

	# Rule 5: cap.
	log.clear()
	var d5 := ProbeDeferrer.new(1000)
	var r5 := Rec.new(log, d5)
	d5.defer(r5.again)
	d5.drain()
	print("P4.r5 ran ", log.size(), " faults ", d5.faults, " pending ", d5.pending())

	# Rule 6: freed target.
	var d6 := ProbeDeferrer.new(1000)
	var r6 := Rec.new([], d6)
	d6.defer(r6.b)
	r6 = null
	d6.drain()
	print("P4.r6 faults ", d6.faults, " infos ", d6.infos)

	# Rule 7: phase.
	var d7 := ProbeDeferrer.new(1000)
	var r7 := Rec.new([], d7)
	d7.enter_phase(&"f6_present")
	d7.defer(r7.b)
	print("P4.r7 pending ", d7.pending(), " faults ", d7.faults)

	# bind() keeps a RefCounted argument alive? And the target?
	var d8 := ProbeDeferrer.new(1000)
	var r8 := Rec.new([], d8)
	var arg := RefCounted.new()
	var wr_arg: WeakRef = weakref(arg)
	d8.defer(r8.keep.bind(arg))
	arg = null
	print("P4.bind keeps its argument alive: ", wr_arg.get_ref() != null, "; target refcount ", r8.get_reference_count())

	# Rule 8: an answer deferred inside an emission runs after it.
	var d9 := ProbeDeferrer.new(1000)
	var o := ProbeOwner.new()
	var ans := Answering.new()
	ans.owner_ref = o
	ans.d = d9
	o.changed.connect(ans.on_changed)
	o.poke(1)
	print("P4.r8 pending after emission ", d9.pending(), " answer saw announcing ", ans.seen_announcing)
	d9.drain()
	print("P4.r8 after drain answer saw announcing ", ans.seen_announcing)

	# Cost of defer + drain for 100 named calls.
	var d10 := ProbeDeferrer.new(100000)
	var r10 := Rec.new([], d10)
	var t0: int = Time.get_ticks_usec()
	for k in 100:
		for i in 100:
			d10.defer(r10.set_flag)
		d10.drain()
	var t1: int = Time.get_ticks_usec()
	print("P4.cost defer+drain: ", snappedf(float(t1 - t0) / 10000.0, 0.001), " us per answer")
	var t2: int = Time.get_ticks_usec()
	for k in 100000:
		d10.drain()
	var t3: int = Time.get_ticks_usec()
	print("P4.cost empty drain: ", snappedf(float(t3 - t2) / 100000.0, 0.001), " us")
	quit()
