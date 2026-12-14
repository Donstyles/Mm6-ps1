## The navigation size classes, held in class index order, and which class a body paths with
## (ADR-0010 Decision 12; world queries story 029). Built from `world_nav_classes.json`'s records,
## ADR-0001's `NavClass` (the schema keeps the list rising strictly in radius and height, so the
## first class that fits is the smallest). The figures `class_for` reads are copied at
## construction, so a record changed later does not change an answer. `ServerNavQuery.class_for`
## and `FakeNavQuery` answer through it (stories 030, 031). Not thread-safe; read on the main thread.
##
## Takes the catalog's records as a plain `Array`: the catalog types its arrays on `RefCounted`, and
## `NavClass` is a `Resource`, so `records()` cannot be assigned to an `Array[NavClass]` (a script
## error in 4.7.2). `classes()` gives the typed list.
##
## Example:
##     var classes: NavClasses = NavClasses.new(catalog.records(CollisionSchema.NAV_CLASSES))
##     var index: int = classes.class_for(0.4, 1.8)  # 1, medium: 0.4 is over small's 0.375
class_name NavClasses
extends RefCounted

var _classes: Array[NavClass] = []
var _radii: PackedFloat64Array = PackedFloat64Array()
var _heights: PackedFloat64Array = PackedFloat64Array()


## Holds `records`, every element a `NavClass`, in their order; index i is class i. The list is
## kept read-only. When any element is not a `NavClass` no class is held (`class_for` is -1).
func _init(records: Array) -> void:
	for record: Variant in records:
		var c: NavClass = record as NavClass
		if c == null:
			_classes.clear()
			break
		_classes.append(c)
	_classes.make_read_only()
	_radii.resize(_classes.size())
	_heights.resize(_classes.size())
	for i: int in _classes.size():
		_radii[i] = _classes[i].agent_radius
		_heights[i] = _classes[i].agent_height


## Returns the index of the first class whose radius and height are each at least the body's
## (compared with `<=`), or -1 when none fits. Allocates nothing.
##
## Example: with the four shipped classes, `class_for(0.626, 2.5)` is 2 (large) and
## `class_for(1.51, 1.0)` is -1.
func class_for(radius: float, height: float) -> int:
	for i: int in _radii.size():
		if radius <= _radii[i] and height <= _heights[i]:
			return i
	return -1


## Returns how many classes are held.
func count() -> int:
	return _classes.size()


## Returns the held classes, in class index order, as a read-only list.
##
## Example: `NavClass.same_list(manifest.nav_classes, nav_classes.classes())`.
func classes() -> Array[NavClass]:
	return _classes


## Builds one `NavClass` from a checked, converted row of `world_nav_classes.json`; checks nothing.
## `CollisionSchema` hands it to the catalog as the table's record maker.
##
## Example: `NavClasses.class_from_row({"name": &"small", "agent_radius": 0.375, ...})`.
static func class_from_row(row: Dictionary) -> NavClass:
	var c: NavClass = NavClass.new()
	c.name = StringName(row["name"])
	c.agent_radius = float(row["agent_radius"])
	c.agent_height = float(row["agent_height"])
	c.agent_max_climb = float(row["agent_max_climb"])
	c.agent_max_slope = float(row["agent_max_slope"])
	return c
