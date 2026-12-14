## The fixture place's script (place pipeline story 007): a small court of open ground across
## three cells of 64 m, a shading wall beside the border x = 64, a shed with a door onto the court,
## and the east lift's cage as a mover part. It asks the layout for what a person may move.
## Read by `tests/integration/places/bake_process_test.gd` through `tools/bake_place.gd`.
extends RefCounted

const SHADER: StringName = &"spatial_env_baked"
## The court floor's squares, in metres.
const TILE: float = 4.0
## The shed's floor square, skipped by the court's floor.
const SHED_TILE: Vector2i = Vector2i(10, 2)


## Builds the fixture court on `builder` from `layout`.
func build(builder: PlaceBuilder, layout: PlaceLayout) -> void:
	var wall_height: float = layout.knob(&"wall_height")
	var gate: Vector3 = layout.anchor(&"gate_foot").origin
	builder.room(&"court", [AABB(Vector3(-8, -2, -8), Vector3(112, 30, 24))] as Array[AABB],
			Color(0, 0, 0, 0), true)
	var shed_lo: Vector3 = Vector3(SHED_TILE.x * TILE, 0, SHED_TILE.y * TILE)
	builder.room(&"shed", [AABB(shed_lo, Vector3(TILE, 3, TILE))] as Array[AABB])
	var door: OpeningRect = OpeningRect.new()
	door.centre = shed_lo + Vector3(TILE * 0.5, 1, TILE)
	door.normal = Vector3(0, 0, -1)
	door.axis_u = Vector3(1, 0, 0)
	door.axis_v = Vector3(0, 1, 0)
	door.half_u = 0.5
	door.half_v = 1.0
	builder.opening(&"shed", &"court", door)

	builder.room(&"court")
	builder.ground(&"grass")
	for i: int in range(-2, 26):
		for k: int in range(-2, 4):
			if Vector2i(i, k) == SHED_TILE:
				continue
			var x: float = i * TILE
			var z: float = k * TILE
			builder.quad(SHADER, Vector3(x, 0, z), Vector3(x + TILE, 0, z), Vector3(x + TILE, 0, z + TILE),
					Vector3(x, 0, z + TILE), Vector3.UP)
	builder.ground(&"stone")
	builder.box(SHADER, Vector3(60, 0, 0), Vector3(62, wall_height * 1.5, 8), true, 0.0)
	builder.box(SHADER, gate + Vector3(-0.5, 0, -0.5), gate + Vector3(0.5, 2, 0.5), true, 0.0)

	builder.room(&"shed")
	builder.ground(&"wood")
	builder.quad(SHADER, shed_lo, shed_lo + Vector3(TILE, 0, 0), shed_lo + Vector3(TILE, 0, TILE),
			shed_lo + Vector3(0, 0, TILE), Vector3.UP)
	builder.quad(SHADER, shed_lo + Vector3(0, 3, 0), shed_lo + Vector3(TILE, 3, 0),
			shed_lo + Vector3(TILE, 3, TILE), shed_lo + Vector3(0, 3, TILE), Vector3.DOWN)

	builder.room(&"court")
	builder.ground(cage_ground())
	builder.part(layout.mark_id(&"east_lift") + "/cage", &"lift_cage", cage_shades(), cage_travels())
	builder.box(SHADER, Vector3(30, 0, -2), Vector3(32, 2.5, 0), true, 0.0)
	builder.end_part()


## The cage's ground kind; a variant overrides it (place pipeline story 014).
func cage_ground() -> StringName:
	return &"stone"


## True when the cage is a baked part; false, a mover. A variant overrides it (story 014).
func cage_shades() -> bool:
	return false


## True when the cage travels between rooms. A variant overrides it (story 014).
func cage_travels() -> bool:
	return false
