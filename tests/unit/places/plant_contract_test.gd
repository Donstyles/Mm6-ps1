## Place pipeline story 031: a plant is a seeded, parameterised spec (`PlacePlantSpec`) built as a
## mesh and cut-out cards inside `builder.plant` ... `builder.end_plant`; plants over their kind's
## cards, cells over `cards_per_cell_max` and eyes over `overdraw_depth_max` (`PlaceOverdraw`) give
## lines that fail the bake, naming the plant, the cell or the eye and its ray (lead rulings 1 to 6).
##
## The overdraw fixture is 8 cards a metre square, one behind another on the line an eye at the
## origin looks down (-z), from 2 m to 9 m away. Solid hits come from a stub.
extends "res://tests/support/test_case.gd"

## The shipped figures the story's rulings name (ruling 3): the exact numbers are the point.
const TEST_KIND_CARDS_MAX: int = 24
const CARDS_PER_CELL_MAX: int = 2000
const OVERDRAW_DEPTH_MAX: int = 6
const OVERDRAW_RAYS: Vector2i = Vector2i(64, 36)
const EYE_HEIGHT: float = 1.6
## The bake's cell side, as `place_bake_knobs.json` ships it.
const CELL: float = 64.0
## The fixture's stack: how many cards, the nearest's distance and the step between them, in metres.
const STACK: int = 8
const STACK_NEAR: float = 2.0
const STACK_STEP: float = 1.0
## A fixture card's half width and its height, in metres.
const CARD_HALF: float = 0.5
const CARD_HEIGHT: float = 1.0
## The four rays about the picture's middle, where the stack stands, and a corner ray that misses it.
const MIDDLE_RAYS: Array[Vector2i] = [Vector2i(31, 17), Vector2i(32, 17), Vector2i(31, 18), Vector2i(32, 18)]
const CORNER_RAY: Vector2i = Vector2i(0, 0)
## A wall the stub puts between the third and fourth cards, and the cards before it.
const WALL_AT: float = 4.5
const CARDS_BEFORE_WALL: int = 3
## The test kind's params: a plant of six cards.
const PLANT_PARAMS: Dictionary = {"height": 1.2, "stem_radius": 0.04, "stem_sides": 5, "cards": 6,
		"card_width": 0.5, "card_height": 0.4}
const PLANT_CARDS: int = 6
## Where the fixture plants stand, inside `YARD`.
const PLANT_AT: Vector3 = Vector3(4.0, 0.0, 9.0)
const YARD: AABB = AABB(Vector3(-20.0, -1.0, -20.0), Vector3(200.0, 12.0, 60.0))
## Plant figures with a small cell budget, for the cell fixture: 3 cards a cell.
const SMALL_PLANTS: Dictionary = {"cards_per_plant_max": {"test": 24}, "cards_per_cell_max": 3,
		"overdraw_depth_max": 6, "overdraw_rays": [64, 36], "eye_height": 1.6}
const SMALL_CELL_MAX: int = 3
const BLEND: StringName = &"spatial_env_blend"
const CUTOUT_SHADER_FILE: String = "res://src/render/shaders/spatial_env_cutout.gdshader"

var _asked: Array[Vector3] = []


# --- overdraw -------------------------------------------------------------------------------------

