## Test double for `CreatureWork` (creature behaviour story 102): counts, per creature, the time
## counted, the thinks, the moves and the probes it was given, and logs each call in order. A think
## asks the path queue for a path, so path asks follow thinks.
##
## Example:
## [codeblock]
## var work: RecordingCreatureWork = RecordingCreatureWork.new(log, paths)
## frame.step_w2(clocks)
## var thinks: int = work.thinks_of(BearerId.for_creature(1))
## [/codeblock]
class_name RecordingCreatureWork
extends CreatureWork

var _log: Array[String]
var _paths: RecordingActivityPaths
var _times: Dictionary[int, int] = {}
var _thinks: Dictionary[int, int] = {}
var _moves: Dictionary[int, int] = {}


## `log` gets "time N", "think N" and "move N" per call; `paths` is asked once a think.
func _init(log: Array[String], paths: RecordingActivityPaths) -> void:
	_log = log
	_paths = paths


## Times creature `id`'s time was counted.
func times_of(id: BearerId) -> int:
	return _times.get(id.creature, 0)


## Thinks creature `id` was given.
func thinks_of(id: BearerId) -> int:
	return _thinks.get(id.creature, 0)


## Moves (each with its probes) creature `id` was given.
func moves_of(id: BearerId) -> int:
	return _moves.get(id.creature, 0)


func count_time(id: BearerId, _world_step: float) -> void:
	_times[id.creature] = _times.get(id.creature, 0) + 1
	_log.append("time %d" % id.creature)


func think(id: BearerId) -> void:
	_thinks[id.creature] = _thinks.get(id.creature, 0) + 1
	_log.append("think %d" % id.creature)
	_paths.ask(id)


func move(id: BearerId, _world_step: float) -> void:
	_moves[id.creature] = _moves.get(id.creature, 0) + 1
	_log.append("move %d" % id.creature)
