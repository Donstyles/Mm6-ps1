# PROTOTYPE - NOT FOR PRODUCTION
class_name ActDefProbe extends RefCounted
## One act row. Sealed after from_row.
var id: StringName:
	set(value): if _write_ok(&"id"): id = value
var tell: float:
	set(value):
		if _write_ok(&"tell"):
			tell = value
var _sealed: bool = false
static func from_row(row: Dictionary) -> ActDefProbe:
	var act := ActDefProbe.new()
	act.id = row["id"]
	act.tell = row["tell"]
	act._sealed = true
	return act
func _write_ok(field: StringName) -> bool:
	if _sealed:
		push_error("ActDef is read-only: %s" % field)
	return not _sealed
