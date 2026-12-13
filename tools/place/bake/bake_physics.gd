## The engine checks of the bake's own rays (ADR-0001 Decision 14, "The bake's own rays"): Jolt
## set explicitly, physics on the main thread, `--fixed-fps 60`, bodies added from the first
## `_process`, and one ray at a known triangle cast before baking, which must hit it.
##
## Rays cast against a `TriangleMesh` (the light) need none of this; the rays through the physics
## server (snapping, probes, floors: stories 012 to 015) do.
##
## Example: `var faults := BakePhysics.setup_faults(delta)`; then `BakePhysics.check_known_ray(space)`.
class_name BakePhysics
extends RefCounted

## The physics engine the bake must run under, as the project setting names it.
const ENGINE: String = "Jolt Physics"
## The project setting that names the 3D physics engine.
const ENGINE_SETTING: String = "physics/3d/physics_engine"
## The project setting that would move physics off the main thread.
const THREAD_SETTING: String = "physics/3d/run_on_separate_thread"
## The frame time `--fixed-fps 60` gives every process frame (measured in 4.7.2 headless).
const FIXED_DELTA: float = 1.0 / 60.0
## The known triangle, far below any place, and the ray cast at it.
const KNOWN_TRIANGLE: PackedVector3Array = [Vector3(-1, -9000, -1), Vector3(1, -9000, -1), Vector3(0, -9000, 1)]
const KNOWN_FROM: Vector3 = Vector3(0, -8999, 0)
const KNOWN_TO: Vector3 = Vector3(0, -9001, 0)
const KNOWN_HIT: Vector3 = Vector3(0, -9000, 0)
## How far a hit may be from where it was expected, in metres.
const HIT_TOLERANCE: float = 0.01


## Returns the physics engine the project names.
static func engine_name() -> String:
	return str(ProjectSettings.get_setting(ENGINE_SETTING, ""))


## Returns one line for each engine condition not met, given the first process frame's `delta`.
static func setup_faults(first_delta: float) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	if engine_name() != ENGINE:
		out.append("the physics engine is '%s', not '%s' (project setting %s)" % [engine_name(), ENGINE, ENGINE_SETTING])
	if bool(ProjectSettings.get_setting(THREAD_SETTING, false)):
		out.append("physics runs on a separate thread (%s); the bake needs the main thread" % THREAD_SETTING)
	if absf(first_delta - FIXED_DELTA) > 1e-9:
		out.append("the first frame's delta is %s s, not 1/60: start the bake with --fixed-fps 60" % first_delta)
	return out


## Casts the ray at the known triangle in `space`; returns "" on a hit where expected, else why.
static func check_known_ray(space: RID) -> String:
	return check_ray(space, KNOWN_TRIANGLE, KNOWN_FROM, KNOWN_TO, KNOWN_HIT)


## Adds a static body of the one triangle `triangle` (both faces collide) to `space`, casts a ray
## from `from` to `to`, frees the body and its shape, and returns "" when the ray hit within
## `HIT_TOLERANCE` of `expected`, else a line naming the miss.
static func check_ray(space: RID, triangle: PackedVector3Array, from: Vector3, to: Vector3,
		expected: Vector3) -> String:
	var shape: RID = PhysicsServer3D.concave_polygon_shape_create()
	PhysicsServer3D.shape_set_data(shape, {"faces": triangle, "backface_collision": true})
	var body: RID = PhysicsServer3D.body_create()
	PhysicsServer3D.body_set_mode(body, PhysicsServer3D.BODY_MODE_STATIC)
	PhysicsServer3D.body_add_shape(body, shape)
	PhysicsServer3D.body_set_state(body, PhysicsServer3D.BODY_STATE_TRANSFORM, Transform3D.IDENTITY)
	PhysicsServer3D.body_set_space(body, space)
	var state: PhysicsDirectSpaceState3D = PhysicsServer3D.space_get_direct_state(space)
	var hit: Dictionary = {}
	if state != null:
		hit = state.intersect_ray(PhysicsRayQueryParameters3D.create(from, to))
	PhysicsServer3D.free_rid(body)
	PhysicsServer3D.free_rid(shape)
	if hit.is_empty():
		return "the known ray from %s to %s missed its triangle" % [from, to]
	var at: Vector3 = hit["position"]
	if at.distance_to(expected) > HIT_TOLERANCE:
		return "the known ray hit at %s, not at %s" % [at, expected]
	return ""
