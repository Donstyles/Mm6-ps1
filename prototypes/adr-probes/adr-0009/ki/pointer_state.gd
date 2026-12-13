# PROTOTYPE - NOT FOR PRODUCTION
class_name PointerState extends RefCounted
enum Mode { LOOKING = 0, FREE = 1, HIDDEN = 2, LET_GO = 3 }
var mode: PointerState.Mode
## Window pixels, as the engine's root viewport gives them. ADR-0011 turns them into units.
var position: Vector2
