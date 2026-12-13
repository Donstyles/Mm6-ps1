# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
func _init():
	# abstract call via fake with wrong signature + calling abstract through base type
	var f: ChanceSource = FixedChance.new()
	print(f.next_float())
	quit(0)
