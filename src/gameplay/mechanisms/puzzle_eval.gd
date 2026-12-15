## The one set of firing rules for a puzzle (place pipeline story 054 lead ruling 2), shared by the
## bake's search (`PlacePuzzleSolve`) and the run (`PuzzleRunner`), so the two agree. A plain object
## made from a `PuzzleInfo`, the baked parts and the trigger placements: no node, no singleton.
##
## Everything is resolved once, at `_init`, to indices in packed arrays: the variables and their
## values, the elements (the puzzle's parts, in its order) and their poses (`pose_list`), the rules,
## the counterweights' partners and pairs, and the goal. A state is a `PackedInt32Array` of each
## variable's value index, then each element's pose index (`variable_count()` is where the poses
## begin). The evaluator keeps one such state of its own for the run (`arrive`, `pose_of`,
## `value_of`); the search hands it states of its own (`fire`).
##
## **Firing** an element's arrival at a pose applies every rule of that element and pose whose
## conditions hold on the variables as they stood when it arrived, in call order; a `move` sets the
## moved element's pose, and a counterweight whose partner moves follows to its paired pose and
## fires its own rules. Past `EVENTS_MAX` arrivals in one firing the firing stops and is a fault.
##
## A frame with no change allocates nothing: reading a pose or a value is an index into a packed
## array, and a firing reuses its own scratch arrays.
##
## Example:
## [codeblock]
## var eval := PuzzleEval.new(manifest.puzzles[0], manifest.parts, manifest.placements)
## eval.arrive(eval.element_of("gate_court/lever/gate"), eval.pose_index(0, &"on"))
## var gate_pose: StringName = eval.pose_name(1, eval.pose_of(1))  # &"open"
## [/codeblock]
class_name PuzzleEval
extends RefCounted

## The most arrivals one firing may hold, counterweights following included. Not a tuning value: a
## guard against rules that drive each other for ever (place pipeline story 053 ruling 11).
const EVENTS_MAX: int = 64
## The trigger kinds as the kit names them.
const LEVER: StringName = &"lever"
const PLATE: StringName = &"plate"
const COUNTERWEIGHT: StringName = &"counterweight"

## The puzzle's id.
var id: String = ""
## The variables' names, in the puzzle's order.
var var_names: PackedStringArray = PackedStringArray()
## Each variable's values, in order; index 0 is its start value.
var var_values: Array[PackedStringArray] = []
## The elements that are parts of the place, in the puzzle's order (a mark is left out).
var element_ids: PackedStringArray = PackedStringArray()
## Each element's pose names (`pose_list`), in index order.
var element_poses: Array[Array] = []
## Each element's trigger kind (`lever`, `plate`, `counterweight`), or `&""` for a part driven only.
var element_kinds: Array[StringName] = []
## Each element's trigger mode (`toggle`, `latch`, `hold`, ...), or `""`.
var element_modes: PackedStringArray = PackedStringArray()
## The goal as [variable, value, ...].
var goal: PackedInt32Array = PackedInt32Array()

var _state: PackedInt32Array = PackedInt32Array()
var _changes: int = 0
var _faults: int = 0
var _cw_partner: PackedInt32Array = PackedInt32Array()
var _cw_pairs: Array[Dictionary] = []
# Rules: element, pose, then [var, value, ...] conditions, sets, and [element, pose, ...] moves.
var _rule_elem: PackedInt32Array = PackedInt32Array()
var _rule_pose: PackedInt32Array = PackedInt32Array()
var _rule_if: Array[PackedInt32Array] = []
var _rule_set: Array[PackedInt32Array] = []
var _rule_move: Array[PackedInt32Array] = []
# Scratch for a firing: the arrivals queue and the variables as they stood.
var _events: PackedInt32Array = PackedInt32Array()
var _before: PackedInt32Array = PackedInt32Array()


