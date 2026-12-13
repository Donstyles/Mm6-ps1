## Hits' test place (design/gdd/hits-damage-and-defence.md, Acceptance Criteria preamble: "a flat
## floor, a wall, a ledge and a pit of stated sizes"), built in a `ScratchSpace` with server static
## bodies on the cell-chunk layer (ADR-0010 Decision 1) and asked through a real
## `PhysicsWorldQuery` (Hits stories 013 and 014). Bodies are never in the engine (ADR-0010
## Decision 8): stand-in creatures and the party are `MoverRegistry` cylinders the test sets.
##
## A stand-in for ADR-0008 Decision 12's `PlaceHarness`, which needs World structure (no stories
## yet): this place has no cells, navigation or parts, only the static geometry Hits' sight asks.
##
## The place has one station per feature, far enough apart that no question at one reaches
## another. The party stands at a station's feet facing north (facing 0 looks along -Z). Every
## size is a constant below. `free_all()` must be called in `after_each` (bodies, then shapes,
## then the world).
class_name HitsTestPlace
extends RefCounted

## The open floor, nothing near (AC-02, AC-03, AC-07's second case, AC-16, AC-49).
const OPEN: Vector3 = Vector3(0.0, 0.0, 0.0)
## A wall 0.2 m thick whose near face is 0.4 m north of the party's middle (AC-07).
const WALL: Vector3 = Vector3(20.0, 0.0, 0.0)
## A ledge whose top is `LEDGE_LOW_TOP` above the floor (AC-06, touched).
const LEDGE_LOW: Vector3 = Vector3(40.0, 0.0, 0.0)
## A ledge whose top is `LEDGE_HIGH_TOP` above the floor (AC-06, not touched).
const LEDGE_HIGH: Vector3 = Vector3(50.0, 0.0, 0.0)
## A pit `PIT_DEPTH` deep north of the party (Edge Cases, "Touching": a pit whose top is below
## `reach_low`).
const PIT: Vector3 = Vector3(60.0, 0.0, 0.0)
## A pillar between the party and a burst's centre `PILLAR_BURST_DISTANCE` north (AC-16).
const PILLAR: Vector3 = Vector3(80.0, 0.0, 0.0)

## The floor's extent, metres, at height 0, laid in quads of `FLOOR_QUAD`.
const FLOOR_LOW: Vector2 = Vector2(-15.0, -15.0)
const FLOOR_HIGH: Vector2 = Vector2(95.0, 15.0)
const FLOOR_QUAD: float = 1.0
## The wall: its near face north of the station, thickness, half width and height, metres.
const WALL_NEAR: float = 0.4
const WALL_THICKNESS: float = 0.2
const WALL_HALF_WIDTH: float = 1.5
const WALL_HEIGHT: float = 3.0
## AC-06's two ledge tops above the floor, metres.
const LEDGE_LOW_TOP: float = 2.1
const LEDGE_HIGH_TOP: float = 2.3
## A ledge's front edge north of the station, its depth north and half width, metres. A stand-in
## 1 m north stands on the ledge (its middle 0.3 m past the edge), and the sight line from the
## middle of the band (1.1 m) to its middle clears the lip of either ledge, so AC-06 is decided
## by the band alone.
const LEDGE_EDGE: float = 0.7
const LEDGE_DEPTH: float = 3.4
const LEDGE_HALF_WIDTH: float = 2.0
## The pit: its opening from 1 m to 3 m north and 1 m to each side, `PIT_DEPTH` deep, metres.
const PIT_NEAR: float = 1.0
const PIT_FAR: float = 3.0
const PIT_HALF_WIDTH: float = 1.0
const PIT_DEPTH: float = 2.0
## The pillar: its middle north of the station, half sizes and height, metres.
const PILLAR_MIDDLE: float = 1.6
const PILLAR_HALF: Vector2 = Vector2(0.3, 0.2)
const PILLAR_HEIGHT: float = 3.0
## AC-16's burst centre north of the pillar station's party middle, metres.
const PILLAR_BURST_DISTANCE: float = 3.2

## The scratch world holding the place's bodies.
var space: ScratchSpace = ScratchSpace.new()
## The real world query over `space`; `setup` hands it the registry.
var query: PhysicsWorldQuery = PhysicsWorldQuery.new()


