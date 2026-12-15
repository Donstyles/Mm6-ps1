## The bake's puzzle search (place pipeline story 053 lead rulings 4 to 8): for each declared puzzle a
## 0-1 breadth-first search over its states, failing one that cannot be solved, has an element
## trigger the party can never use, can leave the party stuck, or has more than `states_max` states.
## Pure: the party's route graph, the gate parts, the parts' poses and `open_poses`, the triggers and
## the pieces they are used from, the drop edges and the `PuzzleInfo`s in; `errors` and `lines` out.
##
## **The state** (ruling 4) is each variable's value, each element part's pose and the party's
## piece. It starts at every variable's first value, every part at `rest` and the party at the start
## piece. **The moves** (ruling 5), tried in this order so the search is deterministic: walk to a
## neighbouring piece through an open edge (cost 0), take a drop (cost 1), use a trigger in the
## party's piece (cost 1). A gated edge is open when its part is an element of the puzzle standing in
## one of its `open_poses`, or when its part is in no puzzle; a part of another puzzle counts at rest.
## A lever `toggle` swaps `rest` and `on`; a `latch` goes `rest` to `on` only. A `hold` plate goes
## `down` when used and back to `rest` when the party leaves its piece, firing its `rest` rules.
##
## **Firing** an element's arrival at a pose applies every rule of that element and pose whose
## conditions hold on the variables as they stood when it arrived, in call order (so a pair of rules
## that open a shut gate and shut an open one do not undo each other); a `move` sets the part's pose,
## and a counterweight whose partner moves follows to its paired pose and fires its own rules.
##
## **Never stuck** (Implementation Notes): from every reachable state the goal, or the starting
## state, is reachable. The first stuck state in search order is the witness: its variables and
## poses, the party's piece and the shortest list of steps that leads there.
##
## Example:
## [codeblock]
## var solve := PlacePuzzleSolve.new(knobs.puzzle_states_max)
## solve.solve_all(puzzles, graph, gate_parts, parts, triggers, trigger_pieces, drops, start_piece)
## [/codeblock]
class_name PlacePuzzleSolve
extends RefCounted

## The prefix of every line.
const PREFIX: String = "puzzle solve"
## A lever's thrown pose and a plate's pose under weight, as the kit names them.
const LEVER_ON: StringName = &"on"
const PLATE_DOWN: StringName = &"down"
## The most arrivals one use may fire, counterweights following included. Not a tuning value: a
## guard against rules that drive each other for ever; past it the use is a fault.
const EVENTS_MAX: int = 64
## The largest key a state may encode to.
const KEY_MAX: int = 1 << 62

## Each fault, one line naming the puzzle.
var errors: PackedStringArray = PackedStringArray()
## The report's lines: each puzzle's state count and its shortest solution, step by step.
var lines: PackedStringArray = PackedStringArray()
## Per puzzle id, how many states the search visited.
var state_counts: Dictionary[String, int] = {}
## Per puzzle id, its shortest solution's steps (empty when none was found).
var solutions: Dictionary[String, PackedStringArray] = {}

var _states_max: int = 0
# The puzzle being searched, resolved to indices.
var _id: String = ""
var _var_names: PackedStringArray = PackedStringArray()
var _var_values: Array[PackedStringArray] = []
var _elem_ids: PackedStringArray = PackedStringArray()
var _elem_poses: Array[Array] = []
var _elem_kind: Array[StringName] = []
var _elem_mode: PackedStringArray = PackedStringArray()
var _elem_piece: PackedInt32Array = PackedInt32Array()
var _cw_partner: PackedInt32Array = PackedInt32Array()
var _cw_pairs: Array[Dictionary] = []
# Per gate: -1 always open, -2 always shut, else the element whose pose opens it.
var _gate_elem: PackedInt32Array = PackedInt32Array()
var _gate_open: Array[PackedByteArray] = []
# Rules: element, pose, then [var, value, ...] conditions, sets, and [element, pose, ...] moves.
var _rule_elem: PackedInt32Array = PackedInt32Array()
var _rule_pose: PackedInt32Array = PackedInt32Array()
var _rule_if: Array[PackedInt32Array] = []
var _rule_set: Array[PackedInt32Array] = []
var _rule_move: Array[PackedInt32Array] = []
var _goal: PackedInt32Array = PackedInt32Array()
var _radix: PackedInt64Array = PackedInt64Array()
var _graph: RouteGraph = null
var _drops: PackedInt32Array = PackedInt32Array()
var _fire_fault: bool = false
var _to: PackedInt32Array = PackedInt32Array()
var _cost: PackedFloat32Array = PackedFloat32Array()
var _gates: PackedInt32Array = PackedInt32Array()


