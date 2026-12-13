# PROTOTYPE - NOT FOR PRODUCTION
class_name RealParty extends PartyBase
func apply(changes: Array[ModifierChange]) -> bool:
	return changes.size() > 0
