## The tests' `PlaceFiles` (ADR-0008 Decision 7, Decision 12): a table from path to a resource
## built in memory. Every request is `LOADED` at once (progress 1), so a place loads in the same
## number of frames every run (P5). A path never added is `FAILED`. Requests are counted per path
## exactly as `ThreadedPlaceFiles` counts them: each needs its own `take`.
##
## Not thread-safe: main thread only.
##
## Usage:
## [codeblock]
## var files: MemoryPlaceFiles = MemoryPlaceFiles.new()
## files.add_resource("res://assets/baked/test/cell_0_0_chunk_0.res", shape)
## files.request("res://assets/baked/test/cell_0_0_chunk_0.res")
## files.status("res://assets/baked/test/cell_0_0_chunk_0.res", progress)   # LOADED
## files.take("res://assets/baked/test/cell_0_0_chunk_0.res")               # shape
## [/codeblock]
class_name MemoryPlaceFiles
extends PlaceFiles

var _resources: Dictionary[String, Resource] = {}
var _open: Dictionary[String, int] = {}
var _open_total: int = 0


## Makes `res` the answer for `path`, replacing any earlier one. MemoryPlaceFiles only.
func add_resource(path: String, res: Resource) -> void:
	_resources[path] = res


## Opens one request of `path`; known or not, it must be taken.
func request(path: String) -> void:
	_open[path] = _open.get(path, 0) + 1
	_open_total += 1


## `LOADED` (progress 1) for an open request of an added path; `FAILED` (progress 1) for an open
## request of a path never added, and for a path with no request open (progress 0).
func status(path: String, progress_out: Array[float]) -> PlaceFiles.Status:
	if _open.get(path, 0) <= 0:
		PlaceFiles._write_progress(progress_out, 0.0)
		return PlaceFiles.Status.FAILED
	PlaceFiles._write_progress(progress_out, 1.0)
	if _resources.has(path):
		return PlaceFiles.Status.LOADED
	return PlaceFiles.Status.FAILED


## Ends one request of `path`: the added resource itself, or null for a path never added. Null,
## ending nothing, when no request of `path` is open.
func take(path: String) -> Resource:
	var count: int = _open.get(path, 0)
	if count <= 0:
		return null
	if count == 1:
		_open.erase(path)
	else:
		_open[path] = count - 1
	_open_total -= 1
	return _resources.get(path, null)


## Requests made and not yet taken.
func open_count() -> int:
	return _open_total