## A search that fails a puzzle past `states_max` states (`place_bake_knobs.json`
## `puzzle_states_max`).
func _init(states_max: int) -> void:
	_states_max = states_max


## Searches each of `puzzles` on `graph` (the party's rule-25 route graph), whose gate indices name
## `gate_parts`; `parts` are the baked parts (poses and `open_poses`), `triggers` the trigger
## placements and `trigger_pieces` each trigger's id to the piece it is used from (-1 for none);
## `drops` holds the one-way drop edges as [from, to, from, to, ...]; `start_piece` is the piece of
## the place's start mark, or -1 for each puzzle's first trigger's piece (a test with no start only).
func solve_all(puzzles: Array[PuzzleInfo], graph: RouteGraph, gate_parts: Array[StringName], parts: Array[PlacePart],
		triggers: Array[PlacementInfo], trigger_pieces: Dictionary[String, int], drops: PackedInt32Array,
		start_piece: int) -> void:
	var in_any: Dictionary[String, bool] = {}
	for puzzle: PuzzleInfo in puzzles:
		for element: String in puzzle.elements:
			in_any[element] = true
	for puzzle: PuzzleInfo in puzzles:
		solve(puzzle, graph, gate_parts, parts, triggers, trigger_pieces, drops, start_piece, in_any)


## Searches `puzzle` alone; `in_any` holds the element ids of every puzzle of the place. The other
## arguments are `solve_all`'s.
func solve(puzzle: PuzzleInfo, graph: RouteGraph, gate_parts: Array[StringName], parts: Array[PlacePart],
		triggers: Array[PlacementInfo], trigger_pieces: Dictionary[String, int], drops: PackedInt32Array,
		start_piece: int, in_any: Dictionary[String, bool]) -> void:
	_id = puzzle.id
	solutions[_id] = PackedStringArray()
	state_counts[_id] = 0
	if graph == null:
		errors.append("%s: '%s': the place has no route graph for the party" % [PREFIX, _id])
		return
	_graph = graph
	_drops = drops
	_resolve(puzzle, gate_parts, parts, triggers, trigger_pieces, in_any)
	var start: PackedInt32Array = PackedInt32Array()
	for v: int in _var_names.size():
		start.append(0)
	for e: int in _elem_ids.size():
		start.append(maxi(_elem_poses[e].find(PlacePart.REST), 0))
	var piece: int = start_piece
	if piece < 0:
		for e: int in _elem_ids.size():
			if (_elem_kind[e] == &"lever" or _elem_kind[e] == &"plate") and _elem_piece[e] >= 0:
				piece = _elem_piece[e]
				break
	if piece < 0 or piece >= graph.piece_count():
		errors.append("%s: '%s': the party's start is in no piece of the route graph" % [PREFIX, _id])
		return
	start.append(piece)
	_radix = PackedInt64Array()
	var product: int = 1
	for v: int in _var_names.size():
		_radix.append(_var_values[v].size())
	for e: int in _elem_ids.size():
		_radix.append(_elem_poses[e].size())
	_radix.append(graph.piece_count())
	for r: int in _radix:
		if product > KEY_MAX / maxi(r, 1):
			errors.append("%s: '%s': its variables, poses and pieces make too many states to number" % [PREFIX, _id])
			return
		product *= maxi(r, 1)
	_search(start)


