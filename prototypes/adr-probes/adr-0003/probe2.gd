# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
func _init() -> void:
	var i: int = 9007199254740991
	var f: float = float(i)
	print("f==i ", int(f) == i, " f: ", JSON.stringify(f), " full: ", JSON.stringify(f, "", true, true))
	var lit: float = 9007199254740991.0
	print("literal int(): ", int(lit))
	var p = JSON.parse_string("9007199254740991")
	print("p==f ", p == f, " stringify(p): ", JSON.stringify(p), " full: ", JSON.stringify(p, "", true, true))
	print("stringify(int(p)): ", JSON.stringify(int(p)))
	quit()
