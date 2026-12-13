# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
func _init() -> void:
	var p: PartyBase = RealParty.new()
	var a: Array = []
	a.append(ModifierChange.new())
	print("t2 calling")
	var ok: bool = p.apply(a)
	print("t2 ran, ok ", ok)
	quit(0)
