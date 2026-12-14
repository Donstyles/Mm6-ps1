## Every place's manifest, read and checked once at Boot and kept until quit (ADR-0008 Decision 11,
## Key Interfaces `PlaceCatalog`). Read-only after Boot.
##
## Per manifest, in this order, the first failed check adds one `REFUSED` entry to ADR-0007's
## `ValidationReport`, naming the file, the place and the check, and the place cannot be loaded
## (`sys.loading.place_unknown`):
## 1. the resource is a `PlaceManifest`;
## 2. cell ids are unique;
## 3. its `nav_classes` equal the data file's list (`NavClass.same_list`: names, figures, order);
## 4. (`load_all` only) every path it names exists: each cell's scene, chunk files and navigation
##    files, each part's scene and shape (empty paths are not checked).
## A second manifest under a name already held is refused and the first kept. App turns a refused
## launch place into a `STOP` through `is_refused` (story 013).
##
## Not thread-safe: Boot, main thread only.
##
## Usage:
## [codeblock]
## var catalog: PlaceCatalog = PlaceCatalog.new(nav_classes, logger)   # the data file's list
## catalog.load_all("res://assets/baked", report)                     # Boot, after the data stage
## if catalog.is_refused(launch_place):
##     report.add_entry(ValidationReport.Outcome.STOP, ...)          # App's, story 013
## var manifest: PlaceManifest = catalog.manifest_of(&"gate_court")   # null: unknown or refused
## catalog.add_manifest(test_manifest, report, &"test_place")         # tests: paths not checked
## [/codeblock]
class_name PlaceCatalog
extends RefCounted

## The file every place folder holds (ADR-0001 Decision 7).
const MANIFEST_FILE: String = "manifest.res"
## The text key a place that cannot be loaded is reported under (ADR-0008 Decision 11).
const UNKNOWN_KEY: String = "sys.loading.place_unknown"

var _nav_classes: Array[NavClass] = []
var _logger: Log
var _held: Dictionary[StringName, PlaceManifest] = {}
var _in_order: Array[PlaceManifest] = []
var _refused: Dictionary[StringName, bool] = {}


## `nav_classes` is the data file's list (`world_nav_classes.json`), which every manifest's copy
## must equal.
func _init(nav_classes: Array[NavClass], logger: Log) -> void:
	_nav_classes = nav_classes.duplicate()
	_logger = logger


## Reads every `<root>/<place>/manifest.res`, in folder-name order, and checks each (all four
## checks). A folder with no manifest is refused. A `root` that does not exist holds nothing and
## adds nothing. Lists through `ResourceLoader.list_directory`, which also sees an exported
## build's remapped files.
func load_all(root: String, report: ValidationReport) -> void:
	var entries: PackedStringArray = ResourceLoader.list_directory(root)
	entries.sort()
	for entry: String in entries:
		if not entry.ends_with("/"):
			continue
		var place_name: StringName = StringName(entry.trim_suffix("/"))
		var file: String = root.path_join(entry.trim_suffix("/")).path_join(MANIFEST_FILE)
		if not ResourceLoader.exists(file):
			_refuse(report, place_name, file, "file", MANIFEST_FILE, "no file")
			continue
		_check_and_hold(ResourceLoader.load(file), place_name, file, report, true)
	_logger.info(&"world", "place catalog: %d held, %d refused" % [_held.size(), _refused.size()])


## Tests: the same checks as `load_all` but the paths' existence. `place_name` defaults to the
## name of the folder holding `manifest.resource_path`; a manifest with neither is refused.
func add_manifest(manifest: PlaceManifest, report: ValidationReport, place_name: StringName = &"") -> void:
	var file: String = manifest.resource_path if manifest != null else ""
	if place_name == &"" and file != "":
		place_name = StringName(file.get_base_dir().get_file())
	if file == "":
		file = "<memory>/%s/%s" % [place_name, MANIFEST_FILE]
	_check_and_hold(manifest, place_name, file, report, false)


