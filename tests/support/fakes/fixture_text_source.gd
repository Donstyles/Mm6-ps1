## Test double for `DataSource` that adds the test languages (interface kit story 014): a language
## folder under `Text.TEXT_ROOT` with a folder of the same name under `fixture_root` is listed from
## there; every other path is read from the project's own files through `ResDataSource`. The test
## languages live in `tests/fixtures/text/` and are never shipped.
##
## Example:
## [codeblock]
## var text: Text = Text.new(FixtureTextSource.new(), logger)
## text.load_language(&"long40", ValidationReport.new())   # English, then the long test language
## [/codeblock]
class_name FixtureTextSource
extends DataSource

## Where the test languages' folders are.
const FIXTURE_ROOT: String = "res://tests/fixtures/text"

## The folder whose sub-folders are test languages.
var fixture_root: String = FIXTURE_ROOT
var _files: ResDataSource = ResDataSource.new()


## Builds a source reading the test languages under `root`.
func _init(root: String = FIXTURE_ROOT) -> void:
	fixture_root = root


## Every `.json` path of `root`, or of the test language's folder when `root` names one.
func list_json(root: String) -> PackedStringArray:
	var prefix: String = Text.TEXT_ROOT + "/"
	if root.begins_with(prefix):
		var folder: String = "%s/%s" % [fixture_root, root.trim_prefix(prefix).trim_suffix("/")]
		if DirAccess.dir_exists_absolute(folder):
			return _files.list_json(folder)
	return _files.list_json(root)


## True when the file exists.
func has_file(path: String) -> bool:
	return _files.has_file(path)


## The file's text.
func read_text(path: String) -> String:
	return _files.read_text(path)
