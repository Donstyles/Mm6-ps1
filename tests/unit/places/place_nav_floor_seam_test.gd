## Place pipeline story 090, lead ruling 15: the navigation bake's floor check casts one ray at a
## polygon's centre, and a ray cast exactly on the edge two collision chunk bodies share can miss
## both. On a miss the check casts again 0.02 m away in plus and minus x and z, so a floor split
## across two chunks counts as present, while a polygon over no floor still fails
## (ADR-0001 Decision 15).
##
## The two chunk bodies are made by hand on the physics server in a scratch `World3D`, one triangle
## of a floor quad each, as the bake split them at (29.625, 0.25, 22.625) in proving_stack, and each
## with one far wall triangle that gives it the bounds that chunk had (measured in the bake: the two
## chunks found that floor at heights 0.000002 and -0.000001, so the shared edge is not the same in
## both, and a ray down it missed both). Without those bounds the ray hits. They are freed in
## `after_each`.
extends "res://tests/support/test_case.gd"

## The floor quad's corners in x and z (the cell the seam was found in), at floor height 0.
const QUAD_LO: Vector2 = Vector2(29.5, 22.5)
const QUAD_HI: Vector2 = Vector2(30.0, 23.0)
## The two chunks' bounds in proving_stack's bake (chunks 9 and 12 of cell 0_0). Each fixture body
## gets a wall triangle across them, far from the quad, so its bounds match.
const BOUNDS_A_LO: Vector3 = Vector3(23.0, -2.9, 15.5)
const BOUNDS_A_HI: Vector3 = Vector3(34.5, 4.5, 23.0)
const BOUNDS_B_LO: Vector3 = Vector3(23.0, -3.2, 22.5)
const BOUNDS_B_HI: Vector3 = Vector3(33.5, 4.5, 30.0)
## A polygon's height above the floor, as the navigation mesh stands (one 0.25 m step up).
const MESH_RISE: float = 0.25
## How far the hole fixture's polygon sits from the quad: well past the check's 0.5 m.
const HOLE_SHIFT: float = 2.0
## The class the check runs for (climb 0.375 m, as `medium` ships).
const CLIMB: float = 0.375

var _world: World3D = null
var _bodies: Array[RID] = []
var _shapes: Array[RID] = []


func after_each() -> void:
	for body: RID in _bodies:
		PhysicsServer3D.free_rid(body)
	for shape: RID in _shapes:
		PhysicsServer3D.free_rid(shape)
	_bodies.clear()
	_shapes.clear()
	_world = null


func test_a_polygon_centred_on_the_seam_between_two_chunk_bodies_finds_its_floor() -> void:
	var allowed: Dictionary[RID, bool] = _split_quad()

	var misses: PackedStringArray = PlaceNavBake.floor_misses(_world.space, _seam_polygon(Vector2.ZERO),
			allowed, Vector2i(0, 0), _class(), 64.0)

	assert_eq(misses, PackedStringArray(), "the floor under the seam is there in two bodies")


func test_a_single_ray_on_the_seam_finds_the_floor_through_the_retry() -> void:
	var allowed: Dictionary[RID, bool] = _split_quad()
	var state: PhysicsDirectSpaceState3D = PhysicsServer3D.space_get_direct_state(_world.space)
	var centre: Vector3 = _seam_centre(Vector2.ZERO)

	assert_true(PlaceNavBake._floor_hit(state, centre, PlaceNavBake.FLOOR_BELOW + CLIMB, allowed),
			"a ray on the seam at %s counts the floor" % centre)


func test_a_polygon_over_a_real_hole_still_fails() -> void:
	var allowed: Dictionary[RID, bool] = _split_quad()

	var misses: PackedStringArray = PlaceNavBake.floor_misses(_world.space,
			_seam_polygon(Vector2(HOLE_SHIFT, 0.0)), allowed, Vector2i(0, 0), _class(), 64.0)

	assert_eq(misses.size(), 1, "the polygon with nothing below it is named")
	if misses.size() == 1:
		assert_true(misses[0].contains("has no collision within 0.5 m"), misses[0])


