## Place pipeline story 052: a place script declares a puzzle (`builder.puzzle(id)` with chained
## `element`, `state`, `rule` and `goal`), the bake's `puzzles` step refuses a bad one naming the
## puzzle and the id, the manifest carries it as a typed `PuzzleInfo` that round-trips unchanged and
## encodes the same on every bake, its id is a placed id of kind `puzzle` the `ids` step counts
## present and checks for Decision 9's faults, and the part id scan reads `puzzle(` as it reads
## `part(`. Proved in-process on the fixture court's layout (lead ruling 8); no shipped place
## declares a puzzle yet.
extends "res://tests/support/test_case.gd"

## The committed fixture layout (place `fixture_court`) and the place's name.
const FIXTURE: String = "res://tests/fixtures/places/fixture_court/layout.tscn"
const PLACE: String = "fixture_court"
const SAVE_DIR: String = "user://place_puzzle_decl_test"
const SAVE_PATH: String = "user://place_puzzle_decl_test/manifest.res"
const IDS_PATH: String = "user://place_puzzle_decl_test/ids.txt"

const PUZZLE_ID: String = "fixture_court/puzzle/gate"
const LEVER_ID: String = "fixture_court/lever/a"
const PLATE_ID: String = "fixture_court/plate/a"
const DOOR_ID: String = "fixture_court/door/gate"
## A mark of the fixture layout carrying an id.
const WELL_ID: String = "fixture_court/shrine/old_well"
const MISSING_ID: String = "fixture_court/door/none"
## The fixture's marks' ids with the test's parts and puzzle, all live.
const IDS_TEXT: String = """fixture_court/lift/east live lift
fixture_court/shrine/old_well live shrine
fixture_court/arrival/main live arrival
fixture_court/lever/a live lever
fixture_court/plate/a live plate
fixture_court/door/gate live door
fixture_court/puzzle/gate live puzzle
"""

var _compared: int = 0


## A step that hands the `puzzles` step its inputs, as the bake's earlier steps would.
class Feed:
	extends BakeStep

	func step_name() -> StringName:
		return &"feed"

	func outputs() -> Array[StringName]:
		return [&"layout", &"builder", &"part_bake", &"triggers"] as Array[StringName]


func after_each() -> void:
	for path: String in [SAVE_PATH, IDS_PATH]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
	if DirAccess.dir_exists_absolute(SAVE_DIR):
		DirAccess.remove_absolute(SAVE_DIR)


# --- the builder call (lead ruling 1) -------------------------------------------------------------

func test_builder_puzzle_answers_a_chainable_declaration_and_puzzles_answers_them_in_call_order() -> void:
	# Arrange
	var builder: PlaceBuilder = _builder()
	# Act
	var first: PlacePuzzleDecl = builder.puzzle(PUZZLE_ID)
	var chained: PlacePuzzleDecl = first.element(LEVER_ID).state("gate", ["shut", "open"]) \
			.rule({"element": LEVER_ID, "pose": "on"}, {"set": {"gate": "open"}}).goal({"gate": "open"})
	var second: PlacePuzzleDecl = builder.puzzle("fixture_court/puzzle/other")
	# Assert
	assert_true(chained == first, "every call answers the declaration itself")
	assert_eq(builder.puzzles().size(), 2, "two puzzles")
	if builder.puzzles().size() == 2:
		assert_true(builder.puzzles()[0] == first and builder.puzzles()[1] == second, "in call order")
	assert_eq(first.id, PUZZLE_ID, "the id as given")
	assert_eq(first.elements, PackedStringArray([LEVER_ID]), "the element")
	assert_eq(first.rules.size(), 1, "the rule")
	assert_eq(first.goals.size(), 1, "the goal")
	assert_eq(builder.errors(), PackedStringArray(), "nothing refused")


# --- criterion 1 ---------------------------------------------------------------------------------

