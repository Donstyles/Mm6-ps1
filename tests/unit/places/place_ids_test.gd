## Place pipeline story 005: `ids.txt` is checked for ADR-0001 Decision 9's eight faults, a new
## placement id is made by Decision 4's rule, and a `part(` call whose id is built any other way
## than the two accepted forms fails the scan by file and line (ADR-0001 Key Interfaces).
extends "res://tests/support/test_case.gd"

const PLACE: String = "gate_court"
const LIST_TEXT: String = """gate_court/shrine/old_well live shrine
gate_court/lift/east live lift
gate_court/lift/east/cage live lift_cage
gate_court/door/old_gate retired door
"""
const FIXTURE_LAYOUT: String = "res://tests/fixtures/places/fixture_court/layout.tscn"
const FIXTURE_IDS: String = "res://tests/fixtures/places/fixture_court/ids.txt"
const SCAN_DIR: String = "res://tests/fixtures/places/part_ids"


# --- the eight faults --------------------------------------------------------------------------

func test_the_clean_fixture_passes() -> void:
	var problems: PackedStringArray = PlaceIdList.check(PLACE, _listed(), _clean_uses())

	assert_eq(problems, PackedStringArray(), "clean")


func test_a_mark_that_must_carry_an_id_and_has_none_fails_by_mark() -> void:
	var uses: Array[PlaceIdUse] = _clean_uses()
	uses.append(_use("mark 'stray_wolf'", "", &"wolf", true))

	_one(PlaceIdList.check(PLACE, _listed(), uses), ["mark 'stray_wolf'", "has no id"])


func test_two_marks_or_parts_sharing_an_id_fail_by_id_and_both_names() -> void:
	var uses: Array[PlaceIdUse] = _clean_uses()
	uses.append(_use("part 'gate_court/lift/east'", "gate_court/lift/east", &"lift", false))

	_one(PlaceIdList.check(PLACE, _listed(), uses),
			["'gate_court/lift/east'", "mark 'east_lift'", "part 'gate_court/lift/east'"])


func test_an_id_not_in_the_list_fails_by_mark_and_id() -> void:
	var uses: Array[PlaceIdUse] = _clean_uses()
	uses.append(_use("mark 'new_bench'", "gate_court/bench/new", &"bench", true))

	_one(PlaceIdList.check(PLACE, _listed(), uses),
			["mark 'new_bench'", "'gate_court/bench/new'", "not in ids.txt"])


func test_a_retired_id_in_use_fails_by_mark_and_id() -> void:
	var uses: Array[PlaceIdUse] = _clean_uses()
	uses.append(_use("part 'gate_court/door/old_gate'", "gate_court/door/old_gate", &"door", false))

	_one(PlaceIdList.check(PLACE, _listed(), uses),
			["part 'gate_court/door/old_gate'", "'gate_court/door/old_gate'", "retired"])


func test_a_kind_that_differs_fails_by_mark_id_and_both_kinds() -> void:
	var uses: Array[PlaceIdUse] = _clean_uses()
	uses[0].kind = &"well"

	_one(PlaceIdList.check(PLACE, _listed(), uses),
			["mark 'old_well'", "'gate_court/shrine/old_well'", "'well'", "'shrine'"])


func test_a_live_id_with_neither_mark_nor_part_fails_by_id() -> void:
	var uses: Array[PlaceIdUse] = _clean_uses()
	uses.remove_at(2)

	_one(PlaceIdList.check(PLACE, _listed(), uses),
			["'gate_court/lift/east/cage'", "neither mark nor part"])


func test_an_id_not_starting_with_the_place_name_fails_by_mark_and_id() -> void:
	var listed: Array[IdEntry] = _listed()
	listed.append(_entry("gorge/bench/stone", &"live", &"bench"))
	var uses: Array[PlaceIdUse] = _clean_uses()
	uses.append(_use("mark 'bench'", "gorge/bench/stone", &"bench", true))

	_one(PlaceIdList.check(PLACE, listed, uses),
			["mark 'bench'", "'gorge/bench/stone'", "does not start with 'gate_court/'"])


func test_an_id_containing_a_hash_fails_by_mark_and_id() -> void:
	var listed: Array[IdEntry] = _listed()
	listed.append(_entry("gate_court/bench/no#2", &"live", &"bench"))
	var uses: Array[PlaceIdUse] = _clean_uses()
	uses.append(_use("mark 'bench'", "gate_court/bench/no#2", &"bench", true))

	_one(PlaceIdList.check(PLACE, listed, uses),
			["mark 'bench'", "'gate_court/bench/no#2'", "contains '#'"])


func test_a_bad_place_name_fails_the_check() -> void:
	for bad: String in ["", "game", "gate/court", "gate#court"]:
		var problems: PackedStringArray = PlaceIdList.check(bad, [] as Array[IdEntry],
				[] as Array[PlaceIdUse])
		assert_eq(problems.size(), 1, "place name '%s': %s" % [bad, problems])