func test_eight_cards_on_one_line_of_sight_read_depth_8_on_those_rays_and_fail_over_6() -> void:
	# Arrange
	var budgets: PlaceKitBudgets = _shipped()
	var cards: Array[PackedVector3Array] = PlaceOverdraw.cards_of(_stack().triangles())
	var eyes: Array[PlaceOverdraw.Eye] = [PlaceOverdraw.Eye.new("fixture", Transform3D.IDENTITY)]
	var estimate: PlaceOverdraw = PlaceOverdraw.new()
	# Act
	var depths: PackedInt32Array = PlaceOverdraw.ray_depths(Transform3D.IDENTITY, cards, _fov(), budgets.overdraw_rays(), _nothing_solid)
	estimate.run(eyes, cards, _fov(), budgets.overdraw_rays(), budgets.overdraw_depth_max(), _nothing_solid)
	# Assert
	assert_eq(cards.size(), STACK, "eight cards, two triangles each")
	assert_eq(depths.size(), OVERDRAW_RAYS.x * OVERDRAW_RAYS.y, "64 by 36 rays")
	for ray: Vector2i in MIDDLE_RAYS:
		assert_eq(depths[ray.y * OVERDRAW_RAYS.x + ray.x], STACK, "ray %s crosses all eight" % ray)
	assert_eq(depths[CORNER_RAY.y * OVERDRAW_RAYS.x + CORNER_RAY.x], 0, "a corner ray crosses none")
	assert_eq(estimate.deepest, PackedInt32Array([STACK]), "the eye's deepest ray")
	assert_eq(estimate.worst, STACK)
	assert_eq(depths[estimate.deepest_ray[0].y * OVERDRAW_RAYS.x + estimate.deepest_ray[0].x], STACK,
			"the ray named is one that crosses all eight: %s" % estimate.deepest_ray[0])
	assert_eq(estimate.lines.size(), 1, "one line, the eye's: %s" % estimate.lines)
	assert_true(estimate.lines[0].contains("eye 'fixture'"), "names the eye: %s" % estimate.lines[0])
	assert_true(estimate.lines[0].contains("column %d, row %d" % [estimate.deepest_ray[0].x, estimate.deepest_ray[0].y]),
			"names the ray: %s" % estimate.lines[0])
	assert_true(estimate.lines[0].contains("crosses %d cards" % STACK), "names the depth: %s" % estimate.lines[0])
	assert_true(estimate.lines[0].contains("overdraw_depth_max of %d" % OVERDRAW_DEPTH_MAX), "names the budget: %s" % estimate.lines[0])


func test_cards_behind_the_first_solid_hit_are_not_counted_and_the_eye_passes() -> void:
	# Arrange
	var cards: Array[PackedVector3Array] = PlaceOverdraw.cards_of(_stack().triangles())
	var eyes: Array[PlaceOverdraw.Eye] = [PlaceOverdraw.Eye.new("fixture", Transform3D.IDENTITY)]
	var estimate: PlaceOverdraw = PlaceOverdraw.new()
	_asked = []
	# Act
	estimate.run(eyes, cards, _fov(), OVERDRAW_RAYS, OVERDRAW_DEPTH_MAX, _wall)
	# Assert
	assert_eq(estimate.deepest, PackedInt32Array([CARDS_BEFORE_WALL]), "only the cards nearer than the wall")
	assert_eq(estimate.lines, PackedStringArray(), "three deep is within six")
	assert_false(_asked.is_empty(), "the solid callable is asked")
	var farthest: float = 0.0
	for to: Vector3 in _asked:
		farthest = maxf(farthest, -to.z)
	assert_almost_eq(farthest, STACK_NEAR + STACK_STEP * (STACK - 1), 1e-3, "asked as far as the farthest card and no farther")


func test_six_cards_deep_passes_and_a_card_behind_the_eye_counts_nothing() -> void:
	# Arrange: the stack's first six, and one card behind the eye.
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder()
	for i: int in OVERDRAW_DEPTH_MAX:
		_stack_card(builder, -(STACK_NEAR + STACK_STEP * i))
	_stack_card(builder, STACK_NEAR)
	var estimate: PlaceOverdraw = PlaceOverdraw.new()
	# Act
	estimate.run([PlaceOverdraw.Eye.new("fixture", Transform3D.IDENTITY)], PlaceOverdraw.cards_of(builder.triangles()),
			_fov(), OVERDRAW_RAYS, OVERDRAW_DEPTH_MAX, _nothing_solid)
	# Assert
	assert_eq(estimate.deepest, PackedInt32Array([OVERDRAW_DEPTH_MAX]), "six, the card behind not counted")
	assert_eq(estimate.lines, PackedStringArray(), "six is not over six")


func test_an_eye_turned_away_from_the_stack_sees_none_and_one_moved_sees_it_from_its_own_place() -> void:
	# Arrange
	var cards: Array[PackedVector3Array] = PlaceOverdraw.cards_of(_stack().triangles())
	var away: Transform3D = Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO)
	var behind_the_stack: Transform3D = Transform3D(Basis(Vector3.UP, PI), Vector3(0.0, 0.0, -(STACK_NEAR + STACK_STEP * STACK)))
	var estimate: PlaceOverdraw = PlaceOverdraw.new()
	# Act
	estimate.run([PlaceOverdraw.Eye.new("away", away), PlaceOverdraw.Eye.new("behind", behind_the_stack)], cards, _fov(),
			OVERDRAW_RAYS, OVERDRAW_DEPTH_MAX, _nothing_solid)
	# Assert
	assert_eq(estimate.deepest, PackedInt32Array([0, STACK]), "none looking away; all eight from behind, back faces counted")
	assert_eq(estimate.deepest_ray[0], Vector2i(-1, -1), "no deepest ray where none was crossed")
	assert_eq(estimate.lines.size(), 1, "only the eye behind fails")
	assert_true(estimate.lines[0].contains("eye 'behind'"), estimate.lines[0])


