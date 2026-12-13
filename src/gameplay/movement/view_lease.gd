## One borrow of the view (ADR-0017 Decision 3; GDD rule 20; party movement story 013). Holds
## Callables of the keeper only (ADR-0005 Decision 3, rule 4); the keeper alone knows whether it
## is still held, so a forced end needs no write here.
##
## Example:
## [codeblock]
## lease.set_pose(origin, yaw, pitch)   # each f4_stage step while staging
## lease.give_back()                    # the view returns over view_return_time
## [/codeblock]
class_name ViewLease
extends RefCounted

var _mode_id: StringName
var _set_pose: Callable
var _give_back: Callable
var _held: Callable


## Made by the keeper only: `set_pose_call(lease, origin, yaw, pitch)`, `give_back_call(lease)`,
## `held_call(lease) -> bool`.
func _init(mode_id: StringName, set_pose_call: Callable, give_back_call: Callable,
		held_call: Callable) -> void:
	_mode_id = mode_id
	_set_pose = set_pose_call
	_give_back = give_back_call
	_held = held_call


## Sets the borrowed pose. After the lease has ended: ignored, one fault log.
func set_pose(origin: Vector3, yaw: float, pitch: float) -> void:
	_set_pose.call(self, origin, yaw, pitch)


## Ends the lease; the return starts at once. After the lease has ended: ignored.
func give_back() -> void:
	_give_back.call(self)


## False once given back or forced back.
func is_held() -> bool:
	return _held.call(self)


## The staged mode the lease was taken for.
func mode_id() -> StringName:
	return _mode_id
