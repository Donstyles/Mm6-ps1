## Local streams for reproducible scenery and animation, independent of gameplay rolls.
class_name SceneryChance
extends RefCounted

static func stream(initial: int) -> RandomNumberGenerator:
	var source := RandomNumberGenerator.new()
	source.seed = initial
	return source
