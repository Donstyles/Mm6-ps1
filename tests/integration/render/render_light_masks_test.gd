## Period rendering story 030 (ADR-0002 Decision 12, Validation 14): a light's `light_cull_mask`
## holds its room's layer and the layer of every room joined to it by an opening within its reach,
## set by `LightPool.apply_masks` from the bridge's `present` through `PlaceRenderView.room_at`. Three
## rooms, A (layer 2) joined to B (layer 3) by a doorway, C (layer 4) joined to neither. The pixels
## (C's floor changes 0 with the light on) are the picture suite's, `render_light_through_doorway`.
extends "res://tests/support/test_case.gd"

const REACH_MAX: float = 12.0
## The doorway's plane is x = -2; room A lies to its -x side, B to its +x side.
const DOOR_ID: String = "door/ab"
## B's far door, in the plane x = 4, to room D (layer 5), a chain's second link.
const FAR_DOOR_ID: String = "door/bd"

var _rig: RenderRig
var _manifest: PlaceManifest
var _clocks: ClockView


func before_each() -> void:
	_rig = RenderRig.new({"room_light_reach_max": REACH_MAX}, RecordingShaderGlobalWriter.new())
	_rig.set_up()
	_clocks = ClockView.new()
	_manifest = PlaceManifest.new()
	_manifest.haze = HazeFigures.new()
	_manifest.sun_direction = Vector3.UP
	_manifest.rooms.append(_room(&"a", 2))
	_manifest.rooms.append(_room(&"b", 3))
	_manifest.rooms.append(_room(&"c", 4))
	_manifest.rooms.append(_room(&"d", 5))
	var opening: OpeningInfo = OpeningInfo.new()
	opening.room_a = 0
	opening.room_b = 1
	opening.centre = Vector3(-2.0, 1.0, 0.0)
	opening.normal = Vector3(-1.0, 0.0, 0.0)
	opening.axis_u = Vector3(0.0, 0.0, 1.0)
	opening.axis_v = Vector3(0.0, 1.0, 0.0)
	opening.half_u = 1.0
	opening.half_v = 1.0
	opening.door = DOOR_ID
	_manifest.openings.append(opening)
	_manifest.openings.append(_door_between(1, 3, Vector3(4, 1, 0), FAR_DOOR_ID))
	_rig.place.add_room(0, AABB(Vector3(-8, 0, -3), Vector3(6, 3, 6)))
	_rig.place.add_room(1, AABB(Vector3(-2, 0, -3), Vector3(6, 3, 6)))
	_rig.place.add_room(2, AABB(Vector3(-8, 0, 4), Vector3(12, 3, 6)))
	_rig.place.add_room(3, AABB(Vector3(4, 0, -3), Vector3(6, 3, 6)))
	_rig.place.held_manifest = _manifest
	_rig.place.held_suns = [DirectionalLight3D.new()] as Array[DirectionalLight3D]
	_rig.bridge._on_place_loaded(&"three_rooms")


func after_each() -> void:
	super()
	_rig.place.held_suns[0].free()
	_rig.free_all()


# A 2 m wide, 2 m high opening in a plane x = centre.x, its normal along -x into `room_a`.
func _door_between(room_a: int, room_b: int, centre: Vector3, door: String) -> OpeningInfo:
	var o: OpeningInfo = OpeningInfo.new()
	o.room_a = room_a
	o.room_b = room_b
	o.centre = centre
	o.normal = Vector3(-1.0, 0.0, 0.0)
	o.axis_u = Vector3(0.0, 0.0, 1.0)
	o.axis_v = Vector3(0.0, 1.0, 0.0)
	o.half_u = 1.0
	o.half_v = 1.0
	o.door = door
	return o


func _room(room_name: StringName, layer: int) -> RoomInfo:
	var room: RoomInfo = RoomInfo.new()
	room.name = room_name
	room.layer = layer
	return room


# The mask bit of render layer `layer` (1 to 20).
func _bit(layer: int) -> int:
	return 1 << (layer - 1)


func _party_mask() -> int:
	return (_rig.bridge.light_pool().lights_node().get_child(0) as OmniLight3D).light_cull_mask


