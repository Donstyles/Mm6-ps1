## Place pipeline story 022, lead ruling 5: `PartMoverCentres` is the culler's `PartCentres` over the
## one `PartMover`. A part's centre is its box centre carried by the transform it was last moved to,
## its rest transform before any move; the serial is the mover's move count. It keeps only the
## mover's two read-only queries. The registry's part body is a server body made here, in no space,
## and freed in `after_each`.
extends "res://tests/support/test_case.gd"

## The registry's grid side (any: no body query is made).
const GRID: float = 4.0
const CRATE: StringName = &"crate_a"
const LIFT: StringName = &"lift_b"
## The lift's index in the manifest's parts (the crate is 0).
const LIFT_PART: int = 1
const REST_AT: Vector3 = Vector3(4.0, 2.0, -3.0)
const BOX: AABB = AABB(Vector3(-1.0, 0.0, -1.0), Vector3(2.0, 1.5, 2.0))
const TOLERANCE: float = 0.0001

var _sink: RecordingLogSink
var _registry: MoverRegistry
var _body: RID
var _mover: PartMover
var _place: FakePlaceRenderView
var _centres: PartMoverCentres


func before_each() -> void:
	_sink = RecordingLogSink.new()
	_registry = MoverRegistry.new(ClockView.new(), GRID, Log.new(_sink))
	_body = PhysicsServer3D.body_create()
	_registry.registrar().add_part(LIFT, _body, _rest(), BOX)
	_mover = _registry.take_part_mover()
	var manifest: PlaceManifest = PlaceManifest.new()
	var crate: PlacePart = PlacePart.new()
	crate.id = CRATE
	manifest.parts.append(crate)
	var lift: PlacePart = PlacePart.new()
	lift.id = LIFT
	lift.travels = true
	lift.rest_transform = _rest()
	lift.local_box = BOX
	manifest.parts.append(lift)
	_place = FakePlaceRenderView.new()
	_place.held_manifest = manifest
	_centres = PartMoverCentres.new(_mover, _place)


func after_each() -> void:
	PhysicsServer3D.free_rid(_body)


static func _rest() -> Transform3D:
	return Transform3D(Basis.IDENTITY, REST_AT)


func test_before_any_move_a_part_is_at_its_rest_centre_and_the_serial_is_0() -> void:
	# Act
	var centre: Vector3 = _centres.centre_of(LIFT_PART)
	# Assert
	assert_eq(_centres.move_serial(), 0)
	assert_le(centre.distance_to(REST_AT + BOX.get_center()), TOLERANCE, str(centre))


func test_a_move_through_the_mover_raises_the_serial_and_carries_the_box_centre() -> void:
	# Arrange
	var moved: Transform3D = Transform3D(Basis(Vector3.UP, 0.5), Vector3(4.0, -3.0, -3.0))
	# Act
	_mover.move_part(LIFT, moved)
	# Assert
	assert_eq(_centres.move_serial(), 1, "one move")
	var centre: Vector3 = _centres.centre_of(LIFT_PART)
	assert_le(centre.distance_to(moved * BOX.get_center()), TOLERANCE, str(centre))
	assert_eq(_sink.fault_count(), 0, str(_sink.entries))


func test_with_no_place_held_or_no_such_part_the_centre_is_zero() -> void:
	# Arrange
	var no_part: Array[int] = [-1, 2]
	# Act and Assert
	for part: int in no_part:
		assert_eq(_centres.centre_of(part), Vector3.ZERO, "part %d" % part)
	_place.held_manifest = null
	assert_eq(_centres.centre_of(LIFT_PART), Vector3.ZERO, "no place held")


func test_it_keeps_no_part_mover_only_its_two_read_queries() -> void:
	# Act
	var kept: Array[String] = []
	for property: Dictionary in _centres.get_property_list():
		var value: Variant = _centres.get(property["name"])
		if value is PartMover:
			kept.append(property["name"])
	# Assert
	assert_eq(kept, [] as Array[String], "no PartMover held, so render cannot move a part")
	var count: Callable = _centres.get(&"_move_count")
	var last: Callable = _centres.get(&"_last_move_to")
	assert_eq(count.get_method(), &"move_count")
	assert_eq(last.get_method(), &"last_move_to")
	assert_true(is_same(count.get_object(), _mover), "the mover's own query")
