## Period rendering story 030 (ADR-0002 Decision 12, Validation 14): a light's `light_cull_mask`
## holds its room's layer and the layer of every room joined to it by an opening within its reach,
## set by `LightPool.apply_masks` from the bridge's `present` through `PlaceRenderView.room_at`. Three
## rooms, A (layer 2) joined to B (layer 3) by a doorway, C (layer 4) joined to neither. The pixels
## (C's floor changes 0 with the light on) are the picture suite's, `render_light_through_doorway`.
extends "res://tests/support/test_case.gd"

const REACH_MAX: float = 12.0
## The doorway's plane is x = -2; room A lies to its -x side, B to its +x side.
const DOOR_ID: String = "door/ab"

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
	_rig.place.add_room(0, AABB(Vector3(-8, 0, -3), Vector3(6, 3, 6)))
	_rig.place.add_room(1, AABB(Vector3(-2, 0, -3), Vector3(6, 3, 6)))
	_rig.place.add_room(2, AABB(Vector3(-8, 0, 4), Vector3(12, 3, 6)))
	_rig.place.held_manifest = _manifest
	_rig.place.held_suns = [DirectionalLight3D.new()] as Array[DirectionalLight3D]
	_rig.bridge._on_place_loaded(&"three_rooms")


func after_each() -> void:
	super()
	_rig.place.held_suns[0].free()
	_rig.free_all()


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