func test_a_missing_element_a_pose_the_part_lacks_and_a_value_outside_its_list_fail_the_bake_naming_puzzle_and_id() -> void:
	# Arrange: one sound puzzle; one naming an element that is no mark or part, a move to a pose the
	# door lacks, and a goal value outside its list.
	var builder: PlaceBuilder = _builder()
	_sound_puzzle(builder.puzzle(PUZZLE_ID))
	var bad_id: String = "fixture_court/puzzle/bad"
	builder.puzzle(bad_id).element(LEVER_ID).element(DOOR_ID).element(MISSING_ID) \
			.state("gate", ["shut", "open"]) \
			.rule({"element": LEVER_ID, "pose": "on"}, {"move": {DOOR_ID: "ajar"}}) \
			.goal({"gate": "wide"})
	var context: BakeContext = _context(builder)
	var step: PlacePuzzleStep = PlacePuzzleStep.new()
	context.begin(step)
	# Act
	step.run(context)
	# Assert
	assert_true(context.report.failed(), "the bake fails")
	assert_eq(context.report.errors.size(), 3, "three lines, the sound puzzle none: %s" % [context.report.errors])
	for line: String in context.report.errors:
		assert_true(line.begins_with("puzzles: puzzle '%s'" % bad_id), "each line names the puzzle: %s" % line)
	var element_line: String = _line_with(context.report.errors, "'%s'" % MISSING_ID)
	assert_true(element_line.contains("neither a mark nor a part"), "the element's line: %s" % element_line)
	var pose_line: String = _line_with(context.report.errors, "'ajar'")
	assert_true(pose_line.contains("'%s'" % DOOR_ID) and pose_line.contains("not a pose"), "the pose's line: %s" % pose_line)
	var value_line: String = _line_with(context.report.errors, "'wide'")
	assert_true(value_line.contains("variable 'gate'") and value_line.contains("outside"), "the value's line: %s" % value_line)
	assert_eq(_line_with(context.report.errors, "'%s'" % PUZZLE_ID), "", "the sound puzzle is named in no line")


func test_each_fault_of_lead_ruling_3_is_one_line_naming_the_puzzle_and_the_id_or_name() -> void:
	# Arrange: each puzzle is the sound one with one fault; the word each line must hold.
	var cases: Array[Dictionary] = [
		{"name": "dup_element", "word": "'%s' is named twice" % LEVER_ID},
		{"name": "when_not_element", "word": "when.element '%s' is not one of the puzzle's elements" % PLATE_ID},
		{"name": "when_not_trigger", "word": "when.element '%s' is not a trigger" % DOOR_ID},
		{"name": "when_pose", "word": "when.pose 'up' is not a pose of '%s'" % LEVER_ID},
		{"name": "move_not_element", "word": "move part '%s' is not one of the puzzle's elements" % PLATE_ID},
		{"name": "undeclared", "word": "variable 'bell' is not declared"},
		{"name": "empty_state", "word": "state 'bell' has an empty list of values"},
		{"name": "dup_state", "word": "state 'gate' is declared twice"},
		{"name": "dup_value", "word": "state 'bell' lists value 'rung' twice"},
		{"name": "no_goal", "word": "has no goal"},
		{"name": "two_goals", "word": "has 2 goals"},
		{"name": "empty_then", "word": "then sets nothing and moves nothing"},
		{"name": "if_value", "word": "value 'ajar' is outside variable 'gate'"},
	]
	var puzzles: Array[PlacePuzzleDecl] = []
	for entry: Dictionary in cases:
		puzzles.append(_faulty(entry["name"]))
	var check: PlacePuzzleCheck = PlacePuzzleCheck.new()
	# Act
	check.check(puzzles, _mark_ids(), _parts(), _triggers())
	# Assert
	assert_eq(check.errors.size(), cases.size(), "one line a fault: %s" % [check.errors])
	for i: int in mini(check.errors.size(), cases.size()):
		var line: String = check.errors[i]
		var label: String = "puzzles: puzzle 'fixture_court/puzzle/%s'" % cases[i]["name"]
		assert_true(line.begins_with(label), "line %d names its puzzle: %s" % [i, line])
		assert_true(line.contains(cases[i]["word"]), "line %d names '%s': %s" % [i, cases[i]["word"], line])