# Resolves the puzzle's names to indices.
func _resolve(puzzle: PuzzleInfo, gate_parts: Array[StringName], parts: Array[PlacePart],
		triggers: Array[PlacementInfo], trigger_pieces: Dictionary[String, int], in_any: Dictionary[String, bool]) -> void:
	_var_names = PackedStringArray()
	_var_values = []
	for state: PuzzleState in puzzle.states:
		_var_names.append(state.name)
		_var_values.append(state.values)
	_elem_ids = PackedStringArray()
	_elem_poses = []
	_elem_kind = []
	_elem_mode = PackedStringArray()
	_elem_piece = PackedInt32Array()
	_cw_partner = PackedInt32Array()
	_cw_pairs = []
	var by_part: Dictionary[String, PlacePart] = {}
	for part: PlacePart in parts:
		by_part[String(part.id)] = part
	var by_trigger: Dictionary[String, PlacementInfo] = {}
	for info: PlacementInfo in triggers:
		by_trigger[info.id] = info
	for element: String in puzzle.elements:
		if not by_part.has(element) or _elem_ids.has(element):
			continue
		var names: Array[StringName] = by_part[element].pose_names()
		if not names.has(PlacePart.REST):
			names.push_front(PlacePart.REST)
		_elem_ids.append(element)
		_elem_poses.append(names)
		var info: PlacementInfo = by_trigger.get(element)
		_elem_kind.append(info.kind if info != null else &"")
		_elem_mode.append(str(info.data.get("mode", "")) if info != null else "")
		_elem_piece.append(trigger_pieces.get(element, -1) if info != null else -1)
	for e: int in _elem_ids.size():
		var partner: int = -1
		var pairs: Dictionary = {}
		if _elem_kind[e] == &"counterweight":
			var info: PlacementInfo = by_trigger[_elem_ids[e]]
			partner = _elem_ids.find(str(info.data.get("partner", "")))
			var given: Variant = info.data.get("pairs", {})
			if partner >= 0 and given is Dictionary:
				for own: Variant in given:
					var mine: int = _elem_poses[e].find(StringName(str(own)))
					var theirs: int = _elem_poses[partner].find(StringName(str((given as Dictionary)[own])))
					if mine >= 0 and theirs >= 0:
						pairs[theirs] = mine
		_cw_partner.append(partner)
		_cw_pairs.append(pairs)
	_gate_elem = PackedInt32Array()
	_gate_open = []
	for gate_id: StringName in gate_parts:
		var at: int = _elem_ids.find(String(gate_id))
		var part: PlacePart = by_part.get(String(gate_id))
		var mask: PackedByteArray = PackedByteArray()
		if at >= 0:
			for pose: StringName in _elem_poses[at]:
				mask.append(1 if part.open_poses.has(pose) else 0)
			_gate_elem.append(at)
		elif part != null and in_any.has(String(gate_id)):
			_gate_elem.append(-1 if part.open_poses.has(PlacePart.REST) else -2)
		else:
			_gate_elem.append(-1)
		_gate_open.append(mask)
	_rule_elem = PackedInt32Array()
	_rule_pose = PackedInt32Array()
	_rule_if = []
	_rule_set = []
	_rule_move = []
	for rule: PuzzleRule in puzzle.rules:
		var e: int = _elem_ids.find(rule.element)
		var p: int = _elem_poses[e].find(StringName(rule.pose)) if e >= 0 else -1
		var conditions: PackedInt32Array = _settings(rule.conditions)
		var sets: PackedInt32Array = _settings(rule.sets)
		var moves: PackedInt32Array = PackedInt32Array()
		var whole: bool = e >= 0 and p >= 0 and conditions.size() == rule.conditions.size() * 2 \
				and sets.size() == rule.sets.size() * 2
		for move: PuzzleSetting in rule.moves:
			var m: int = _elem_ids.find(move.key)
			var q: int = _elem_poses[m].find(StringName(move.value)) if m >= 0 else -1
			whole = whole and q >= 0
			moves.append_array([m, q])
		if not whole:
			continue
		_rule_elem.append(e)
		_rule_pose.append(p)
		_rule_if.append(conditions)
		_rule_set.append(sets)
		_rule_move.append(moves)
	_goal = _settings(puzzle.goal)


# The settings as [variable, value, ...]; one left out names no variable or value.
func _settings(settings: Array[PuzzleSetting]) -> PackedInt32Array:
	var out: PackedInt32Array = PackedInt32Array()
	for setting: PuzzleSetting in settings:
		var v: int = _var_names.find(setting.key)
		var value: int = _var_values[v].find(setting.value) if v >= 0 else -1
		if value >= 0:
			out.append_array([v, value])
	return out


