## How the loader gets baked files (ADR-0008 Decision 7, Key Interfaces `PlaceFiles`).
## `ThreadedPlaceFiles` is the game's; `MemoryPlaceFiles` is the tests' (Decision 12).
##
## Every `request` must be ended by exactly one `take`, also a failed one: a request never taken
## keeps its resource in the engine's loader (threaded-load spike 5c). A path asked twice must be
## taken twice. The loader checks each taken resource's class itself.
##
## Not thread-safe: main thread only.
##
## Usage:
## [codeblock]
## files.request(path)                        # LoadPlaceTask.begin()
## var progress: Array[float] = [0.0]
## match files.status(path, progress):        # once a slice; never blocks
##     PlaceFiles.Status.LOADED:
##         var shape: Shape3D = files.take(path) as Shape3D   # null: wrong class, fail the task
##     PlaceFiles.Status.FAILED:
##         files.take(path)                   # null; ends the request
## [/codeblock]
@abstract class_name PlaceFiles
extends RefCounted

## Where one request stands. `IN_FLIGHT`: still loading; `LOADED`: ready to take; `FAILED`: will
## never load (missing, unreadable, or no request open); take it to end the request.
enum Status { IN_FLIGHT, LOADED, FAILED }


## Starts loading `path`. A path asked twice must be taken twice.
@abstract func request(path: String) -> void


## One poll; never blocks. Writes the fraction, 0 to 1, into `progress_out[0]` (appending it when
## the array is empty). `FAILED` when no request of `path` is open.
@abstract func status(path: String, progress_out: Array[float]) -> PlaceFiles.Status


## Only after `status()` left `IN_FLIGHT`. Ends one request of `path` and gives its resource;
## null when `FAILED`. Null, ending nothing, when no request of `path` is open or it is still in
## flight (never blocks).
@abstract func take(path: String) -> Resource


## Requests made and not yet taken.
@abstract func open_count() -> int


# Writes `fraction` into `progress_out[0]`, appending when empty.
static func _write_progress(progress_out: Array[float], fraction: float) -> void:
	if progress_out.is_empty():
		progress_out.append(fraction)
	else:
		progress_out[0] = fraction
