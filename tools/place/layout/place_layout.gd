## Reads a place's layout scene for the bake: the bake's only way into a layout (ADR-0001
## Decision 2 and Key Interfaces). It copies what the place script may ask for (marks, lines,
## knobs, the place's name and seed) when it is made and never writes the file.
##
## Every position is in the place's space: the layout root's own frame, its transform left out,
## so a mark under a folder node is moved by the folder.
##
## A question that cannot be answered (a missing anchor, line or knob, a knob outside its range,
## an id asked of a mark with none, a note asked for as an anchor) answers a neutral value and adds
## one line to `errors()` naming the mark or knob; the bake fails when `errors()` is not empty.
## A fault asked twice is listed once.
##
## Example:
## ```
## var layout := PlaceLayout.read("res://assets/places/gate_court/layout.tscn")
## var foot := layout.anchor(&"gate_foot")
## if not layout.errors().is_empty(): ...
## ```
class_name PlaceLayout
extends RefCounted

## The layout root's script. Loaded by path in `from_root`, not named by class: `PlaceLayoutRoot`
## runs the bake, which reads this class, so naming it here made a class-name loop (story 084).
const ROOT_SCRIPT_PATH: String = "res://tools/place/layout/place_layout_root.gd"

## One mark as read: what the script may ask of it.
class MarkRow:
	extends RefCounted
	## The mark's node name.
	var name: StringName = &""
	## Its path under the root, for messages.
	var path: String = ""
	## Its role.
	var role: PlaceMark.Role = PlaceMark.Role.PLACEMENT
	## Its id, `""` when none.
	var id: String = ""
	## Its kind.
	var kind: StringName = &""
	## A deep copy of its settings.
	var settings: Dictionary = {}
	## Its note.
	var note: String = ""
	## True when the bake sets it on the ground.
	var snap: bool = false
	## Where it stands, in the place's space.
	var transform: Transform3D = Transform3D.IDENTITY
	## A deep copy of its node metadata, keys starting `_` (the editor's own) left out: a terrain
	## shape's settings (story 023; ADR-0001 amendment b).
	var meta: Dictionary = {}

var _source: String = ""
var _place_name: StringName = &""
var _place_seed: int = 0
var _root_meta: Dictionary = {}
var _marks: Array[MarkRow] = []
var _mark_index: Dictionary[StringName, int] = {}
var _lines: Dictionary[StringName, PackedVector3Array] = {}
var _line_meta: Dictionary[StringName, Dictionary] = {}
var _knobs: Dictionary[StringName, PlaceKnob] = {}
var _asked_ids: Array[StringName] = []
var _errors: PackedStringArray = PackedStringArray()


## Reads the layout scene at `path`. Always returns a layout; a file that is missing or whose root
## is not a `PlaceLayoutRoot` gives one line in `errors()`. The file is only loaded, never saved.
static func read(path: String) -> PlaceLayout:
	if not ResourceLoader.exists(path, "PackedScene"):
		var none: PlaceLayout = new()
		none._source = path
		none._fail("no layout at %s" % path)
		return none
	var pack: PackedScene = ResourceLoader.load(path, "PackedScene",
			ResourceLoader.CACHE_MODE_IGNORE) as PackedScene
	var root: Node = pack.instantiate() if pack != null else null
	var layout: PlaceLayout = from_root(root, path)
	if root != null:
		root.free()
	return layout


## Reads a layout from a root already made (a test's, or the editor's open scene). Only nodes the
## root owns are read, so preview nodes are never seen. `source` names the layout in messages.
static func from_root(root: Node, source: String) -> PlaceLayout:
	var layout: PlaceLayout = new()
	layout._source = source
	if root == null or not is_instance_of(root, load(ROOT_SCRIPT_PATH)):
		layout._fail("the root is not a PlaceLayoutRoot")
		return layout
	var top: Node3D = root as Node3D
	layout._place_name = top.get(&"place_name")
	layout._place_seed = top.get(&"place_seed")
	layout._root_meta = _meta_of(top)
	var root_knobs: Array[PlaceKnob] = top.get(&"knobs")
	for knob: PlaceKnob in root_knobs:
		if knob == null:
			layout._fail("an empty knob slot on the root")
		elif layout._knobs.has(knob.name):
			layout._fail("two knobs named '%s'" % knob.name)
		else:
			layout._knobs[knob.name] = knob.duplicate() as PlaceKnob
	layout._walk(top)
	return layout


