# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
func _init() -> void:
	var p: PartyBase = RealParty.new()
	var ok: bool = p.apply([ModifierChange.new()])
	print("t4 ran, ok ", ok)
	quit(0)
