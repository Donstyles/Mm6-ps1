# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
class Owner extends RefCounted:
	signal told(x: int)
	var back: RefCounted = null
	var queue: Array[Callable] = []
class Listener extends RefCounted:
	var owner_ref: Owner
	var got: int = 0
	func _init(o: Owner) -> void:
		owner_ref = o
	func on_told(x: int) -> void:
		got += x
	func on_told_bound(x: int, _extra: Variant) -> void:
		got += x
	func connect_plain() -> void:
		owner_ref.told.connect(on_told)
	func connect_bound() -> void:
		owner_ref.told.connect(on_told_bound.bind(self))
	func connect_lambda() -> void:
		owner_ref.told.connect(func(x: int) -> void: got += x)
	func teardown() -> void:
		for c in owner_ref.told.get_connections():
			owner_ref.told.disconnect(c.callable)
		owner_ref.queue.clear()
		owner_ref.back = null
func _case(label: String, how: Callable, do_teardown: bool) -> void:
	var before := Performance.get_monitor(Performance.OBJECT_COUNT)
	var o := Owner.new()
	var l := Listener.new(o)
	how.call(o, l)
	o.told.emit(1)
	if do_teardown:
		l.teardown()
	var wo: WeakRef = weakref(o); var wl: WeakRef = weakref(l)
	o = null; l = null
	print("  %-42s teardown=%-5s owner alive=%-5s listener alive=%-5s objects +%d" % [label, do_teardown, wo.get_ref() != null, wl.get_ref() != null, Performance.get_monitor(Performance.OBJECT_COUNT) - before])
func _initialize() -> void:
	print("P4 RefCounted lifetimes (listener holds owner; owner's signal -> listener):")
	for td in [false, true]:
		_case("plain method connection", func(o, l): l.connect_plain(), td)
		_case("bound Callable (.bind(self))", func(o, l): l.connect_bound(), td)
		_case("lambda capturing self (got += x)", func(o, l): l.connect_lambda(), td)
		_case("owner queue holds Callable(l.on_told)", func(o, l): o.queue.append(l.on_told), td)
		_case("owner holds listener in a var", func(o, l): o.back = l, td)
	await process_frame
	print("P4b orphan nodes:")
	var before_orphans := Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)
	var n := Node.new()
	print("  orphan count +", Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT) - before_orphans, " ids=", Node.get_orphan_node_ids().size())
	n.free()
	print("  after free +", Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT) - before_orphans, " ids=", Node.get_orphan_node_ids().size())
	var parent := Node.new(); root.add_child(parent)
	var child := Node.new(); parent.add_child(child)
	parent.remove_child(child)
	print("  removed child, not freed: orphan +", Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT) - before_orphans)
	child.free(); parent.free()
	quit()