func _stand(point: Vector3, reach: float) -> void:
	_rig.bridge.light_pool().set_party(point, 1.0, reach, Color.WHITE)
	_rig.bridge.present(_clocks)


func test_a_light_in_a_with_the_doorway_in_reach_holds_a_and_b_and_not_c() -> void:
	_stand(Vector3(-4, 1, 0), 3.0)
	assert_eq(_party_mask(), _bit(2) | _bit(3))
	assert_eq(_party_mask() & _bit(4), 0, "C's layer is not in the mask")


func test_out_of_reach_of_the_opening_b_leaves_the_mask() -> void:
	_stand(Vector3(-4, 1, 0), 3.0)
	_stand(Vector3(-5.5, 1, 0), 3.0)
	assert_eq(_party_mask(), _bit(2))


func test_a_shut_door_drops_b_that_frame_and_opening_it_brings_b_back() -> void:
	_stand(Vector3(-4, 1, 0), 3.0)
	_rig.place.shut_doors[DOOR_ID] = true
	_rig.bridge.present(_clocks)
	assert_eq(_party_mask(), _bit(2))
	_rig.place.shut_doors.erase(DOOR_ID)
	_rig.bridge.present(_clocks)
	assert_eq(_party_mask(), _bit(2) | _bit(3))


func test_the_reach_is_measured_to_the_openings_rectangle_not_its_centre() -> void:
	# 2.5 m in front of the doorway's plane and 2.0 m beside its edge in z: the rectangle is
	# sqrt(2.5^2 + 1.0^2) = 2.69 m away (half_u 1, so 1 m past its edge), its centre 3.2 m.
	_stand(Vector3(-4.5, 1, 2.0), 2.8)
	assert_eq(_party_mask(), _bit(2) | _bit(3))
	_stand(Vector3(-4.5, 1, 2.0), 2.6)
	assert_eq(_party_mask(), _bit(2))


func test_a_point_in_no_room_keeps_the_last_room() -> void:
	_stand(Vector3(-4, 1, 0), 3.0)
	_stand(Vector3(-4, 1, 40.0), 3.0)   # in no room box
	assert_ne(_party_mask() & _bit(2), 0, "A's layer stays")
	assert_eq(_party_mask() & _bit(4), 0)


func test_a_light_in_b_holds_b_and_a_since_the_opening_joins_both_ways() -> void:
	_stand(Vector3(0, 1, 0), 3.0)
	assert_eq(_party_mask(), _bit(2) | _bit(3))


func test_a_light_in_c_holds_only_c() -> void:
	_stand(Vector3(-4, 1, 6), 12.0)
	assert_eq(_party_mask(), _bit(4))


func test_a_light_before_it_has_held_any_room_keeps_every_layer() -> void:
	_stand(Vector3(-4, 1, 40.0), 3.0)
	assert_eq(_party_mask(), 0xFFFFFFFF, "no room yet: the engine's default, every layer")


func test_a_look_light_given_back_forgets_its_room() -> void:
	var pool: LightPool = _rig.bridge.light_pool()
	_rig.fx_lights_max = 0
	# fx_lights_max is 0 in this rig; build a pool with one look light directly.
	var own: LightPool = LightPool.new(_rig.knobs, 1, _rig.logger)
	var handle: int = own.ask()
	own.set_look(handle, Vector3(-4, 1, 0), 1.0, 3.0, Color.WHITE)
	own.present()
	own.apply_masks(_manifest, _rig.place)
	var light: OmniLight3D = own.lights_node().get_child(1) as OmniLight3D
	assert_eq(light.light_cull_mask, _bit(2) | _bit(3))
	own.give_back(handle)
	var again: int = own.ask()
	own.set_look(again, Vector3(-4, 1, 40.0), 1.0, 3.0, Color.WHITE)
	own.present()
	own.apply_masks(_manifest, _rig.place)
	assert_eq(light.light_cull_mask, _bit(2) | _bit(3), "the mask is left as it was; no room is known")
	own.teardown()
	assert_ne(pool, null)