func test_a_place_with_no_puzzle_passes_and_is_noted_none_declared() -> void:
	# Arrange
	var context: BakeContext = _context(_builder())
	var step: PlacePuzzleStep = PlacePuzzleStep.new()
	context.begin(step)
	# Act
	step.run(context)
	# Assert
	assert_false(context.report.failed(), "nothing fails: %s" % [context.report.errors])
	assert_true(context.report.lines.has("puzzles: none declared"), "noted: %s" % [context.report.lines])
	assert_eq(context.value(&"puzzles").size(), 0, "no puzzle written")


# --- criterion 2 ---------------------------------------------------------------------------------

func test_a_valid_puzzle_round_trips_through_the_manifest_unchanged() -> void:
	# Arrange
	var manifest: PlaceManifest = _baked_manifest(false)
	DirAccess.make_dir_recursive_absolute(SAVE_DIR)
	# Act
	var saved: Error = ResourceSaver.save(manifest, SAVE_PATH)
	var loaded: PlaceManifest = ResourceLoader.load(SAVE_PATH, "", ResourceLoader.CACHE_MODE_IGNORE) as PlaceManifest
	# Assert
	assert_eq(saved, OK, "saved")
	assert_not_null(loaded, "loaded as a PlaceManifest")
	if loaded == null:
		return
	assert_eq(loaded.puzzles.size(), 1, "one puzzle")
	_same(loaded.puzzles, manifest.puzzles, "puzzles")
	assert_ge(_compared, 40, "every field of every puzzle record was compared (%d)" % _compared)
	assert_eq(_encoding(loaded.puzzles), _encoding(manifest.puzzles), "the loaded puzzle encodes as the baked one")
	if loaded.puzzles.size() == 1:
		var rule: PuzzleRule = loaded.puzzles[0].rules[0]
		assert_eq(rule.element, LEVER_ID, "the rule's trigger")
		assert_eq(_pairs(rule.moves), [DOOR_ID, "open", PLATE_ID, "down"], "the moves, keys sorted")
		assert_eq(loaded.puzzles[0].states[0].values[0], "shut", "the first value is the start value")


func test_two_bakes_encode_a_puzzle_byte_for_byte_alike_whatever_order_its_maps_were_written_in() -> void:
	# Arrange: the second bake's script writes every map's keys in the other order.
	var first: PlaceManifest = _baked_manifest(false)
	var second: PlaceManifest = _baked_manifest(true)
	# Act
	var a: PackedByteArray = _encoding(first.puzzles)
	var b: PackedByteArray = _encoding(second.puzzles)
	# Assert
	assert_eq(first.puzzles.size(), 1, "the first bake writes the puzzle")
	assert_ge(a.size(), 100, "an encoding of some size (%d bytes)" % a.size())
	assert_eq(a, b, "the same bytes on both bakes (%d and %d)" % [a.size(), b.size()])


# --- criterion 3 ---------------------------------------------------------------------------------

