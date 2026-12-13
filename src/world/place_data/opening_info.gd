## One opening between two rooms, or a room and the open air (ADR-0001 Decision 12): a rectangle
## with centre `centre`, unit `normal` into `room_a`, unit axes `axis_u` and `axis_v` in its plane
## and half-sizes `half_u` and `half_v`.
##
## Example: a point p is in the opening's plane when `(p - centre).dot(normal)` is 0.
class_name OpeningInfo
extends Resource

## The room the normal points into, a room number.
@export var room_a: int = -1
## The room on the other side, a room number.
@export var room_b: int = -1
## The rectangle's centre.
@export var centre: Vector3 = Vector3.ZERO
## The unit normal, into `room_a`.
@export var normal: Vector3 = Vector3.ZERO
## The first unit axis in the rectangle's plane.
@export var axis_u: Vector3 = Vector3.ZERO
## The second unit axis in the rectangle's plane.
@export var axis_v: Vector3 = Vector3.ZERO
## Half the rectangle's size along `axis_u`.
@export var half_u: float = 0.0
## Half the rectangle's size along `axis_v`.
@export var half_v: float = 0.0
## The placement id of the part that closes the opening, or "".
@export var door: String = ""