## True when `place_name`'s manifest is held (it passed every check).
func has_place(place_name: StringName) -> bool:
	return _held.has(place_name)


## The held manifest of `place_name`; null when unknown or refused.
func manifest_of(place_name: StringName) -> PlaceManifest:
	return _held.get(place_name, null)


## True when `place_name` was seen and refused (and none of that name is held); false for a held
## place and for a name never seen. App turns a refused launch place into a `STOP`.
func is_refused(place_name: StringName) -> bool:
	return _refused.has(place_name) and not _held.has(place_name)


## Every held manifest, in the order held. A copy. For `SaveFile.read` (ADR-0003).
func manifests() -> Array[PlaceManifest]:
	return _in_order.duplicate()


## The names of the places offered to the player (arrival choices, travel, the kingdom layout), in
## the order held: every held place but a test-only one (place pipeline story 090 lead rulings 3
## and 17). A refused place is not held, so it is not listed. A test place stays loadable by name.
func player_places() -> Array[StringName]:
	var out: Array[StringName] = []
	for place_name: StringName in _held:
		if not _held[place_name].test_only:
			out.append(place_name)
	return out


func _check_and_hold(res: Resource, place_name: StringName, file: String, report: ValidationReport,
		check_paths: bool) -> void:
	if place_name == &"":
		_refuse(report, place_name, file, "place name", "a place folder name", "none")
		return
	if _held.has(place_name):
		_refuse(report, place_name, file, "place name", "one manifest per place", "a second")
		return
	if not res is PlaceManifest:
		_refuse(report, place_name, file, "class", "PlaceManifest",
				"null" if res == null else res.get_class())
		return
	var manifest: PlaceManifest = res as PlaceManifest
	var seen: Dictionary[String, bool] = {}
	for index: int in manifest.cells.size():
		var cell: PlaceCell = manifest.cells[index]
		var cell_id: String = cell.cell_id if cell != null else "<null>"
		if seen.has(cell_id):
			_refuse(report, place_name, file, "cells[%d].cell_id" % index, "unique cell ids",
					"%s twice" % cell_id)
			return
		seen[cell_id] = true
	if not NavClass.same_list(manifest.nav_classes, _nav_classes):
		_refuse(report, place_name, file, "nav_classes", _class_names(_nav_classes),
				_class_names(manifest.nav_classes) + " (a name, figure or order differs: a stale bake)")
		return
	if check_paths:
		var missing: String = _first_missing_path(manifest)
		if missing != "":
			_refuse(report, place_name, file, "paths", "every named file exists", "%s missing" % missing)
			return
	_held[place_name] = manifest
	_in_order.append(manifest)
	_refused.erase(place_name)


func _first_missing_path(manifest: PlaceManifest) -> String:
	var paths: PackedStringArray = PackedStringArray()
	for cell: PlaceCell in manifest.cells:
		if cell == null:
			continue
		paths.append(cell.scene_path)
		for chunk: CellChunk in cell.chunks:
			if chunk != null:
				paths.append(chunk.path)
		paths.append_array(cell.nav_paths)
	for part: PlacePart in manifest.parts:
		if part != null:
			paths.append(part.scene_path)
			paths.append(part.shape_path)
	for path: String in paths:
		if path != "" and not ResourceLoader.exists(path):
			return path
	return ""


func _refuse(report: ValidationReport, place_name: StringName, file: String, check: String,
		expected: String, found: String) -> void:
	var consequence: String = "place %s cannot be loaded (%s)" % [place_name, UNKNOWN_KEY]
	report.add_entry(ValidationReport.Outcome.REFUSED, file, check, expected, found, consequence)
	_logger.warn(&"world", "place catalog refused %s: %s: expected %s, found %s" % [
			place_name, check, expected, found])
	if place_name != &"":
		_refused[place_name] = true


func _class_names(classes: Array[NavClass]) -> String:
	var names: PackedStringArray = PackedStringArray()
	for nav_class: NavClass in classes:
		names.append(String(nav_class.name) if nav_class != null else "<null>")
	return "[%s]" % ", ".join(names)