## Returns the place's name as the root gives it.
func place_name() -> StringName:
	return _place_name


## Returns the place's seed as the root gives it.
func place_seed() -> int:
	return _place_seed


## Returns a copy of the root's node metadata, keys starting `_` left out: the place's own
## settings, such as `haze_preset` (place pipeline story 037).
func root_meta() -> Dictionary:
	return _root_meta.duplicate(true)


## Returns where the mark named `mark_name` stands, as the owner left it. An anchor or a
## placement; a note or a missing mark fails by name and answers the identity.
func anchor(mark_name: StringName) -> Transform3D:
	var row: MarkRow = _mark(&"anchor", mark_name)
	if row == null:
		return Transform3D.IDENTITY
	if row.role == PlaceMark.Role.NOTE:
		_fail("anchor '%s' is a note, which places nothing" % mark_name)
		return Transform3D.IDENTITY
	return row.transform


## Returns the points of the line named `line_name`, in the place's space; a missing line fails
## by name and answers no points.
func line(line_name: StringName) -> PackedVector3Array:
	if not _lines.has(line_name):
		_fail("line '%s': no line by that name" % line_name)
		return PackedVector3Array()
	return _lines[line_name].duplicate()


## Returns the names of every line, in the scene's order.
func line_names() -> Array[StringName]:
	var names: Array[StringName] = []
	for line_name: StringName in _lines:
		names.append(line_name)
	return names


## Returns a copy of the node metadata of the line named `line_name`, keys starting `_` left out:
## a terrain shape's settings (story 023; ADR-0001 amendment b). A missing line fails by name and
## answers `{}`.
func line_meta(line_name: StringName) -> Dictionary:
	if not _lines.has(line_name):
		_fail("line_meta '%s': no line by that name" % line_name)
		return {}
	return _line_meta[line_name].duplicate(true)


## Returns the knob named `knob_name`. A missing knob fails by name and answers 0; a knob outside
## its min and max fails by name and still answers its value.
func knob(knob_name: StringName) -> float:
	if not _knobs.has(knob_name):
		_fail("knob '%s': no knob by that name" % knob_name)
		return 0.0
	var row: PlaceKnob = _knobs[knob_name]
	if row.value < row.min_value or row.value > row.max_value:
		_fail("knob '%s' is %s, outside %s to %s" % [knob_name, _num(row.value),
				_num(row.min_value), _num(row.max_value)])
	return row.value


## Returns true when the layout has a knob named `knob_name`: for a knob a place may leave out
## (story 094, the place's own sun figures). Asking fails nothing.
func has_knob(knob_name: StringName) -> bool:
	return _knobs.has(knob_name)


## Returns the id of the mark named `mark_name`; a missing mark or a mark with no id fails by
## name and answers `""`. Every mark asked for is listed by `asked_ids()` (story 005's check).
func mark_id(mark_name: StringName) -> String:
	if not _asked_ids.has(mark_name):
		_asked_ids.append(mark_name)
	var row: MarkRow = _mark(&"mark_id", mark_name)
	if row == null:
		return ""
	if row.id.is_empty():
		_fail("mark_id '%s': the mark has no id" % mark_name)
	return row.id


## Returns every placement in the scene's order, unsnapped, as the owner left it; `data` is a
## copy of the mark's settings.
func placements() -> Array[PlacementInfo]:
	var out: Array[PlacementInfo] = []
	for row: MarkRow in _marks:
		if row.role != PlaceMark.Role.PLACEMENT:
			continue
		var info: PlacementInfo = PlacementInfo.new()
		info.id = row.id
		info.kind = row.kind
		info.transform = row.transform
		info.data = row.settings.duplicate(true)
		info.arrival = row.kind == &"arrival"
		out.append(info)
	return out


