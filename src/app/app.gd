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


var _services: Services = Services.new()
var _close_requested: bool = false
var _exit_wished: bool = false


## Optional, before `add_child`: a record with some pre-fillable fields already set.
func setup(prefilled: Services) -> void:
	_services = prefilled


## Runs the Boot stages built so far.
func _ready() -> void:
	var stages: BootStages = BootStages.new()
	stages.stage_1(_services, get_tree(), _make_app_exit)
	var report: ValidationReport = stages.stage_2(_services, not OS.is_debug_build())
	stages.stage_3(_services, report)
	if report.stops_boot():
		return
	stages.stage_4(_services)
	stages.stage_5(_services)
	stages.stage_6(_services, self, make_bindings_source)
	# Stages 7 to 10 and 11 (no wire_<module> exists yet) are not built.
	stages.stage_12(_services)
	add_child(_services.frame_loop)
	stages.stage_13(_services)


## The adapter Settings asks for the player's bindings (stage 6).
static func make_bindings_source(input: InputSystem) -> BindingsSource:
	return BindingsAdapter.new(input.saved_bindings)


## Only records a close request; it never quits (ADR-0004 Decision 8).
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		_close_requested = true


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