# --- the list file -----------------------------------------------------------------------------

func test_the_list_reads_each_line_with_status_and_kind() -> void:
	var problems: PackedStringArray = PackedStringArray()

	var listed: Array[IdEntry] = PlaceIdList.parse(LIST_TEXT, "ids.txt", problems)

	assert_eq(problems, PackedStringArray(), "clean")
	assert_eq(listed.size(), 4, "four lines")
	if listed.size() == 4:
		assert_eq(listed[3].id, "gate_court/door/old_gate", "id")
		assert_eq(listed[3].status, &"retired", "status")
		assert_eq(listed[3].kind, &"door", "kind")


func test_a_bad_list_line_fails_by_file_and_line_number() -> void:
	var problems: PackedStringArray = PackedStringArray()
	var text: String = LIST_TEXT + "gate_court/door/new live\n\ngate_court/door/x lost door\n" \
			+ "gate_court/lift/east live lift\n"

	var listed: Array[IdEntry] = PlaceIdList.parse(text, "ids.txt", problems)

	assert_eq(problems.size(), 3, str(problems))
	_has(problems, ["ids.txt:5", "three"])
	_has(problems, ["ids.txt:7", "'lost'"])
	_has(problems, ["ids.txt:8", "'gate_court/lift/east'", "twice"])
	assert_eq(listed.size(), 4, "only the good, first lines are kept")


func test_the_committed_fixture_layout_and_list_pass_together() -> void:
	var problems: PackedStringArray = PackedStringArray()
	var listed: Array[IdEntry] = PlaceIdList.read_file(FIXTURE_IDS, problems)
	var layout: PlaceLayout = PlaceLayout.read(FIXTURE_LAYOUT)
	var cage: String = layout.mark_id(&"east_lift") + "/cage"
	var part: PlacePart = PlacePart.new()
	part.id = StringName(cage)
	part.kind = &"lift_cage"

	var uses: Array[PlaceIdUse] = PlaceIdList.uses_from_layout(layout)
	uses.append_array(PlaceIdList.uses_from_parts([part] as Array[PlacePart]))
	problems.append_array(PlaceIdList.check("fixture_court", listed, uses))

	assert_eq(problems, PackedStringArray(), "the fixture is clean")
	assert_eq(uses.size(), 4, "two placements, the asked anchor and the part")


func test_from_layout_needs_an_id_of_every_placement_and_of_an_anchor_asked_by_mark_id() -> void:
	var layout: PlaceLayout = PlaceLayout.read(FIXTURE_LAYOUT)
	layout.mark_id(&"gate_foot")

	var uses: Array[PlaceIdUse] = PlaceIdList.uses_from_layout(layout)
	var problems: PackedStringArray = PlaceIdList.check("fixture_court",
			PlaceIdList.read_file(FIXTURE_IDS, PackedStringArray()), uses)

	_has(problems, ["mark 'gate_foot'", "has no id"])


# --- new placement ids -------------------------------------------------------------------------

func test_a_new_placement_id_takes_the_notes_words_and_the_next_free_number() -> void:
	var problems: PackedStringArray = PackedStringArray()
	var listed: Array[IdEntry] = [_entry("gate_court/shrine/old_well_north", &"live", &"shrine")] \
			as Array[IdEntry]

	var taken: String = PlaceIdList.new_placement_id(PLACE, &"shrine", "Old Well, North!", listed, problems)
	var free: String = PlaceIdList.new_placement_id(PLACE, &"shrine", "Old Well, South", listed, problems)
	var empty: String = PlaceIdList.new_placement_id(PLACE, &"shrine", "", listed, problems)
	var dropped: String = PlaceIdList.new_placement_id(PLACE, &"crate", "!!! ??", listed, problems)

	assert_eq(taken, "gate_court/shrine/old_well_north_2", "taken")
	assert_eq(free, "gate_court/shrine/old_well_south", "free")
	assert_eq(empty, "gate_court/shrine/thing", "empty note")
	assert_eq(dropped, "gate_court/crate/thing", "nothing left")
	assert_eq(problems, PackedStringArray(), "none refused")


func test_a_new_id_skips_retired_ids_and_counts_on() -> void:
	var listed: Array[IdEntry] = [_entry("gate_court/door/east", &"live", &"door"),
			_entry("gate_court/door/east_2", &"retired", &"door")] as Array[IdEntry]

	var made: String = PlaceIdList.new_placement_id(PLACE, &"door", "east", listed, PackedStringArray())

	assert_eq(made, "gate_court/door/east_3", "a retired id is never reused")