# The layered 0-1 search from `start`, then the checks of ruling 7.
func _search(start: PackedInt32Array) -> void:
	var keys: Dictionary[int, int] = {}
	var codes: PackedInt64Array = PackedInt64Array()
	var dist: PackedInt32Array = PackedInt32Array()
	var parent: PackedInt32Array = PackedInt32Array()
	var via: PackedInt32Array = PackedInt32Array()
	var settled: PackedByteArray = PackedByteArray()
	var order: PackedInt32Array = PackedInt32Array()
	var edge_from: PackedInt32Array = PackedInt32Array()
	var edge_to: PackedInt32Array = PackedInt32Array()
	var usable: PackedByteArray = PackedByteArray()
	usable.resize(_elem_ids.size())
	usable.fill(0)
	_fire_fault = false
	var start_key: int = _encode(start)
	keys[start_key] = 0
	codes.append(start_key)
	dist.append(0)
	parent.append(-1)
	via.append(0)
	settled.append(0)
	var layer: PackedInt32Array = PackedInt32Array([0])
	var depth: int = 0
	var over: bool = false
	var next_keys: PackedInt64Array = PackedInt64Array()
	var next_cost: PackedInt32Array = PackedInt32Array()
	var next_via: PackedInt32Array = PackedInt32Array()
	while not layer.is_empty() and not over:
		var later: PackedInt32Array = PackedInt32Array()
		var i: int = 0
		while i < layer.size() and not over:
			var s: int = layer[i]
			i += 1
			if settled[s] == 1 or dist[s] != depth:
				continue
			settled[s] = 1
			order.append(s)
			_moves(_decode(codes[s]), next_keys, next_cost, next_via, usable)
			for k: int in next_keys.size():
				var t: int = keys.get(next_keys[k], -1)
				if t < 0:
					if codes.size() >= _states_max:
						over = true
						break
					t = codes.size()
					keys[next_keys[k]] = t
					codes.append(next_keys[k])
					dist.append(0x7fffffff)
					parent.append(-1)
					via.append(0)
					settled.append(0)
				edge_from.append(s)
				edge_to.append(t)
				var reach: int = depth + next_cost[k]
				if reach < dist[t]:
					dist[t] = reach
					parent[t] = s
					via[t] = next_via[k]
					if next_cost[k] == 0:
						layer.append(t)
					else:
						later.append(t)
		layer = later
		depth += 1
	state_counts[_id] = codes.size()
	if over:
		errors.append("%s: '%s': more than puzzle_states_max %d states visited; narrow its states or split it"
				% [PREFIX, _id, _states_max])
		return
	if _fire_fault:
		errors.append("%s: '%s': a use fires more than %d arrivals; its rules drive each other without end"
				% [PREFIX, _id, EVENTS_MAX])
	var good: PackedByteArray = PackedByteArray()
	good.resize(codes.size())
	good.fill(0)
	good[0] = 1
	var first_goal: int = -1
	for s: int in order:
		if _holds_goal(_decode(codes[s])):
			good[s] = 1
			if first_goal < 0:
				first_goal = s
	if first_goal < 0:
		errors.append("%s: '%s': the goal (%s) holds in none of its %d reachable states"
				% [PREFIX, _id, _describe_goal(), codes.size()])
	else:
		var steps: PackedStringArray = _path(first_goal, parent, via, codes)
		solutions[_id] = steps
		lines.append("%s: '%s': %d states; solved in %d steps" % [PREFIX, _id, codes.size(), steps.size()])
		for n: int in steps.size():
			lines.append("%s: '%s' step %d: %s" % [PREFIX, _id, n + 1, steps[n]])
	for e: int in _elem_ids.size():
		if (_elem_kind[e] == &"lever" or _elem_kind[e] == &"plate") and usable[e] == 0:
			errors.append("%s: '%s': unreachable element '%s': its %s is usable in none of its %d reachable states (used from piece %d)"
					% [PREFIX, _id, _elem_ids[e], _elem_kind[e], codes.size(), _elem_piece[e]])
	_stuck(codes, order, edge_from, edge_to, good, parent, via)


