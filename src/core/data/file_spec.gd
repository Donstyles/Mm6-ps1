## One data file a `Schema` declares: its id, version, whether it is required, its fields and the
## `Callable` that builds its record (ADR-0007 Decision 2). Built by `Schema`, read by the catalog.
class_name FileSpec
extends RefCounted

## What shape the file has.
enum Shape { KNOBS, TABLE, EXTRA_ROWS }

## The file name without `.json`; begins with the declaring schema's slug and `_`.
var file_id: StringName
## The `schema` number the loader reads.
var version: int
## True when a problem with the file stops Boot.
var required: bool
## KNOBS, TABLE or EXTRA_ROWS.
var shape: Shape
## The checks for the knobs or the rows. Null for an extra rows file (the table's own are used).
var rows: RowSpec
## `func(row: Dictionary) -> RefCounted`, builds the sealed record from a checked row.
var record_maker: Callable
## For an extra rows file: the table id its rows join.
var into_table: StringName
## The slug of the schema that declared this file.
var slug: StringName


## Returns the path of the file under `root`.
func path_under(root: String) -> String:
	return "%s/%s/%s.json" % [root.trim_suffix("/"), slug, file_id]
