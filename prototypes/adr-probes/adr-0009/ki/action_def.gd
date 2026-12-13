# PROTOTYPE - NOT FOR PRODUCTION
## One row of input_actions.json (rules 4 to 7, 19). Sealed after from_row (ADR-0007 Decision 7).
class_name ActionDef extends RefCounted
enum Shape { BUTTON = 0, HELD = 1, PAIR = 2, ONE_AXIS = 3, DIRECTIONS = 4 }
var id: StringName
var shape: ActionDef.Shape
var contexts: Array[StringName]
var name_key: StringName
var essential_keys: bool
var essential_pad: bool
var reserved_keys: Array[int]
var reserved_pad: Array[int]
var keys_1: Array[int]
var keys_2: Array[int]
var pad_1: Array[int]
var pad_2: Array[int]
static func from_row(row: Dictionary) -> ActionDef: return ActionDef.new()
