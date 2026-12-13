## Period rendering story 031 (ADR-0002 Decision 7 and Key Interfaces, `haze_colour_at`; ADR-0001
## Decision 13, `HazeFade.colour_at`; Validation 21 (d)): the haze colour of the floor under a point.
## A dark room X with a 4 m wide door (plane z = 0, normal into X) to a lit room Y and a second
## door (plane x = 3) to a lit room Z; `haze_blend` 4, `haze_blend_side` 1.0.
## "The bake's value" is what the bake leaves: `HazeFade.colour_at` at the corners of triangles cut
## along the fade's planes with no edge over `haze_fade_edge` (0.25 m), filled straight between the
## corners; the worked figures are computed here from the record's formula, not from `HazeFade`.
extends "res://tests/support/test_case.gd"

const X_COLOUR: Color = Color(0.20, 0.25, 0.30)
const Y_COLOUR: Color = Color(0.80, 0.75, 0.70)
const Z_COLOUR: Color = Color(0.85, 0.80, 0.50)
const PLACE_COLOUR: Color = Color(0.5, 0.5, 0.5)
const BLEND: float = 4.0
const SIDE: float = 1.0
const EDGE: float = 0.25
const ONE_STEP: float = 1.0 / 255.0

var _rooms: Array[RoomInfo] = []
var _openings: Array[OpeningInfo] = []


func before_each() -> void:
	_rooms = [_room(X_COLOUR), _room(Y_COLOUR), _room(Z_COLOUR)] as Array[RoomInfo]
	_openings = [
		_opening(0, 1, Vector3(0, 1.5, 0), Vector3(0, 0, 1), Vector3(1, 0, 0), 2.0, 1.5),
		_opening(0, 2, Vector3(3, 1.5, 1.5), Vector3(-1, 0, 0), Vector3(0, 0, 1), 1.5, 1.5),
	] as Array[OpeningInfo]


func _room(colour: Color) -> RoomInfo:
	var room: RoomInfo = RoomInfo.new()
	room.own_haze = true
	room.haze_colour = colour
	return room


func _opening(a: int, b: int, centre: Vector3, normal: Vector3, axis_u: Vector3, half_u: float,
		half_v: float) -> OpeningInfo:
	var o: OpeningInfo = OpeningInfo.new()
	o.room_a = a
	o.room_b = b
	o.centre = centre
	o.normal = normal
	o.axis_u = axis_u
	o.axis_v = Vector3.UP
	o.half_u = half_u
	o.half_v = half_v
	return o


func _at(point: Vector3, room: int = 0) -> Color:
	return HazeFade.colour_at(point, room, _rooms, _openings, BLEND, SIDE, PLACE_COLOUR)


func _worst(a: Color, b: Color) -> float:
	return maxf(absf(a.r - b.r), maxf(absf(a.g - b.g), absf(a.b - b.b)))


# What the bake leaves at (u, v): the fade sampled at the corners of the triangle of the EDGE grid
# holding it, filled straight. `lift` maps (u, v) to a point of the surface.
func _baked(lift: Callable, u: float, v: float) -> Color:
	var iu: float = floorf(u / EDGE) * EDGE
	var iv: float = floorf(v / EDGE) * EDGE
	var fu: float = (u - iu) / EDGE
	var fv: float = (v - iv) / EDGE
	var c00: Color = _at(lift.call(iu, iv))
	var c10: Color = _at(lift.call(iu + EDGE, iv))
	var c01: Color = _at(lift.call(iu, iv + EDGE))
	var c11: Color = _at(lift.call(iu + EDGE, iv + EDGE))
	if fu + fv <= 1.0:
		return c00 + (c10 - c00) * fu + (c01 - c00) * fv
	return c11 + (c01 - c11) * (1.0 - fu) + (c10 - c11) * (1.0 - fv)


func _floor(x: float, z: float) -> Vector3:
	return Vector3(x, 0.0, z)


func test_a_point_one_metre_in_front_of_the_door_follows_the_worked_figure() -> void:
	_openings.resize(1)   # the worked figure is door 1's alone
	# d = 1, x = 0, y = 0: w = 0.75 and the sum is under 1, so no division.
	var want: Color = X_COLOUR + (Y_COLOUR - X_COLOUR) * 0.75
	assert_le(_worst(_at(Vector3(0.5, 0, 1.0)), want), 0.5 * ONE_STEP)


func test_beside_the_door_at_half_a_metre_one_and_a_half_and_three_matches_the_bake() -> void:
	# The floor at d = 0.5 m, along the doorway's plane: lateral offsets from the door's edge at
	# x = 2 give x = 0 (inside), 0.5 and, at 3 m, beyond the side reach (w = 0).
	for lateral: float in [0.5, 1.5, 3.0]:
		var x_world: float = 2.0 + lateral - 1.5   # 0.5 m inside the edge, 0.5 beyond, 1.5 beyond
		var lift: Callable = func(u: float, v: float) -> Vector3: return Vector3(u, 0.0, v)
		var baked: Color = _baked(lift, x_world, 0.5)
		assert_le(_worst(_at(Vector3(x_world, 0, 0.5)), baked), 2.0 * ONE_STEP, "x = %s" % x_world)


func test_the_fade_is_zero_beyond_the_side_reach() -> void:
	# 1.5 m past the door's edge at x = 2 is beyond haze_blend_side (1 m): w = 0, the room's own colour
	# bar door 2, which is 6 m off along x and behind its plane's reach here.
	var far: Color = _at(Vector3(-3.5, 0, 0.5))
	assert_le(_worst(far, X_COLOUR), 0.5 * ONE_STEP)


