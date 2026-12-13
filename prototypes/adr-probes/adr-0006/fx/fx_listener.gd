# PROTOTYPE - NOT FOR PRODUCTION
class_name FxListener extends RefCounted
class Other extends RefCounted:
	var y: int = 0
## Good: takes a base of the signal's record type (assignable).
func _on_got(rec: FxRec, n: int) -> void:
	pass
## Wrong type.
func _on_got_wrong(rec: FxOther, n: int) -> void:
	pass
## Wrong count.
func _on_went(slot: int, extra: int) -> void:
	pass
## Inner-class trap: a different inner class, which reflects as RefCounted like the signal's.
func _on_held(r: FxListener.Other) -> void:
	pass
## Typed array: same element type.
func _on_listed(recs: Array[FxRec]) -> void:
	pass
## Typed array, wrong element type.
func _on_listed_wrong(recs: Array[FxOther]) -> void:
	pass
func _on_only(slot: int) -> void:
	pass
