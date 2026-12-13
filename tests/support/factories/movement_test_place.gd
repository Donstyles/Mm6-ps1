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
## How far a step, a ledge's far floor or a gap's far side runs on, m.
const LONG: float = 40.0
## How deep a box under a top reaches, m.
const DEEP: float = 100.0
## Story 014's course (`course()`), m and degrees: the long wall's face, the stair's first face,
## its risers, their height and depth, the platform's ledge, the slope's foot, angle and rise.
const COURSE_WALL_X: float = 1.5
const COURSE_STAIR: float = 4.0
const COURSE_RISERS: int = 2
const COURSE_RISER: float = 0.3
const COURSE_TREAD: float = 0.6
const COURSE_LEDGE: float = 9.0
const COURSE_SLOPE: float = 13.0
const COURSE_SLOPE_DEG: float = 20.0
const COURSE_SLOPE_RISE: float = 0.5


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


## A step ahead `height` m high, its near face at z = -NEAR, running `LONG` m on.
static func add_step(world: FakeWorldQuery, height: float, ground_kind: StringName = STONE) -> void:
	world.add_box(AABB(Vector3(-SIDE, 0.0, -NEAR - LONG), Vector3(2.0 * SIDE, height, LONG)), ground_kind)


## A place whose top, at y = `height`, ends at the edge z = -NEAR; the floor below is y = 0. The
## party starts on the top at (0, `height`, 0).
static func ledge(height: float, top_kind: StringName = STONE,
		floor_kind: StringName = STONE) -> FakeWorldQuery:
	var world: FakeWorldQuery = FakeWorldQuery.new()
	world.add_plane(Plane(Vector3.UP, 0.0), floor_kind)
	world.add_box(AABB(Vector3(-SIDE, 0.0, -NEAR), Vector3(2.0 * SIDE, height, NEAR + SIDE)), top_kind)
	return world


## A flight of `count` steps going down, each `riser` m, `tread` m deep, from the top at y = 0 whose
## edge is z = -NEAR; the floor below is y = -`riser` x `count`.
static func flight_down(riser: float, tread: float, count: int) -> FakeWorldQuery:
	var world: FakeWorldQuery = FakeWorldQuery.new()
	world.add_plane(Plane(Vector3.UP, -riser * float(count)), STONE)
	for index: int in count:
		var top: float = -riser * float(index)
		world.add_box(AABB(Vector3(-SIDE, -DEEP, -NEAR - tread * float(index)),
				Vector3(2.0 * SIDE, DEEP + top, NEAR + SIDE + tread * float(index))), STONE)
	return world


## A level floor at y = 0 with a gap `width` m wide across the way, its near edge at z = -NEAR; the
## pit's floor is `depth` m down.
static func floor_gap(width: float, depth: float) -> FakeWorldQuery:
	var world: FakeWorldQuery = FakeWorldQuery.new()
	world.add_plane(Plane(Vector3.UP, -depth), STONE)
	world.add_box(AABB(Vector3(-SIDE, -DEEP, -NEAR), Vector3(2.0 * SIDE, DEEP, NEAR + SIDE)), STONE)
	world.add_box(AABB(Vector3(-SIDE, -DEEP, -NEAR - width - LONG), Vector3(2.0 * SIDE, DEEP, LONG)), STONE)
	return world


## A slope of `degrees` going down along -Z from the top at y = `top` (its edge at z = -NEAR) to the
## floor at y = `bottom`; the party starts on the top.
static func slope_down(degrees: float, top: float, bottom: float) -> FakeWorldQuery:
	var world: FakeWorldQuery = FakeWorldQuery.new()
	world.add_plane(Plane(Vector3.UP, bottom), STONE)
	world.add_box(AABB(Vector3(-SIDE, bottom - DEEP, -NEAR), Vector3(2.0 * SIDE, DEEP + top - bottom,
			NEAR + SIDE)), STONE)
	var angle: float = deg_to_rad(degrees)
	var normal: Vector3 = Vector3(0.0, cos(angle), -sin(angle))
	var run: float = (top - bottom) / tan(angle)
	world.add_plane(Plane(normal, normal.dot(Vector3(0.0, top, -NEAR))), STONE, 1,
			AABB(Vector3(-SIDE, bottom - 1.0, -NEAR - run), Vector3(2.0 * SIDE, top - bottom + 2.0, run)))
	return world


