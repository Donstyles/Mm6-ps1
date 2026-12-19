## Place pipeline story 092, lead ruling 3 and criterion 3: an opening has a kind. The builder's
## `opening` call takes `PlaceBuilder.OPENING_PASSAGE` (the default) or `OPENING_WINDOW`; both are
## declared alike, so sight and light pass both; world measure's passage rule skips a window and
## still fails, by name, a declared passage narrower or lower than the rule; and an enterable kit
## house declares its door a passage and each window a window. Ruling 2: the kit house's door
## head is the scale-giver table's, the two files moving together.
##
## The world-measure fixture builds in memory and casts in a scratch `World3D`, as
## `place_world_measure_test.gd` does; its bodies are freed in `after_each`. The figures are the
## shipped ones (`movement_tuning.json`, `place_measure_knobs.json`, `place_kit_house_knobs.json`).
extends "res://tests/support/test_case.gd"

const SHADER: StringName = &"spatial_env_baked"
const CELL_SIZE: float = 64.0
const CHUNK_MAX: int = 2500
const TRIANGLES_MAX: int = 1000000
const FALL_OUT: float = -10.0
const CANNOT_STAND: Array[StringName] = [&"deep_water"]
const WADE: Array[StringName] = [&"wade"]
## The fixture's wall: its plane (x), its half thickness and its height, metres.
const WALL_X: float = 5.0
const WALL_HALF: float = 0.15
const WALL_HEIGHT: float = 3.0
## The fixture's window, the kit house's size: where it is along z, its width, sill and head.
const WINDOW_Z: float = 4.0
const WINDOW_WIDTH: float = 0.6
const WINDOW_SILL: float = 1.0
const WINDOW_HEAD: float = 1.7
## The fixture's two doors along z: one too narrow under no lintel, one wide enough under a low one.
const NARROW_Z: float = 10.0
const NARROW_WIDTH: float = 0.9
const LOW_Z: float = 15.0
const LOW_WIDTH: float = 1.2
const LOW_HEAD: float = 1.9
## The same two doors at the passage rule's own size, which pass.
const FAIR_WIDTH: float = 1.0
const FAIR_HEAD: float = 2.0
## What each break's line says, and what every passage line names.
const NARROW_TEXT: String = "passage 0.90 m wide"
const LOW_TEXT: String = "by 1.90 m high"
const WINDOW_TEXT: String = "passage 0.60 m wide by 0.70 m high"
const BETWEEN_TEXT: String = "the opening between 'hall' and 'yard'"
const HOUSE_NAME: StringName = &"town/row/house_a"

var _world: World3D = null
var _collision: PlaceCollisionBake = null


func after_each() -> void:
	if _collision != null:
		_collision.free_bodies()
	_collision = null
	_world = null


# --- the builder's call (ruling 3) ---------------------------------------------------------------

func test_an_opening_is_a_passage_unless_it_is_declared_a_window() -> void:
	# Arrange
	var builder: PlaceBuilder = _rooms()
	# Act
	builder.opening(&"hall", &"yard", _rect(NARROW_Z, FAIR_WIDTH, 0.0, FAIR_HEAD))
	builder.opening(&"hall", &"yard", _rect(LOW_Z, FAIR_WIDTH, 0.0, FAIR_HEAD), "", PlaceBuilder.OPENING_PASSAGE)
	builder.opening(&"hall", &"yard", _rect(WINDOW_Z, WINDOW_WIDTH, WINDOW_SILL, WINDOW_HEAD), "", PlaceBuilder.OPENING_WINDOW)
	# Assert
	assert_eq(builder.errors(), PackedStringArray(), "all three are taken")
	assert_eq(builder.openings().size(), 3, "a window is declared among the openings, as a passage is")
	assert_eq(builder.opening_kind(0), PlaceBuilder.OPENING_PASSAGE, "no kind given is a passage")
	assert_eq(builder.opening_kind(1), PlaceBuilder.OPENING_PASSAGE, "a passage is a passage")
	assert_eq(builder.opening_kind(2), PlaceBuilder.OPENING_WINDOW, "a window is a window")


