# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
## Probe 1: listener order, mutation during emission, abstract base signals, typed arguments,
## freed listeners, reference counts, double connect, re-entrancy depth.

class Act extends RefCounted:
	var tag: String
	var log_to: Array
	var action: Callable
	func _init(t: String, l: Array) -> void:
		tag = t
		log_to = l
	func on_pinged() -> void:
		log_to.append(tag)
		if action.is_valid():
			var a: Callable = action
			action = Callable()
			a.call()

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

func _initialize() -> void:
	# 1. Order of 8 listeners, connected in a shuffled-looking but known order.
	var o: ProbeOwnerBase = ProbeOwner.new()
	var log: Array = []
	var ls: Array = []
	var order: Array = ["e", "b", "h", "a", "g", "c", "f", "d"]
	for t in order:
		var l := ProbeListener.new(t, log)
		ls.append(l)
		o.pinged.connect(l.on_pinged)
	for i in 5:
		o.pinged.emit()
	print("P1.order 5 emits: ", "".join(PackedStringArray(log)), " expected ", "".join(PackedStringArray(order)).repeat(5))
	var conn_tags: Array = []
	for c in o.pinged.get_connections():
		conn_tags.append((c["callable"] as Callable).get_object().tag)
	print("P1.get_connections order: ", conn_tags)

	# 1b. A disconnects itself during emission; then later listeners still run?
	var o2: ProbeOwnerBase = ProbeOwner.new()
	var log2: Array = []
	var a := Act.new("A", log2); var b := Act.new("B", log2); var c := Act.new("C", log2)
	o2.pinged.connect(a.on_pinged); o2.pinged.connect(b.on_pinged); o2.pinged.connect(c.on_pinged)
	a.action = func() -> void: o2.pinged.disconnect(a.on_pinged)
	o2.pinged.emit()
	log2.append("|")
	o2.pinged.emit()
	print("P1.self-disconnect: ", "".join(PackedStringArray(log2)))

	# 1c. A disconnects B (later in the list) during emission.
	var o3: ProbeOwnerBase = ProbeOwner.new()
	var log3: Array = []
	var a3 := Act.new("A", log3); var b3 := Act.new("B", log3); var c3 := Act.new("C", log3)
	o3.pinged.connect(a3.on_pinged); o3.pinged.connect(b3.on_pinged); o3.pinged.connect(c3.on_pinged)
	a3.action = func() -> void: o3.pinged.disconnect(b3.on_pinged)
	o3.pinged.emit()
	log3.append("|")
	o3.pinged.emit()
	print("P1.disconnect-later: ", "".join(PackedStringArray(log3)))

	# 1d. A connects D during emission: does D run in this emission?
	var o4: ProbeOwnerBase = ProbeOwner.new()
	var log4: Array = []
	var a4 := Act.new("A", log4); var b4 := Act.new("B", log4); var d4 := Act.new("D", log4)
	o4.pinged.connect(a4.on_pinged); o4.pinged.connect(b4.on_pinged)
	a4.action = func() -> void: o4.pinged.connect(d4.on_pinged)
	o4.pinged.emit()
	log4.append("|")
	o4.pinged.emit()
	print("P1.connect-during: ", "".join(PackedStringArray(log4)))

	# 1e. Disconnect A and reconnect it: where does it go?
	var o5: ProbeOwnerBase = ProbeOwner.new()
	var log5: Array = []
	var x := ProbeListener.new("A", log5); var y := ProbeListener.new("B", log5); var z := ProbeListener.new("C", log5)
	o5.pinged.connect(x.on_pinged); o5.pinged.connect(y.on_pinged); o5.pinged.connect(z.on_pinged)
	o5.pinged.disconnect(x.on_pinged); o5.pinged.connect(x.on_pinged)
	o5.pinged.emit()
	print("P1.reconnect: ", "".join(PackedStringArray(log5)))

	# 2. Abstract base: the subclass emits, a listener connected through the base type hears.
	var base_typed: ProbeOwnerBase = ProbeOwner.new()
	var log6: Array = []
	var l6 := ProbeListener.new("L", log6)
	base_typed.changed.connect(l6.on_changed)
	base_typed.poke(3)
	print("P2.abstract base emit heard: ", log6, " has_signal on base var: ", base_typed.has_signal(&"changed"))

	# 3. Typed arguments: connect a handler whose first parameter is String.
	var o7 := ProbeOwner.new()
	var log7: Array = []
	var l7 := ProbeListener.new("W", log7)
	var err: int = o7.changed.connect(l7.on_changed_wrong)
	print("P3.connect mismatched handler returned: ", err)
	o7.poke(1)
	print("P3.after emit with int to String handler, log: ", log7)
	var o8 := ProbeOwner.new()
	var log8: Array = []
	var l8 := ProbeListener.new("R", log8)
	o8.changed.connect(l8.on_changed)
	o8.emit_wrong()
	print("P3.emit String into int-typed signal, log: ", log8)
	o8.emit_few()
	print("P3.emit too few args, log: ", log8)

	# 4. Double connect.
	var o9 := ProbeOwner.new()
	var l9 := ProbeListener.new("D", [])
	var e1: int = o9.pinged.connect(l9.on_pinged)
	var e2: int = o9.pinged.connect(l9.on_pinged)
	print("P4.double connect: ", e1, " then ", e2, " connections: ", o9.pinged.get_connections().size())

	# 5. Freed listener (RefCounted dropped) and a Node listener freed.
	var o10 := ProbeOwner.new()
	var log10: Array = []
	var l10: ProbeListener = ProbeListener.new("F", log10)
	var wr: WeakRef = weakref(l10)
	o10.pinged.connect(l10.on_pinged)
	var cb: Callable = l10.on_pinged
	print("P5.refcount with connection and callable held: ", l10.get_reference_count())
	cb = Callable()
	l10 = null
	print("P5.listener alive after last var dropped (connection only): ", wr.get_ref() != null)
	print("P5.connections left: ", o10.pinged.get_connections().size())
	o10.pinged.emit()
	print("P5.emit after listener freed, log: ", log10)
	var l11 := ProbeListener.new("G", [])
	var cb11: Callable = l11.on_pinged
	var id11: int = l11.get_instance_id()
	l11 = null
	print("P5.stored Callable after target freed: is_valid=", cb11.is_valid(), " is_null=", cb11.is_null(), " target alive=", instance_from_id(id11) != null)

	var n := Node.new()
	n.set_script(null)
	var o12 := ProbeOwner.new()
	o12.pinged.connect(n.queue_free)
	var cbn: Callable = n.get_child_count
	n.free()
	print("P5.Node freed: callable is_valid=", cbn.is_valid(), " connections left on owner: ", o12.pinged.get_connections().size())

	# 6. Re-entrancy: a handler that emits the same signal.
	for lim in [10, 100, 500, 2000]:
		var o13 := ProbeOwner.new()
		var r := Reent.new()
		r.src = o13
		r.limit = lim
		o13.pinged.connect(r.on_pinged)
		o13.pinged.emit()
		print("P6.reentrant limit ", lim, " reached depth ", r.max_depth)
	quit()