func test_every_puzzle_element_id_is_written_in_a_form_the_id_check_accepts() -> void:
	# Arrange
	var manifest: PlaceManifest = _baked_manifest(false)
	var problems: PackedStringArray = PackedStringArray()
	var listed: Array[IdEntry] = PlaceIdList.parse(IDS_TEXT, "ids.txt", problems)
	var builder: PlaceBuilder = _builder()
	_sound_puzzle(builder.puzzle(PUZZLE_ID))
	var uses: Array[PlaceIdUse] = PlaceIdList.uses_from_layout(PlaceLayout.read(FIXTURE))
	uses.append_array(PlaceIdList.uses_from_parts(_parts()))
	uses.append_array(PlaceIdList.uses_from_puzzles(builder.puzzles()))
	var used: PackedStringArray = PackedStringArray()
	for use: PlaceIdUse in uses:
		used.append(use.id)
	var live: PackedStringArray = PackedStringArray()
	for entry: IdEntry in listed:
		if entry.status == PlaceIdList.LIVE:
			live.append(entry.id)
	# Act
	var lines: PackedStringArray = PlaceIdList.check(PLACE, listed, uses)
	# Assert
	assert_eq(problems, PackedStringArray(), "the list reads clean")
	assert_eq(lines, PackedStringArray(), "the id check accepts every id of the place: %s" % [lines])
	assert_eq(manifest.puzzles.size(), 1, "one puzzle")
	if manifest.puzzles.size() != 1:
		return
	var elements: PackedStringArray = manifest.puzzles[0].elements
	assert_eq(elements.size(), 4, "four elements: %s" % [elements])
	for element: String in elements:
		assert_true(element.begins_with(PLACE + "/") and not element.contains("#"), "'%s' is a placed id of the place" % element)
		assert_true(live.has(element), "'%s' is listed live" % element)
		assert_true(used.has(element), "'%s' is a mark's or part's id the id check read" % element)


# --- criterion 4 ---------------------------------------------------------------------------------

func test_the_ids_step_counts_the_puzzle_present_with_kind_puzzle_and_the_manifest_carries_its_id() -> void:
	# Arrange
	DirAccess.make_dir_recursive_absolute(SAVE_DIR)
	var file: FileAccess = FileAccess.open(IDS_PATH, FileAccess.WRITE)
	file.store_string(IDS_TEXT)
	file.close()
	var builder: PlaceBuilder = _builder_with_parts()
	for part: PlacePart in _parts():
		builder.part(String(part.id), part.kind)
		builder.end_part()
	_sound_puzzle(builder.puzzle(PUZZLE_ID))
	var context: BakeContext = _context(builder)
	context.place_name = PLACE
	context.ids_path = IDS_PATH
	var step: PlaceBakeSteps.StepIds = PlaceBakeSteps.StepIds.new()
	context.begin(step)
	# Act
	step.run(context)
	# Assert
	assert_false(context.report.failed(), "the ids pass: %s" % [context.report.errors])
	var present: Array[IdEntry] = context.value(&"ids_present")
	var kinds: Dictionary[String, StringName] = {}
	for entry: IdEntry in present:
		kinds[entry.id] = entry.kind
	assert_eq(kinds.get(PUZZLE_ID, &""), &"puzzle", "the puzzle is counted present with kind puzzle")
	assert_true(context.report.lines.has("id %s (puzzle)" % PUZZLE_ID), "and reported: %s" % [context.report.lines])
	assert_eq(_baked_manifest(false).puzzles[0].id, PUZZLE_ID, "PuzzleInfo.id is the puzzle's id")


