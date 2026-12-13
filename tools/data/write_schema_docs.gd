## Writes `schema.md` beside each module's `Schema` (ADR-0007 Decision 13).
## Run: godot --headless --path . -s tools/data/write_schema_docs.gd
## Commit the files it writes; `tests/integration/data/schema_docs_test.gd` fails when one differs.
extends SceneTree


func _init() -> void:
	var failed: bool = false
	for schema: Schema in RealSchemas.all():
		var path: String = SchemaDoc.doc_path(schema)
		var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
		if file == null:
			printerr("cannot write %s" % path)
			failed = true
			continue
		file.store_string(SchemaDoc.render(schema))
		print("wrote %s" % path)
	quit(1 if failed else 0)
