# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
## Probe 3: when CONNECT_DEFERRED and call_deferred run against a _process-driven frame.

var log: Array = []
var loop: Loop

class Loop extends Node:
	var frame: int = 0
	var log_to: Array
	var src: ProbeOwner
	func _process(_delta: float) -> void:
		frame += 1
		log_to.append("f%d:process-start" % frame)
		if frame == 2:
			src.pinged.emit()
			log_to.append("f%d:emitted(deferred connection)" % frame)
			call_deferred(&"later", "call_deferred")
			log_to.append("f%d:call_deferred queued" % frame)
		log_to.append("f%d:process-end" % frame)
	func _physics_process(_delta: float) -> void:
		log_to.append("f%d:physics" % frame)
	func later(what: String) -> void:
		log_to.append("f%d:%s ran" % [frame, what])
		if what == "call_deferred":
			call_deferred(&"later", "nested call_deferred")
	func on_pinged() -> void:
		log_to.append("f%d:deferred listener ran" % frame)

func _initialize() -> void:
	loop = Loop.new()
	loop.log_to = log
	loop.src = ProbeOwner.new()
	loop.src.pinged.connect(loop.on_pinged, CONNECT_DEFERRED)
	root.add_child(loop)
	process_frame.connect(func() -> void: log.append("f%d:SceneTree.process_frame" % loop.frame))

func _process(_delta: float) -> bool:
	log.append("f%d:SceneTree._process (main loop)" % loop.frame)
	if loop.frame >= 4:
		for l in log:
			print("P3 ", l)
		return true
	return false