# --- card budgets ---------------------------------------------------------------------------------

func test_a_plant_with_more_cards_than_its_kinds_budget_gives_a_line_naming_it() -> void:
	# Arrange
	var budgets: PlaceKitBudgets = _shipped()
	var builder: PlaceBuilder = _yard_builder()
	var over: Dictionary = PLANT_PARAMS.duplicate()
	over["cards"] = TEST_KIND_CARDS_MAX + 1
	var full: Dictionary = PLANT_PARAMS.duplicate()
	full["cards"] = TEST_KIND_CARDS_MAX
	# Act
	PlacePlantSpec.plant(builder, Transform3D(Basis(), PLANT_AT), PlacePlantSpec.new(&"test", &"thick_bush", over))
	PlacePlantSpec.plant(builder, Transform3D(Basis(), PLANT_AT + Vector3(3, 0, 0)), PlacePlantSpec.new(&"test", &"full_bush", full))
	var lines: PackedStringArray = PlacePlantSpec.budget_lines(builder.triangles(), builder.plant_names(), builder.plant_kinds(), budgets, CELL)
	# Assert
	assert_eq(builder.check(), PackedStringArray(), "the builder has no fault of its own")
	assert_eq(PlacePlantSpec.cards_per_plant(builder.triangles(), 2), PackedInt32Array([TEST_KIND_CARDS_MAX + 1, TEST_KIND_CARDS_MAX]))
	assert_eq(lines.size(), 1, "only the plant over its budget: %s" % lines)
	assert_true(lines[0].contains("plant 'thick_bush'"), "names the plant: %s" % lines[0])
	assert_true(lines[0].contains("%d cards" % (TEST_KIND_CARDS_MAX + 1)), "names its count: %s" % lines[0])
	assert_true(lines[0].contains("cards_per_plant_max of %d" % TEST_KIND_CARDS_MAX), "names the budget: %s" % lines[0])


func test_a_cell_with_more_cards_than_cards_per_cell_max_gives_a_line_naming_the_cell() -> void:
	# Arrange: three cards in cell (0, 0), within the small budget; four in cell (1, 0), over it.
	var budgets: PlaceKitBudgets = PlaceKitBudgets.new()
	var problems: PackedStringArray = PackedStringArray()
	assert_true(budgets.set_plants(SMALL_PLANTS, problems), "the small figures read: %s" % problems)
	var builder: PlaceBuilder = _yard_builder()
	for i: int in SMALL_CELL_MAX:
		builder.card(PlaceShaderTable.CUTOUT, Vector3(2.0 + i, 0.0, 5.0), Vector3(CARD_HALF, 0, 0), Vector3(0, CARD_HEIGHT, 0))
	for i: int in SMALL_CELL_MAX + 1:
		builder.card(PlaceShaderTable.CUTOUT, Vector3(CELL + 2.0 + i, 0.0, 5.0), Vector3(CARD_HALF, 0, 0), Vector3(0, CARD_HEIGHT, 0))
	# Act
	var lines: PackedStringArray = PlacePlantSpec.budget_lines(builder.triangles(), builder.plant_names(), builder.plant_kinds(), budgets, CELL)
	# Assert
	assert_eq(PlacePlantSpec.cards_per_cell(builder.triangles(), CELL), {Vector2i(0, 0): SMALL_CELL_MAX, Vector2i(1, 0): SMALL_CELL_MAX + 1})
	assert_eq(lines.size(), 1, "only the cell over its budget: %s" % lines)
	assert_true(lines[0].contains("cell (1, 0)"), "names the cell: %s" % lines[0])
	assert_true(lines[0].contains("%d cards" % (SMALL_CELL_MAX + 1)), "names its count: %s" % lines[0])
	assert_true(lines[0].contains("cards_per_cell_max of %d" % SMALL_CELL_MAX), "names the budget: %s" % lines[0])


