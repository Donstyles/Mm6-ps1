# PROTOTYPE - NOT FOR PRODUCTION
class_name ProbeRec3 extends RefCounted
## Fields set once by from_row, then sealed: a write after that is refused loudly and changes nothing.
var tell: float:
	set(value):
		if _sealed:
			push_error("ProbeRec3 is read-only: tell")
			return
		tell = value
var acts: Array[StringName]:
	set(value):
		if _sealed:
			push_error("ProbeRec3 is read-only: acts")
			return
		acts = value
var _sealed := false
static func from_row(row: Dictionary) -> ProbeRec3:
	var r := ProbeRec3.new()
	r.tell = row["tell"]
	var a: Array[StringName] = []
	for s in row["acts"]: a.append(StringName(s))
	a.make_read_only()
	r.acts = a
	r._sealed = true
	return r
