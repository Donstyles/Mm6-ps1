## One id counted as present in a place: a mark's, a part's or a puzzle's (ADR-0001 Decision 9;
## a puzzle's, place pipeline story 052). The id check
## (`PlaceIdList.check`) reads a list of them; `source` names the mark or part in its messages.
##
## Example: `PlaceIdList.uses_from_layout(layout)` for the marks,
## `PlaceIdList.uses_from_parts(builder.parts())` for the parts.
##
## Data only (story 084): the two readers that make a list of uses live in `PlaceIdList`. Here they
## typed their lists `Array[PlaceIdUse]`, a script naming its own class in a typed array, which
## left this script and the layout scripts in use at exit when a later suite ran (tests/README.md,
## leak traps).
class_name PlaceIdUse
extends RefCounted

## Who carries the id, as messages name it: `"mark 'old_well'"`, `"part 'gorge/lift/east'"` or
## `"puzzle 'gorge/puzzle/sluice'"`.
var source: String = ""
## The id, `""` when the mark has none.
var id: String = ""
## The kind it is used as.
var kind: StringName = &""
## True when the mark must carry an id: every placement, and every anchor `mark_id()` was asked of.
var needs_id: bool = false

