# PROTOTYPE - NOT FOR PRODUCTION
class_name RealParty extends PartyStats
func apply(changes: Array[ModifierChange], out: ChangeAnswer) -> bool:
	out.accepted = true
	for i in changes.size():
		if changes[i].value == 0.0:
			out.accepted = false; out.failed_index = i; out.reason = &"zero"
			break
	if out.accepted:
		stat_changed.emit(&"x", 0.0, 1.0)
	return out.accepted
func add_creature_bearer(id: int, bases: Dictionary[StringName, float]) -> bool:
	return bases.size() > 0
func with_default(a: int, b: int = 3) -> int:
	return a + b
