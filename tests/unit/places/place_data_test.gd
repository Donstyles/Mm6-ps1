## Place pipeline story 001: the manifest and its records are resources that save and load with
## every field and its type, `NavClass.same_list` matches names, figures and order, and a chunk
## reads a face's ground kind from its face ends (ADR-0001 Key Interfaces; ADR-0008 Decision 11).
extends "res://tests/support/test_case.gd"

const SAVE_DIR: String = "user://place_data_test"
const SAVE_PATH: String = "user://place_data_test/manifest.res"

var _compared: int = 0


func after_each() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(SAVE_PATH)
	if DirAccess.dir_exists_absolute(SAVE_DIR):
		DirAccess.remove_absolute(SAVE_DIR)


# --- round trip ---------------------------------------------------------------------------------

func test_a_full_manifest_saves_and_loads_with_every_field_and_type() -> void:
	var manifest: PlaceManifest = _full_manifest()
	DirAccess.make_dir_recursive_absolute(SAVE_DIR)

	var saved: Error = ResourceSaver.save(manifest, SAVE_PATH)
	var loaded: PlaceManifest = ResourceLoader.load(SAVE_PATH, "",
			ResourceLoader.CACHE_MODE_IGNORE) as PlaceManifest

	assert_eq(saved, OK, "saved")
	assert_not_null(loaded, "loaded as a PlaceManifest")
	if loaded == null:
		return
	assert_ne(loaded, manifest, "a new object, not the cached one")
	_same(loaded, manifest, "manifest")
	assert_ge(_compared, 120, "every field of every record was compared (%d)" % _compared)


func test_a_loaded_manifest_keeps_its_types_and_the_duplicate_id_in_order() -> void:
	DirAccess.make_dir_recursive_absolute(SAVE_DIR)
	ResourceSaver.save(_full_manifest(), SAVE_PATH)

	var loaded: PlaceManifest = ResourceLoader.load(SAVE_PATH, "",
			ResourceLoader.CACHE_MODE_IGNORE) as PlaceManifest

	assert_not_null(loaded)
	if loaded == null:
		return
	assert_eq(loaded.cells.size(), 2, "two cells")
	assert_eq(loaded.cells[0].chunks.size() + loaded.cells[1].chunks.size(), 3, "three chunks")
	assert_true(loaded.cells[1].chunks[0].body_only, "the body-only chunk")
	assert_eq(typeof(loaded.parts[0].id), TYPE_STRING_NAME, "PlacePart.id is a StringName")
	assert_eq(loaded.parts[0].style, PlacePart.Style.BAKED)
	assert_eq(typeof(loaded.placements[0].arrival), TYPE_BOOL, "PlacementInfo.arrival is a bool")
	assert_true(loaded.placements[0].arrival)
	assert_eq(loaded.rooms.size(), 2, "two rooms")
	assert_eq(loaded.openings.size(), 1, "one opening")
	var present: PackedStringArray = PackedStringArray()
	for entry: IdEntry in loaded.ids_present:
		present.append(entry.id)
	assert_eq(present, PackedStringArray(["gate_court/door/east", "gate_court/arrival/gate",
			"gate_court/door/east"]), "ids_present keeps the duplicate in order")
	assert_null(loaded.cells[1].probe, "a cell's probe may be null")


# --- NavClass.same_list ----------------------------------------------------------------------

func test_same_list_is_true_for_equal_lists() -> void:
	assert_true(NavClass.same_list(_nav_list(), _nav_list()))
	assert_true(NavClass.same_list([] as Array[NavClass], [] as Array[NavClass]), "two empty lists")


func test_same_list_is_false_on_any_name_figure_or_order_difference() -> void:
	var renamed: Array[NavClass] = _nav_list()
	renamed[1].name = &"middling"
	var wider: Array[NavClass] = _nav_list()
	wider[0].agent_radius = 0.5
	var taller: Array[NavClass] = _nav_list()
	taller[0].agent_height = 2.125
	var climber: Array[NavClass] = _nav_list()
	climber[1].agent_max_climb = 0.5
	var steeper: Array[NavClass] = _nav_list()
	steeper[1].agent_max_slope = 45.0
	var swapped: Array[NavClass] = _nav_list()
	swapped.reverse()
	var shorter: Array[NavClass] = _nav_list()
	shorter.pop_back()

	assert_false(NavClass.same_list(_nav_list(), renamed), "name")
	assert_false(NavClass.same_list(_nav_list(), wider), "agent_radius")
	assert_false(NavClass.same_list(_nav_list(), taller), "agent_height")
	assert_false(NavClass.same_list(_nav_list(), climber), "agent_max_climb")
	assert_false(NavClass.same_list(_nav_list(), steeper), "agent_max_slope")
	assert_false(NavClass.same_list(_nav_list(), swapped), "order")
	assert_false(NavClass.same_list(_nav_list(), shorter), "length")
	assert_false(NavClass.same_list(shorter, _nav_list()), "length, the other way")


