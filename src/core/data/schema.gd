## Declares one module's data files and what each field means (ADR-0007 Decision 2). A subclass
## builds its files in `_init` with `knobs_file`, `table_file` and `extra_rows_file`.
class_name Schema
extends RefCounted

## What a bad value does (ADR-0007 Decision 5).
enum Bad { REFUSE_ROW, CLAMP, REPORT, REFUSE_FILE }

## "No limit" for `whole` and `number`: plus or minus this (Decision 5, case c).
const WHOLE_LIMIT: int = 9007199254740991

## The module's slug: the first part of every file id and the folder under `assets/data/`.
var slug: StringName
## Every file declared, in declaration order.
var files: Array[FileSpec] = []
## Cross-file checks, each `func(view: DataView, out: CheckSink) -> void`.
var across: Array[Callable] = []


## Builds a schema for the module `slug`.
func _init(module_slug: StringName) -> void:
	slug = module_slug


## Declares a knobs file `{"schema": n, "knobs": {...}}` and returns its spec.
func knobs_file(file_id: StringName, version: int, required: bool, knobs: RowSpec, record_maker: Callable) -> FileSpec:
	return _declare(FileSpec.Shape.KNOBS, file_id, version, required, knobs, record_maker, &"")


## Declares a table file `{"schema": n, "rows": [...]}` and returns its spec. The table's id is
## the file id.
func table_file(file_id: StringName, version: int, required: bool, rows: RowSpec, record_maker: Callable) -> FileSpec:
	return _declare(FileSpec.Shape.TABLE, file_id, version, required, rows, record_maker, &"")


## Declares rows for another module's table `into_table`, checked by that table's `RowSpec`.
func extra_rows_file(file_id: StringName, version: int, required: bool, into_table: StringName) -> FileSpec:
	return _declare(FileSpec.Shape.EXTRA_ROWS, file_id, version, required, null, Callable(), into_table)


## Adds a check run after every file is read: `func(view: DataView, out: CheckSink) -> void`.
func check_across(check: Callable) -> void:
	across.append(check)


func _declare(shape: FileSpec.Shape, file_id: StringName, version: int, required: bool, rows: RowSpec, maker: Callable, into_table: StringName) -> FileSpec:
	var spec: FileSpec = FileSpec.new()
	spec.shape = shape
	spec.file_id = file_id
	spec.version = version
	spec.required = required
	spec.rows = rows
	spec.record_maker = maker
	spec.into_table = into_table
	spec.slug = slug
	files.append(spec)
	return spec


## Returns what is wrong with this schema's declarations, one line each; empty when sound.
## Tests read it; the catalog never runs it at Boot (ADR-0007 Validation 9). `others` are the
## schemas whose tables this one's references name.
func faults(others: Array[Schema] = []) -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	var all: Array[Schema] = [self]
	all.append_array(others)
	var edges: Dictionary = {}  # "file|knob" -> Array of "file|knob" it reads
	for spec: FileSpec in files:
		if not String(spec.file_id).begins_with("%s_" % slug):
			found.append("%s: file id must begin with \"%s_\"" % [spec.file_id, slug])
		if spec.shape == FileSpec.Shape.EXTRA_ROWS:
			continue
		_check_fields(spec, spec.rows, all, edges, found, String(spec.file_id))
	for node: String in edges:
		if _reaches(node, node, edges, {}):
			found.append("knob limits form a cycle through %s" % node)
	return found


func _check_fields(spec: FileSpec, rows: RowSpec, all: Array[Schema], edges: Dictionary, found: PackedStringArray, where: String) -> void:
	for field: FieldSpec in rows.fields:
		var name: String = "%s.%s" % [where, field.key]
		match field.kind:
			FieldSpec.Kind.ONE_OF:
				if not _one_of_sound(field.values):
					found.append("%s: one_of list mixes kinds or is empty" % name)
			FieldSpec.Kind.REF:
				var key_kind: Variant = _table_key_kind(field.table_id, all)
				if key_kind != null and key_kind != FieldSpec.Kind.IDENT and key_kind != FieldSpec.Kind.DOTTED_KEY:
					found.append("%s: ref names a table whose key is not an ident or dotted_key" % name)
			FieldSpec.Kind.LIST_OF:
				if field.item == null:
					found.append("%s: list_of has no item" % name)
			FieldSpec.Kind.OBJECT, FieldSpec.Kind.ROWS_OF:
				_check_fields(spec, field.rows, all, edges, found, name)
		if field.is_nullable and (field.kind == FieldSpec.Kind.OBJECT or field.kind == FieldSpec.Kind.LIST_OF or field.kind == FieldSpec.Kind.ROWS_OF):
			found.append("%s: nullable is for single values; an object, list_of or rows_of cannot be null" % name)
		if (field.kind == FieldSpec.Kind.WHOLE or field.kind == FieldSpec.Kind.NUMBER) and field.lo > field.hi:
			found.append("%s: lower limit above upper limit" % name)
		if spec.shape == FileSpec.Shape.KNOBS and where == String(spec.file_id):
			if not spec.required and not field.has_default and field.default_knob == &"" and not field.is_nullable:
				found.append("%s: optional knobs file field has no default" % name)
			var node: String = "%s|%s" % [spec.file_id, field.key]
			var reads: Array = []
			for pair: Array in [[field.lo_file, field.lo_knob], [field.hi_file, field.hi_knob], [field.default_file, field.default_knob]]:
				if pair[1] != &"":
					reads.append("%s|%s" % [pair[0], pair[1]])
			edges[node] = reads


func _one_of_sound(values: Array) -> bool:
	if values.is_empty():
		return false
	var all_whole: bool = true
	for value: Variant in values:
		var is_whole: bool = (typeof(value) == TYPE_INT) or (typeof(value) == TYPE_FLOAT and value == floorf(value))
		if not is_whole:
			all_whole = false
	if all_whole:
		return true
	for value: Variant in values:
		if typeof(value) != typeof(values[0]):
			return false
	return true


# Returns the kind of the first key field of the table `table_id`, or null when not found.
func _table_key_kind(table_id: StringName, all: Array[Schema]) -> Variant:
	for schema: Schema in all:
		for spec: FileSpec in schema.files:
			if spec.shape == FileSpec.Shape.TABLE and spec.file_id == table_id:
				var key_field: FieldSpec = spec.rows.field_named(spec.rows.key_fields[0])
				return null if key_field == null else key_field.kind
	return null


func _reaches(from: String, target: String, edges: Dictionary, seen: Dictionary) -> bool:
	for next: String in edges.get(from, []):
		if next == target:
			return true
		if not seen.has(next):
			seen[next] = true
			if _reaches(next, target, edges, seen):
				return true
	return false
