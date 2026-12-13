## The composition root: the only node of `app.tscn`. Runs Boot's stages into one `Services`
## record (ADR-0005 Decisions 1 and 9). Nothing depends on it.
class_name App
extends Node


## App's `AppExit`: holds `Callable`s of App's methods only, never App (ADR-0005 Decision 3).
class AppExitAdapter:
	extends AppExit

	var _read_close: Callable
	var _record_wish: Callable
	var _logger: Log

	func _init(read_close: Callable, record_wish: Callable, logger: Log) -> void:
		_read_close = read_close
		_record_wish = record_wish
		_logger = logger

	## True once the window asked to close.
	func close_requested() -> bool:
		if not _read_close.is_valid():
			_logger.fault(&"app", "close_requested asked after App was freed")
			return false
		return _read_close.call()

	## Records the wish to exit after this frame.
	func exit_after_frame() -> void:
		if not _record_wish.is_valid():
			_logger.fault(&"app", "exit_after_frame asked after App was freed")
			return
		_record_wish.call()


## App's `BindingsSource`: holds a `Callable` of `InputSystem.saved_bindings`, not Input.
class BindingsAdapter:
	extends BindingsSource

	var _ask: Callable

	func _init(ask: Callable) -> void:
		_ask = ask

	## Fills `out` with Input's changed rows.
	func saved_bindings(out: Array[Dictionary]) -> void:
		_ask.call(out)


## App's `WindowSize`: reads the root window's pixels each time it is asked.
class RootWindowSize:
	extends WindowSize

	var _window: Window

	func _init(window: Window) -> void:
		_window = window

	## The window's size in pixels now.
	func pixels() -> Vector2i:
		return _window.size


var _stages: BootStages = BootStages.new()
var _services: Services = Services.new()
var _close_requested: bool = false
var _exit_wished: bool = false
var _torn_down: bool = false
var _report: ValidationReport = null
# The one `PartMover` (stage 9): App's alone, handed to Movement and the creature push when they
# are built (ADR-0010 Decision 8).
var _part_mover: PartMover = null
# The `chance` writer (stage 7): App's alone, handed only to the new-game task when it is built
# (ADR-0005 Decision 4; ADR-0003 Decision 12); never a `Services` field.
var _chance_writer: FieldWriter = null


## Optional, before `add_child`: a record with some pre-fillable fields already set.
func setup(prefilled: Services) -> void:
	_services = prefilled


## Runs the Boot stages built so far.
func _ready() -> void:
	var stages: BootStages = _stages
	stages.stage_1(_services, get_tree(), _make_app_exit)
	var report: ValidationReport = stages.stage_2(_services, not OS.is_debug_build())
	if not report.stops_boot():
		stages.stage_2_window(_services, get_window(), DisplayServer.screen_get_usable_rect())
	_report = report
	stages.stage_3(_services, report)
	if report.stops_boot():
		# ADR-0007 Decision 8: the start-up failure screen, and nothing after stage 3.
		stages.stage_3_failure(_services, self, report)
		return
	stages.stage_4(_services)
	stages.stage_5(_services)
	stages.stage_6(_services, self, make_bindings_source)
	_chance_writer = stages.stage_7(_services)
	# Stage 8 is not built; stage 9 builds the mover registry, stage 10 Sound, the kit and the
	# options handout.
	_part_mover = stages.stage_9(_services)
	stages.stage_10(_services, self, RootWindowSize.new(get_window()))
	stages.stage_10_check_keys(_services, report)
	stages.stage_11(_services)
	stages.stage_12(_services, close_if_asked)
	add_child(_services.frame_loop)
	stages.stage_13(_services)


## The adapter Settings asks for the player's bindings (stage 6).
static func make_bindings_source(input: InputSystem) -> BindingsSource:
	return BindingsAdapter.new(input.saved_bindings)


## Only records a close request; it never quits (ADR-0004 Decision 8).
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		_close_requested = true


## Reports a close that did not go through `close_if_asked`: one fault, nothing else (ADR-0005
## Decision 10). In `_exit_tree` the children are already out of the tree, so no work is done here.
func _exit_tree() -> void:
	if not _torn_down and _services.logger != null:
		_services.logger.fault(&"app", "App left the tree without close_if_asked tearing down")
	# The audio buses live in the engine, not the tree: take them out so a later Boot in this process
	# finds none carrying the prefix. Needs no tree, so it is safe here.
	for module: Object in _services.built:
		if module is VoiceBusPool:
			(module as VoiceBusPool).teardown()


## The last step of `f7_between` (ADR-0004 Decision 8): when an exit was wished, calls `teardown()`
## on every built module in reverse build order, FrameLoop excepted, all still in the tree, then
## quits. One flag test a frame otherwise.
func close_if_asked(_clocks: ClockView) -> void:
	if not _exit_wished or _torn_down:
		return
	teardown_modules()
	get_tree().quit()


## Calls `teardown()` once on every built module in reverse build order, FrameLoop excepted;
## called by `close_if_asked` and by tests that close the game without quitting.
func teardown_modules() -> void:
	_torn_down = true
	for index: int in range(_services.built.size() - 1, -1, -1):
		var module: Object = _services.built[index]
		if module != null and is_instance_valid(module) and module != _services.frame_loop \
				and module.has_method(&"teardown"):
			module.call(&"teardown")


## The owners a stand-in was handed for at stage 10 (a test seam).
func stand_ins_handed() -> Array[StringName]:
	return _stages.stand_ins_handed


## The `chance` writer stage 7 made, which App holds until the new-game task takes it (a test
## seam; read-only, never handed to a module). Null when the store was prefilled.
func chance_writer_for_test() -> FieldWriter:
	return _chance_writer


## The data report Boot made at stage 2, with stage 3's and stage 10's text entries (a test seam).
func boot_report() -> ValidationReport:
	return _report


## Returns the record Boot built, for the wiring test.
func services() -> Services:
	return _services


## Returns the `AppExit` Boot stage 1 made (or the one a test handed in).
func app_exit() -> AppExit:
	return _services.app_exit


## True once `exit_after_frame()` was called on App's adapter; read by `close_if_asked` (story 012).
func exit_wished() -> bool:
	return _exit_wished


func _make_app_exit(logger: Log) -> AppExit:
	return AppExitAdapter.new(_read_close_flag, _record_exit_wish, logger)


func _read_close_flag() -> bool:
	return _close_requested


func _record_exit_wish() -> void:
	_exit_wished = true