func test_a_window_is_declared_as_a_passage_of_the_same_rectangle_is_so_sight_and_light_pass_both() -> void:
	# Arrange
	var builder: PlaceBuilder = _rooms()
	var rect: OpeningRect = _rect(WINDOW_Z, WINDOW_WIDTH, WINDOW_SILL, WINDOW_HEAD)
	# Act
	builder.opening(&"hall", &"yard", rect)
	builder.opening(&"hall", &"yard", rect, "", PlaceBuilder.OPENING_WINDOW)
	# Assert
	var passage: OpeningInfo = builder.openings()[0]
	var window: OpeningInfo = builder.openings()[1]
	for field: String in ["room_a", "room_b", "centre", "normal", "axis_u", "axis_v", "half_u", "half_v", "door"]:
		assert_eq(window.get(field), passage.get(field), "the window's %s is the passage's" % field)


func test_a_kind_that_is_neither_and_a_window_with_a_door_are_refused() -> void:
	# Arrange
	var builder: PlaceBuilder = _rooms()
	var rect: OpeningRect = _rect(WINDOW_Z, WINDOW_WIDTH, WINDOW_SILL, WINDOW_HEAD)
	# Act
	builder.opening(&"hall", &"yard", rect, "", &"hatch")
	builder.opening(&"hall", &"yard", rect, "test/door/shutter", PlaceBuilder.OPENING_WINDOW)
	# Assert
	assert_eq(builder.openings().size(), 0, "neither is declared")
	if assert_eq(builder.errors().size(), 2, "one line each: %s" % [builder.errors()]):
		assert_true(builder.errors()[0].contains("kind 'hatch'"), builder.errors()[0])
		assert_true(builder.errors()[1].contains("a window takes no door"), builder.errors()[1])


# --- world measure (ruling 3, criterion 3) -------------------------------------------------------

func test_world_measure_skips_a_window_and_fails_a_narrow_and_a_low_passage_by_name() -> void:
	# Arrange
	var builder: PlaceBuilder = _wall_fixture(PlaceBuilder.OPENING_WINDOW, NARROW_WIDTH, LOW_HEAD)
	# Act
	var lines: PackedStringArray = _passage_lines(builder)
	# Assert
	assert_eq(lines.size(), 2, "the two passages are listed and the window is not: %s" % [lines])
	for text: String in [NARROW_TEXT, LOW_TEXT]:
		var named: int = 0
		for line: String in lines:
			if line.contains(text) and line.contains(BETWEEN_TEXT):
				named += 1
		assert_eq(named, 1, "'%s' is listed once, by name: %s" % [text, lines])


func test_world_measure_lists_nothing_for_a_window_beside_passages_of_the_rules_size() -> void:
	# Arrange
	var builder: PlaceBuilder = _wall_fixture(PlaceBuilder.OPENING_WINDOW, FAIR_WIDTH, FAIR_HEAD)
	# Act
	var lines: PackedStringArray = _passage_lines(builder)
	# Assert
	assert_eq(lines, PackedStringArray(), "a window is not held to the passage's size")


func test_world_measure_fails_the_same_hole_when_it_is_declared_a_passage() -> void:
	# Arrange
	var builder: PlaceBuilder = _wall_fixture(PlaceBuilder.OPENING_PASSAGE, FAIR_WIDTH, FAIR_HEAD)
	# Act
	var lines: PackedStringArray = _passage_lines(builder)
	# Assert
	if assert_eq(lines.size(), 1, "the hole, a passage now, is listed: %s" % [lines]):
		assert_true(lines[0].contains(WINDOW_TEXT) and lines[0].contains(BETWEEN_TEXT), lines[0])


# --- the kit house (criterion 2) -----------------------------------------------------------------