func test_at_the_wall_corner_one_metre_beside_and_above_the_door_matches_the_bake() -> void:
	# On the door's wall (d = 0): x = 1 m past the edge and y = 1 m above the lintel.
	var lift: Callable = func(u: float, v: float) -> Vector3: return Vector3(u, v, 0.0)
	var x_world: float = 2.0 + 1.0
	var y_world: float = 3.0 + 1.0
	var baked: Color = _baked(lift, x_world, y_world)
	assert_le(_worst(_at(Vector3(x_world, y_world, 0.0)), baked), 2.0 * ONE_STEP)
	# And a point 0.5 m beside and 0.5 m above, where both side terms are 0.5, is worked by hand
	# (door 1 alone: d = 0, so w = 1 x 0.5 x 0.5).
	_openings.resize(1)
	var want: Color = X_COLOUR + (Y_COLOUR - X_COLOUR) * 0.25
	assert_le(_worst(_at(Vector3(2.5, 3.5, 0.0)), want), 0.5 * ONE_STEP)


func test_where_two_openings_overlap_beyond_the_bend_it_matches_the_bake_within_four_steps() -> void:
	# (2.5, 0, 0.5): door 1 w = 0.4375, door 2 w = 0.875; the sum 1.3125 passes 1.
	var point: Vector3 = Vector3(2.5, 0.0, 0.5)
	var w1: float = (1.0 - 0.5 / BLEND) * (1.0 - 0.5 / SIDE)
	var w2: float = 1.0 - 0.5 / BLEND
	assert_true(w1 + w2 > 1.0, "the sum passes 1")
	var sum: float = w1 + w2
	var worked: Color = X_COLOUR + ((Y_COLOUR - X_COLOUR) * w1 + (Z_COLOUR - X_COLOUR) * w2) / maxf(1.0, sum)
	assert_le(_worst(_at(point), worked), 0.5 * ONE_STEP)
	var lift: Callable = func(u: float, v: float) -> Vector3: return Vector3(u, 0.0, v)
	assert_le(_worst(_at(point), _baked(lift, point.x, point.z)), 4.0 * ONE_STEP)


func test_a_point_in_the_lighter_room_takes_its_rooms_colour() -> void:
	assert_eq(_at(Vector3(0, 0, -1), 1), Y_COLOUR)
	assert_eq(_at(Vector3(5, 0, 1.5), 2), Z_COLOUR)


func test_a_point_behind_an_openings_plane_takes_w_zero() -> void:
	# x = 3.5 is behind door 2's plane (d < 0) and 6 m from door 1: no fade at all.
	assert_eq(_at(Vector3(3.5, 0, 6.0)), X_COLOUR)


func test_equal_colours_give_no_fade() -> void:
	_rooms[1].haze_colour = X_COLOUR
	_rooms[2].haze_colour = X_COLOUR
	assert_eq(_at(Vector3(0.5, 0, 0.5)), X_COLOUR)


func test_a_darker_neighbour_gives_no_fade() -> void:
	_rooms[1].haze_colour = Color(0.05, 0.05, 0.05)
	_rooms[2].haze_colour = Color(0.05, 0.05, 0.05)
	assert_eq(_at(Vector3(0.5, 0, 0.5)), X_COLOUR)


func test_a_room_with_no_haze_of_its_own_takes_the_places_colour() -> void:
	_rooms[0].own_haze = false
	assert_eq(_at(Vector3(3.5, 0, 6.0)), PLACE_COLOUR)
	assert_eq(HazeFade.colour_at(Vector3.ZERO, -1, _rooms, _openings, BLEND, SIDE, PLACE_COLOUR), PLACE_COLOUR)


func test_the_bridge_answers_with_the_room_the_view_finds_and_its_knobs() -> void:
	var rig: RenderRig = RenderRig.new({"haze_blend": BLEND, "haze_blend_side": SIDE},
			RecordingShaderGlobalWriter.new())
	var bridge: RenderBridge = rig.set_up()
	var manifest: PlaceManifest = PlaceManifest.new()
	manifest.haze = HazeFigures.new()
	manifest.sun_direction = Vector3.UP
	manifest.haze_colour = PLACE_COLOUR
	manifest.rooms = _rooms
	_openings.resize(1)   # door 1 alone, so the worked figure holds
	manifest.openings = _openings
	rig.place.held_manifest = manifest
	var sun: DirectionalLight3D = DirectionalLight3D.new()
	rig.place.held_suns = [sun] as Array[DirectionalLight3D]
	rig.place.add_room(0, AABB(Vector3(-4, 0, 0), Vector3(8, 4, 8)))
	rig.place.add_room(1, AABB(Vector3(-4, 0, -8), Vector3(8, 4, 8)))
	assert_eq(bridge.haze_colour_at(Vector3(0.5, 0, 1.0)), Color(0, 0, 0, 1), "no place yet: black, no haze")
	bridge._on_place_loaded(&"p")
	bridge.present(ClockView.new())
	var want: Color = X_COLOUR + (Y_COLOUR - X_COLOUR) * 0.75
	assert_le(_worst(bridge.haze_colour_at(Vector3(0.5, 0, 1.0)), want), 0.5 * ONE_STEP)
	assert_eq(bridge.haze_colour_at(Vector3(0, 0, -1)), Y_COLOUR, "a point in the lighter room")
	assert_eq(bridge.haze_colour_at(Vector3(0, 0, 100)), PLACE_COLOUR, "in no room: the place's colour")
	sun.free()
	rig.free_all()