## Resolves `puzzle` against the baked `parts` (their poses) and the `triggers` (each trigger's
## kind and `mode`, a counterweight's `partner` and `pairs`); any placement that is no trigger is
## ignored, so a manifest's whole `placements` may be handed. Its own state starts at every
## variable's first value and every element at `rest`.
func _init(puzzle: PuzzleInfo, parts: Array[PlacePart], triggers: Array[PlacementInfo]) -> void:
	id = puzzle.id
	for state: PuzzleState in puzzle.states:
		var_names.append(state.name)
		var_values.append(state.values)
	var by_part: Dictionary[String, PlacePart] = {}
	for part: PlacePart in parts:
		by_part[String(part.id)] = part
	var by_trigger: Dictionary[String, PlacementInfo] = {}
	for info: PlacementInfo in triggers:
		if info.kind == LEVER or info.kind == PLATE or info.kind == COUNTERWEIGHT:
			by_trigger[info.id] = info
	for element: String in puzzle.elements:
		if not by_part.has(element) or element_ids.has(element):
			continue
		element_ids.append(element)
		element_poses.append(pose_list(by_part[element]))
		var info: PlacementInfo = by_trigger.get(element)
		element_kinds.append(info.kind if info != null else &"")
		element_modes.append(str(info.data.get("mode", "")) if info != null else "")
	_resolve_counterweights(by_trigger)
	_resolve_rules(puzzle)
	goal = _settings(puzzle.goal)
	_state = start_state()
	_events.resize(EVENTS_MAX * 2)
	_before.resize(var_names.size())


## The names of `part`'s poses as an evaluator numbers them: `PlacePart.pose_names()` (sorted), with
## `rest` put first when the part has no pose of that name. The run numbers a part's poses the same.
static func pose_list(part: PlacePart) -> Array[StringName]:
	var names: Array[StringName] = part.pose_names()
	if not names.has(PlacePart.REST):
		names.push_front(PlacePart.REST)
	return names


## How many variables a state begins with; element `e`'s pose is at `variable_count() + e`.
func variable_count() -> int:
	return var_names.size()


## A new start state: every variable at its first value, every element at `rest`.
func start_state() -> PackedInt32Array:
	var start: PackedInt32Array = PackedInt32Array()
	for v: int in var_names.size():
		start.append(0)
	for e: int in element_ids.size():
		start.append(maxi(element_poses[e].find(PlacePart.REST), 0))
	return start


## The index of element `element_id`, or -1 when it is no part of the puzzle.
func element_of(element_id: String) -> int:
	return element_ids.find(element_id)


## The index of pose `pose` of element `element`, or -1.
func pose_index(element: int, pose: StringName) -> int:
	if element < 0 or element >= element_poses.size():
		return -1
	return element_poses[element].find(pose)


## The name of pose index `pose` of element `element`.
func pose_name(element: int, pose: int) -> StringName:
	return element_poses[element][pose]


## Element `element`'s pose index in the evaluator's own state: where the puzzle has it, or drives
## it. Allocates nothing.
func pose_of(element: int) -> int:
	return _state[var_names.size() + element]


## Variable `variable`'s value index in the evaluator's own state. Allocates nothing.
func value_of(variable: int) -> int:
	return _state[variable]


## How many arrivals the evaluator's own state has taken; a reader that follows it asks again only
## when this changed. Allocates nothing.
func change_count() -> int:
	return _changes


## How many of the own state's firings went past `EVENTS_MAX`.
func fault_count() -> int:
	return _faults


## True when every goal setting holds in the evaluator's own state.
func goal_reached() -> bool:
	return holds_goal(_state)


## True when every goal setting holds in `state`.
func holds_goal(state: PackedInt32Array) -> bool:
	for c: int in goal.size() / 2:
		if state[goal[c * 2]] != goal[c * 2 + 1]:
			return false
	return true


## Trigger element `element`'s part arrives at pose `pose` in the evaluator's own state: sets its
## pose and fires (`fire`). False when the firing went past `EVENTS_MAX` (counted in
## `fault_count`) or the element or pose is out of range.
func arrive(element: int, pose: int) -> bool:
	if element < 0 or element >= element_ids.size() or pose < 0 or pose >= element_poses[element].size():
		return false
	_state[var_names.size() + element] = pose
	_changes += 1
	if fire(_state, element, pose):
		return true
	_faults += 1
	return false