func test_a_puzzle_id_missing_retired_of_another_kind_shared_outside_its_place_or_with_a_hash_fails_naming_it() -> void:
	# Arrange: each case changes the list or the puzzle's id; the word its line must hold.
	var cases: Array[Dictionary] = [
		{"id": PUZZLE_ID, "list": "", "word": "is not in ids.txt"},
		{"id": PUZZLE_ID, "list": "%s retired puzzle" % PUZZLE_ID, "word": "is retired"},
		{"id": PUZZLE_ID, "list": "%s live lever" % PUZZLE_ID, "word": "is kind 'puzzle' here and 'lever' in ids.txt"},
		{"id": LEVER_ID, "list": "", "word": "is used 2 times"},
		{"id": WELL_ID, "list": "", "word": "is used 2 times"},
		{"id": "elsewhere/puzzle/gate", "list": "elsewhere/puzzle/gate live puzzle", "word": "does not start with 'fixture_court/'"},
		{"id": "fixture_court/puzzle/ga#te", "list": "fixture_court/puzzle/ga#te live puzzle", "word": "contains '#'"},
		{"id": "", "list": "", "word": "puzzle #1 has no id"},
	]
	var base: String = IDS_TEXT.replace("%s live puzzle\n" % PUZZLE_ID, "")
	var layout_uses: Array[PlaceIdUse] = PlaceIdList.uses_from_layout(PlaceLayout.read(FIXTURE))
	for entry: Dictionary in cases:
		var problems: PackedStringArray = PackedStringArray()
		var listed: Array[IdEntry] = PlaceIdList.parse(base + str(entry["list"]), "ids.txt", problems)
		var builder: PlaceBuilder = _builder()
		builder.puzzle(entry["id"])
		var uses: Array[PlaceIdUse] = layout_uses.duplicate()
		uses.append_array(PlaceIdList.uses_from_parts(_parts()))
		uses.append_array(PlaceIdList.uses_from_puzzles(builder.puzzles()))
		# Act
		var lines: PackedStringArray = PlaceIdList.check(PLACE, listed, uses)
		# Assert
		var line: String = _line_with(lines, str(entry["word"]))
		assert_eq(problems, PackedStringArray(), "the list reads clean")
		assert_ne(line, "", "'%s' fails with '%s': %s" % [entry["id"], entry["word"], lines])
		var named: String = "puzzle '%s'" % entry["id"] if not str(entry["id"]).is_empty() else "puzzle #1"
		assert_true(line.contains(named), "the line names the puzzle: %s" % line)
	var listed_only: Array[IdEntry] = PlaceIdList.parse(IDS_TEXT, "ids.txt", PackedStringArray())
	var without: Array[PlaceIdUse] = layout_uses.duplicate()
	without.append_array(PlaceIdList.uses_from_parts(_parts()))
	assert_true(_line_with(PlaceIdList.check(PLACE, listed_only, without), PUZZLE_ID).contains("neither mark nor part nor puzzle"),
			"a live puzzle id nothing declares is named, the wording covering puzzles")


# --- criterion 5 ---------------------------------------------------------------------------------

func test_a_puzzle_call_whose_first_argument_is_a_variable_a_format_or_str_fails_the_part_id_scan_as_file_line() -> void:
	# Arrange
	var good: PackedStringArray = PackedStringArray([
		'builder.puzzle("fixture_court/puzzle/gate").element("fixture_court/lever/a")',
		'builder.puzzle(layout.mark_id(&"gate_foot") + "/puzzle").goal({})',
		"var all: Array = builder.puzzles()",
		"func puzzle(id: String) -> void:",
	])
	var bad: PackedStringArray = PackedStringArray([
		"builder.puzzle(puzzle_id)",
		'builder.puzzle("fixture_court/puzzle/%s" % name)',
		'builder.puzzle(str("fixture_court/puzzle/", 2))',
	])
	# Act
	var good_lines: PackedStringArray = PartIdScan.scan_text("\n".join(good), "place.gd")
	var bad_lines: PackedStringArray = PartIdScan.scan_text("\n".join(bad), "place.gd")
	# Assert
	assert_eq(good_lines, PackedStringArray(), "a literal and a mark's id pass, puzzles( and func puzzle( are not calls")
	assert_eq(bad_lines.size(), bad.size(), "each refused: %s" % [bad_lines])
	for i: int in mini(bad_lines.size(), bad.size()):
		assert_true(bad_lines[i].begins_with("place.gd:%d: puzzle(" % (i + 1)), "line %d is named: %s" % [i + 1, bad_lines[i]])
	assert_true(PartIdScan.CALLS.has("puzzle"), "puzzle is one of the scanned calls")


# --- the step's place (lead ruling 6) -------------------------------------------------------------

