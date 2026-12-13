## Events story 005: the announcement catalogue is a typed table (`WiringCatalogue`) that matches
## ADR-0006's Appendix row for row (ADR-0006 Migration Plan step 2; TR-events-006).
##
## Two groups. The `test_appendix_*` cases are the one-time parity migration check: they read the
## ADR file and go, with `_appendix_*` helpers, when the technical director makes the Appendix a
## pointer to `wiring_catalogue.gd` (ruling 2026-12-13). The `test_table_*` cases need no ADR text
## and stay.
extends "res://tests/support/test_case.gd"

const ADR_PATH: String = "res://docs/architecture/adr-0006-event-architecture.md"
const APPENDIX_HEADING: String = "## Appendix: the announcement catalogue"
const BUILTIN_TYPES: Array[String] = ["int", "float", "bool", "String", "StringName"]


# --- Appendix parity (removed at the migration) ---------------------------------------------

# The lines of the Appendix's two fenced blocks, comments and blanks left out.
func _appendix_blocks() -> Array[PackedStringArray]:
	var text: String = FileAccess.get_file_as_string(ADR_PATH)
	var start: int = text.find(APPENDIX_HEADING)
	assert_true(start >= 0, "the Appendix heading is in the ADR")
	var blocks: Array[PackedStringArray] = []
	var current: PackedStringArray = PackedStringArray()
	var inside: bool = false
	for line: String in text.substr(start).split("\n"):
		if line.begins_with("```"):
			if inside:
				blocks.append(current)
				current = PackedStringArray()
			inside = not inside
		elif inside and not line.is_empty() and not line.begins_with("#"):
			current.append(line)
	return blocks


# "a, b" to ["a", "b"] with a trailing " (note)" taken off each item.
func _appendix_listeners(text: String) -> Array:
	var made: Array = []
	if text == "(none)":
		return made
	for item: String in text.split(", "):
		var word: String = item
		if word.ends_with(")") and word.contains(" ("):
			word = word.substr(0, word.find(" ("))
		var bracketed: bool = word.begins_with("[") and word.ends_with("]")
		if bracketed:
			word = word.substr(1, word.length() - 2)
		var cut: int = word.rfind(" ")
		var name: String = word.substr(0, cut)
		if bracketed:
			name = "[%s]" % name
		made.append([name, word.substr(cut + 1)])
	return made


func _appendix_args(text: String) -> Array:
	var made: Array = []
	if text.is_empty():
		return made
	for pair: String in text.split(", "):
		var halves: PackedStringArray = pair.split(": ")
		made.append([halves[0], halves[1]])
	return made


func test_appendix_every_row_is_a_table_row_with_the_same_parts_in_the_same_order() -> void:
	var lines: PackedStringArray = _appendix_blocks()[0]

	assert_eq(WiringCatalogue.ROWS.size(), lines.size())
	for i: int in mini(lines.size(), WiringCatalogue.ROWS.size()):
		var parts: PackedStringArray = lines[i].split(" | ")
		var open: int = parts[1].find("(")
		var row: Array = WiringCatalogue.ROWS[i]
		var label: String = "row %d: %s" % [i, parts[1]]
		assert_eq(String(row[WiringCatalogue.BASE]), parts[0], label)
		assert_eq(String(row[WiringCatalogue.SIGNAL]), parts[1].substr(0, open), label)
		var args: Array = _appendix_args(parts[1].substr(open + 1, parts[1].length() - open - 2))
		assert_eq(_strings(row[WiringCatalogue.ARGS]), _strings(args), label)
		assert_eq(String(row[WiringCatalogue.PHASE]), parts[2], label)
		var listeners: Array = []
		for listener: Array in row[WiringCatalogue.LISTENERS]:
			listeners.append([listener[0], listener[1]])
		assert_eq(_strings(listeners), _strings(_appendix_listeners(parts[3])), label)
		assert_eq(String(row[WiringCatalogue.BUILD]), parts[4], label)


func test_appendix_every_defer_graph_line_is_a_table_line() -> void:
	var lines: PackedStringArray = _appendix_blocks()[1]

	assert_eq(WiringCatalogue.DEFER_GRAPH.size(), lines.size())
	for i: int in mini(lines.size(), WiringCatalogue.DEFER_GRAPH.size()):
		var parts: PackedStringArray = lines[i].split(" | ")
		var emits: Array = []
		if not parts[2].begins_with("(none"):
			var shown: String = parts[2]
			if shown.contains(" ("):
				shown = shown.substr(0, shown.find(" ("))
			for word: String in shown.split(", "):
				emits.append(word)
		var line: Array = WiringCatalogue.DEFER_GRAPH[i]
		assert_eq(String(line[0]), parts[0], "line %d" % i)
		assert_eq(String(line[1]), parts[1], "line %d" % i)
		assert_eq(_strings(line[2]), _strings(emits), "line %d" % i)


# --- Checks that need no ADR text (stay after the migration) --------------------------------

func test_table_each_blocked_listener_carries_the_record_that_blocks_it() -> void:
	var seen: Array[String] = []
	for row: Array in WiringCatalogue.ROWS:
		for listener: Array in row[WiringCatalogue.LISTENERS]:
			if WiringCatalogue.BLOCKED.has(listener[0]):
				seen.append(listener[0])
				assert_false(String(WiringCatalogue.BLOCKED[listener[0]]).is_empty())

	assert_true(seen.has("Figures"))
	assert_true(seen.has("render bridge"))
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


# A defer line names the listener as the Appendix's second block does: "Game flow", the roster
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
