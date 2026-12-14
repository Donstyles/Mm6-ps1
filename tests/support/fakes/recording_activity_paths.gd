## Test double for `ActivityPaths` (creature behaviour story 102): a path queue that answers
## nothing and records every call. A test or `RecordingCreatureWork` asks for a path with `ask`;
## `forget` takes it out; `serve` only counts and logs.
##
## Example:
## [codeblock]
## var log: Array[String] = []
## var paths: RecordingActivityPaths = RecordingActivityPaths.new(log)
## paths.ask(BearerId.for_creature(3))
## [/codeblock]
class_name RecordingActivityPaths
extends ActivityPaths

## Every creature number `forget` was called for, in order.
var forgotten: Array[int] = []
## Times `serve` ran.
var serves: int = 0
## Requests asked, a count a creature number.
var asks: Dictionary[int, int] = {}

var _log: Array[String]
var _waiting: Dictionary[int, bool] = {}


## `log` (shared with other recorders, may be empty) gets "serve" at each `serve`.
func _init(log: Array[String]) -> void:
	_log = log


## Queues a request for creature `id`, as a think asking for a path.
func ask(id: BearerId) -> void:
	_waiting[id.creature] = true
	asks[id.creature] = asks.get(id.creature, 0) + 1


## Requests asked by creature `id`.
func asks_of(id: BearerId) -> int:
	return asks.get(id.creature, 0)


func is_waiting(id: BearerId) -> bool:
	return _waiting.get(id.creature, false)


func forget(id: BearerId) -> void:
	_waiting.erase(id.creature)
	forgotten.append(id.creature)


func serve() -> void:
	serves += 1
	_log.append("serve")