## Returns every note mark in the scene's order, with its words.
func notes() -> Array[PlaceNote]:
	var out: Array[PlaceNote] = []
	for row: MarkRow in _marks:
		if row.role != PlaceMark.Role.NOTE:
			continue
		var note: PlaceNote = PlaceNote.new()
		note.name = row.name
		note.transform = row.transform
		note.text = row.note
		out.append(note)
	return out


## Returns a copy of every mark as read, in the scene's order (the id check and snapping read it).
func marks() -> Array[MarkRow]:
	return _marks.duplicate()


## Returns the names of the marks `mark_id()` was asked for, in first-asked order.
func asked_ids() -> Array[StringName]:
	return _asked_ids.duplicate()


## Returns one line for each fault found so far, each starting with the layout's path.
func errors() -> PackedStringArray:
	return _errors.duplicate()


func _mark(question: StringName, mark_name: StringName) -> MarkRow:
	if not _mark_index.has(mark_name):
		_fail("%s '%s': no mark by that name" % [question, mark_name])
		return null
	return _marks[_mark_index[mark_name]]


func _walk(root: Node3D) -> void:
	var seen_lines: Dictionary[StringName, String] = {}
	var stack: Array[Node] = [root]
	var order: Array[Node] = []
	while not stack.is_empty():
		var node: Node = stack.pop_back()
		if node != root:
			order.append(node)
		var children: Array[Node] = node.get_children()
		for i: int in range(children.size() - 1, -1, -1):
			if children[i].owner == root:
				stack.append(children[i])
	for node: Node in order:
		var path: String = String(root.get_path_to(node))
		if node is PlaceMark:
			var mark: PlaceMark = node as PlaceMark
			if _mark_index.has(mark.name):
				_fail("two marks named '%s' (%s and %s)" % [mark.name,
						_marks[_mark_index[mark.name]].path, path])
				continue
			var row: MarkRow = MarkRow.new()
			row.name = mark.name
			row.path = path
			row.role = mark.role
			row.id = mark.id
			row.kind = mark.kind
			row.settings = mark.settings.duplicate(true)
			row.note = mark.note
			row.snap = mark.snap
			row.transform = _in_place(root, mark)
			row.meta = _meta_of(mark)
			_mark_index[mark.name] = _marks.size()
			_marks.append(row)
		elif node is PlaceLine:
			var drawn: PlaceLine = node as PlaceLine
			if seen_lines.has(drawn.name):
				_fail("two lines named '%s' (%s and %s)" % [drawn.name, seen_lines[drawn.name], path])
				continue
			seen_lines[drawn.name] = path
			if drawn.curve == null:
				_fail("line '%s' (%s) has no curve" % [drawn.name, path])
				continue
			var frame: Transform3D = _in_place(root, drawn)
			var points: PackedVector3Array = PackedVector3Array()
			for i: int in drawn.curve.point_count:
				points.append(frame * drawn.curve.get_point_position(i))
			_lines[drawn.name] = points
			_line_meta[drawn.name] = _meta_of(drawn)


## A deep copy of the node's metadata, keys starting `_` (the editor's own) left out.
static func _meta_of(node: Node) -> Dictionary:
	var meta: Dictionary = {}
	for key: StringName in node.get_meta_list():
		if not String(key).begins_with("_"):
			meta[String(key)] = node.get_meta(key)
	return meta.duplicate(true)


## The node's transform in the root's own frame (the root's transform left out).
static func _in_place(root: Node, node: Node3D) -> Transform3D:
	var frame: Transform3D = Transform3D.IDENTITY
	var at: Node = node
	while at != null and at != root:
		if at is Node3D:
			frame = (at as Node3D).transform * frame
		at = at.get_parent()
	return frame


## A number as the report writes it: `1.5`, and `2` for 2.0.
static func _num(value: float) -> String:
	return str(int(value)) if value == floorf(value) and absf(value) < 1e15 else str(value)


func _fail(what: String) -> void:
	var line_text: String = "%s: %s" % [_source, what]
	if not _errors.has(line_text):
		_errors.append(line_text)
