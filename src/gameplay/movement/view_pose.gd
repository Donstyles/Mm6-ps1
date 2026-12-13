## One pose of the view: a point and a facing, no roll (ADR-0017 Key Interfaces). Made here by
## period-rendering story 005 under that epic's lead ruling 14 (the first story needing a base of
## an epic with no stories yet makes it as its record gives it); Movement's own stories own it.
##
## Example:
## [codeblock]
## var pose: ViewPose = ViewPose.new()
## view.shown_pose(pose)
## camera.global_transform = pose.to_transform()
## [/codeblock]
class_name ViewPose
extends RefCounted

## The point, in world metres.
var origin: Vector3
## Radians about world up, in [0, 2 pi). 0 looks along -Z; positive turns left. The body's facing.
var yaw: float
## Radians, positive looks up.
var pitch: float


## The unit vector the pose looks along (the view line's direction).
func forward() -> Vector3:
	return Basis.from_euler(Vector3(pitch, yaw, 0.0)) * Vector3.FORWARD


## The pose as a transform, for the render bridge and the listener.
func to_transform() -> Transform3D:
	return Transform3D(Basis.from_euler(Vector3(pitch, yaw, 0.0)), origin)


## Copies another pose's fields into this one.
func copy_from(other: ViewPose) -> void:
	origin = other.origin
	yaw = other.yaw
	pitch = other.pitch
