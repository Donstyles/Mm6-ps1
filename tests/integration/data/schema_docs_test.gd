## Story 017: each module's schema.md is written from its Schema, and a test fails when one
## differs (ADR-0007 Decision 13, Validation 14).
##
## Renders each real schema in memory with `SchemaDoc.render` (the function the tool uses) and
## compares it with the committed `schema.md`. It never writes a file.
extends "res://tests/support/test_case.gd"


func _read(path: String) -> String:
	if not FileAccess.file_exists(path):
		return ""
	return FileAccess.get_file_as_string(path)


func test_every_committed_schema_md_matches_what_the_tool_writes() -> void:
	var schemas: Array[Schema] = RealSchemas.all()

	assert_ge(schemas.size(), 1, "at least the core schema is found")
	for schema: Schema in schemas:
		var path: String = SchemaDoc.doc_path(schema)
		assert_eq(_read(path), SchemaDoc.render(schema), "module %s: %s differs from the schema; run tools/data/write_schema_docs.gd" % [schema.slug, path])


func test_a_doc_edited_by_hand_would_differ_from_the_render() -> void:
	var schema: Schema = RealSchemas.all()[0]
	var rendered: String = SchemaDoc.render(schema)

	assert_ne(rendered + "hand edit\n", rendered)
	assert_ne(rendered.replace("|", "!"), rendered)


func test_a_field_added_without_rerunning_the_tool_changes_the_render() -> void:
	var schema: Schema = CoreSchema.new()
	var before: String = SchemaDoc.render(schema)
	schema.files[0].rows.flag(&"added_later").means("A field added after the doc was written.")

	var after: String = SchemaDoc.render(schema)

	assert_ne(after, before)
	assert_true(after.contains("added_later"))


func test_the_render_lists_files_fields_and_has_no_em_dash() -> void:
	var text: String = SchemaDoc.render(CoreSchema.new())

	assert_true(text.contains("core_knobs"))
	assert_true(text.contains("Required"))
	assert_false(text.contains(char(0x2014)))
