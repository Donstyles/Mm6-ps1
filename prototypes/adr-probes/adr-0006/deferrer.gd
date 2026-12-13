# PROTOTYPE - NOT FOR PRODUCTION
## Prototype of the Deferrer as ADR-0006 specifies it (probe only, not game code).
class_name ProbeDeferrer extends RefCounted

const NO_DEFER_PHASES: Array[StringName] = [&"f6_present", &"f7_between"]

var faults: Array[String] = []
var infos: Array[String] = []
var _max: int
var _queue: Array[Callable] = []
var _phase: StringName = &"boot"
var _draining: bool = false

func _init(deferred_calls_max: int) -> void:
	_max = deferred_calls_max

## Queues a named method; never runs it now.
func defer(answer: Callable) -> void:
	if answer.is_null():
		faults.append("defer refused: null callable")
		return
	var m: String = answer.get_method()
	if m.is_empty() or m.begins_with("<"):
		faults.append("defer refused: %s.%s" % [_who(answer), m])
		return
	if _phase in NO_DEFER_PHASES:
		faults.append("defer in %s: %s.%s" % [_phase, _who(answer), m])
		return
	_queue.append(answer)

## FrameLoop only.
func drain() -> void:
	if _draining:
		faults.append("drain called during a drain")
		return
	_draining = true
	var ran: int = 0
	var i: int = 0
	while i < _queue.size():
		var answer: Callable = _queue[i]
		i += 1
		if not answer.is_valid():
			infos.append("skipped freed target: %s" % answer.get_method())
			continue
		if ran == _max:
			faults.append("drain cap %d reached after %s.%s; %d dropped" % [_max, _who(answer), answer.get_method(), _queue.size() - i + 1])
			break
		ran += 1
		answer.call()
	_queue.clear()
	_draining = false

## FrameLoop only.
func enter_phase(phase: StringName) -> void:
	_phase = phase
	if phase == &"f6_present" and not _queue.is_empty():
		faults.append("queue not empty at f6_present: %d" % _queue.size())

func pending() -> int:
	return _queue.size()

func _who(answer: Callable) -> String:
	var o: Object = answer.get_object()
	if o == null:
		return "<null>"
	var s: Script = o.get_script()
	return s.resource_path.get_file() if s != null else o.get_class()
