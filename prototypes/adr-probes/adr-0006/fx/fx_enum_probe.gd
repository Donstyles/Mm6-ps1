# PROTOTYPE - NOT FOR PRODUCTION
class_name FxEnumProbe extends RefCounted
enum Kind { A, B }
signal kinded(k: FxEnumProbe.Kind)
func _on_kinded(k: FxEnumProbe.Kind) -> void:
	pass
func _on_kinded_int(k: int) -> void:
	pass
