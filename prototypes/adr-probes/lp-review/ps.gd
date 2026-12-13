# PROTOTYPE - NOT FOR PRODUCTION
@abstract class_name PartyStats2 extends RefCounted
signal health_changed(slot: int, old: int, new: int)
@abstract func is_down(slot: int) -> bool