# --- CellChunk.kind_of_face ----------------------------------------------------------------

func test_kind_of_face_reads_the_kind_from_the_face_ends() -> void:
	var chunk: CellChunk = CellChunk.new()
	chunk.ground_kinds = [&"stone", &"wade"] as Array[StringName]
	chunk.ground_face_ends = PackedInt32Array([10, 25])

	assert_eq(chunk.kind_of_face(0), &"stone", "face 0")
	assert_eq(chunk.kind_of_face(9), &"stone", "face 9")
	assert_eq(chunk.kind_of_face(10), &"wade", "face 10, the first of the second kind")
	assert_eq(chunk.kind_of_face(12), &"wade", "face 12")
	assert_eq(chunk.kind_of_face(24), &"wade", "face 24")
	assert_eq(chunk.kind_of_face(25), &"", "face 25, one past the end")
	assert_eq(chunk.kind_of_face(-1), &"", "face -1")


func test_kind_of_face_on_an_empty_chunk_is_empty() -> void:
	assert_eq(CellChunk.new().kind_of_face(0), &"")


# --- fixtures --------------------------------------------------------------------------------

## A manifest with 2 cells, 3 chunks (one body-only), 1 part, 2 rooms, 1 opening and an
## `ids_present` list holding one id twice. Every field is set off its default.
func _full_manifest() -> PlaceManifest:
	var m: PlaceManifest = PlaceManifest.new()
	m.engine_version = "4.7.2.stable.official"
	m.tool_version = "place-bake 1"
	m.source_hashes = PackedStringArray(["aa11", "bb22", "cc33"])
	m.sun_direction = Vector3(0.0, 0.6, 0.8)
	m.shadow_keep = Color(0.3, 0.32, 0.35, 1.0)
	m.shade_light = Color(0.4, 0.42, 0.45, 1.0)
	var haze: HazeFigures = HazeFigures.new()
	haze.reach = 120.0
	haze.curve = 1.5
	haze.most = 0.85
	haze.tone_span = Vector2(0.2, 0.9)
	haze.near_colour = Color(0.5, 0.55, 0.6, 1.0)
	haze.far_colour = Color(0.7, 0.72, 0.75, 1.0)
	m.haze = haze
	m.haze_colour = Color(0.61, 0.63, 0.66, 1.0)
	m.rooms = [_room(&"open_air", 2, true, false), _room(&"keep", 3, false, true)] as Array[RoomInfo]
	var opening: OpeningInfo = OpeningInfo.new()
	opening.room_a = 1
	opening.room_b = 0
	opening.centre = Vector3(4.0, 1.5, -2.0)
	opening.normal = Vector3(0.0, 0.0, -1.0)
	opening.axis_u = Vector3(1.0, 0.0, 0.0)
	opening.axis_v = Vector3(0.0, 1.0, 0.0)
	opening.half_u = 1.25
	opening.half_v = 1.75
	opening.door = "gate_court/door/east"
	m.openings = [opening] as Array[OpeningInfo]
	m.cells = [_cell("0_0", 2, true), _cell("1_0", 1, false)] as Array[PlaceCell]
	m.nav_classes = _nav_list()
	m.fall_out_height = -7.5
	var part: PlacePart = PlacePart.new()
	part.id = &"gate_court/door/east"
	part.kind = &"door"
	part.style = PlacePart.Style.BAKED
	part.travels = true
	part.rest_transform = Transform3D(Basis(Vector3.UP, 0.5), Vector3(4.0, 0.0, -2.0))
	part.start_room = 1
	part.scene_path = "parts/door__east.scn"
	part.shape_path = "parts/door__east.shape.res"
	part.ground_kinds = [&"wood"] as Array[StringName]
	part.ground_face_ends = PackedInt32Array([12])
	part.poses = {PlacePart.REST: Transform3D.IDENTITY,
			&"open": Transform3D(Basis(Vector3.UP, -1.25), Vector3(0.4, 0.0, 0.6))} as Dictionary[StringName, Transform3D]
	part.open_poses = [&"open"] as Array[StringName]
	m.parts = [part] as Array[PlacePart]
	m.id_list = [_id("gate_court/door/east", &"live", &"door"),
			_id("gate_court/arrival/gate", &"live", &"arrival"),
			_id("gate_court/door/old", &"retired", &"door")] as Array[IdEntry]
	m.ids_present = [_id("gate_court/door/east", &"", &"door"),
			_id("gate_court/arrival/gate", &"", &"arrival"),
			_id("gate_court/door/east", &"", &"door")] as Array[IdEntry]
	var arrival: PlacementInfo = PlacementInfo.new()
	arrival.id = "gate_court/arrival/gate"
	arrival.kind = &"arrival"
	arrival.transform = Transform3D(Basis(Vector3.UP, 1.0), Vector3(1.0, 0.25, 3.0))
	arrival.data = {"facing": "north", "count": 2}
	arrival.arrival = true
	m.placements = [arrival] as Array[PlacementInfo]
	return m