# Fails the first state of `order` from which no `good` state is reachable, with its witness.
func _stuck(codes: PackedInt64Array, order: PackedInt32Array, edge_from: PackedInt32Array, edge_to: PackedInt32Array,
		good: PackedByteArray, parent: PackedInt32Array, via: PackedInt32Array) -> void:
	var count: int = codes.size()
	var into_offsets: PackedInt32Array = PackedInt32Array()
	into_offsets.resize(count + 1)
	into_offsets.fill(0)
	for e: int in edge_to.size():
		into_offsets[edge_to[e] + 1] += 1
	for s: int in count:
		into_offsets[s + 1] += into_offsets[s]
	var fill: PackedInt32Array = into_offsets.duplicate()
	var into: PackedInt32Array = PackedInt32Array()
	into.resize(edge_to.size())
	for e: int in edge_to.size():
		into[fill[edge_to[e]]] = edge_from[e]
		fill[edge_to[e]] += 1
	var queue: PackedInt32Array = PackedInt32Array()
	for s: int in count:
		if good[s] == 1:
			queue.append(s)
	var head: int = 0
	while head < queue.size():
		var s: int = queue[head]
		head += 1
		for k: int in range(into_offsets[s], into_offsets[s + 1]):
			if good[into[k]] == 0:
				good[into[k]] = 1
				queue.append(into[k])
	var stuck: int = 0
	var witness: int = -1
	for s: int in order:
		if good[s] == 0:
			stuck += 1
			if witness < 0:
				witness = s
	if witness < 0:
		return
	var steps: PackedStringArray = _path(witness, parent, via, codes)
	var way: PackedStringArray = PackedStringArray()
	for n: int in steps.size():
		way.append("%d. %s" % [n + 1, steps[n]])
	errors.append("%s: '%s': stuck: %d reachable states reach neither the goal nor the start; the first: %s; the shortest way there: %s"
			% [PREFIX, _id, stuck, _describe(_decode(codes[witness])), "; ".join(way) if not way.is_empty() else "none (the start)"])


# Appends the moves from `state`, in ruling 5's order, as keys, costs and the step each is.
func _moves(state: PackedInt32Array, out_keys: PackedInt64Array, out_cost: PackedInt32Array, out_via: PackedInt32Array,
		usable: PackedByteArray) -> void:
	out_keys.resize(0)
	out_cost.resize(0)
	out_via.resize(0)
	var at: int = state.size() - 1
	var piece: int = state[at]
	var count: int = _graph.edges_from(piece, _to, _cost, _gates)
	for i: int in count:
		if not _open(state, _gates[i]):
			continue
		var next: PackedInt32Array = state.duplicate()
		_leave(next, piece, _to[i])
		out_keys.append(_encode(next))
		out_cost.append(0)
		out_via.append(0)
	for d: int in _drops.size() / 2:
		if _drops[d * 2] != piece:
			continue
		var next: PackedInt32Array = state.duplicate()
		_leave(next, piece, _drops[d * 2 + 1])
		out_keys.append(_encode(next))
		out_cost.append(1)
		out_via.append(-1 - d)
	var base: int = _var_names.size()
	for e: int in _elem_ids.size():
		if _elem_piece[e] != piece or piece < 0:
			continue
		var pose: StringName = _elem_poses[e][state[base + e]]
		var arrive: StringName = &""
		if _elem_kind[e] == &"lever":
			if pose == PlacePart.REST:
				arrive = LEVER_ON
			elif pose == LEVER_ON and _elem_mode[e] != "latch":
				arrive = PlacePart.REST
		elif _elem_kind[e] == &"plate" and pose == PlacePart.REST:
			arrive = PLATE_DOWN
		var p: int = _elem_poses[e].find(arrive)
		if arrive == &"" or p < 0:
			continue
		usable[e] = 1
		var next: PackedInt32Array = state.duplicate()
		next[base + e] = p
		_fire(next, e, p)
		out_keys.append(_encode(next))
		out_cost.append(1)
		out_via.append(1 + e * 256 + p)


# True when gate `gate` (or none, -1) lets the party through in `state`.
func _open(state: PackedInt32Array, gate: int) -> bool:
	if gate < 0 or gate >= _gate_elem.size():
		return true
	var e: int = _gate_elem[gate]
	if e == -1:
		return true
	if e == -2:
		return false
	return _gate_open[gate][state[_var_names.size() + e]] == 1


# Moves the party in `state` from piece `from` to `to`, letting up each plate held down in `from`.
func _leave(state: PackedInt32Array, from: int, to: int) -> void:
	state[state.size() - 1] = to
	if from == to:
		return
	var base: int = _var_names.size()
	for e: int in _elem_ids.size():
		if _elem_kind[e] == &"plate" and _elem_piece[e] == from and _elem_poses[e][state[base + e]] != PlacePart.REST:
			var rest: int = _elem_poses[e].find(PlacePart.REST)
			state[base + e] = rest
			_fire(state, e, rest)


