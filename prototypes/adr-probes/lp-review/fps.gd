# PROTOTYPE - NOT FOR PRODUCTION
class_name FakeParty2 extends PartyStats2
func is_down(slot: int) -> bool: return false
func fire() -> void: health_changed.emit(1, 5, 3)