func test_the_puzzles_step_runs_right_after_triggers_and_reads_only_what_earlier_steps_write() -> void:
	# Arrange
	var bake: Object = load("res://tools/place/bake/place_bake.gd")
	var at: int = PlaceBake.ORDER.find(&"puzzles")
	# Act
	var steps: Array[BakeStep] = bake.call("steps")
	var names: Array[StringName] = []
	for step: BakeStep in steps:
		names.append(step.step_name())
	# Assert
	assert_ge(at, 1, "puzzles is in the order")
	assert_eq(PlaceBake.ORDER[at - 1], &"triggers", "right after triggers")
	assert_eq(names, PlaceBake.ORDER, "steps() runs every step of the order, puzzles among them")
	assert_eq(PlaceBake.check_order(steps), PackedStringArray(), "no step reads what a later one writes")


# --- helpers -------------------------------------------------------------------------------------

# The sound puzzle: a lever and a plate open the gate and set the bell; the well mark is an element.
func _sound_puzzle(decl: PlacePuzzleDecl, reversed: bool = false) -> void:
	decl.element(LEVER_ID).element(PLATE_ID).element(DOOR_ID).element(WELL_ID)
	decl.state("gate", ["shut", "open"]).state("bell", ["still", "rung"])
	var moves: Dictionary = {PLATE_ID: "down", DOOR_ID: "open"} if reversed else {DOOR_ID: "open", PLATE_ID: "down"}
	var sets: Dictionary = {"gate": "open", "bell": "rung"} if reversed else {"bell": "rung", "gate": "open"}
	var when: Dictionary = {"if": {"gate": "shut"}, "pose": "on", "element": LEVER_ID} if reversed \
			else {"element": LEVER_ID, "pose": "on", "if": {"gate": "shut"}}
	decl.rule(when, {"move": moves, "set": sets} if reversed else {"set": sets, "move": moves})
	decl.rule({"element": PLATE_ID, "pose": "rest"}, {"set": {"bell": "still"}})
	decl.goal({"gate": "open", "bell": "rung"} if reversed else {"bell": "rung", "gate": "open"})


# A puzzle `fixture_court/puzzle/<fault>`, the sound one with that one fault.
func _faulty(fault: String) -> PlacePuzzleDecl:
	var decl: PlacePuzzleDecl = PlacePuzzleDecl.new("fixture_court/puzzle/" + fault)
	decl.element(LEVER_ID).element(DOOR_ID)
	if fault == "dup_element":
		decl.element(LEVER_ID)
	decl.state("gate", ["shut", "open"])
	match fault:
		"empty_state":
			decl.state("bell", [])
		"dup_state":
			decl.state("gate", ["up", "down"])
		"dup_value":
			decl.state("bell", ["still", "rung", "rung"])
	var when: Dictionary = {"element": LEVER_ID, "pose": "on"}
	var then: Dictionary = {"set": {"gate": "open"}, "move": {DOOR_ID: "open"}}
	match fault:
		"when_not_element":
			when["element"] = PLATE_ID
		"when_not_trigger":
			when["element"] = DOOR_ID
		"when_pose":
			when["pose"] = "up"
		"move_not_element":
			then["move"] = {PLATE_ID: "down"}
		"undeclared":
			then["set"] = {"bell": "rung"}
		"empty_then":
			then = {}
		"if_value":
			when["if"] = {"gate": "ajar"}
	decl.rule(when, then)
	if fault != "no_goal":
		decl.goal({"gate": "open"})
	if fault == "two_goals":
		decl.goal({"gate": "shut"})
	return decl


# The manifest the `puzzles` step's output makes, the sound puzzle declared (its maps' keys in the
# other order when `reversed`).
func _baked_manifest(reversed: bool) -> PlaceManifest:
	var builder: PlaceBuilder = _builder_with_parts()
	_sound_puzzle(builder.puzzle(PUZZLE_ID), reversed)
	var context: BakeContext = _context(builder)
	var step: PlacePuzzleStep = PlacePuzzleStep.new()
	context.begin(step)
	step.run(context)
	assert_false(context.report.failed(), "the sound puzzle passes: %s" % [context.report.errors])
	return PlaceManifestWriter.manifest_of(context)


