# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
## Probe 6: a listener disconnects everything connected to it with get_incoming_connections().

func _initialize() -> void:
	var o := ProbeOwner.new()
	var o2 := ProbeOwner.new()
	var log: Array = []
	var l := ProbeListener.new("L", log)
	o.pinged.connect(l.on_pinged)
	o.changed.connect(l.on_changed)
	o2.pinged.connect(l.on_pinged)
	var inc: Array = l.get_incoming_connections()
	print("P6.incoming count ", inc.size(), " keys ", inc[0].keys())
	for c in inc:
		(c["signal"] as Signal).disconnect(c["callable"])
	print("P6.after teardown incoming ", l.get_incoming_connections().size(), " owner connections ", o.pinged.get_connections().size() + o.changed.get_connections().size() + o2.pinged.get_connections().size())
	quit()