func test_a_plant_of_a_kind_with_no_budget_gives_a_line_naming_it() -> void:
	# Arrange
	var builder: PlaceBuilder = _yard_builder()
	builder.plant(&"odd_one", &"no_such_kind")
	builder.card(PlaceShaderTable.CUTOUT, PLANT_AT, Vector3(CARD_HALF, 0, 0), Vector3(0, CARD_HEIGHT, 0))
	builder.end_plant()
	# Act
	var lines: PackedStringArray = PlacePlantSpec.budget_lines(builder.triangles(), builder.plant_names(), builder.plant_kinds(), _shipped(), CELL)
	# Assert
	assert_eq(lines.size(), 1, str(lines))
	assert_true(lines[0].contains("plant 'odd_one'") and lines[0].contains("plant kind 'no_such_kind' has no cards_per_plant_max"), lines[0])


func test_the_shipped_budgets_carry_the_rulings_plant_figures() -> void:
	# Act
	var budgets: PlaceKitBudgets = _shipped()
	# Assert
	assert_eq(budgets.plant_cards_max(&"test"), TEST_KIND_CARDS_MAX)
	assert_eq(budgets.plant_cards_max(&"no_such_kind"), -1, "no budget, no number")
	assert_eq(budgets.cards_per_cell_max(), CARDS_PER_CELL_MAX)
	assert_eq(budgets.overdraw_depth_max(), OVERDRAW_DEPTH_MAX)
	assert_eq(budgets.overdraw_rays(), OVERDRAW_RAYS)
	assert_almost_eq(budgets.eye_height(), EYE_HEIGHT, 1e-6)


func test_bad_plant_figures_are_refused_by_field() -> void:
	# Arrange
	var bad: Dictionary = SMALL_PLANTS.duplicate(true)
	bad["cards_per_cell_max"] = 0
	bad["overdraw_rays"] = [64]
	bad.erase("eye_height")
	bad["cards_per_plant_max"]["test"] = 2.5
	bad["blended"] = true
	var problems: PackedStringArray = PackedStringArray()
	var none: PackedStringArray = PackedStringArray()
	# Act
	var read: bool = PlaceKitBudgets.new().set_plants(bad, problems)
	var read_none: bool = PlaceKitBudgets.new().set_plants(null, none)
	# Assert
	assert_false(read)
	assert_eq(problems.size(), 5, "one line a fault: %s" % problems)
	for field: String in ["'cards_per_cell_max'", "'overdraw_rays'", "'eye_height'", "'cards_per_plant_max' 'test'", "'blended'"]:
		assert_true("\n".join(problems).contains(field), "a line names %s: %s" % [field, problems])
	assert_false(read_none)
	assert_eq(none.size(), 1, "no 'plants' object is one line: %s" % none)


# --- the contract ---------------------------------------------------------------------------------

func test_a_plant_built_twice_with_one_name_and_seed_is_bit_identical_and_another_name_differs() -> void:
	# Arrange
	var first: PlaceBuilder = _yard_builder()
	var second: PlaceBuilder = _yard_builder()
	var other_name: PlaceBuilder = _yard_builder()
	var other_seed: PlaceBuilder = PlaceBuilderFixtures.builder(8)
	other_seed.room(&"yard", [YARD] as Array[AABB])
	var frame: Transform3D = Transform3D(Basis(), PLANT_AT)
	# Act
	PlacePlantSpec.plant(first, frame, PlacePlantSpec.new(&"test", &"yard_bush", PLANT_PARAMS))
	PlacePlantSpec.plant(second, frame, PlacePlantSpec.new(&"test", &"yard_bush", PLANT_PARAMS))
	PlacePlantSpec.plant(other_name, frame, PlacePlantSpec.new(&"test", &"gate_bush", PLANT_PARAMS))
	PlacePlantSpec.plant(other_seed, frame, PlacePlantSpec.new(&"test", &"yard_bush", PLANT_PARAMS))
	# Assert
	assert_eq(first.check(), PackedStringArray(), "the plant builds clean")
	assert_false(_vertex_bytes(first).is_empty(), "it has vertices")
	assert_eq(_vertex_bytes(first), _vertex_bytes(second), "one name, one seed: the same bytes")
	assert_ne(_vertex_bytes(first), _vertex_bytes(other_name), "another name differs")
	assert_ne(_vertex_bytes(first), _vertex_bytes(other_seed), "another place seed differs")
	assert_eq(_vertex_bytes(first).size(), _vertex_bytes(other_name).size(), "the same shape, other chance")
	assert_eq(first.seed_names()[0], &"yard_bush", "chance is drawn from seed_for(name)")
	for seed_name: StringName in first.seed_names().slice(1):
		assert_true(String(seed_name).begins_with("builder/"), "every other seed is the builder's own (the stem's warp and grain): %s" % seed_name)


