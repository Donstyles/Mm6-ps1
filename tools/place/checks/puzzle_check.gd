## The bake's puzzle checks (place pipeline story 052 lead rulings 2 to 4): every puzzle a place
## script declared (`PlaceBuilder.puzzle`), against the layout's mark ids, the baked parts and the
## trigger placements of story 051. Each fault is a line naming the puzzle and the id or name:
## an element that is neither a mark nor a part of the place, or named twice; a variable with no
## values, declared twice, or with a value listed twice; a rule whose `when.element` is not one of
## the puzzle's elements or not a trigger, whose pose its part does not have, whose `then` sets and
## moves nothing, whose `move` names a part outside the elements or a pose the part does not have;
## a variable not declared or a value outside its list (in an `if`, a `set` or the goal); no goal,
## a second goal or an empty one; and any map in a shape lead ruling 2 does not give.
##
## `info_of` writes a declaration as the manifest keeps it, every map's keys sorted. Whether the
## puzzle can be solved is story 053's.
##
## Example: `var check := PlacePuzzleCheck.new(); check.check(builder.puzzles(), mark_ids, part_bake.parts, builder.triggers())`.
class_name PlacePuzzleCheck
extends RefCounted

## The prefix of every line.
const PREFIX: String = "puzzles"
## The keys a rule's `when` and `then` take.
const WHEN_KEYS: Array[String] = ["element", "pose", "if"]
const THEN_KEYS: Array[String] = ["set", "move"]

## Each fault, one line.
var errors: PackedStringArray = PackedStringArray()
## What was checked, for the report's line.
var elements: int = 0
var states: int = 0
var rules: int = 0


## Checks each of `puzzles` against the place: `mark_ids` (the layout's marks' ids), the baked
## `parts` and the trigger placements `triggers`.
func check(puzzles: Array[PlacePuzzleDecl], mark_ids: PackedStringArray, parts: Array[PlacePart],
		triggers: Array[PlacementInfo]) -> void:
	var trigger_ids: PackedStringArray = PackedStringArray()
	for info: PlacementInfo in triggers:
		trigger_ids.append(info.id)
	for decl: PlacePuzzleDecl in puzzles:
		var label: String = "%s: puzzle '%s'" % [PREFIX, decl.id]
		_elements(decl, label, mark_ids, parts)
		var values: Dictionary[String, PackedStringArray] = _states(decl, label)
		for i: int in decl.rules.size():
			_rule(decl, decl.rules[i], "%s: rule #%d" % [label, i + 1], values, parts, trigger_ids)
		rules += decl.rules.size()
		if decl.goals.is_empty():
			errors.append("%s has no goal" % label)
		elif decl.goals.size() > 1:
			errors.append("%s has %d goals; a puzzle has exactly one" % [label, decl.goals.size()])
		else:
			if decl.goals[0].is_empty():
				errors.append("%s: its goal names no variable" % label)
			_settings(decl.goals[0], "%s: goal" % label, values)


## Returns `decl` as the manifest keeps it: its id, elements, states and rules in call order, every
## map's keys sorted, and its first goal. Values that are not names are written as text.
static func info_of(decl: PlacePuzzleDecl) -> PuzzleInfo:
	var info: PuzzleInfo = PuzzleInfo.new()
	info.id = decl.id
	info.elements = decl.elements.duplicate()
	for i: int in decl.state_names.size():
		var state: PuzzleState = PuzzleState.new()
		state.name = decl.state_names[i]
		for value: Variant in decl.state_values[i]:
			state.values.append(str(value))
		info.states.append(state)
	for entry: Dictionary in decl.rules:
		var when: Dictionary = entry["when"]
		var then: Dictionary = entry["then"]
		var rule: PuzzleRule = PuzzleRule.new()
		rule.element = str(when.get("element", ""))
		rule.pose = str(when.get("pose", ""))
		rule.conditions = sorted_settings(when.get("if", {}))
		rule.sets = sorted_settings(then.get("set", {}))
		rule.moves = sorted_settings(then.get("move", {}))
		info.rules.append(rule)
	if not decl.goals.is_empty():
		info.goal = sorted_settings(decl.goals[0])
	return info


## Returns the map `map` as settings with its keys sorted, keys and values as text; empty when it is
## not a map.
static func sorted_settings(map: Variant) -> Array[PuzzleSetting]:
	var out: Array[PuzzleSetting] = []
	if not map is Dictionary:
		return out
	var by_key: Dictionary[String, String] = {}
	for key: Variant in map:
		by_key[str(key)] = str((map as Dictionary)[key])
	var keys: PackedStringArray = PackedStringArray(by_key.keys())
	keys.sort()
	for key: String in keys:
		var setting: PuzzleSetting = PuzzleSetting.new()
		setting.key = key
		setting.value = by_key[key]
		out.append(setting)
	return out


# Each element is a mark's or a part's id, and is named once.
func _elements(decl: PlacePuzzleDecl, label: String, mark_ids: PackedStringArray, parts: Array[PlacePart]) -> void:
	var seen: Dictionary[String, bool] = {}
	for element: String in decl.elements:
		elements += 1
		if seen.has(element):
			errors.append("%s: element '%s' is named twice" % [label, element])
			continue
		seen[element] = true
		if not mark_ids.has(element) and _part(parts, element) == null:
			errors.append("%s: element '%s' is neither a mark nor a part of the place" % [label, element])


