# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
func _initialize() -> void:
	step_bom()
	step_getter()
	step_setter_refuses()
	step_array()
	step_dict()
	step_nested()
	step_typed_array_in_record()
	quit()
func step_bom() -> void:
	print("== BOM through FileAccess")
	var f := FileAccess.open("user://bom.json", FileAccess.WRITE)
	f.store_buffer(PackedByteArray([0xEF, 0xBB, 0xBF]) + "{\"a\": 1}".to_utf8_buffer())
	f.close()
	var t := FileAccess.get_file_as_string("user://bom.json")
	print("get_file_as_string len=%d first=%d parse err=%d" % [t.length(), t.unicode_at(0), JSON.new().parse(t)])
	var f2 := FileAccess.open("user://bom.json", FileAccess.READ)
	var t2 := f2.get_as_text()
	print("get_as_text len=%d first=%d parse err=%d" % [t2.length(), t2.unicode_at(0), JSON.new().parse(t2)])
	var raw := FileAccess.get_file_as_bytes("user://bom.json")
	print("bytes then get_string_from_utf8: first=%d" % raw.get_string_from_utf8().unicode_at(0))
func step_getter() -> void:
	print("== getter-only property")
	var r := ProbeRec.new(&"a", 0.5, 2, PackedFloat32Array([1, 2, 3]))
	r.set("tell", 9.0)
	print("after set('tell'): tell=%s" % r.tell)
	var times := r.times
	times[0] = 99.0
	print("after editing a copy of times: times=%s" % r.times)
func step_setter_refuses() -> void:
	print("== setter that refuses")
	var r := ProbeRec2.new()
	r.tell = 9.0
	print("after assign: tell=%s" % r.tell)
func step_array() -> void:
	print("== make_read_only array")
	var a: Array[int] = [1, 2, 3]
	a.make_read_only()
	print("is_read_only=%s" % a.is_read_only())
	a[0] = 7
	print("array after index write: %s" % [a])
func step_dict() -> void:
	print("== make_read_only dict")
	var d := {"x": 1}
	d.make_read_only()
	d["x"] = 2
	print("dict after write: %s" % [d])
func step_nested() -> void:
	print("== nested")
	var nested := {"inner": [1, 2]}
	nested.make_read_only()
	nested["inner"].append(3)
	print("nested inner after append: %s" % [nested])
func step_typed_array_in_record() -> void:
	print("== array returned by getter is the same object?")
	var holder := ArrHolder.new()
	var got: Array[StringName] = holder.acts
	got.append(&"x")
	print("holder.acts after append on returned array: %s" % [holder.acts])
class ArrHolder:
	var acts: Array[StringName]:
		get: return _acts
	var _acts: Array[StringName] = [&"a"]
