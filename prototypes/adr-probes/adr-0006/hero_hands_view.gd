# PROTOTYPE - NOT FOR PRODUCTION
## Read-only view of the heroes' hands, and the hands' announcements (Hero actions rule 28).
@abstract class_name HeroHandsView extends RefCounted
signal act_began(slot: int, act_slot: int, act_id: StringName, windup: float)
signal act_released(slot: int, act_id: StringName, fizzled: bool, whiffed: bool, next_length: float)
signal act_broken(slot: int, act_id: StringName, during: StringName, cause: StringName)
signal hand_changed(slot: int, old_state: int, new_state: int, length: float)
signal hero_ready(slot: int)
signal up_changed(slot: int, old_slot: int, cause: StringName)
signal press_refused(button: StringName, slot: int, reason: StringName)
## True only while this owner is emitting one burst of announcements. Tests and debug asserts only.
@abstract func is_announcing() -> bool