func test_a_plants_triangles_and_cards_are_marked_as_its_own_and_its_cards_are_cut_out() -> void:
	# Arrange
	var builder: PlaceBuilder = _yard_builder()
	builder.card(PlaceShaderTable.CUTOUT, PLANT_AT + Vector3(6, 0, 0), Vector3(CARD_HALF, 0, 0), Vector3(0, CARD_HEIGHT, 0))
	var loose_end: int = builder.triangles().size()
	# Act
	var made: int = PlacePlantSpec.plant(builder, Transform3D(Basis(), PLANT_AT), PlacePlantSpec.new(&"test", &"yard_bush", PLANT_PARAMS))
	builder.card(PlaceShaderTable.CUTOUT, PLANT_AT + Vector3(8, 0, 0), Vector3(CARD_HALF, 0, 0), Vector3(0, CARD_HEIGHT, 0))
	# Assert
	var triangles: Array[BuilderTriangle] = builder.triangles()
	assert_eq(builder.check(), PackedStringArray())
	assert_eq(builder.plant_names(), [&"yard_bush"] as Array[StringName])
	assert_eq(builder.plant_kinds(), [&"test"] as Array[StringName])
	assert_eq(made, triangles.size() - loose_end - 2, "plant() answers its triangles")
	var cards: int = 0
	var stem: int = 0
	for i: int in triangles.size():
		var t: BuilderTriangle = triangles[i]
		var in_plant: bool = i >= loose_end and i < loose_end + made
		assert_eq(t.plant, 0 if in_plant else -1, "triangle %d's plant" % i)
		if not in_plant:
			continue
		if t.call_name == &"card":
			cards += 1
			assert_eq(t.shader, PlaceShaderTable.CUTOUT, "a plant's card is cut out")
			assert_false(t.solid, "a card collides with nothing")
		else:
			stem += 1
	assert_eq(cards, PLANT_CARDS * 2, "six cards, two triangles each")
	assert_true(stem > 0, "and a stem mesh")
	assert_eq(PlacePlantSpec.cards_per_plant(triangles, 1), PackedInt32Array([PLANT_CARDS]), "the loose cards are not the plant's")


func test_a_card_on_a_blend_shader_inside_a_plant_is_a_builder_problem_naming_the_plant() -> void:
	# Arrange
	var builder: PlaceBuilder = _yard_builder()
	# Act
	builder.plant(&"soft_fern", &"test")
	var made: int = builder.card(BLEND, PLANT_AT, Vector3(CARD_HALF, 0, 0), Vector3(0, CARD_HEIGHT, 0))
	builder.end_plant()
	var loose: int = builder.card(BLEND, PLANT_AT, Vector3(CARD_HALF, 0, 0), Vector3(0, CARD_HEIGHT, 0))
	# Assert
	var problems: PackedStringArray = builder.check()
	assert_eq(made, 0, "the card is refused")
	assert_eq(loose, 2, "outside a plant the builder's card is as it was")
	assert_eq(problems.size(), 1, str(problems))
	assert_true(problems[0].contains("plant 'soft_fern'"), "names the plant: %s" % problems[0])
	assert_true(problems[0].contains(String(BLEND)), "names the shader: %s" % problems[0])


