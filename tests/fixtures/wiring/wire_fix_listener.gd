## Fixture listener: handlers for `WireFixOwnerBase`'s signals, some deliberately wrong.
class_name WireFixListener
extends RefCounted


## A different inner class, which reflects as RefCounted like the signal's.
class Other:
	extends RefCounted
	var y: int = 0


# Correct: a base of the signal's record type is assignable.
func _on_got(_rec: WireFixRec, _n: int) -> void:
	pass


# Fault: a class unrelated to the signal's.
func _on_got_wrong(_rec: WireFixOther, _n: int) -> void:
	pass


# Fault: one parameter too few.
func _on_got_few(_rec: WireFixRec) -> void:
	pass


# Correct.
func _on_went(_slot: int) -> void:
	pass


# Correct handler, connected with a flag (fault).
func _on_went_flagged(_slot: int) -> void:
	pass


# Fault: an inner-class argument.
func _on_held(_inner: WireFixListener.Other) -> void:
	pass


# Correct: same typed array.
func _on_listed(_recs: Array[WireFixRec]) -> void:
	pass


# Correct.
func _on_kinded(_kind: WireFixEnumA.Kind) -> void:
	pass


# Fault: a different enum.
func _on_kinded_other(_kind: WireFixEnumB.Kind) -> void:
	pass


# Fault when connected: the signal is not on the narrow base.
func _on_only(_slot: int) -> void:
	pass