# Each variable is declared once, with distinct names for values; returns variable to values.
func _states(decl: PlacePuzzleDecl, label: String) -> Dictionary[String, PackedStringArray]:
	var out: Dictionary[String, PackedStringArray] = {}
	for i: int in decl.state_names.size():
		var variable: String = decl.state_names[i]
		states += 1
		if out.has(variable):
			errors.append("%s: state '%s' is declared twice" % [label, variable])
			continue
		var list: PackedStringArray = PackedStringArray()
		for value: Variant in decl.state_values[i]:
			if not _is_name(value):
				errors.append("%s: state '%s' lists %s, not a name" % [label, variable, value])
			elif list.has(str(value)):
				errors.append("%s: state '%s' lists value '%s' twice" % [label, variable, value])
			else:
				list.append(str(value))
		if decl.state_values[i].is_empty():
			errors.append("%s: state '%s' has an empty list of values" % [label, variable])
		out[variable] = list
	return out


# One rule: its `when` names a trigger element and a pose it has, its `if` and `set` declared
# variables and their values, its `move` element parts and their poses, and it does something.
func _rule(decl: PlacePuzzleDecl, entry: Dictionary, label: String, values: Dictionary[String, PackedStringArray],
		parts: Array[PlacePart], trigger_ids: PackedStringArray) -> void:
	var when: Dictionary = entry["when"]
	var then: Dictionary = entry["then"]
	for key: Variant in when:
		if not WHEN_KEYS.has(str(key)):
			errors.append("%s: when takes %s, not '%s'" % [label, ", ".join(PackedStringArray(WHEN_KEYS)), key])
	for key: Variant in then:
		if not THEN_KEYS.has(str(key)):
			errors.append("%s: then takes %s, not '%s'" % [label, ", ".join(PackedStringArray(THEN_KEYS)), key])
	var element: Variant = when.get("element")
	var pose: Variant = when.get("pose")
	if not _is_name(element) or not _is_name(pose):
		errors.append("%s: when is not {\"element\": <trigger part id>, \"pose\": <pose name>} (%s)" % [label, when])
	elif not decl.elements.has(str(element)):
		errors.append("%s: when.element '%s' is not one of the puzzle's elements" % [label, element])
	elif not trigger_ids.has(str(element)):
		errors.append("%s: when.element '%s' is not a trigger (a plate, lever or counterweight)" % [label, element])
	else:
		_pose(label + ": when.pose", str(element), str(pose), parts)
	if when.has("if"):
		_settings(when["if"], label + ": if", values)
	var sets: Variant = then.get("set", {})
	var moves: Variant = then.get("move", {})
	if not sets is Dictionary or not moves is Dictionary:
		errors.append("%s: then's set and move are each {name: value} (%s)" % [label, then])
		return
	if (sets as Dictionary).is_empty() and (moves as Dictionary).is_empty():
		errors.append("%s: then sets nothing and moves nothing" % label)
	_settings(sets, label + ": set", values)
	for key: Variant in moves:
		var part_id: String = str(key)
		var to: Variant = (moves as Dictionary)[key]
		if not _is_name(to):
			errors.append("%s: move '%s' to %s, not a pose name" % [label, part_id, to])
		elif not decl.elements.has(part_id):
			errors.append("%s: move part '%s' is not one of the puzzle's elements" % [label, part_id])
		elif _part(parts, part_id) == null:
			errors.append("%s: move '%s' names a mark, not a part" % [label, part_id])
		else:
			_pose(label + ": move", part_id, str(to), parts)


# Every variable of `map` is declared and its value is in the variable's list.
func _settings(map: Variant, label: String, values: Dictionary[String, PackedStringArray]) -> void:
	if not map is Dictionary:
		errors.append("%s is not {variable: value} (%s)" % [label, map])
		return
	for key: Variant in map:
		var variable: String = str(key)
		var value: Variant = (map as Dictionary)[key]
		if not values.has(variable):
			errors.append("%s: variable '%s' is not declared" % [label, variable])
		elif not _is_name(value) or not values[variable].has(str(value)):
			errors.append("%s: value '%s' is outside variable '%s's list (%s)"
					% [label, value, variable, ", ".join(values[variable])])


# The part `part_id` has pose `pose`.
func _pose(label: String, part_id: String, pose: String, parts: Array[PlacePart]) -> void:
	var part: PlacePart = _part(parts, part_id)
	if part != null and not part.pose_names().has(StringName(pose)):
		errors.append("%s '%s' is not a pose of '%s' (its poses: %s)"
				% [label, pose, part_id, ", ".join(PackedStringArray(part.pose_names()))])


# The part of `parts` with id `id`; null when none.
static func _part(parts: Array[PlacePart], id: String) -> PlacePart:
	for part: PlacePart in parts:
		if String(part.id) == id:
			return part
	return null


# True for a String or StringName that is not empty.
static func _is_name(value: Variant) -> bool:
	return (typeof(value) == TYPE_STRING or typeof(value) == TYPE_STRING_NAME) and not str(value).is_empty()
