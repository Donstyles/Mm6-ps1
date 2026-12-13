# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
func _initialize() -> void:
	var src: Array = [ProbeRec3.from_row({"tell": 1.0, "acts": []})]
	src.make_read_only()
	var a: Array[ProbeRec3] = []
	a.assign(src)
	print("assign copy read_only=%s" % a.is_read_only())
	var b := Array(src, TYPE_OBJECT, &"RefCounted", ProbeRec3)
	print("constructor copy read_only=%s typed=%s script=%s" % [b.is_read_only(), b.is_typed(), b.get_typed_script() == ProbeRec3])
	b.make_read_only()
	var c: Array[ProbeRec3] = b
	print("assign typed read-only array to Array[ProbeRec3] var: read_only=%s same=%s" % [c.is_read_only(), is_same(b, c)])
	var maker: Callable = ProbeRec3.from_row
	var rec: RefCounted = maker.call({"tell": 2.0, "acts": []})
	var scr: Script = rec.get_script()
	var built := Array([], TYPE_OBJECT, &"RefCounted", scr)
	built.append(rec)
	built.make_read_only()
	var typed_var: Array[ProbeRec3] = built
	print("catalog-built typed array from the record's script: read_only=%s size=%d" % [typed_var.is_read_only(), typed_var.size()])
	quit()