## Fires element `element` arriving at pose `pose` in `state` (whose pose for the element the caller
## has already set): its rules, and the counterweights that follow the parts they move. False when
## it went past `EVENTS_MAX` arrivals; `state` then holds what was applied before.
func fire(state: PackedInt32Array, element: int, pose: int) -> bool:
	var base: int = var_names.size()
	_events[0] = element
	_events[1] = pose
	var tail: int = 2
	var head: int = 0
	while head < tail:
		if head / 2 >= EVENTS_MAX:
			return false
		var e: int = _events[head]
		var p: int = _events[head + 1]
		head += 2
		for v: int in base:
			_before[v] = state[v]
		for r: int in _rule_elem.size():
			if _rule_elem[r] != e or _rule_pose[r] != p:
				continue
			var conditions: PackedInt32Array = _rule_if[r]
			var holds: bool = true
			for c: int in conditions.size() / 2:
				holds = holds and _before[conditions[c * 2]] == conditions[c * 2 + 1]
			if not holds:
				continue
			var sets: PackedInt32Array = _rule_set[r]
			for c: int in sets.size() / 2:
				state[sets[c * 2]] = sets[c * 2 + 1]
			var moves: PackedInt32Array = _rule_move[r]
			for c: int in moves.size() / 2:
				var m: int = moves[c * 2]
				state[base + m] = moves[c * 2 + 1]
				for w: int in element_ids.size():
					if _cw_partner[w] == m and _cw_pairs[w].has(moves[c * 2 + 1]):
						var own: int = _cw_pairs[w][moves[c * 2 + 1]]
						if state[base + w] != own:
							state[base + w] = own
							if tail + 2 > _events.size():
								_events.resize(_events.size() * 2)
							_events[tail] = w
							_events[tail + 1] = own
							tail += 2
	return true


# Each counterweight's partner element and its pairs, partner's pose index to its own.
func _resolve_counterweights(by_trigger: Dictionary[String, PlacementInfo]) -> void:
	for e: int in element_ids.size():
		var partner: int = -1
		var pairs: Dictionary = {}
		if element_kinds[e] == COUNTERWEIGHT:
			var info: PlacementInfo = by_trigger[element_ids[e]]
			partner = element_ids.find(str(info.data.get("partner", "")))
			var given: Variant = info.data.get("pairs", {})
			if partner >= 0 and given is Dictionary:
				for own: Variant in given:
					var mine: int = element_poses[e].find(StringName(str(own)))
					var theirs: int = element_poses[partner].find(StringName(str((given as Dictionary)[own])))
					if mine >= 0 and theirs >= 0:
						pairs[theirs] = mine
		_cw_partner.append(partner)
		_cw_pairs.append(pairs)


# The rules as indices; one naming an element, pose, variable or value the puzzle lacks is left out.
func _resolve_rules(puzzle: PuzzleInfo) -> void:
	for rule: PuzzleRule in puzzle.rules:
		var e: int = element_ids.find(rule.element)
		var p: int = element_poses[e].find(StringName(rule.pose)) if e >= 0 else -1
		var conditions: PackedInt32Array = _settings(rule.conditions)
		var sets: PackedInt32Array = _settings(rule.sets)
		var moves: PackedInt32Array = PackedInt32Array()
		var whole: bool = e >= 0 and p >= 0 and conditions.size() == rule.conditions.size() * 2 \
				and sets.size() == rule.sets.size() * 2
		for move: PuzzleSetting in rule.moves:
			var m: int = element_ids.find(move.key)
			var q: int = element_poses[m].find(StringName(move.value)) if m >= 0 else -1
			whole = whole and q >= 0
			moves.append_array([m, q])
		if not whole:
			continue
		_rule_elem.append(e)
		_rule_pose.append(p)
		_rule_if.append(conditions)
		_rule_set.append(sets)
		_rule_move.append(moves)


# The settings as [variable, value, ...]; one left out names no variable or value.
func _settings(settings: Array[PuzzleSetting]) -> PackedInt32Array:
	var out: PackedInt32Array = PackedInt32Array()
	for setting: PuzzleSetting in settings:
		var v: int = var_names.find(setting.key)
		var value: int = var_values[v].find(setting.value) if v >= 0 else -1
		if value >= 0:
			out.append_array([v, value])
	return out
