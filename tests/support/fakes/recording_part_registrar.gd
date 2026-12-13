## Test double for `PartRegistrar` (ADR-0010 Decision 6, Key Interfaces): records every
## `add_part` and `remove_part` in order and holds the parts entered, so a test sees that World
## structure's loader and `LoadedPlace.free_all` went through the registrar. It makes and frees no
## body. When handed an order log, it appends its calls there too, so one list shows the ledger's
## frees and the registrar's removals in the order they happened.
##
## Usage:
## [codeblock]
## var order: Array[String] = []
## var parts: RecordingPartRegistrar = RecordingPartRegistrar.new(order)
## ledger.record_free_order(order)
## ledger.free_all(cells, parts)
## parts.calls   # ["remove_part crate"]
## [/codeblock]
class_name RecordingPartRegistrar
extends PartRegistrar

## Every call, in order: `"add_part <id>"` or `"remove_part <id>"`.
var calls: Array[String] = []
## The parts entered and not removed: id to body.
var bodies: Dictionary[StringName, RID] = {}
## The transform each part was entered at: id to transform.
var xforms: Dictionary[StringName, Transform3D] = {}
## The box each part was entered with: id to box (empty when none was given).
var boxes: Dictionary[StringName, AABB] = {}

var _order: Array[String] = []


## `order`, when given, receives a copy of every call line, shared with other recorders.
func _init(order: Array[String] = []) -> void:
	_order = order


## Records the call and holds the part.
func add_part(part_id: StringName, body: RID, xform: Transform3D,
		local_box: AABB = AABB()) -> void:
	_record("add_part %s" % part_id)
	bodies[part_id] = body
	xforms[part_id] = xform
	boxes[part_id] = local_box


## Records the call and lets the part go.
func remove_part(part_id: StringName) -> void:
	_record("remove_part %s" % part_id)
	bodies.erase(part_id)
	xforms.erase(part_id)
	boxes.erase(part_id)


func _record(line: String) -> void:
	calls.append(line)
	_order.append(line)