# A context holding the fixture layout, `builder`, the test's parts and `builder`'s triggers.
func _context(builder: PlaceBuilder) -> BakeContext:
	if builder.triggers().is_empty():
		_add_triggers(builder)
	var context: BakeContext = BakeContext.new()
	context.begin(Feed.new())
	context.write(&"layout", PlaceLayout.read(FIXTURE))
	context.write(&"builder", builder)
	var none_triangles: Array[BuilderTriangle] = []
	var none_kinds: Array[StringName] = []
	context.write(&"part_bake", PlacePartBake.new(PLACE, _parts(), none_triangles, none_kinds, none_kinds))
	context.write(&"triggers", builder.triggers())
	return context


func _builder_with_parts() -> PlaceBuilder:
	var builder: PlaceBuilder = _builder()
	_add_triggers(builder)
	return builder


func _add_triggers(builder: PlaceBuilder) -> void:
	builder.trigger(LEVER_ID, &"lever", Transform3D.IDENTITY, {"drives": [], "mode": "toggle"})
	builder.trigger(PLATE_ID, &"plate", Transform3D.IDENTITY, {"drives": [], "mode": "hold"})


# The baked parts: a lever (`rest`, `on`), a plate (`rest`, `down`) and a door (`rest`, `open`).
func _parts() -> Array[PlacePart]:
	var out: Array[PlacePart] = []
	for row: Array in [[LEVER_ID, &"lever", &"on"], [PLATE_ID, &"plate", &"down"], [DOOR_ID, &"door", &"open"]]:
		var part: PlacePart = PlacePart.new()
		part.id = StringName(row[0])
		part.kind = row[1]
		part.poses[PlacePart.REST] = Transform3D.IDENTITY
		part.poses[row[2]] = Transform3D(Basis.IDENTITY, Vector3(0.0, 1.0, 0.0))
		out.append(part)
	return out


func _triggers() -> Array[PlacementInfo]:
	var builder: PlaceBuilder = _builder()
	_add_triggers(builder)
	return builder.triggers()


func _mark_ids() -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	for row: PlaceLayout.MarkRow in PlaceLayout.read(FIXTURE).marks():
		if not row.id.is_empty():
			out.append(row.id)
	return out


func _builder() -> PlaceBuilder:
	return PlaceBuilderFixtures.builder(7)


# The first line of `lines` holding `word`; "" when none.
func _line_with(lines: PackedStringArray, word: String) -> String:
	for line: String in lines:
		if line.contains(word):
			return line
	return ""


# A settings list as [key, value, key, value, ...].
func _pairs(settings: Array[PuzzleSetting]) -> Array:
	var out: Array = []
	for setting: PuzzleSetting in settings:
		out.append(setting.key)
		out.append(setting.value)
	return out


# The bytes of `value`: every script field of every record, through arrays, by name, in the class's
# field order.
func _encoding(value: Variant) -> PackedByteArray:
	return var_to_bytes(_plain(value))


func _plain(value: Variant) -> Variant:
	if value is Resource:
		var out: Array = [(value as Resource).get_script().resource_path]
		for prop: Dictionary in (value as Resource).get_property_list():
			if int(prop["usage"]) & PROPERTY_USAGE_SCRIPT_VARIABLE:
				out.append(prop["name"])
				out.append(_plain((value as Resource).get(prop["name"])))
		return out
	if value is Array:
		var list: Array = []
		for item: Variant in value:
			list.append(_plain(item))
		return list
	return value


## Compares every script field of two values, through records and arrays, value and type alike (as
## story 001's round-trip test does).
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
