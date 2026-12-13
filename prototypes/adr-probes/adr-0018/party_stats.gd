# PROTOTYPE - NOT FOR PRODUCTION
@abstract class_name PartyStats extends RefCounted
signal stat_changed(stat_name: StringName, old: float, new: float)
@abstract func apply(changes: Array[ModifierChange], out: ChangeAnswer) -> bool
@abstract func add_creature_bearer(id: int, bases: Dictionary[StringName, float]) -> bool
@abstract func with_default(a: int, b: int = 3) -> int