func _room(room_name: StringName, layer: int, open_air: bool, own_haze: bool) -> RoomInfo:
	var room: RoomInfo = RoomInfo.new()
	room.name = room_name
	room.layer = layer
	room.boxes = [AABB(Vector3(-8, -1, -8), Vector3(16, 10, 16)),
			AABB(Vector3(2, 0, 2), Vector3(4, 3, 4))] as Array[AABB]
	room.open_air = open_air
	room.own_haze = own_haze
	room.haze_colour = Color(0.2, 0.25, 0.3, 1.0) if own_haze else Color(0, 0, 0, 0)
	room.sound = &"room.keep_hall" if own_haze else &""
	return room


func _cell(cell_id: String, chunk_count: int, with_probe: bool) -> PlaceCell:
	var cell: PlaceCell = PlaceCell.new()
	cell.cell_id = cell_id
	cell.square = Rect2(0.0, 0.0, 64.0, 64.0)
	cell.bounds = AABB(Vector3(0, -3, 0), Vector3(64, 20, 64))
	cell.scene_path = cell_id + "/cell.scn"
	var chunks: Array[CellChunk] = []
	for n: int in chunk_count:
		var chunk: CellChunk = CellChunk.new()
		chunk.path = "%s/collision_%d.res" % [cell_id, n]
		chunk.triangle_count = 2500 - n
		chunk.ground_kinds = [&"stone", &"wade"] as Array[StringName]
		chunk.ground_face_ends = PackedInt32Array([10, 25])
		chunk.body_only = not with_probe
		chunk.face_light = PackedByteArray() if chunk.body_only else PackedByteArray([1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12])
		chunks.append(chunk)
	cell.chunks = chunks
	cell.nav_paths = PackedStringArray([cell_id + "/nav_small.res", cell_id + "/nav_large.res"])
	var rooms: CellRooms = CellRooms.new()
	rooms.single_room = -1 if with_probe else 1
	rooms.boxes = [AABB(Vector3(0, 0, 0), Vector3(8, 4, 8))] as Array[AABB]
	rooms.box_rooms = PackedInt32Array([1])
	rooms.column_starts = PackedInt32Array([0, 1])
	rooms.column_boxes = PackedInt32Array([0])
	rooms.column_origin = Vector2(0.0, 64.0)
	rooms.column_count = Vector2i(8, 8)
	cell.rooms = rooms
	if with_probe:
		var probe: CellProbe = CellProbe.new()
		probe.from = Vector3(32, 10, 32)
		probe.direction = Vector3(0, -1, 0)
		probe.length = 20.0
		probe.expected_hit = Vector3(32, 0.5, 32)
		cell.probe = probe
	return cell


func _nav_list() -> Array[NavClass]:
	var small: NavClass = NavClass.new()
	small.name = &"small"
	small.agent_radius = 0.375
	small.agent_height = 2.0
	small.agent_max_climb = 0.375
	small.agent_max_slope = 40.0
	var medium: NavClass = NavClass.new()
	medium.name = &"medium"
	medium.agent_radius = 0.625
	medium.agent_height = 2.5
	medium.agent_max_climb = 0.375
	medium.agent_max_slope = 40.0
	return [small, medium] as Array[NavClass]


func _id(id: String, status: StringName, kind: StringName) -> IdEntry:
	var entry: IdEntry = IdEntry.new()
	entry.id = id
	entry.status = status
	entry.kind = kind
	return entry


## Compares every script field of two values, through records and arrays, value and type alike.
func _same(actual: Variant, expected: Variant, where: String) -> void:
	_compared += 1
	if not assert_eq(typeof(actual), typeof(expected), "%s: type" % where):
		return
	if expected is Resource:
		assert_eq((actual as Resource).get_script(), (expected as Resource).get_script(), "%s: class" % where)
		var fields: int = 0
		for prop: Dictionary in (expected as Resource).get_property_list():
			if not (int(prop["usage"]) & PROPERTY_USAGE_SCRIPT_VARIABLE):
				continue
			fields += 1
			var field: String = prop["name"]
			_same((actual as Resource).get(field), (expected as Resource).get(field), where + "." + field)
		assert_true(fields > 0, "%s: has fields" % where)
	elif expected is Array:
		var a: Array = actual
		var e: Array = expected
		assert_eq(a.get_typed_builtin(), e.get_typed_builtin(), "%s: element type" % where)
		assert_eq(a.get_typed_script(), e.get_typed_script(), "%s: element class" % where)
		if assert_eq(a.size(), e.size(), "%s: size" % where):
			for i: int in e.size():
				_same(a[i], e[i], "%s[%d]" % [where, i])
	elif expected == null:
		assert_null(actual, where)
	else:
		assert_eq(actual, expected, where)
