# PROTOTYPE - NOT FOR PRODUCTION
@abstract class_name ProbeOwnerBase extends RefCounted
signal changed(slot: int, old: int, new: int, reason: StringName)
signal pinged()
@abstract func poke(slot: int) -> void
