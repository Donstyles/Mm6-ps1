## A plan-view (x, z) grid over numbered items' rectangles, so a bake step that asks "which items
## could hold this point?" reads one square's short list instead of every item (place pipeline
## story 017: the rule-25 report's per-sample searches over every polygon and every triangle made
## the first real place's bake take minutes).
##
## Items are added in rising number; each square's list keeps that order, so a search that takes
## the first match in item order finds the same item through the index as without it. A rectangle
## is entered in every square it touches, its edges included, so a point on an edge is found.
##
## Example:
## [codeblock]
## var index: PlaceFlatIndex = PlaceFlatIndex.new(4.0)
## index.add(0, Rect2(0, 0, 2, 2))
## index.at(Vector2(1, 1))   # [0]
## [/codeblock]
class_name PlaceFlatIndex
extends RefCounted

var _square: float
var _squares: Dictionary[Vector2i, PackedInt32Array] = {}
var _none: PackedInt32Array = PackedInt32Array()


## An empty index of squares `square` metres on a side.
func _init(square: float) -> void:
	_square = square


## Enters item `item` in every square `rect` (x, z) touches. Add items in rising number.
func add(item: int, rect: Rect2) -> void:
	var lo: Vector2i = Vector2i(floori(rect.position.x / _square), floori(rect.position.y / _square))
	var hi: Vector2i = Vector2i(floori(rect.end.x / _square), floori(rect.end.y / _square))
	for x: int in range(lo.x, hi.x + 1):
		for z: int in range(lo.y, hi.y + 1):
			var key: Vector2i = Vector2i(x, z)
			if not _squares.has(key):
				_squares[key] = PackedInt32Array()
			_squares[key].append(item)


## The items whose rectangles touch the square holding `point` (x, z), in rising number. Read
## only: the list is the index's own.
func at(point: Vector2) -> PackedInt32Array:
	return _squares.get(Vector2i(floori(point.x / _square), floori(point.y / _square)), _none)


## The rectangle (x, z) around `points`, seen from above.
static func plan_rect(points: PackedVector3Array) -> Rect2:
	var rect: Rect2 = Rect2(points[0].x, points[0].z, 0, 0)
	for p: Vector3 in points:
		rect = rect.expand(Vector2(p.x, p.z))
	return rect
