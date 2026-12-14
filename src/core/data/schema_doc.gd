## Writes a module's `schema.md` text from its `Schema` (ADR-0007 Decision 13). The tool
## `tools/data/write_schema_docs.gd` writes the text to the file; the integration test renders the
## same text in memory and compares, so the document cannot drift from the code.
class_name SchemaDoc
extends RefCounted

const _BAD_NAMES: Array[String] = ["refuse the row", "hold to the range", "report and keep", "refuse the file"]
const _SHAPE_NAMES: Array[String] = ["knobs", "table", "extra rows"]


## Returns the path of the `schema.md` for `schema`: beside the script that declares it.
static func doc_path(schema: Schema) -> String:
	return (schema.get_script() as Script).resource_path.get_base_dir().path_join("schema.md")


## Returns the Markdown for `schema`: each file (id, shape, required, version) and each field
## (kind, range and unit, meaning, owner, registry name, outcome on a bad value). Plain tables,
## the same text every time.
static func render(schema: Schema) -> String:
	var out: String = "# Data schema: %s\n\n" % schema.slug
	out += "Written by `tools/data/write_schema_docs.gd` from `%s`. Do not edit by hand.\n\n" % (schema.get_script() as Script).resource_path.get_file()
	for spec: FileSpec in schema.files:
		out += "## %s\n\n" % spec.file_id
		out += "| File id | Shape | Required | Version |\n| --- | --- | --- | --- |\n"
		out += "| %s | %s | %s | %d |\n\n" % [spec.file_id, _SHAPE_NAMES[spec.shape], "yes" if spec.required else "no", spec.version]
		if spec.shape == FileSpec.Shape.EXTRA_ROWS:
			out += "Rows join the table `%s`, under that table's checks.\n\n" % spec.into_table
			continue
		out += _render_rows(spec.rows, "")
	return out


static func _render_rows(rows: RowSpec, prefix: String) -> String:
	var out: String = ""
	if rows.refuse_file_on_row_fault:
		out += "Any row fault refuses the whole file (`whole_file()`: the file's order is an index).\n\n"
	out += "| Field | Kind | Range and unit | Meaning | Owner | Registry | On a bad value |\n| --- | --- | --- | --- | --- | --- | --- |\n"
	var nested: Array[FieldSpec] = []
	for field: FieldSpec in rows.fields:
		out += "| %s | %s | %s | %s | %s | %s | %s |\n" % [
			_cell(prefix + String(field.key)), _kind(field), _cell(_range(field)), _cell(field.meaning),
			_cell(String(field.owner_gdd)), _cell(String(field.registry_name)),
			"file refused" if rows.refuse_file_on_row_fault else _bad(field),
		]
		if field.rows != null:
			nested.append(field)
	out += "\n"
	for field: FieldSpec in nested:
		out += "Rows of `%s%s`:\n\n" % [prefix, field.key]
		out += _render_rows(field.rows, "%s%s." % [prefix, field.key])
	return out


static func _kind(field: FieldSpec) -> String:
	var name: String = String(FieldSpec.Kind.keys()[field.kind]).to_lower()
	if field.is_nullable:
		name += ", nullable"
	if field.has_default:
		name += ", optional (default %s)" % var_to_str(field.default_value)
	elif field.default_knob != &"":
		name += ", optional (default from %s.%s)" % [field.default_file, field.default_knob]
	return name


static func _range(field: FieldSpec) -> String:
	var text: String = ""
	match field.kind:
		FieldSpec.Kind.WHOLE, FieldSpec.Kind.NUMBER:
			var lo: String = "from %s.%s" % [field.lo_file, field.lo_knob] if field.lo_knob != &"" else _num(field.lo)
			var hi: String = "from %s.%s" % [field.hi_file, field.hi_knob] if field.hi_knob != &"" else _num(field.hi)
			text = "%s to %s" % [lo, hi]
		FieldSpec.Kind.WORD:
			text = "one of " + ", ".join(PackedStringArray(field.words.map(func(w: StringName) -> String: return String(w))))
		FieldSpec.Kind.ONE_OF:
			text = "one of " + ", ".join(PackedStringArray(field.values.map(func(v: Variant) -> String: return str(v))))
		FieldSpec.Kind.TEXT:
			var least: String = _num(field.lo)
			var most: String = "from %s.%s" % [field.hi_file, field.hi_knob] if field.hi_knob != &"" else _num(field.hi)
			text = "%s to %s characters" % [least, most]
		FieldSpec.Kind.REF:
			text = "key of table " + String(field.table_id)
		FieldSpec.Kind.LIST_OF, FieldSpec.Kind.ROWS_OF:
			text = "%d to %d items" % [field.min_count, field.max_count]
	if field.unit != &"":
		text += " " + String(field.unit)
	if not field.excluded.is_empty():
		text += "; not " + ", ".join(PackedStringArray(field.excluded.map(func(w: StringName) -> String: return String(w))))
	return text.strip_edges()


static func _bad(field: FieldSpec) -> String:
	if field.bad < 0:
		return "default for the kind"
	return _BAD_NAMES[field.bad]


static func _num(x: float) -> String:
	if x >= float(Schema.WHOLE_LIMIT):
		return "no limit"
	if x <= -float(Schema.WHOLE_LIMIT):
		return "no limit"
	return String.num(x) if x != floorf(x) else str(int(x))


static func _cell(text: String) -> String:
	return text.replace("|", "/").replace("\n", " ")
