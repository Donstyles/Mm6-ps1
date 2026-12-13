## The game's `PlaceFiles` (ADR-0008 Decision 7, Guideline 5): loads baked files on the engine's
## loader threads and never blocks the main thread.
##
## - Requests go out as `load_threaded_request(path, "", false)`: `use_sub_threads` is always false
##   (in 4.7.2 it keeps every dependency in the cache for good; threaded-load spike 1c).
## - `load_threaded_get` is called in one place only, `take`, and only once the status has left
##   `IN_PROGRESS` (called before, it blocks until the file is in; spike 2b).
## - Requests are counted per path. A second request of a path in flight joins it in the engine and
##   needs its own take (spike 5c).
## - A path that does not exist is answered `FAILED` here without asking the engine, which would
##   print `ERROR:` lines for it (spike 5a). It is still a request: it must be taken (null).
## - There is no cancel (spike 5c): a request an abandoned task left is World structure's stray
##   list's to poll and take (story 009).
##
## Not thread-safe: main thread only. `status` allocates nothing.
##
## Usage:
## [codeblock]
## var files: PlaceFiles = ThreadedPlaceFiles.new()   # App, Boot stage 7
## files.request("res://assets/baked/gate_court/cell_0_0.scn")
## # once a slice:
## if files.status(path, progress) != PlaceFiles.Status.IN_FLIGHT:
##     var scene: PackedScene = files.take(path) as PackedScene
## [/codeblock]
class_name ThreadedPlaceFiles
extends PlaceFiles

# Open requests the engine's loader holds, per path.
var _open: Dictionary[String, int] = {}
# Open requests answered FAILED here (the path does not exist, or the engine refused it), per path.
var _refused: Dictionary[String, int] = {}
var _open_total: int = 0
# The progress array handed to the engine; reused so a poll allocates nothing.
var _progress: Array = [0.0]


## Starts loading `path` on a loader thread, or opens a request answered `FAILED` when the path
## does not exist or the engine refuses it. Either way it must be taken.
func request(path: String) -> void:
	_open_total += 1
	if ResourceLoader.exists(path):
		if ResourceLoader.load_threaded_request(path, "", false) == OK:
			_open[path] = _open.get(path, 0) + 1
			return
	_refused[path] = _refused.get(path, 0) + 1


## One poll; never blocks. `IN_FLIGHT` while the engine reads it, then `LOADED` or `FAILED`.
## `FAILED` (progress 1) for a refused request; `FAILED` (progress 0) when none is open.
func status(path: String, progress_out: Array[float]) -> PlaceFiles.Status:
	if _open.get(path, 0) > 0:
		var engine_status: ResourceLoader.ThreadLoadStatus = \
				ResourceLoader.load_threaded_get_status(path, _progress)
		PlaceFiles._write_progress(progress_out, _progress[0] if not _progress.is_empty() else 0.0)
		match engine_status:
			ResourceLoader.THREAD_LOAD_IN_PROGRESS:
				return PlaceFiles.Status.IN_FLIGHT
			ResourceLoader.THREAD_LOAD_LOADED:
				return PlaceFiles.Status.LOADED
		return PlaceFiles.Status.FAILED
	if _refused.get(path, 0) > 0:
		PlaceFiles._write_progress(progress_out, 1.0)
		return PlaceFiles.Status.FAILED
	PlaceFiles._write_progress(progress_out, 0.0)
	return PlaceFiles.Status.FAILED


## Ends one request of `path`: its resource when `LOADED`, null when `FAILED`. Null, ending
## nothing, when no request is open or the engine still has it `IN_PROGRESS` (never blocks).
func take(path: String) -> Resource:
	var count: int = _open.get(path, 0)
	if count > 0:
		var engine_status: ResourceLoader.ThreadLoadStatus = \
				ResourceLoader.load_threaded_get_status(path, _progress)
		if engine_status == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			return null
		var res: Resource = null
		if engine_status != ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
			res = ResourceLoader.load_threaded_get(path)   # the one guarded call: status left IN_PROGRESS
		_end(_open, path, count)
		return res if engine_status == ResourceLoader.THREAD_LOAD_LOADED else null
	count = _refused.get(path, 0)
	if count > 0:
		_end(_refused, path, count)
	return null


## Requests made and not yet taken.
func open_count() -> int:
	return _open_total


func _end(table: Dictionary[String, int], path: String, count: int) -> void:
	if count == 1:
		table.erase(path)
	else:
		table[path] = count - 1
	_open_total -= 1
