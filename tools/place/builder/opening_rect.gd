## The rectangle of an opening a place script declares (ADR-0001 Key Interfaces and Decision 12):
## centre, unit normal into `room_a`, unit axes in its plane and half-sizes. `PlaceBuilder.opening`
## refuses one whose normal and axes are not unit and at right angles within 1e-4.
##
## Example:
## `var rect := OpeningRect.new(); rect.centre = gate; rect.normal = Vector3.BACK; ...`
class_name OpeningRect
extends RefCounted

## The rectangle's centre.
var centre: Vector3 = Vector3.ZERO
## The unit normal, pointing into `room_a`.
var normal: Vector3 = Vector3.ZERO
## The first unit axis in the plane.
var axis_u: Vector3 = Vector3.ZERO
## The second unit axis in the plane.
var axis_v: Vector3 = Vector3.ZERO
## Half the size along `axis_u`.
var half_u: float = 0.0
## Half the size along `axis_v`.
var half_v: float = 0.0