## Builds the floor (with the pit's opening left out), the wall, the two ledges, the pit and the
## pillar.
func _init() -> void:
	space.add_trimesh(_floor_with_pit_opening(), ScratchSpace.LAYER_CHUNK)
	space.add_trimesh(ScratchSpace.box_faces(
			Vector3(WALL.x - WALL_HALF_WIDTH, 0.0, WALL.z - WALL_NEAR - WALL_THICKNESS),
			Vector3(WALL.x + WALL_HALF_WIDTH, WALL_HEIGHT, WALL.z - WALL_NEAR)), ScratchSpace.LAYER_CHUNK)
	_add_ledge(LEDGE_LOW, LEDGE_LOW_TOP)
	_add_ledge(LEDGE_HIGH, LEDGE_HIGH_TOP)
	space.add_trimesh(_pit_faces(), ScratchSpace.LAYER_CHUNK)
	space.add_trimesh(ScratchSpace.box_faces(
			Vector3(PILLAR.x - PILLAR_HALF.x, 0.0, PILLAR.z - PILLAR_MIDDLE - PILLAR_HALF.y),
			Vector3(PILLAR.x + PILLAR_HALF.x, PILLAR_HEIGHT, PILLAR.z - PILLAR_MIDDLE + PILLAR_HALF.y)),
			ScratchSpace.LAYER_CHUNK)


## Sets the query up over `registry` (ADR-0010: every cell queryable, no ground kinds).
func setup(registry: MoverRegistry, logger: Log) -> void:
	query.setup(space.world, registry, null, null, CollisionKnobs.from_row(CollisionData.knobs()), logger)


## Frees every body, then every shape, then the world.
func free_all() -> void:
	query = null
	space.free_all()


## A point `north` metres north of `station` and `east` metres east, `up` above the floor.
static func at(station: Vector3, north: float, east: float = 0.0, up: float = 0.0) -> Vector3:
	return station + Vector3(east, up, -north)


func _add_ledge(station: Vector3, top: float) -> void:
	space.add_trimesh(ScratchSpace.box_faces(
			Vector3(station.x - LEDGE_HALF_WIDTH, 0.0, station.z - LEDGE_EDGE - LEDGE_DEPTH),
			Vector3(station.x + LEDGE_HALF_WIDTH, top, station.z - LEDGE_EDGE)), ScratchSpace.LAYER_CHUNK)


# The floor's quads, front faces up, leaving out those inside the pit's opening.
static func _floor_with_pit_opening() -> PackedVector3Array:
	var faces: PackedVector3Array = PackedVector3Array()
	var nx: int = roundi((FLOOR_HIGH.x - FLOOR_LOW.x) / FLOOR_QUAD)
	var nz: int = roundi((FLOOR_HIGH.y - FLOOR_LOW.y) / FLOOR_QUAD)
	for i: int in nx:
		for k: int in nz:
			var xa: float = FLOOR_LOW.x + FLOOR_QUAD * i
			var za: float = FLOOR_LOW.y + FLOOR_QUAD * k
			var xb: float = xa + FLOOR_QUAD
			var zb: float = za + FLOOR_QUAD
			if _in_pit_opening((xa + xb) * 0.5, (za + zb) * 0.5):
				continue
			ScratchSpace.quad(faces, Vector3(xa, 0.0, za), Vector3(xb, 0.0, za), Vector3(xb, 0.0, zb),
					Vector3(xa, 0.0, zb))
	return faces


static func _in_pit_opening(x: float, z: float) -> bool:
	return absf(x - PIT.x) < PIT_HALF_WIDTH and z < PIT.z - PIT_NEAR and z > PIT.z - PIT_FAR


# The pit's four sides and its bottom.
static func _pit_faces() -> PackedVector3Array:
	var faces: PackedVector3Array = PackedVector3Array()
	var x0: float = PIT.x - PIT_HALF_WIDTH
	var x1: float = PIT.x + PIT_HALF_WIDTH
	var z0: float = PIT.z - PIT_FAR
	var z1: float = PIT.z - PIT_NEAR
	var low: float = -PIT_DEPTH
	ScratchSpace.quad(faces, Vector3(x0, low, z0), Vector3(x1, low, z0), Vector3(x1, low, z1), Vector3(x0, low, z1))
	ScratchSpace.quad(faces, Vector3(x0, low, z0), Vector3(x0, 0.0, z0), Vector3(x1, 0.0, z0), Vector3(x1, low, z0))
	ScratchSpace.quad(faces, Vector3(x0, low, z1), Vector3(x1, low, z1), Vector3(x1, 0.0, z1), Vector3(x0, 0.0, z1))
	ScratchSpace.quad(faces, Vector3(x0, low, z0), Vector3(x0, low, z1), Vector3(x0, 0.0, z1), Vector3(x0, 0.0, z0))
	ScratchSpace.quad(faces, Vector3(x1, low, z0), Vector3(x1, 0.0, z0), Vector3(x1, 0.0, z1), Vector3(x1, low, z1))
	return faces
