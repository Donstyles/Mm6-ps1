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
# The object fields the record held before the first Boot: the test's pre-filled fields, kept by a
# Try again's fresh record and never torn down by App (boot story 016).
var _prefilled: Dictionary[StringName, Object] = {}


## Optional, before `add_child`: a record with some pre-fillable fields already set.
func setup(prefilled: Services) -> void:
	_services = prefilled


## Notes the pre-filled fields, then runs the Boot stages built so far.
func _ready() -> void:
	_prefilled = _filled_fields(_services)
	_boot()


# Boot stages 1 to 13 into `_services`; run by `_ready` and again by a Try again.
func _boot() -> void:
	var stages: BootStages = _stages
	stages.stage_1(_services, get_tree(), _make_app_exit)
	var report: ValidationReport = stages.stage_2(_services, not OS.is_debug_build())
	if not report.stops_boot():
		stages.stage_2_window(_services, get_window(), DisplayServer.screen_get_usable_rect())
	_report = report
	stages.stage_3(_services, report)
	if report.stops_boot() or not stages.physics_difference.is_empty():
		# ADR-0007 Decision 8, architecture § 6.6: the start-up failure screen, nothing after stage 3.
		stages.stage_3_failure(_services, self, report, stages.physics_difference)
		_services.start_up_failure.bind_choices(_try_again_pressed, _quit_pressed)
		return
	stages.stage_4(_services)
	stages.stage_5(_services)
	stages.stage_6(_services, self, make_bindings_source)
	_chance_writer = stages.stage_7(_services, report)
	if report.stops_boot():
		# ADR-0008 Decision 11: a refused or unknown launch place is a STOP (world story 013): the
		# start-up failure screen, nothing after stage 7.
		stages.stage_3_failure(_services, self, report)
		_services.start_up_failure.bind_choices(_try_again_pressed, _quit_pressed)
		return
	# Stage 8 builds Heroes and party; stage 9 the world display (under App, after InputReader), the
	# mover registry, InstanceSlots, the closed stat catalogue and Movement; stage 10 the render
	# bridge, World structure, Sound, the kit and the options handout.
	stages.stage_8(_services)
	_part_mover = stages.stage_9(_services, self)
	stages.stage_10(_services, self, RootWindowSize.new(get_window()), BootStages.SOUND_BUS_PREFIX,
			_part_mover)
	stages.stage_10_check_keys(_services, report)
	stages.stage_11(_services)
	stages.stage_12(_services, close_if_asked)
	add_child(_services.frame_loop)
	stages.stage_13(_services)
	_offer_ward()


## Only the running main scene hosts the chapter. Embedded App instances leave
## navigation to their host, and a source checkout can still boot without a town bake.
func _offer_ward() -> void:
	if get_tree().current_scene != self or _services.title_owner == null:
		return
	if not ResourceLoader.exists("res://assets/baked/night_market.scn"):
		return
	var handle: ScreenHandle = _services.title_owner.handle()
	if handle == null:
		return
	var screen: TitleScreen = handle.root() as TitleScreen
	if screen != null:
		screen.offer_chapter(_request_ward, WardEntry.has_watch())


func _request_ward(entry: StringName) -> void:
	# Leave the kit's input step before tearing down the frame loop and shared services.
	_enter_ward.call_deferred(entry)


func _enter_ward(entry: StringName) -> void:
	if _torn_down or _exit_wished or get_tree().current_scene != self:
		return
	var chapter: WardEntry = WardEntry.new()
	chapter.name = "LanternWard"
	chapter.request = entry
	chapter.return_to_title = _leave_ward.bind(chapter)
	# The kit and Ward own separate input readers and frame loops. Retire
	# the boot nodes before attaching Ward, keeping App and its window alive.
	teardown_modules()
	for child: Node in get_children():
		child.free()
	_reset_boot()
	get_tree().auto_accept_quit = true
	add_child(chapter)


