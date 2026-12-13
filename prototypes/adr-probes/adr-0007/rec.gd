# PROTOTYPE - NOT FOR PRODUCTION
class_name ProbeRec extends RefCounted
## A typed record with read-only properties.
var id: StringName:
	get: return _id
var tell: float:
	get: return _tell
var rank: int:
	get: return _rank
var times: PackedFloat32Array:
	get: return _times
var _id: StringName
var _tell: float
var _rank: int
var _times: PackedFloat32Array
func _init(p_id: StringName, p_tell: float, p_rank: int, p_times: PackedFloat32Array) -> void:
	_id = p_id
	_tell = p_tell
	_rank = p_rank
	_times = p_times
