## Test double for `PartyBodyView` (ADR-0005 Decision 3): answers the body a test set, and emits
## each announcement on a `announce_` call inside one burst (`is_announcing()` true only there).
class_name FixedPartyBodyView
extends PartyBodyView

## What `feet()` answers.
var feet_value: Vector3 = Vector3.ZERO
## What `velocity()` answers.
var velocity_value: Vector3 = Vector3.ZERO
## What `facing()` answers.
var facing_value: float = 0.0
## What `tilt()` answers.
var tilt_value: float = 0.0
## What `where()` answers.
var where_value: CylinderWalker.Where = CylinderWalker.Where.ON_GROUND

var _announcing: bool = false


func is_announcing() -> bool:
	return _announcing


func feet() -> Vector3:
	return feet_value


func velocity() -> Vector3:
	return velocity_value


func facing() -> float:
	return facing_value


func tilt() -> float:
	return tilt_value


func where() -> CylinderWalker.Where:
	return where_value


## Emits `footfall(ground_kind)` in a burst of its own.
func announce_footfall(ground_kind: StringName) -> void:
	_announcing = true
	footfall.emit(ground_kind)
	_announcing = false


## Emits `landed(height, speed)` in a burst of its own.
func announce_landed(height: float, speed: float) -> void:
	_announcing = true
	landed.emit(height, speed)
	_announcing = false


## Emits `returned(cause)` in a burst of its own.
func announce_returned(cause: StringName) -> void:
	_announcing = true
	returned.emit(cause)
	_announcing = false
