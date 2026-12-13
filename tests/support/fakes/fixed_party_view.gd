## Test double for `PartyViewSource` (and so `EyePoseSource`; ADR-0017 Key Interfaces): one fixed
## pose served as both the eye pose and the shown pose, at the eyes, and a fixed `fov_deg`.
class_name FixedPartyView
extends PartyViewSource

## The pose served as both the eye pose and the shown pose.
var pose: ViewPose = ViewPose.new()
## What `fov_deg()` answers; -1.0 stands for "before any options".
var fov: float
## What `return_fade_amount()` answers; 0.0 is no return.
var fade: float = 0.0


## A view at `origin` looking along `yaw` and `pitch` (radians), `fov_degrees` high.
func _init(origin: Vector3 = Vector3.ZERO, yaw: float = 0.0, pitch: float = 0.0, fov_degrees: float = 60.0) -> void:
	pose.origin = origin
	pose.yaw = yaw
	pose.pitch = pitch
	fov = fov_degrees


## Copies the fixed pose into `out`.
func eye_pose(out: ViewPose) -> void:
	out.copy_from(pose)


## Copies the fixed pose into `out`.
func shown_pose(out: ViewPose) -> void:
	out.copy_from(pose)


## Always at the eyes.
func at_eyes() -> bool:
	return true


## The fixed field of view.
func fov_deg() -> float:
	return fov


## The fixed return fade.
func return_fade_amount() -> float:
	return fade