func test_an_enterable_kit_house_declares_its_door_a_passage_and_each_window_a_window() -> void:
	# Arrange
	var problems: PackedStringArray = PackedStringArray()
	var knobs: PlaceKitHouseKnobs = PlaceKitHouseKnobs.read_file(PlaceKitHouseKnobs.FILE, problems)
	var budgets: PlaceKitBudgets = PlaceKitBudgets.read_file(PlaceKitBudgets.FILE, problems)
	assert_eq(problems, PackedStringArray(), "the shipped figures read")
	for size: StringName in PlaceKitHouseKnobs.SIZES:
		var builder: PlaceBuilder = PlaceBuilderFixtures.builder()
		builder.room(&"street", [AABB(Vector3(-20, -2, -20), Vector3(40, 30, 40))] as Array[AABB], Color(0, 0, 0, 0), true)
		var house: PlaceKitHouse = PlaceKitHouse.new(knobs, budgets)
		# Act
		house.house(builder, Vector3.ZERO, size, Vector3.BACK, true, HOUSE_NAME, &"slab")
		# Assert
		assert_eq(builder.check(), PackedStringArray(), "%s: built clean" % size)
		var rects: Array[OpeningRect] = house.opening_rects()
		var windows: int = int(knobs.size_row(size)["front_windows"]) + int(knobs.size_row(size)["back_windows"]) \
				+ 2 * int(knobs.size_row(size)["side_windows"])
		assert_eq(rects.size(), windows + 1, "%s: a door and %d windows" % [size, windows])
		if not assert_eq(builder.openings().size(), rects.size(), "%s: every one is declared" % size):
			continue
		assert_eq(builder.openings()[0].centre, house.door_rect().centre, "%s: the door's is first" % size)
		assert_eq(builder.opening_kind(0), PlaceBuilder.OPENING_PASSAGE, "%s: the door is a passage" % size)
		for i: int in range(1, rects.size()):
			assert_eq(builder.opening_kind(i), PlaceBuilder.OPENING_WINDOW, "%s: opening %d is a window" % [size, i])


# --- the door's figures (ruling 2) ----------------------------------------------------------------

func test_the_kit_houses_door_head_is_the_scale_giver_tables() -> void:
	# Arrange
	var problems: PackedStringArray = PackedStringArray()
	# Act
	var knobs: PlaceKitHouseKnobs = PlaceKitHouseKnobs.read_file(PlaceKitHouseKnobs.FILE, problems)
	var table: PlaceScaleGivers = PlaceScaleGivers.read_file(PlaceScaleGivers.FILE, problems)
	# Assert
	assert_eq(problems, PackedStringArray(), "both files read")
	assert_eq(knobs.figure(&"door", &"height"), table.door_height, "the house door's height is the table's")


# --- helpers -------------------------------------------------------------------------------------

# A builder with the open 'yard' (x under the wall's plane) and the 'hall' past it.
func _rooms() -> PlaceBuilder:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder()
	builder.room(&"yard", [AABB(Vector3(-1, -1, -1), Vector3(WALL_X + 1.0, 6, 22))] as Array[AABB])
	builder.room(&"hall", [AABB(Vector3(WALL_X, -1, -1), Vector3(26, 6, 22))] as Array[AABB])
	return builder


# The rectangle in the wall's plane, its middle at `z`, `width` wide, from `sill` to `head`, its
# normal into the hall.
func _rect(z: float, width: float, sill: float, head: float) -> OpeningRect:
	var rect: OpeningRect = OpeningRect.new()
	rect.centre = Vector3(WALL_X, (sill + head) * 0.5, z)
	rect.normal = Vector3(1, 0, 0)
	rect.axis_u = Vector3(0, 0, 1)
	rect.axis_v = Vector3(0, 1, 0)
	rect.half_u = width * 0.5
	rect.half_v = (head - sill) * 0.5
	return rect


