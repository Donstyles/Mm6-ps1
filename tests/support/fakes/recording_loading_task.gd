## Test double for `LoadingTask`: writes `<id>:begin`, `<id>:run_slice` and `<id>:abandon` to a
## shared log and answers `run_slice` from a scripted list of statuses.
class_name RecordingLoadingTask
extends LoadingTask

var _id: StringName
var _log: Array[String]
var _statuses: Array[LoadingTask.Status]
var _failure_key: StringName
var _next: int = 0


## `log` is shared by every task of a test; `statuses` is answered one per slice and its last
## entry repeats (default: DONE).
func _init(id: StringName, log: Array[String], statuses: Array[LoadingTask.Status] = [],
		failure_key: StringName = &"") -> void:
	_id = id
	_log = log
	_statuses = statuses
	if _statuses.is_empty():
		_statuses = [LoadingTask.Status.DONE]
	_failure_key = failure_key


## Logs the call and starts the script over.
func begin() -> void:
	_next = 0
	_log.append("%s:begin" % _id)


## Logs the call and answers the next scripted status.
func run_slice(_clocks: ClockView) -> LoadingTask.Status:
	_log.append("%s:run_slice" % _id)
	var status: LoadingTask.Status = _statuses[mini(_next, _statuses.size() - 1)]
	_next += 1
	return status


## Logs the call.
func abandon() -> void:
	_log.append("%s:abandon" % _id)


## Returns the key given at construction.
func failure_text_key() -> StringName:
	return _failure_key


## Returns the id given at construction.
func task_id() -> StringName:
	return _id
