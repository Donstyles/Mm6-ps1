## The movement GDD's plain-shape test place (party movement stories 005 onward), built on a
## `FakeWorldQuery` (planes and axis-aligned boxes; no file read). The party starts at the origin
## facing -Z; every shape is placed ahead of it along -Z unless named otherwise.
class_name MovementTestPlace
extends RefCounted

## The floor's ground kind.
const STONE: StringName = &"stone"
## Where the shapes ahead begin, m along -Z (their near face is at z = -NEAR).
const NEAR: float = 2.0
## How far the shapes ahead reach along -Z, m.
const LENGTH: float = 4.0
## How tall a wall is, m.
const WALL_HEIGHT: float = 3.0
## How wide a roof or a long wall reaches either side, m.
const SIDE: float = 4.0


## A place with only the flat floor at y = 0.
static func flat(ground_kind: StringName = STONE) -> FakeWorldQuery:
	var world: FakeWorldQuery = FakeWorldQuery.new()
	world.add_plane(Plane(Vector3.UP, 0.0), ground_kind)
	return world


## Two walls ahead leaving a gap `width` m wide, centred on x = 0.
static func add_gap(world: FakeWorldQuery, width: float) -> void:
	var half: float = width * 0.5
	world.add_box(AABB(Vector3(-half - 1.0, 0.0, -NEAR - LENGTH), Vector3(1.0, WALL_HEIGHT, LENGTH)))
	world.add_box(AABB(Vector3(half, 0.0, -NEAR - LENGTH), Vector3(1.0, WALL_HEIGHT, LENGTH)))


## A roof ahead whose underside is `height` m above the floor.
static func add_roof(world: FakeWorldQuery, height: float) -> void:
	world.add_box(AABB(Vector3(-SIDE, height, -NEAR - LENGTH), Vector3(2.0 * SIDE, 1.0, LENGTH)))


## A wall across the way ahead, its near face at z = -`near`, `thickness` m thick.
static func add_wall_across(world: FakeWorldQuery, near: float, thickness: float) -> void:
	world.add_box(AABB(Vector3(-SIDE, 0.0, -near - thickness), Vector3(2.0 * SIDE, WALL_HEIGHT, thickness)))


## A long wall along the Z axis whose face is the plane x = `x`, solid on +X.
static func add_long_wall(world: FakeWorldQuery, x: float) -> void:
	world.add_plane(Plane(Vector3(-1.0, 0.0, 0.0), -x))


## An inside corner ahead: the long wall x = `x` and the cross wall z = -`near`.
static func add_corner(world: FakeWorldQuery, x: float, near: float) -> void:
	add_long_wall(world, x)
	world.add_plane(Plane(Vector3(0.0, 0.0, 1.0), -near))