# A stone floor (x 0 to 24, z 0 to 20) and a wall in the plane `WALL_X` from z 2 to 18 with three
# holes: a window-sized one declared as `window_kind`, a door `narrow` wide to the wall's top,
# and a door `LOW_WIDTH` wide under a lintel at `low_head`; both doors are declared passages.
func _wall_fixture(window_kind: StringName, narrow: float, low_head: float) -> PlaceBuilder:
	var builder: PlaceBuilder = _rooms()
	builder.ground(&"stone")
	builder.quad(SHADER, Vector3(0, 0, 0), Vector3(24, 0, 0), Vector3(24, 0, 20), Vector3(0, 0, 20), Vector3.UP)
	var lo: float = WALL_X - WALL_HALF
	var hi: float = WALL_X + WALL_HALF
	var window: Vector2 = Vector2(WINDOW_Z - WINDOW_WIDTH * 0.5, WINDOW_Z + WINDOW_WIDTH * 0.5)
	var first: Vector2 = Vector2(NARROW_Z - narrow * 0.5, NARROW_Z + narrow * 0.5)
	var second: Vector2 = Vector2(LOW_Z - LOW_WIDTH * 0.5, LOW_Z + LOW_WIDTH * 0.5)
	builder.box(SHADER, Vector3(lo, 0, 2), Vector3(hi, WALL_HEIGHT, window.x), true, 0.0)
	builder.box(SHADER, Vector3(lo, 0, window.x), Vector3(hi, WINDOW_SILL, window.y), true, 0.0)
	builder.box(SHADER, Vector3(lo, WINDOW_HEAD, window.x), Vector3(hi, WALL_HEIGHT, window.y), true, 0.0)
	builder.box(SHADER, Vector3(lo, 0, window.y), Vector3(hi, WALL_HEIGHT, first.x), true, 0.0)
	builder.box(SHADER, Vector3(lo, 0, first.y), Vector3(hi, WALL_HEIGHT, second.x), true, 0.0)
	builder.box(SHADER, Vector3(lo, low_head, second.x), Vector3(hi, WALL_HEIGHT, second.y), true, 0.0)
	builder.box(SHADER, Vector3(lo, 0, second.y), Vector3(hi, WALL_HEIGHT, 18), true, 0.0)
	builder.opening(&"hall", &"yard", _rect(WINDOW_Z, WINDOW_WIDTH, WINDOW_SILL, WINDOW_HEAD), "", window_kind)
	builder.opening(&"hall", &"yard", _rect(NARROW_Z, narrow, 0.0, WALL_HEIGHT))
	builder.opening(&"hall", &"yard", _rect(LOW_Z, LOW_WIDTH, 0.0, low_head))
	assert_eq(builder.errors(), PackedStringArray(), "the fixture builds")
	return builder


# World measure's passage lines for `builder`, in the check's order (sorted by their text).
func _passage_lines(builder: PlaceBuilder) -> PackedStringArray:
	var body: Dictionary = _json(PlaceWorldMeasureCheck.MOVEMENT_FILE)["knobs"]
	var problems: PackedStringArray = PackedStringArray()
	var figures: PlaceWorldMeasureCheck.Figures = PlaceWorldMeasureCheck.figures_of(body,
			_json(PlaceWorldMeasureCheck.KNOBS_FILE), problems)
	assert_eq(problems, PackedStringArray(), "the figures read")
	var triangles: Array[BuilderTriangle] = builder.triangles()
	var mesh: BakeMesh = PlaceWeld.weld(triangles)
	PlaceCellCut.cut(mesh, CELL_SIZE)
	var count: int = mesh.corners.size()
	mesh.corner_share.resize(count)
	mesh.corner_sky.resize(count)
	mesh.corner_sun.resize(count)
	_collision = PlaceCollisionBake.new(CELL_SIZE, CHUNK_MAX, TRIANGLES_MAX, PlaceBuilderFixtures.ground_kinds())
	_collision.build(mesh, triangles)
	_world = World3D.new()
	_collision.add_bodies(_world.space)
	var arrival: PlacementInfo = PlacementInfo.new()
	arrival.id = "road"
	arrival.kind = &"arrival"
	arrival.arrival = true
	arrival.transform = Transform3D(Basis.IDENTITY, Vector3(2, 0, 2))
	var check: PlaceWorldMeasureCheck = PlaceWorldMeasureCheck.new(figures)
	check.run(builder, _collision, [arrival] as Array[PlacementInfo], CELL_SIZE, _world.space, CANNOT_STAND, WADE, FALL_OUT)
	var out: PackedStringArray = PackedStringArray()
	for line: String in check.findings:
		if line.contains("passage "):
			out.append(line)
	return out


func _json(path: String) -> Dictionary:
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	assert_true(data is Dictionary, "%s parses" % path)
	return data if data is Dictionary else {}
