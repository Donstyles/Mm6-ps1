## The think ring (ADR-0010 Decision 13 and its sixth amendment; GDD rule 3): the Active creatures
## in waking order, a cursor at the next to think, and a carried fraction `due`. Each frame adds
## `members x world_step / think_interval` to `due` and hands out `floor(due)` thinks from the
## cursor, so the thinks of one interval spread over its frames and no frame gives more than
## `ceil(members x world_step / think_interval) + 1`. A creature woken joins just behind the
## cursor (it thinks last in the round under way); one that leaves goes, the cursor kept. Members
## are `CreatureActivity`'s entry numbers. Only `CreatureActivity` joins and removes.
##
## Example:
## [codeblock]
## var count: int = ring.take_due(clocks.world_step(), think_interval, _due)
## for index: int in count:
##     work.think(activity.id_at(_due[index]))
## [/codeblock]
class_name ThinkRing
extends RefCounted

## A numerical guard on the summed fraction, as ActivityRules' `TIME_EPSILON`: a `due` within it
## of a whole think gives the think. Not a design value.
const DUE_EPSILON: float = 1e-6

var _members: PackedInt32Array = PackedInt32Array()
var _cursor: int = 0
var _due: float = 0.0


## Adds `entry` just behind the cursor. An entry already in the ring is left where it is.
func join(entry: int) -> void:
	if has(entry):
		return
	if _members.is_empty():
		_members.append(entry)
		_cursor = 0
		return
	_members.insert(_cursor, entry)
	_cursor += 1


## Takes `entry` out, the cursor kept on the creature it was at. An entry not in the ring: nothing.
func leave(entry: int) -> void:
	var at: int = _members.find(entry)
	if at < 0:
		return
	_members.remove_at(at)
	if at < _cursor:
		_cursor -= 1
	if _cursor >= _members.size():
		_cursor = 0
	if _members.is_empty():
		_due = 0.0


## True when `entry` is in the ring.
func has(entry: int) -> bool:
	return _members.has(entry)


## How many creatures are in the ring.
func size() -> int:
	return _members.size()


## The entry at `position` in the ring's own array, from 0 (thinks go from the cursor in waking
## order, which `take_due` follows; this is for listing members).
func entry_at(position: int) -> int:
	return _members[position]


## Adds this frame's share to `due` and writes the entries due a think, from the cursor, into the
## first entries of `out` (grown only when too short); returns how many. An empty ring carries
## nothing over.
func take_due(world_step: float, think_interval: float, out: PackedInt32Array) -> int:
	var count: int = _members.size()
	if count == 0:
		_due = 0.0
		return 0
	_due += count * world_step / think_interval
	var thinks: int = mini(floori(_due + DUE_EPSILON), count)
	_due = maxf(_due - thinks, 0.0)
	if out.size() < thinks:
		out.resize(thinks)
	for index: int in thinks:
		out[index] = _members[_cursor]
		_cursor = (_cursor + 1) % count
	return thinks
