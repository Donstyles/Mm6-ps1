## Events story 005: the announcement catalogue is a typed table (`WiringCatalogue`), the source of
## truth for ADR-0006's announcements (ADR-0006 Appendix and Migration Plan step 2; TR-events-006).
##
## The one-time parity check against the ADR's Appendix tables passed at `6981b2d` and was removed
## when the technical director made the Appendix a pointer to `wiring_catalogue.gd` (2026-12-13).
## These cases need no ADR text. A change to a row is made in the table and here, and is reviewed
## as an amendment to ADR-0006 would be.
extends "res://tests/support/test_case.gd"

const BUILTIN_TYPES: Array[String] = ["int", "float", "bool", "String", "StringName"]


func test_table_each_blocked_listener_carries_the_record_that_blocks_it() -> void:
	var seen: Array[String] = []
	for row: Array in WiringCatalogue.ROWS:
		for listener: Array in row[WiringCatalogue.LISTENERS]:
			if WiringCatalogue.BLOCKED.has(listener[0]):
				seen.append(listener[0])
				assert_false(String(WiringCatalogue.BLOCKED[listener[0]]).is_empty())

	assert_true(seen.has("Figures"))
	assert_false(WiringCatalogue.BLOCKED.has("render bridge"),
			"ADR-0002 is Accepted: the render bridge is not blocked (world story 013)")
	for name: String in WiringCatalogue.BLOCKED:
		assert_true(seen.has(name), "a blocked listener is in a row: %s" % name)


func test_table_every_argument_type_is_built_in_or_a_global_class_or_listed_unbuilt() -> void:
	var globals: Array[String] = []
	for entry: Dictionary in ProjectSettings.get_global_class_list():
		globals.append(String(entry["class"]))
	var used: Array[String] = []
	for row: Array in WiringCatalogue.ROWS:
		for arg: Array in row[WiringCatalogue.ARGS]:
			var type: String = String(arg[1])
			if type.begins_with("Array["):
				type = type.substr(6, type.length() - 7)
			type = type.get_slice(".", 0)
			if BUILTIN_TYPES.has(type):
				continue
			used.append(type)
			if not globals.has(type):
				assert_true(WiringCatalogue.UNBUILT_TYPES.has(StringName(type)),
						"%s.%s names %s, neither built nor listed" % [row[0], row[1], type])
	for type: StringName in WiringCatalogue.UNBUILT_TYPES:
		assert_true(used.has(String(type)), "listed unbuilt type is used: %s" % type)
		assert_false(globals.has(String(type)), "listed unbuilt type is still unbuilt: %s" % type)


func test_table_every_phase_listener_code_and_build_is_valid() -> void:
	for row: Array in WiringCatalogue.ROWS:
		var label: String = "%s.%s" % [row[0], row[1]]
		for word: String in String(row[WiringCatalogue.PHASE]).split(", "):
			assert_true(_phase_ok(word), "%s: phase '%s'" % [label, word])
		for listener: Array in row[WiringCatalogue.LISTENERS]:
			assert_true(listener[1] == &"R" or listener[1] == &"D", "%s: code of %s" % [label, listener[0]])
		assert_true(row[WiringCatalogue.BUILD] == &"all" or row[WiringCatalogue.BUILD] == &"debug", label)


func test_table_every_defer_line_names_a_d_listener_of_the_signal_it_hears() -> void:
	for line: Array in WiringCatalogue.DEFER_GRAPH:
		if line[0] == &"every asker":
			continue  # the exempt self-edge's listener is every asking module (row asker_told)
		var found: bool = false
		for row: Array in WiringCatalogue.ROWS:
			if row[WiringCatalogue.SIGNAL] != line[1]:
				continue
			for listener: Array in row[WiringCatalogue.LISTENERS]:
				if listener[1] == &"D" and _same_listener(listener[0], line[0]):
					found = true
		assert_true(found, "%s hears %s as D" % [line[0], line[1]])


func test_table_every_not_yet_wired_pair_names_a_row() -> void:
	assert_false(WiringCatalogue.NOT_YET_WIRED.is_empty())
	for pair: Array in WiringCatalogue.NOT_YET_WIRED:
		var found: bool = false
		for row: Array in WiringCatalogue.ROWS:
			if row[WiringCatalogue.SIGNAL] != pair[0]:
				continue
			for listener: Array in row[WiringCatalogue.LISTENERS]:
				if listener[0] == pair[1]:
					found = true
		assert_true(found, "%s / %s is a row's listener" % [pair[0], pair[1]])


func test_table_area_left_waits_only_for_its_seven_unbuilt_listeners_not_sound() -> void:
	# Sound story 035: Sound's `area_left` pair left NOT_YET_WIRED; the row's other seven stay.
	var row_listeners: Array[String] = []
	for row: Array in WiringCatalogue.ROWS:
		if row[WiringCatalogue.BASE] == &"WorldStructure" and row[WiringCatalogue.SIGNAL] == &"area_left":
			for listener: Array in row[WiringCatalogue.LISTENERS]:
				row_listeners.append(listener[0])
	var waiting: Array[String] = []
	for pair: Array in WiringCatalogue.NOT_YET_WIRED:
		if pair[0] == &"area_left":
			waiting.append(pair[1])
	assert_eq(row_listeners.size(), 8, "the row lists eight listeners: %s" % [row_listeners])
	assert_eq(row_listeners[-1], "Sound", "Sound is the row's last listener in the wiring order")
	assert_false(waiting.has("Sound"), "Sound's area_left pair is wired")
	var others: Array[String] = row_listeners.slice(0, row_listeners.size() - 1)
	assert_eq(waiting, others, "the other seven still wait, in the row's order")


func test_table_each_listener_names_the_wire_method_that_wires_it() -> void:
	for row: Array in WiringCatalogue.ROWS:
		for listener: Array in row[WiringCatalogue.LISTENERS]:
			assert_true(String(listener[2]).begins_with("wire_"), "%s: %s" % [row[1], listener[0]])


func _phase_ok(word: String) -> bool:
	if FrameLoop.PHASES.has(StringName(word)) or word == "answer" or word.begins_with("any "):
		return true
	if word.contains(" to "):
		var ends: PackedStringArray = word.split(" to ")
		return FrameLoop.PHASES.has(StringName(ends[0])) and FrameLoop.PHASES.has(StringName(ends[1]))
	return false


# A defer line names the listener as `DEFER_GRAPH` does: "Game flow", the roster
# and so on; a row may spell the same module in the same words.
func _same_listener(row_name: String, line_name: String) -> bool:
	return _plain(row_name) == _plain(line_name)


# A name without its brackets and the number of a system not yet designed ("[Attrition 24]").
func _plain(name: String) -> String:
	var plain: String = name.trim_prefix("[").trim_suffix("]")
	var cut: int = plain.rfind(" ")
	if cut >= 0 and plain.substr(cut + 1).is_valid_int():
		plain = plain.substr(0, cut)
	return plain


# Nested arrays of names to nested arrays of Strings, so a StringName and a String compare equal.
func _strings(value: Variant) -> Variant:
	if value is Array:
		var made: Array = []
		for item: Variant in value:
			made.append(_strings(item))
		return made
	return String(value)
