# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
func _init() -> void:
	var p: PartyBase = RealParty.new()
	var a: Array[ModifierChange] = []
	a.append(ModifierChange.new())
	var ok: bool = p.apply(a)
	print("t3 ran, ok ", ok)
	quit(0)
