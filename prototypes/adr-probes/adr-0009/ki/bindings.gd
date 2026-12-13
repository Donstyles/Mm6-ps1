# PROTOTYPE - NOT FOR PRODUCTION
## The live bindings: defaults from ActionDefs, then the player's rows (rules 5 to 8).
class_name Bindings extends RefCounted
func _init(defs: Array[ActionDef], host: InputHost, logger: Log) -> void: pass
## Applies the player's checked rows over the defaults; returns the actions marked (Edge Cases).
func apply_saved(rows: Array[Dictionary], marked: Array[StringName]) -> bool: return true
## The action this input drives in this context, or &"".
func action_for(context: StringName, code: int) -> StringName: return &""
func slot(action: StringName, device: InputCode.DeviceKind, index: int, out: Array[int]) -> void: pass
## Rule 7: sets one slot, whole or not at all. codes: one input, a stick, or 2 or 4 buttons.
func set_slot(action: StringName, device: InputCode.DeviceKind, index: int, codes: Array[int], out: RebindResult) -> void: pass
func reset_action(action: StringName) -> void: pass
func reset_device(device: InputCode.DeviceKind) -> void: pass
func reset_all() -> void: pass
## Rows that differ from the defaults, in the saved form (Decision 11).
func saved_rows(out: Array[Dictionary]) -> void: pass
