## A drawn path in a layout for anything long: a road, a wall, a stream (ADR-0001 Decision 2 and
## Key Interfaces). Its node name is the name `PlaceLayout.line()` takes; the curve's points are
## what the place script reads, in the place's space.
##
## Example: a `PlaceLine` named `road` with three points gives `layout.line(&"road")` three points.
@tool
class_name PlaceLine
extends Path3D
