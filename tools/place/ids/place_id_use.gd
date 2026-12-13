## One id counted as present in a place: a mark's or a part's (ADR-0001 Decision 9). The id check
## (`PlaceIdList.check`) reads a list of them; `source` names the mark or part in its messages.
##
## Example: `PlaceIdUse.from_layout(layout)` for the marks, `PlaceIdUse.from_parts(builder.parts())`
## for the parts.
class_name PlaceIdUse
extends RefCounted

## Who carries the id, as messages name it: `"mark 'old_well'"` or `"part 'gorge/lift/east'"`.
var source: String = ""
## The id, `""` when the mark has none.
var id: String = ""
## The kind it is used as.
var kind: StringName = &""
## True when the mark must carry an id: every placement, and every anchor `mark_id()` was asked of.
var needs_id: bool = false


## Returns the layout's marks that count: every placement, every anchor `mark_id()` was asked of,
## and any other mark that carries an id. Read after the place script has run, so the asked
## anchors are known.
static func from_layout(layout: PlaceLayout) -> Array[PlaceIdUse]:
	var asked: Array[StringName] = layout.asked_ids()
	var out: Array[PlaceIdUse] = []
	for row: PlaceLayout.MarkRow in layout.marks():
		var needs: bool = row.role == PlaceMark.Role.PLACEMENT or asked.has(row.name)
		if not needs and row.id.is_empty():
			continue
		var use: PlaceIdUse = PlaceIdUse.new()
		use.source = "mark '%s'" % row.name
		use.id = row.id
		use.kind = row.kind
		use.needs_id = needs
		out.append(use)
	return out


## Returns one use for each part, in the builder's order. A part always needs its id.
static func from_parts(parts: Array[PlacePart]) -> Array[PlaceIdUse]:
	var out: Array[PlaceIdUse] = []
	for i: int in parts.size():
		var use: PlaceIdUse = PlaceIdUse.new()
		use.id = String(parts[i].id)
		use.source = "part '%s'" % use.id if not use.id.is_empty() else "part #%d" % (i + 1)
		use.kind = parts[i].kind
		use.needs_id = true
		out.append(use)
	return out