func test_a_new_id_for_a_bad_place_name_or_kind_is_refused_by_name() -> void:
	for bad: String in ["gate/court", "gate#court", "game", ""]:
		var problems: PackedStringArray = PackedStringArray()
		var made: String = PlaceIdList.new_placement_id(bad, &"shrine", "x", [] as Array[IdEntry], problems)
		assert_eq(made, "", "refused '%s'" % bad)
		assert_eq(problems.size(), 1, "one line for '%s'" % bad)
		if problems.size() == 1:
			assert_true(problems[0].contains("'%s'" % bad), problems[0])
	var kind_problems: PackedStringArray = PackedStringArray()
	assert_eq(PlaceIdList.new_placement_id(PLACE, &"a/b", "x", [] as Array[IdEntry], kind_problems), "",
			"a kind with '/'")
	assert_eq(kind_problems.size(), 1, str(kind_problems))


# --- the part id scan --------------------------------------------------------------------------

func test_a_literal_id_and_a_mark_id_plus_a_literal_pass_the_scan() -> void:
	var text: String = "\n".join([
		'builder.part("gorge/lift/east", &"lift")',
		'builder.part(layout.mark_id(&"east_lift") + "/cage", &"cage")',
		"builder.part( layout.mark_id(\"east_lift\")  +  \"/rope\" , &\"rope\")",
		'builder.end_part()',
		'var text: String = "part(anything)"',
		'# part(anything)',
	])

	assert_eq(PartIdScan.scan_text(text, "place.gd"), PackedStringArray(), "all accepted")


func test_a_variable_a_format_and_a_str_call_fail_the_scan_by_file_and_line() -> void:
	var text: String = "\n".join([
		'var id: String = "gorge/lift/west"',
		'builder.part(id, &"lift")',
		'builder.part("gorge/gate/%s" % side, &"gate")',
		'builder.part(str(number), &"gate")',
		'builder.part(layout.mark_id(&"east_lift") + "cage", &"cage")',
		'builder.part(layout.mark_id(name) + "/cage", &"cage")',
		'builder.part(layout.mark_id(&"a") + suffix, &"cage")',
	])

	var problems: PackedStringArray = PartIdScan.scan_text(text, "res://tools/places/gorge/place.gd")

	assert_eq(problems.size(), 6, str(problems))
	for line: int in [2, 3, 4, 5, 6, 7]:
		_has(problems, ["res://tools/places/gorge/place.gd:%d:" % line])
	_has(problems, [":2:", "id"])
	_has(problems, [":3:", "%"])
	_has(problems, [":4:", "str("])


func test_the_scan_of_a_folder_names_every_bad_file_and_line_and_passes_the_good() -> void:
	var problems: PackedStringArray = PartIdScan.scan_dir(SCAN_DIR)

	assert_eq(problems.size(), 3, str(problems))
	for line: int in [9, 11, 13]:
		_has(problems, ["part_ids/bad_place.gd:%d:" % line])
	for problem: String in problems:
		assert_false(problem.contains("good_place"), problem)


func test_a_missing_places_folder_scans_clean() -> void:
	assert_eq(PartIdScan.scan_dir("res://tests/fixtures/places/no_such_folder"), PackedStringArray())


# --- helpers -----------------------------------------------------------------------------------

func _listed() -> Array[IdEntry]:
	return PlaceIdList.parse(LIST_TEXT, "ids.txt", PackedStringArray())


## The marks and parts that match `LIST_TEXT`'s live ids exactly.
func _clean_uses() -> Array[PlaceIdUse]:
	return [
		_use("mark 'old_well'", "gate_court/shrine/old_well", &"shrine", true),
		_use("mark 'east_lift'", "gate_court/lift/east", &"lift", true),
		_use("part 'gate_court/lift/east/cage'", "gate_court/lift/east/cage", &"lift_cage", false),
		_use("mark 'gate_foot'", "", &"", false),
	] as Array[PlaceIdUse]


func _use(source: String, id: String, kind: StringName, needs_id: bool) -> PlaceIdUse:
	var use: PlaceIdUse = PlaceIdUse.new()
	use.source = source
	use.id = id
	use.kind = kind
	use.needs_id = needs_id
	return use


func _entry(id: String, status: StringName, kind: StringName) -> IdEntry:
	var entry: IdEntry = IdEntry.new()
	entry.id = id
	entry.status = status
	entry.kind = kind
	return entry


## Fails unless `problems` is exactly one line holding every part.
func _one(problems: PackedStringArray, parts: Array) -> void:
	assert_eq(problems.size(), 1, "one line: " + str(problems))
	_has(problems, parts)


## Fails unless one line of `problems` holds every part.
func _has(problems: PackedStringArray, parts: Array) -> void:
	for line: String in problems:
		var all: bool = true
		for part: Variant in parts:
			if not line.contains(str(part)):
				all = false
				break
		if all:
			return
	fail("no line holds %s in %s" % [str(parts), str(problems)])
