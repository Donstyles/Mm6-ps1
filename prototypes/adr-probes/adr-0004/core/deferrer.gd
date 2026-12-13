# PROTOTYPE - NOT FOR PRODUCTION
class_name Deferrer extends RefCounted
var _queue: Array[Callable] = []
var _phase: StringName = &""
var faults: PackedStringArray = []
func defer(answer: Callable) -> void:
	if answer.is_null() or answer.get_method() == &"" or String(answer.get_method()).begins_with("<"):
		faults.append("refused"); return
	if _phase == &"f6_present" or _phase == &"f7_between":
		faults.append("defer in " + _phase); return
	_queue.append(answer)
func drain() -> void:
	var i := 0
	while i < _queue.size():
		var c: Callable = _queue[i]; i += 1
		if c.is_valid(): c.call()
	_queue.clear()
func enter_phase(phase: StringName) -> void: _phase = phase
func pending() -> int: return _queue.size()
