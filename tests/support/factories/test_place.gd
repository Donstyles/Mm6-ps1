## The in-memory test place every place test loads (ADR-0008 Decision 12; world structure story
## 006): its manifest, its place name, the size classes it was baked for, and a table from each
## file path the manifest names to the resource built in memory. No file is written. Made by
## `TestPlaceMaker.make()`.
##
## Usage:
## [codeblock]
## var place: TestPlace = TestPlaceMaker.make()
## var files: MemoryPlaceFiles = place.files()          # every path LOADED at once
## var job: CellJob = CellJob.new(place.manifest.cells[0], Transform3D.IDENTITY)
## [/codeblock]
class_name TestPlace
extends RefCounted

## The place's name, as the catalog holds it.
var place_name: StringName = &""
## What the bake would have written.
var manifest: PlaceManifest = null
## The size classes, in the order of every cell's `nav_paths` (the data file's list).
var nav_classes: Array[NavClass] = []
## The side of a cell, in metres (ADR-0001 Decision 6).
var cell_size: float = 0.0
## The navigation cell size and height the meshes were made with (`NavMaps.new`).
var nav_cell_size: float = 0.0
var nav_cell_height: float = 0.0
## Every file the manifest names: path to resource.
var resources: Dictionary[String, Resource] = {}


## A new `MemoryPlaceFiles` holding every resource of the place.
func files() -> MemoryPlaceFiles:
	var memory: MemoryPlaceFiles = MemoryPlaceFiles.new()
	for path: String in resources:
		memory.add_resource(path, resources[path])
	return memory


## The cell whose id is `cell_id`; null when the place has none.
func cell(cell_id: String) -> PlaceCell:
	for each: PlaceCell in manifest.cells:
		if each.cell_id == cell_id:
			return each
	return null
