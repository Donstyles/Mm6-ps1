## Holds answers to announcements until FrameLoop drains them (ADR-0006 Decision 8).
##
## There is one path in every build: no build flag changes any rule here.
class_name Deferrer
extends RefCounted

## Every build: a drain hit `deferred_calls_max` and dropped the rest. App wires it to
## `GameFlow._on_overflowed()`, which records it.
signal overflowed(last_method: StringName, dropped: int)

var _deferred_calls_max: int
var _logger: Log
var _queue: Array[Callable] = []
var _draining: bool = false
var _phase: StringName = &"boot"


## `deferred_calls_max` comes from data (1,000); `logger` receives faults and skips.
func _init(deferred_calls_max: int, logger: Log) -> void:
	_deferred_calls_max = deferred_calls_max
	_logger = logger


## Queues a named method (a named method's `bind()` is allowed); never runs it now. Refuses a
## null Callable, an empty method name or a lambda, and any call in `f6_present` or
## `f7_between`: one fault each, nothing queued.
func defer(answer: Callable) -> void:
	if answer.is_null() or String(answer.get_method()).is_empty():
		_logger.fault(&"deferrer", "defer refused: no method (%s)" % _describe(answer))
		return
	if String(answer.get_method()).begins_with("<"):
		_logger.fault(&"deferrer", "defer refused: a lambda (%s)" % _describe(answer))
		return
	if _phase == &"f6_present" or _phase == &"f7_between":
		_logger.fault(&"deferrer", "defer refused in %s (%s)" % [_phase, _describe(answer)])
		return
	_queue.append(answer)


## FrameLoop only (tests may drain a Deferrer they built). First in, first out, including calls
## queued meanwhile; a call whose target was freed is skipped with one fault. A drain inside a
## drain is one fault and returns. Past `deferred_calls_max` calls the rest are dropped, one
## fault is logged and `overflowed` is emitted, with the queue already empty.
func drain() -> void:
	if _draining:
		_logger.fault(&"deferrer", "drain refused: a drain is already running")
		return
	_draining = true
	var i: int = 0
	var overflowed_by: int = 0
	var last_method: StringName = &""
	while i < _queue.size():
		if i >= _deferred_calls_max:
			overflowed_by = _queue.size() - i
			break
		var answer: Callable = _queue[i]
		i += 1
		last_method = answer.get_method()
		if not answer.is_valid():
			_logger.fault(&"deferrer", "call skipped: its target is gone (method '%s')" % answer.get_method())
			continue
		answer.call()
	_queue.clear()
	_draining = false
	if overflowed_by > 0:
		_logger.fault(&"deferrer", "drain hit the cap of %d calls; dropped %d (last run: '%s')"
				% [_deferred_calls_max, overflowed_by, last_method])
		overflowed.emit(last_method, overflowed_by)


## FrameLoop only, before each phase. `phase` is one of `FrameLoop.PHASES` or `&"boot"`; anything
## else is one fault and the last phase stays. At `f6_present` a non-empty queue is one fault.
func enter_phase(phase: StringName) -> void:
	if phase != &"boot" and not FrameLoop.PHASES.has(phase):
		_logger.fault(&"deferrer", "enter_phase: unknown phase '%s'" % phase)
		return
	_phase = phase
	if phase == &"f6_present" and not _queue.is_empty():
		_logger.fault(&"deferrer", "%d calls still queued at f6_present" % _queue.size())


## Calls waiting. For tests, and the checks at `f0_modes` and `f6_present`.
func pending() -> int:
	return _queue.size()


## Boot's `teardown()` (ADR-0006 Decision 3): drops every queued call. Safe to call twice; runs
## nothing and emits nothing.
func teardown() -> void:
	_queue.clear()


# Names the target's script path (or class) and the method, for a fault line.
func _describe(answer: Callable) -> String:
	var target: Object = answer.get_object()
	var where: String = "no target"
	if target != null:
		# A lambda's object is the script that holds it.
		var script: Script = target as Script
		if script == null:
			script = target.get_script() as Script
		where = script.resource_path if script != null and not script.resource_path.is_empty() \
				else target.get_class()
	return "target %s, method '%s'" % [where, answer.get_method()]