func test_the_cut_out_shader_cuts_at_a_threshold_and_never_blends() -> void:
	# Arrange
	var code: String = FileAccess.get_file_as_string(CUTOUT_SHADER_FILE)
	var render_mode: String = ""
	for line: String in code.split("\n"):
		if line.begins_with("render_mode"):
			render_mode = line
	# Assert
	assert_eq(PlaceShaderTable.CUTOUT, &"spatial_env_cutout")
	assert_true(PlaceShaderTable.for_places(PlaceShaderTable.CUTOUT), "a place may build it")
	assert_true(code.contains("ALPHA_SCISSOR_THRESHOLD = cut_threshold"), "cut at a threshold")
	assert_ne(render_mode, "", "it has a render mode")
	assert_false(render_mode.contains("blend_"), "no blend mode: %s" % render_mode)
	assert_false(code.contains("ALPHA_HASH") or code.contains("ALPHA_ANTIALIASING"), "no dithered or blended edge")


func test_plants_are_refused_nested_unnamed_twice_named_and_unended() -> void:
	# Arrange
	var builder: PlaceBuilder = _yard_builder()
	# Act
	assert_true(builder.plant(&"oak", &"test"), "the first starts")
	assert_false(builder.plant(&"elm", &"test"), "not inside another")
	builder.end_plant()
	assert_false(builder.plant(&"", &"test"), "not with no name")
	assert_false(builder.plant(&"oak", &"test"), "not a name used twice")
	builder.end_plant()
	assert_true(builder.plant(&"ash", &"test"), "another starts")
	# Assert
	var problems: PackedStringArray = builder.check()
	assert_eq(problems.size(), 5, str(problems))
	assert_true(problems[0].contains("'elm'") and problems[0].contains("'oak'"), problems[0])
	assert_true(problems[2].contains("'oak'") and problems[2].contains("twice"), problems[2])
	assert_true(problems[3].contains("no plant is open"), problems[3])
	assert_true(problems[4].contains("plant 'ash' is never ended"), problems[4])


func test_an_unknown_kind_or_a_bad_param_is_a_problem_naming_the_plant_and_leaves_no_plant_open() -> void:
	# Arrange
	var builder: PlaceBuilder = _yard_builder()
	var short: Dictionary = PLANT_PARAMS.duplicate()
	short.erase("cards")
	# Act
	var odd: int = PlacePlantSpec.plant(builder, Transform3D(Basis(), PLANT_AT), PlacePlantSpec.new(&"triffid", &"odd_one", PLANT_PARAMS))
	var bad: int = PlacePlantSpec.plant(builder, Transform3D(Basis(), PLANT_AT), PlacePlantSpec.new(&"test", &"short_one", short))
	# Assert
	var problems: PackedStringArray = builder.check()
	assert_eq([odd, bad], [0, 0])
	assert_eq(problems.size(), 2, str(problems))
	assert_true(problems[0].contains("plant 'odd_one'") and problems[0].contains("'triffid'"), problems[0])
	assert_true(problems[1].contains("plant 'short_one'") and problems[1].contains("'cards'"), problems[1])


# --- the bake's steps and eyes --------------------------------------------------------------------

func test_plants_runs_right_after_build_and_overdraw_after_the_placement_checks_with_collision_made() -> void:
	# Arrange: the bake reached through its loaded script (tests/README.md, the steps() trap).
	var bake: Object = load("res://tools/place/bake/place_bake.gd")
	# Act
	var order: Array = bake.get(&"ORDER")
	var names: Array[StringName] = []
	var reads: Dictionary[StringName, Array] = {}
	for step: Object in bake.call(&"steps"):
		names.append(step.call(&"step_name"))
		reads[step.call(&"step_name")] = step.call(&"inputs")
	# Assert
	assert_eq(order[order.find(&"plants") - 1], &"build", "plants right after build and its checks")
	assert_eq(order[order.find(&"overdraw") - 1], &"placement_checks", "overdraw right after the placement checks")
	assert_true(order.find(&"overdraw") > order.find(&"collision"), "once collision exists")
	assert_eq(names, order, "steps() runs every step of the order, plants and overdraw among them")
	assert_true(reads[&"plants"].has(&"builder"), "plants reads the builder")
	assert_true(reads[&"overdraw"].has(&"collision") and reads[&"overdraw"].has(&"placements"), "overdraw reads collision and the snapped placements")
	assert_eq(bake.call(&"check_order", bake.call(&"steps")), PackedStringArray(), "no step reads ahead")