func test_a_ray_beside_a_floor_edge_but_over_a_hole_does_not_hit() -> void:
	var allowed: Dictionary[RID, bool] = _split_quad()
	var state: PhysicsDirectSpaceState3D = PhysicsServer3D.space_get_direct_state(_world.space)
	var outside: Vector3 = Vector3(QUAD_HI.x + 0.05, MESH_RISE, (QUAD_LO.y + QUAD_HI.y) * 0.5)

	assert_false(PlaceNavBake._floor_hit(state, outside, PlaceNavBake.FLOOR_BELOW + CLIMB, allowed),
			"0.05 m past the floor's edge is past the 0.02 m retry")


## Makes the quad as two static chunk bodies on layer 1, split along its diagonal, each with its
## far wall triangle, and returns them as the allowed bodies.
func _split_quad() -> Dictionary[RID, bool]:
	_world = World3D.new()
	var a: Vector3 = Vector3(QUAD_LO.x, 0.0, QUAD_LO.y)
	var b: Vector3 = Vector3(QUAD_HI.x, 0.0, QUAD_LO.y)
	var c: Vector3 = Vector3(QUAD_HI.x, 0.0, QUAD_HI.y)
	var d: Vector3 = Vector3(QUAD_LO.x, 0.0, QUAD_HI.y)
	var allowed: Dictionary[RID, bool] = {}
	allowed[_body(PackedVector3Array([a, b, c, BOUNDS_A_LO, Vector3(BOUNDS_A_HI.x, BOUNDS_A_HI.y, BOUNDS_A_LO.z),
			Vector3(BOUNDS_A_LO.x, BOUNDS_A_HI.y, BOUNDS_A_LO.z + 0.1)]))] = true
	allowed[_body(PackedVector3Array([a, c, d, BOUNDS_B_LO, Vector3(BOUNDS_B_HI.x, BOUNDS_B_HI.y, BOUNDS_B_HI.z),
			Vector3(BOUNDS_B_LO.x, BOUNDS_B_HI.y, BOUNDS_B_HI.z - 0.1)]))] = true
	return allowed


func _body(faces: PackedVector3Array) -> RID:
	var shape: RID = PhysicsServer3D.concave_polygon_shape_create()
	PhysicsServer3D.shape_set_data(shape, {"faces": faces, "backface_collision": true})
	var body: RID = PhysicsServer3D.body_create()
	PhysicsServer3D.body_set_mode(body, PhysicsServer3D.BODY_MODE_STATIC)
	PhysicsServer3D.body_add_shape(body, shape)
	PhysicsServer3D.body_set_state(body, PhysicsServer3D.BODY_STATE_TRANSFORM, Transform3D.IDENTITY)
	PhysicsServer3D.body_set_collision_layer(body, PlaceCollisionBake.LAYER_CHUNK)
	PhysicsServer3D.body_set_space(body, _world.space)
	_shapes.append(shape)
	_bodies.append(body)
	return body


## The point on the quad's diagonal the bake's polygon was centred on, moved by `shift`.
func _seam_centre(shift: Vector2) -> Vector3:
	return Vector3(29.625 + shift.x, MESH_RISE, 22.625 + shift.y)


## A three-corner polygon inside the quad whose centre is `_seam_centre`, moved by `shift`.
func _seam_polygon(shift: Vector2) -> NavigationMesh:
	var mesh: NavigationMesh = NavigationMesh.new()
	var offset: Vector3 = Vector3(shift.x, 0.0, shift.y)
	mesh.set_vertices(PackedVector3Array([
		Vector3(29.525, MESH_RISE, 22.6) + offset,
		Vector3(29.65, MESH_RISE, 22.525) + offset,
		Vector3(29.7, MESH_RISE, 22.75) + offset,
	]))
	mesh.add_polygon(PackedInt32Array([0, 1, 2]))
	return mesh


func _class() -> NavClass:
	var nav_class: NavClass = NavClass.new()
	nav_class.name = &"medium"
	nav_class.agent_max_climb = CLIMB
	return nav_class
