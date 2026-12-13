# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
## Probe 5: does CONNECT_DEFAULT exist in 4.7.2? (A parse error here means it does not.)

func _initialize() -> void:
	var o := ProbeOwner.new()
	var l := ProbeListener.new("x", [])
	o.pinged.connect(l.on_pinged, CONNECT_DEFAULT)
	print("P5.CONNECT_DEFAULT parsed")
	quit()