func test_route_eyes_stand_eye_height_up_and_face_along_the_route() -> void:
	# Arrange: a route east, then south (+z), climbing.
	var route: PackedVector3Array = PackedVector3Array([Vector3(0, 0, 0), Vector3(10, 0, 0), Vector3(10, 2, 10)])
	# Act
	var eyes: Array[PlaceOverdraw.Eye] = PlaceOverdrawStep.route_eyes(route, EYE_HEIGHT)
	# Assert
	assert_eq(eyes.size(), 3, "an eye a point")
	assert_true(eyes[0].pose.origin.is_equal_approx(Vector3(0, EYE_HEIGHT, 0)), str(eyes[0].pose.origin))
	assert_true(eyes[2].pose.origin.is_equal_approx(Vector3(10, 2 + EYE_HEIGHT, 10)), str(eyes[2].pose.origin))
	assert_true((-eyes[0].pose.basis.z).is_equal_approx(Vector3(1, 0, 0)), "the first faces the second")
	assert_true((-eyes[1].pose.basis.z).is_equal_approx(Vector3(0, 0, 1)), "the second faces the third, level")
	assert_true((-eyes[2].pose.basis.z).is_equal_approx(Vector3(0, 0, 1)), "the last faces as the one before it")
	assert_eq(eyes[1].name, "route point 1")
	assert_eq(PlaceOverdrawStep.route_eyes(PackedVector3Array(), EYE_HEIGHT).size(), 0, "no route, no eyes")


func test_the_pictures_height_is_read_from_movements_own_field_of_view_row() -> void:
	# Arrange
	var problems: PackedStringArray = PackedStringArray()
	var missing: PackedStringArray = PackedStringArray()
	var options: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(PlaceOverdrawStep.VIEW_OPTIONS_FILE))
	var shipped: float = -1.0
	for row: Dictionary in options["rows"]:
		if row["id"] == String(ViewOptions.FOV_ID):
			shipped = float(row["default_number"])
	# Act
	var fov: float = PlaceOverdrawStep.read_fov(PlaceOverdrawStep.VIEW_OPTIONS_FILE, problems)
	var none: float = PlaceOverdrawStep.read_fov("res://tests/no_such_options.json", missing)
	# Assert
	assert_eq(PlaceOverdrawStep.FOV_ROW, String(ViewOptions.FOV_ID), "Movement's own row")
	assert_eq(problems, PackedStringArray())
	assert_true(shipped > 0.0, "the row ships a default")
	assert_almost_eq(fov, shipped, 1e-6, "the game's default field of view")
	assert_almost_eq(none, -1.0, 1e-6)
	assert_eq(missing.size(), 1, "a missing file is one line: %s" % missing)


# --- fixtures -------------------------------------------------------------------------------------

func _shipped() -> PlaceKitBudgets:
	var problems: PackedStringArray = PackedStringArray()
	var budgets: PlaceKitBudgets = PlaceKitBudgets.read_file(PlaceKitBudgets.FILE, problems)
	assert_eq(problems, PackedStringArray(), "the shipped budgets read")
	return budgets


func _fov() -> float:
	return PlaceOverdrawStep.read_fov(PlaceOverdrawStep.VIEW_OPTIONS_FILE, PackedStringArray())


func _yard_builder() -> PlaceBuilder:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder()
	builder.room(&"yard", [YARD] as Array[AABB])
	return builder


# Eight cards one behind another down -z, each centred on the eye's line.
func _stack() -> PlaceBuilder:
	var builder: PlaceBuilder = PlaceBuilderFixtures.builder()
	for i: int in STACK:
		_stack_card(builder, -(STACK_NEAR + STACK_STEP * i))
	return builder


func _stack_card(builder: PlaceBuilder, z: float) -> void:
	builder.card(PlaceShaderTable.CUTOUT, Vector3(0.0, -CARD_HEIGHT * 0.5, z), Vector3(CARD_HALF, 0, 0), Vector3(0, CARD_HEIGHT, 0))


func _vertex_bytes(builder: PlaceBuilder) -> PackedByteArray:
	var points: PackedVector3Array = PackedVector3Array()
	for t: BuilderTriangle in builder.triangles():
		points.append_array(PackedVector3Array([t.a, t.b, t.c]))
	return points.to_byte_array()


func _nothing_solid(_from: Vector3, _to: Vector3) -> float:
	return INF


func _wall(_from: Vector3, to: Vector3) -> float:
	_asked.append(to)
	return WALL_AT
