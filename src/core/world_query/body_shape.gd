## One body's upright cylinder as last given to `MoverRegistry.set_body` (ADR-0010 Decision 8):
## caller-owned and reused, every field typed, written whole by `MoverRegistry.body_shape`. A
## copy: moving the body later does not change an answer already given. With no body every field
## is zero.
##
## Not thread-safe: read and written on the main thread only, as the registry is.
##
## Usage:
## [codeblock]
## var shape: BodyShape = BodyShape.new()  # held by the caller and reused
## if registry.body_shape(id, shape):
##     var middle: Vector3 = shape.feet + Vector3.UP * shape.height * 0.5
## [/codeblock]
class_name BodyShape
extends RefCounted

## The middle of the cylinder's bottom.
var feet: Vector3 = Vector3.ZERO
## The cylinder's radius, metres, 0 or more.
var radius: float = 0.0
## The cylinder's height above `feet`, metres, 0 or more.
var height: float = 0.0
