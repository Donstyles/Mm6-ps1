## Test double for `LoadingTask`: logs like `RecordingLoadingTask`, answers FAILED to its first
## slice after the first `begin` and DONE to every other.
class_name FailingOnceLoadingTask
extends LoadingTask

var _id: StringName
var _log: Array[String]
var _failure_key: StringName
var _begun: int = 0


## `log` is shared by every task of a test; `failure_key` is what `failure_text_key` answers.
func _init(id: StringName, log: Array[String], failure_key: StringName = &"") -> void:
	_id = id
	_log = log
	_failure_key = failure_key


## Logs the call.
func begin() -> void:
	_begun += 1
	_log.append("%s:begin" % _id)


## Logs the call; FAILED in the first run, DONE after.
func run_slice(_clocks: ClockView) -> LoadingTask.Status:
	_log.append("%s:run_slice" % _id)
	return LoadingTask.Status.FAILED if _begun == 1 else LoadingTask.Status.DONE


## Logs the call.
func abandon() -> void:
	_log.append("%s:abandon" % _id)


## Returns the key given at construction.
func failure_text_key() -> StringName:
	return _failure_key


## Returns the id given at construction.
func task_id() -> StringName:
	return _id
