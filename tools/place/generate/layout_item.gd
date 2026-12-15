## One thing a layout generator wants in a layout: a mark, a line or a knob (place pipeline story
## 056, lead ruling 2). A generator makes a list of these from a seed and hands it to
## `PlaceLayoutWriter.write`, which adds the ones the layout does not have.
##
## The `name` is what an item is matched by (ruling 4), so a generator makes it from the seed and
## the item's role in the place (`well_north`, `road_main`), never from a count that shifts when an
## earlier item is deleted.
##
## Example: `PlaceLayoutItem.mark(&"well_north", PlaceMark.Role.PLACEMENT, &"well", at)`.
class_name PlaceLayoutItem
extends RefCounted

## What the item is.
enum What { MARK, LINE, KNOB }

## What the item is.
var what: What = What.MARK
## The node name of a mark or a line, or a knob's name: lower-case `a-z`, `0-9` and `_`.
var name: StringName = &""
## A mark's role.
var role: PlaceMark.Role = PlaceMark.Role.PLACEMENT
## A mark's kind.
var kind: StringName = &""
## Where a mark stands, in the place's space.
var transform: Transform3D = Transform3D.IDENTITY
## A mark's settings, plain values only.
var settings: Dictionary = {}
## Words added after `generated` in a mark's note; `""` for none.
var words: String = ""
## True when a mark carries a placement id: always for a placement, and for an anchor the place
## script asks `mark_id()` of.
var needs_id: bool = false
## A line's points, in the place's space.
var points: PackedVector3Array = PackedVector3Array()
## A knob's value.
var value: float = 0.0
## A knob's least value.
var min_value: float = 0.0
## A knob's most value.
var max_value: float = 1.0


## Returns a wanted mark. A placement always carries an id; an anchor carries one when
## `with_id` is true; a note never does.
static func mark(mark_name: StringName, mark_role: PlaceMark.Role, mark_kind: StringName,
		at: Transform3D, mark_settings: Dictionary = {}, with_id: bool = false) -> PlaceLayoutItem:
	var item: PlaceLayoutItem = new()
	item.what = What.MARK
	item.name = mark_name
	item.role = mark_role
	item.kind = mark_kind
	item.transform = at
	item.settings = mark_settings.duplicate(true)
	item.needs_id = mark_role == PlaceMark.Role.PLACEMENT or (with_id and mark_role == PlaceMark.Role.ANCHOR)
	return item


## Returns a wanted line through `line_points`.
static func line(line_name: StringName, line_points: PackedVector3Array) -> PlaceLayoutItem:
	var item: PlaceLayoutItem = new()
	item.what = What.LINE
	item.name = line_name
	item.points = line_points.duplicate()
	return item


## Returns a wanted knob of `knob_value` between `least` and `most`.
static func knob(knob_name: StringName, knob_value: float, least: float, most: float) -> PlaceLayoutItem:
	var item: PlaceLayoutItem = new()
	item.what = What.KNOB
	item.name = knob_name
	item.value = knob_value
	item.min_value = least
	item.max_value = most
	return item
