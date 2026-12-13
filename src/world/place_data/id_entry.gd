## One id of a place (ADR-0001 Decision 9): a line of `ids.txt` in `PlaceManifest.id_list`, or a
## mark's or part's id counted as present in `PlaceManifest.ids_present`.
##
## Example: `entry.id = "gate_court/door/east"; entry.status = &"live"; entry.kind = &"door"`.
class_name IdEntry
extends Resource

## The placement id, `<place_name>/...`, never containing `#`.
@export var id: String = ""
## `&"live"` or `&"retired"` in `id_list`; `&""` in `ids_present`.
@export var status: StringName = &""
## The lasting-thing kind listed for the id.
@export var kind: StringName = &""
