## `RouteGates` set by hand (place pipeline story 069): each part's way opened or closed by the test,
## and the serial rising by one on every open or close and never otherwise (a part set to what it
## already is changes nothing). A part never set is shut. No file, no engine call.
##
## Example:
## [codeblock]
## var gates: FakeRouteGates = FakeRouteGates.new()
## gates.set_open(&"gate_court/gate/main", true)   # serial() is now 1
## [/codeblock]
class_name FakeRouteGates
extends RouteGates

var _open: Dictionary[StringName, bool] = {}
var _serial: int = 0


## Opens or closes the way through `part_id`. The serial rises by one when the way changes.
func set_open(part_id: StringName, open: bool) -> void:
	if _open.get(part_id, false) == open:
		return
	_open[part_id] = open
	_serial += 1


## True while `part_id`'s way is open; false for a part never set.
func is_open(part_id: StringName) -> bool:
	return _open.get(part_id, false)


## The count of opens and closes so far.
func serial() -> int:
	return _serial
