# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
class K extends RefCounted:
	func m(): pass
func _initialize():
	var k := K.new()
	var lam := func(): pass
	print("lambda: obj=", lam.get_object(), " method='", lam.get_method(), "' custom=", lam.is_custom())
	var b := Callable(k, "m"); print("bound: ", b.get_object() != null, " '", b.get_method(), "'")
	var bb := k.m.bind(); print("bind: obj ok ", bb.get_object() != null, " method='", bb.get_method(), "' custom=", bb.is_custom())
	var f := k.m; print("k.m: '", f.get_method(), "' custom=", f.is_custom())
	quit(0)
