# PROTOTYPE - NOT FOR PRODUCTION
class_name Hud2 extends RefCounted
var seen := 0
func setup(stats: PartyStats2) -> void:
	stats.health_changed.connect(func(s: int, o: int, n: int) -> void: seen += 1)