## A slope of `degrees` going up along -Z from the floor at y = 0 (its foot at z = -NEAR), rising
## `rise` m, with a top beyond it.
static func slope_up(degrees: float, rise: float) -> FakeWorldQuery:
	var world: FakeWorldQuery = flat()
	add_slope_up(world, degrees, rise, NEAR)
	return world


## A slope of `degrees` going up along -Z from the floor at y = 0, its foot at z = -`foot`, rising
## `rise` m, with a top `LONG` m long beyond it.
static func add_slope_up(world: FakeWorldQuery, degrees: float, rise: float, foot: float) -> void:
	var angle: float = deg_to_rad(degrees)
	var normal: Vector3 = Vector3(0.0, cos(angle), sin(angle))
	var run: float = rise / tan(angle)
	world.add_plane(Plane(normal, normal.dot(Vector3(0.0, 0.0, -foot))), STONE, 1,
			AABB(Vector3(-SIDE, -1.0, -foot - run), Vector3(2.0 * SIDE, rise + 2.0, run)))
	world.add_box(AABB(Vector3(-SIDE, 0.0, -foot - run - LONG), Vector3(2.0 * SIDE, rise, LONG)), STONE)


## Party movement story 014's course (AC-26's test place): the floor at y = 0; a long wall whose
## face is x = `COURSE_WALL_X` (solid on +X); a stair of `COURSE_RISERS` risers `COURSE_RISER` m
## high and `COURSE_TREAD` m deep up from z = -`COURSE_STAIR` to a platform whose far edge,
## z = -`COURSE_LEDGE`, is a ledge down to the floor; and a slope of `COURSE_SLOPE_DEG` rising
## `COURSE_SLOPE_RISE` m from its foot at z = -`COURSE_SLOPE`. The party starts at the origin.
static func course() -> FakeWorldQuery:
	var world: FakeWorldQuery = flat()
	add_long_wall(world, COURSE_WALL_X)
	for index: int in COURSE_RISERS:
		var near: float = COURSE_STAIR + COURSE_TREAD * float(index)
		world.add_box(AABB(Vector3(-SIDE, 0.0, -COURSE_LEDGE),
				Vector3(2.0 * SIDE, COURSE_RISER * float(index + 1), COURSE_LEDGE - near)), STONE)
	add_slope_up(world, COURSE_SLOPE_DEG, COURSE_SLOPE_RISE, COURSE_SLOPE)
	return world


## A floor at y = 0 whose edge is z = -`edge`, with nothing beyond or below it: a pit with no
## bottom (party movement story 011). The test sets the world's `fall_out` height.
static func pit(edge: float = NEAR) -> FakeWorldQuery:
	var world: FakeWorldQuery = FakeWorldQuery.new()
	world.add_box(AABB(Vector3(-SIDE, -1.0, -edge), Vector3(2.0 * SIDE, 1.0, edge + SIDE)), STONE)
	return world


## The pit's floor (edge z = -`edge`) with a ledge `drop` m lower and `length` m long beyond its
## edge, and nothing beyond the ledge (party movement story 011).
static func ledge_over_pit(drop: float, length: float, edge: float = NEAR) -> FakeWorldQuery:
	var world: FakeWorldQuery = pit(edge)
	world.add_box(AABB(Vector3(-SIDE, -drop - 1.0, -edge - length), Vector3(2.0 * SIDE, 1.0, length)), STONE)
	return world