func _leave_ward(chapter: WardEntry) -> void:
	if not is_instance_valid(chapter) or chapter.get_parent()!=self:
		return
	chapter.free()
	_torn_down = false
	_boot()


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
	# The audio buses, the global shader values and the navigation maps live in the engine, not the
	# tree: take them out so a later Boot in this process finds none carrying the prefix and adds the
	# globals with no engine error (boot story 020), and no map is left at exit (world story 013).
	# None needs the tree, so it is safe here; each is safe twice.
	for module: Object in _services.built:
		if module is VoiceBusPool:
			(module as VoiceBusPool).teardown()
		elif is_instance_valid(module) and module is RenderBridge:
			(module as RenderBridge).teardown()
		elif module is NavMaps:
			# Server maps, not tree state (world story 013): World structure's own `_exit_tree` frees
			# them when it was built; this covers a Boot that made them and no World structure.
			(module as NavMaps).teardown()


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


## The failure screen's Try again (ADR-0007 Decision 8; boot story 016): deferred out of the
## button's own signal with the engine's `call_deferred`, which the manifest allows App here (ADR-0004
## D7), so the signal finishes before the screen is freed. No FrameLoop or Deferrer exists on the
## failure path; not named `_on_`, as the spine check's handler rule is for the Deferrer's handlers.
func _try_again_pressed() -> void:
	_try_again.call_deferred()


## The failure screen's Quit (ADR-0007 Decision 8; boot story 016), deferred like Try again.
func _quit_pressed() -> void:
	_quit_from_failure.call_deferred()


# Try again: tears down what Boot built in reverse, frees the failure screen, drops the record for a
# fresh one holding only the pre-filled fields, and runs Boot from stage 1 (ADR-0007 Decision 8;
# ADR-0005 Decision 5: a Try again is a fresh Boot after a full teardown).
func _try_again() -> void:
	var screen: StartUpFailureScreen = _services.start_up_failure
	if screen == null:
		return
	teardown_modules()
	remove_child(screen)
	screen.free()
	# A STOP after stage 6 (world story 013) leaves stage 6's InputReader under App; the fresh Boot
	# makes its own, so this one goes (a stage 3 failure never made one).
	var reader: InputReader = _services.input_reader
	if reader != null and is_instance_valid(reader) and reader.get_parent() == self:
		remove_child(reader)
		reader.free()
	_reset_boot()
	_torn_down = false
	_boot()


func _reset_boot() -> void:
	_part_mover = null
	_chance_writer = null
	var fresh: Services = Services.new()
	for field: StringName in _prefilled:
		fresh.set(field, _prefilled[field])
	_services = fresh
	_stages = BootStages.new()
	_report = null


# Quit: tears down in reverse, marked done so `_exit_tree` reports nothing, then quits. No FrameLoop
# runs on the failure path, so this does not go through `close_if_asked` (ADR-0005 Decision 10).
func _quit_from_failure() -> void:
	if _services.start_up_failure == null or _torn_down:
		return
	teardown_modules()
	get_tree().quit()


# Every object field of `record` that is set, by name.
static func _filled_fields(record: Services) -> Dictionary[StringName, Object]:
	var filled: Dictionary[StringName, Object] = {}
	for property: Dictionary in record.get_property_list():
		if property["type"] != TYPE_OBJECT or not (property["usage"] & PROPERTY_USAGE_SCRIPT_VARIABLE):
			continue
		var value: Object = record.get(property["name"])
		if value != null:
			filled[StringName(property["name"])] = value
	return filled


## The owners a stand-in was handed for at stage 10 (a test seam).
func stand_ins_handed() -> Array[StringName]:
	return _stages.stand_ins_handed


## Every `ModeAsker` Boot handed out, in the order handed (a test seam; boot story 018). A copy.
func askers_handed() -> Array[ModeAsker]:
	return _stages.askers_handed.duplicate()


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
