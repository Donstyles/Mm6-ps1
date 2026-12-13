# PROTOTYPE - NOT FOR PRODUCTION
class_name FakeParty extends PartyStats
var calls: int = 0
func apply(changes: Array[ModifierChange], out: ChangeAnswer) -> bool:
	calls += 1
	out.accepted = true
	return true
func add_creature_bearer(id: int, bases: Dictionary[StringName, float]) -> bool:
	return true
func with_default(a: int, b: int = 3) -> int:
	return a * b