func test_the_sun_keeps_every_layer() -> void:
	_rig.bridge.present(_clocks)
	var sun: DirectionalLight3D = _rig.place.held_suns[0]
	assert_eq(sun.light_cull_mask, 0xFFFFFFFF)


func test_lights_keep_the_default_mask_before_any_manifest_loaded() -> void:
	_rig.place.held_manifest = null
	_stand(Vector3(-4, 1, 0), 3.0)
	assert_eq(_party_mask(), 0xFFFFFFFF)


func test_a_faulting_load_leaves_the_last_places_masks_in_force() -> void:
	_stand(Vector3(-4, 1, 0), 3.0)
	_rig.place.held_manifest = null
	_rig.bridge._on_place_loaded(&"none")
	_stand(Vector3(-4, 1, 0), 3.0)
	assert_eq(_party_mask(), _bit(2) | _bit(3))


func test_a_chain_of_three_rooms_holds_the_third_when_its_door_is_within_reach_of_the_light() -> void:
	# A light in A at x = -2.5 with reach 7: the doorway A|B is 0.5 m off and B's far door 6.5 m off,
	# both within reach of the light itself, so D joins the mask through B.
	_stand(Vector3(-2.5, 1, 0), 7.0)
	assert_eq(_party_mask(), _bit(2) | _bit(3) | _bit(5))
	assert_eq(_party_mask() & _bit(4), 0, "C joins no chain")


func test_a_chain_broken_by_distance_stops_at_the_second_room() -> void:
	# Reach 6: the doorway A|B is within it, B's far door (6.5 m) is not.
	_stand(Vector3(-2.5, 1, 0), 6.0)
	assert_eq(_party_mask(), _bit(2) | _bit(3))


func test_the_far_door_is_measured_from_the_light_not_from_the_previous_opening() -> void:
	# A light at x = -5: the doorway A|B is 3 m off, the far door 9 m off. Reach 8 holds B only
	# although the far door is 6 m past the doorway; reach 9 holds D too.
	_stand(Vector3(-5, 1, 0), 8.0)
	assert_eq(_party_mask(), _bit(2) | _bit(3))
	_stand(Vector3(-5, 1, 0), 9.0)
	assert_eq(_party_mask(), _bit(2) | _bit(3) | _bit(5))


func test_a_chain_with_a_shut_link_stops_there() -> void:
	_rig.place.shut_doors[FAR_DOOR_ID] = true
	_stand(Vector3(-2.5, 1, 0), 7.0)
	assert_eq(_party_mask(), _bit(2) | _bit(3))
	_rig.place.shut_doors.erase(FAR_DOOR_ID)
	_rig.place.shut_doors[DOOR_ID] = true
	_rig.bridge.present(_clocks)
	assert_eq(_party_mask(), _bit(2), "a shut first door cuts the whole chain")


func test_a_closed_loop_of_rooms_terminates_and_holds_every_room_in_it() -> void:
	# Rooms 0, 1, 2 joined in a ring by three openings, all within reach.
	var ring: PlaceManifest = PlaceManifest.new()
	for layer: int in [2, 3, 4]:
		ring.rooms.append(_room(&"r", layer))
	ring.openings.append(_door_between(0, 1, Vector3(0, 1, 0), ""))
	ring.openings.append(_door_between(1, 2, Vector3(1, 1, 0), ""))
	ring.openings.append(_door_between(2, 0, Vector3(2, 1, 0), ""))
	var mask: int = LightMasks.mask_of(0, Vector3(0, 1, 0), 5.0, ring, _rig.place)
	assert_eq(mask, _bit(2) | _bit(3) | _bit(4))
	assert_eq(LightMasks.mask_of(1, Vector3(0, 1, 0), 0.5, ring, _rig.place), _bit(3) | _bit(2), "out of reach, a ring link is not crossed")


func test_a_chain_is_found_whatever_order_the_openings_are_listed_in() -> void:
	_manifest.openings.reverse()   # the far door B|D first, the doorway A|B second
	_stand(Vector3(-2.5, 1, 0), 7.0)
	assert_eq(_party_mask(), _bit(2) | _bit(3) | _bit(5))