# Fires element `element` arriving at pose `pose` in `state`: its rules, and the counterweights
# that follow the parts they move.
func _fire(state: PackedInt32Array, element: int, pose: int) -> void:
	var base: int = _var_names.size()
	var events: PackedInt32Array = PackedInt32Array([element, pose])
	var head: int = 0
	while head < events.size():
		if head / 2 >= EVENTS_MAX:
			_fire_fault = true
			return
		var e: int = events[head]
		var p: int = events[head + 1]
		head += 2
		var before: PackedInt32Array = state.slice(0, base)
		for r: int in _rule_elem.size():
			if _rule_elem[r] != e or _rule_pose[r] != p:
				continue
			var holds: bool = true
			var conditions: PackedInt32Array = _rule_if[r]
			for c: int in conditions.size() / 2:
				holds = holds and before[conditions[c * 2]] == conditions[c * 2 + 1]
			if not holds:
				continue
			var sets: PackedInt32Array = _rule_set[r]
			for c: int in sets.size() / 2:
				state[sets[c * 2]] = sets[c * 2 + 1]
			var moves: PackedInt32Array = _rule_move[r]
			for c: int in moves.size() / 2:
				var m: int = moves[c * 2]
				state[base + m] = moves[c * 2 + 1]
				for w: int in _elem_ids.size():
					if _cw_partner[w] == m and _cw_pairs[w].has(moves[c * 2 + 1]):
						var own: int = _cw_pairs[w][moves[c * 2 + 1]]
						if state[base + w] != own:
							state[base + w] = own
							events.append_array([w, own])


# True when every goal setting holds in `state`.
func _holds_goal(state: PackedInt32Array) -> bool:
	for c: int in _goal.size() / 2:
		if state[_goal[c * 2]] != _goal[c * 2 + 1]:
			return false
	return true


# The steps from the start to state `s`: each trigger use or drop, walks implied.
func _path(s: int, parent: PackedInt32Array, via: PackedInt32Array, codes: PackedInt64Array) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	var at: int = s
	while parent[at] >= 0:
		var move: int = via[at]
		var from: PackedInt32Array = _decode(codes[parent[at]])
		var piece: int = from[from.size() - 1]
		if move < 0:
			var d: int = -1 - move
			out.append("drop from piece %d to piece %d" % [_drops[d * 2], _drops[d * 2 + 1]])
		elif move > 0:
			var e: int = (move - 1) / 256
			var p: int = (move - 1) % 256
			out.append("use %s '%s' to '%s' in piece %d" % [_elem_kind[e], _elem_ids[e], _elem_poses[e][p], piece])
		at = parent[at]
	out.reverse()
	return out


# The state in words: variables, element poses, the party's piece.
func _describe(state: PackedInt32Array) -> String:
	var vars: PackedStringArray = PackedStringArray()
	for v: int in _var_names.size():
		vars.append("%s=%s" % [_var_names[v], _var_values[v][state[v]]])
	var poses: PackedStringArray = PackedStringArray()
	for e: int in _elem_ids.size():
		poses.append("%s=%s" % [_elem_ids[e], _elem_poses[e][state[_var_names.size() + e]]])
	return "variables %s; poses %s; party in piece %d" % [", ".join(vars), ", ".join(poses), state[state.size() - 1]]


# The goal in words.
func _describe_goal() -> String:
	var out: PackedStringArray = PackedStringArray()
	for c: int in _goal.size() / 2:
		out.append("%s=%s" % [_var_names[_goal[c * 2]], _var_values[_goal[c * 2]][_goal[c * 2 + 1]]])
	return ", ".join(out)


# The state's key: its digits in mixed radix.
func _encode(state: PackedInt32Array) -> int:
	var key: int = 0
	for i: int in state.size():
		key = key * _radix[i] + state[i]
	return key


# The state of `key`.
func _decode(key: int) -> PackedInt32Array:
	var out: PackedInt32Array = PackedInt32Array()
	out.resize(_radix.size())
	var rest: int = key
	for i: int in range(_radix.size() - 1, -1, -1):
		out[i] = rest % _radix[i]
		rest /= _radix[i]
	return out
