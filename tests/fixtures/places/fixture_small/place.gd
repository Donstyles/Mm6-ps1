## The smallest fixture place (place pipeline story 016): one open-air room, an 8 m square of
## grass in one cell and a low stone wall around it (the outer bound, story 012), so `tools/bake_all.gd` and the layout root's button have a place that bakes
## in about a second. Read by `tests/integration/places/place_bake_commands_test.gd`.
extends RefCounted

const SHADER: StringName = &"spatial_env_baked"
## The square's side, in metres.
const SIDE: float = 8.0
## The wall's height and thickness, in metres.
const WALL_HIGH: float = 2.5
const WALL_THICK: float = 0.5


## Builds the square on `builder`; the layout holds no mark.
func build(builder: PlaceBuilder, _layout: PlaceLayout) -> void:
	builder.room(&"yard", [AABB(Vector3(-1, -2, -1), Vector3(SIDE + 2, 10, SIDE + 2))] as Array[AABB],
			Color(0, 0, 0, 0), true)
	builder.ground(&"grass")
	builder.quad(SHADER, Vector3(0, 0, 0), Vector3(SIDE, 0, 0), Vector3(SIDE, 0, SIDE), Vector3(0, 0, SIDE),
			Vector3.UP)
	builder.ground(&"stone")
	var t: float = WALL_THICK
	builder.box(SHADER, Vector3(-t, 0, -t), Vector3(0, WALL_HIGH, SIDE + t), true, 0.0)
	builder.box(SHADER, Vector3(SIDE, 0, -t), Vector3(SIDE + t, WALL_HIGH, SIDE + t), true, 0.0)
	builder.box(SHADER, Vector3(0, 0, -t), Vector3(SIDE, WALL_HIGH, 0), true, 0.0)
	builder.box(SHADER, Vector3(0, 0, SIDE), Vector3(SIDE, WALL_HIGH, SIDE + t), true, 0.0)
