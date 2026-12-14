## Events story 007: the wiring module records its calls, and the static wire check fails every
## planted fault (ADR-0006 Decision 10 rules 1 to 3; TR-events-008). Rule 4, the wires against
## the catalogue's rows, is story 008's.
extends "res://tests/support/test_case.gd"

## The planted faults: the handler each is on and the words its report must hold.
const FAULTS: Dictionary = {
	"_on_went_flagged": "flags",
	"_on_only": "not declared",
	"_on_got_few": "handler args",
	"_on_got_wrong": "not assignable",
	"_on_held": "not a global class",
	"_on_kinded_other": "enum",
}
const CORRECT: Array[String] = ["_on_got", "_on_went", "_on_listed", "_on_kinded"]

const _DATA_ROOT: String = "res://assets/data"


func _wire_listener() -> Array:
	var wiring: WireFixWiring = WireFixWiring.new()
	var listener: WireFixListener = WireFixListener.new()
	var owner: WireFixOwner = WireFixOwner.new()
	wiring.wire_listener(listener, owner)
	return WireCheck.check(wiring, &"wire_listener")


func test_wired_with_returns_the_arguments_the_wire_was_called_with() -> void:
	var wiring: WireFixWiring = WireFixWiring.new()
	var listener: WireFixListener = WireFixListener.new()
	var owner: WireFixOwner = WireFixOwner.new()

	wiring.wire_clean(listener, owner)

	var recorded: Array = wiring.wired_with(&"wire_clean")
	assert_eq(recorded.size(), 2)
	assert_true(is_same(recorded[0], listener))
	assert_true(is_same(recorded[1], owner))
	assert_eq(wiring.wired_with(&"wire_nothing"), [])


func test_each_planted_fault_is_reported_once_naming_method_signal_and_handler() -> void:
	var reports: Array = _wire_listener()

	assert_eq(reports.size(), FAULTS.size(), "\n".join(reports))
	for handler: String in FAULTS:
		var hits: Array[String] = []
		for line: String in reports:
			if line.contains("-> %s:" % handler):
				hits.append(line)
		assert_eq(hits.size(), 1, handler)
		if hits.size() == 1:
			assert_true(hits[0].begins_with("wire_listener: "), hits[0])
			assert_true(hits[0].contains(FAULTS[handler]), hits[0])


func test_the_report_names_the_signal_and_its_class() -> void:
	var reports: Array = _wire_listener()

	assert_true(_has_line(reports, "WireFixOwnerBase.went -> _on_went_flagged"))
	assert_true(_has_line(reports, "WireFixOwnerBase.got -> _on_got_few"))
	assert_true(_has_line(reports, "WireFixOwnerBase.kinded -> _on_kinded_other"))


func test_correct_wires_are_not_reported() -> void:
	var reports: Array = _wire_listener()

	for handler: String in CORRECT:
		assert_false(_has_line(reports, "-> %s:" % handler), handler)


func test_a_wire_with_only_correct_connections_reports_nothing() -> void:
	var wiring: WireFixWiring = WireFixWiring.new()
	wiring.wire_clean(WireFixListener.new(), WireFixOwner.new())

	assert_eq(WireCheck.check(wiring, &"wire_clean"), [])


func test_a_parameter_not_typed_on_a_global_class_is_reported() -> void:
	var wiring: BadlyTypedWiring = BadlyTypedWiring.new()
	wiring.wire_loose(WireFixOwner.new())

	var reports: Array = WireCheck.check(wiring, &"wire_loose")

	assert_eq(reports.size(), 1)
	assert_true(_has_line(reports, "not typed on a global class"))


func test_every_real_wire_method_was_called_by_boot_stage_11() -> void:
	var wiring: Wiring = _boot().services().wiring

	assert_not_null(wiring)
	for method: StringName in WireCheck.wire_methods(Wiring):
		assert_false(wiring.wired_with(method).is_empty(), "boot did not call %s" % method)


func test_the_real_wiring_reports_nothing() -> void:
	var wiring: Wiring = _boot().services().wiring

	for method: StringName in WireCheck.wire_methods(Wiring):
		assert_eq(WireCheck.check(wiring, method), [], String(method))


func _has_line(reports: Array, words: String) -> bool:
	for line: String in reports:
		if line.contains(words):
			return true
	return false


## A wire whose parameter is a native class (the fault the check names first).
class BadlyTypedWiring extends Wiring:
	func wire_loose(owner: Object) -> void:  # not a global class on purpose
		_record(&"wire_loose", [owner])


# ---- Events story 008: rule 4, the wires against the catalogue, in the wiring order ----

## Records, in order, which listener heard the signal (story 008 (a)).
class Hearer:
	extends RefCounted
	var name: String
	var heard: Array[String]
	func _init(who: String, into: Array[String]) -> void:
		name = who
		heard = into
	func _on_got() -> void:
		heard.append(name)


## A fixture owner with one signal.
class Owner:
	extends RefCounted
	signal got()
	signal other()


func _boot() -> App:
	var real: ResDataSource = ResDataSource.new()
	var memory: MemoryDataSource = MemoryDataSource.new()
	for root: String in [_DATA_ROOT, Text.TEXT_ROOT]:
		for path: String in real.list_json(root):
			memory.put(path, real.read_text(path))
	var prefilled: Services = Services.new()
	prefilled.log_sink = RecordingLogSink.new()
	prefilled.data_source = memory
	var app: App = App.new()
	app.setup(prefilled)
	scene_root.add_child(app)
	return app


func _owners(services: Services) -> Dictionary:
	return {&"ModeRequests": services.game_flow, &"InputActions": services.input,
			&"Deferrer": services.deferrer, &"Text": services.text, &"OptionsView": services.settings,
			&"WorldStructure": services.world, &"PartyStats": services.get(&"heroes")}


func _listeners(services: Services) -> Dictionary:
	return {"Game flow": services.game_flow, "Input": services.input, "Settings": services.settings,
			"options handout": services.options_handout, "kit": services.kit,
			"Sound": services.sound, "render bridge": services.render_bridge,
			"World structure": services.world,
			"party view keeper": services.movement.view_keeper() if services.movement != null else null}


# One catalogue row of the fixture owner: signal `got`, listeners in `names`, in the given build.
func _fixture_row(names: Array[String], build: StringName = &"all") -> Array:
	var listeners: Array = []
	for who: String in names:
		listeners.append([who, &"R", StringName("wire_" + who.to_lower())])
	return [&"Owner", &"got", [], &"any step", listeners, build]


func _fixture_check(rows: Array, not_yet: Array, wired: Array[String], is_release: bool = false) -> Array[String]:
	var owner: Owner = Owner.new()
	var heard: Array[String] = []
	var listeners: Dictionary = {}
	for who: String in wired:
		var hearer: Hearer = Hearer.new(who, heard)
		listeners[who] = hearer
		owner.got.connect(hearer._on_got)
	for who: String in ["a", "b", "c"]:
		if not listeners.has(who):
			listeners[who] = Hearer.new(who, heard)
	return WireCheck.check_catalogue(rows, not_yet, ["a", "b", "c"], {&"Owner": owner}, listeners, is_release)


func test_listeners_run_in_the_order_they_were_connected() -> void:
	var owner: Owner = Owner.new()
	var heard: Array[String] = []
	var keep: Array[Hearer] = []  # a connection does not keep its listener alive
	for who: String in ["x", "y", "z"]:
		keep.append(Hearer.new(who, heard))
		owner.got.connect(keep[-1]._on_got)

	owner.got.emit()

	assert_eq(heard, ["x", "y", "z"] as Array[String])


func test_every_catalogue_row_lists_its_listeners_in_the_wiring_order() -> void:
	for row: Array in WiringCatalogue.ROWS:
		var last: int = -1
		for listener: Array in row[WiringCatalogue.LISTENERS]:
			var at: int = WiringCatalogue.WIRING_ORDER.find(listener[0])
			assert_ge(at, 0, "%s.%s: %s is not in WIRING_ORDER" % [row[0], row[1], listener[0]])
			assert_ge(at, last, "%s.%s: %s is out of order" % [row[0], row[1], listener[0]])
			last = at


func test_every_wire_the_catalogue_names_for_a_wired_listener_is_a_wire_method() -> void:
	var methods: Array[StringName] = WireCheck.wire_methods(Wiring)
	var named: Array[StringName] = []
	for row: Array in WiringCatalogue.ROWS:
		for listener: Array in row[WiringCatalogue.LISTENERS]:
			if _not_yet(row[WiringCatalogue.SIGNAL], listener[0]):
				continue
			named.append(listener[2])
			assert_true(methods.has(listener[2]), "%s.%s -> %s is not a method of Wiring" % [row[0], row[1], listener[2]])
	for method: StringName in methods:
		assert_true(named.has(method), "%s is named by no wired row" % method)


func _not_yet(signal_name: StringName, listener: String) -> bool:
	for pair: Array in WiringCatalogue.NOT_YET_WIRED:
		if pair[0] == signal_name and pair[1] == listener:
			return true
	return false


func test_the_booted_game_wires_match_the_catalogue_one_to_one_in_order() -> void:
	var services: Services = _boot().services()

	var reports: Array[String] = WireCheck.check_catalogue(WiringCatalogue.ROWS,
			WiringCatalogue.NOT_YET_WIRED, WiringCatalogue.WIRING_ORDER, _owners(services),
			_listeners(services), not OS.is_debug_build())

	assert_eq(reports, [] as Array[String], "\n".join(reports))
	print("INFO    wiring: %d (signal, listener) pairs remain in NOT_YET_WIRED" % WiringCatalogue.NOT_YET_WIRED.size())


func test_area_left_has_one_connection_to_sound_on_area_left() -> void:
	# Sound story 035 AC-1: wire_sound's fourth row. World structure read through `get` and held
	# as Object (tests/README.md leak traps).
	var services: Services = _boot().services()
	var world: Object = services.get(&"world")
	var sound: Object = services.get(&"sound")
	if world == null or sound == null:
		fail("World structure or Sound not built")
		return

	var connections: Array = Signal(world, &"area_left").get_connections()

	assert_eq(connections.size(), 1, "area_left has one connection")
	if connections.size() == 1:
		var callable: Callable = connections[0]["callable"]
		assert_true(callable.get_object() == sound, "to Sound")
		assert_eq(callable.get_method(), &"_on_area_left")
		assert_eq(connections[0]["flags"], 0, "no flags (ADR-0006 Decision 3)")
	assert_false(WiringCatalogue.NOT_YET_WIRED.has([&"area_left", "Sound"]))
	var wired: Array = services.wiring.wired_with(&"wire_sound")
	assert_eq(wired.size(), 4)
	if wired.size() == 4:
		assert_true(wired[3] == world, "wire_sound was handed World structure")
	assert_eq(WireCheck.check(services.wiring, &"wire_sound"), [])


func test_game_flow_hears_the_system_menu_press_through_the_wire() -> void:
	var services: Services = _boot().services()

	services.input.system_menu_pressed.emit()

	assert_eq(services.deferrer.pending(), 1)


func test_a_swapped_pair_is_reported_naming_the_row() -> void:
	var rows: Array = [_fixture_row(["a", "b"])]

	var reports: Array[String] = _fixture_check(rows, [], ["b", "a"])

	assert_eq(reports.size(), 1, "\n".join(reports))
	assert_true(_has_line(reports, "Owner.got"))
	assert_true(_has_line(reports, "order"))


func test_the_right_order_reports_nothing() -> void:
	assert_eq(_fixture_check([_fixture_row(["a", "b"])], [], ["a", "b"]), [] as Array[String])


func test_a_row_never_wired_is_reported_naming_the_listener() -> void:
	var reports: Array[String] = _fixture_check([_fixture_row(["a", "b"])], [], ["a"])

	assert_eq(reports.size(), 1, "\n".join(reports))
	assert_true(_has_line(reports, "Owner.got -> b"))
	assert_true(_has_line(reports, "not wired"))


func test_a_not_yet_wired_pair_may_be_missing_but_not_present() -> void:
	var rows: Array = [_fixture_row(["a", "b"])]
	var not_yet: Array = [[&"got", "b"]]

	assert_eq(_fixture_check(rows, not_yet, ["a"]), [] as Array[String])
	var reports: Array[String] = _fixture_check(rows, not_yet, ["a", "b"])
	assert_eq(reports.size(), 1, "\n".join(reports))
	assert_true(_has_line(reports, "Owner.got -> b"))


func test_a_wire_with_no_row_is_reported() -> void:
	var reports: Array[String] = _fixture_check([_fixture_row(["a"])], [], ["a", "c"])

	assert_eq(reports.size(), 1, "\n".join(reports))
	assert_true(_has_line(reports, "Owner.got -> c"))
	assert_true(_has_line(reports, "no row"))


func test_a_debug_row_is_wired_in_a_debug_build_and_reported_in_a_release_build() -> void:
	var rows: Array = [_fixture_row(["a"]), _fixture_row(["b"], &"debug")]

	assert_eq(_fixture_check(rows, [], ["a", "b"], false), [] as Array[String])
	assert_eq(_fixture_check(rows, [], ["a"], true), [] as Array[String])
	var wired: Array[String] = _fixture_check(rows, [], ["a", "b"], true)
	assert_eq(wired.size(), 1, "\n".join(wired))
	assert_true(_has_line(wired, "Owner.got -> b"))
	assert_true(_has_line(wired, "debug"))
	var missing: Array[String] = _fixture_check(rows, [], ["a"], false)
	assert_eq(missing.size(), 1, "\n".join(missing))
	assert_true(_has_line(missing, "Owner.got -> b"))


func test_rows_of_one_signal_in_both_builds_are_merged_before_the_order_is_compared() -> void:
	# The debug row's listener sits between the two `all` listeners in the wiring order.
	var rows: Array = [_fixture_row(["a", "c"]), _fixture_row(["b"], &"debug")]

	assert_eq(_fixture_check(rows, [], ["a", "b", "c"]), [] as Array[String])
	assert_eq(_fixture_check(rows, [], ["a", "c"], true), [] as Array[String])
	assert_eq(_fixture_check(rows, [], ["a", "c", "b"]).size(), 1)


func test_game_flow_teardown_removes_its_connection_and_is_safe_twice() -> void:
	var services: Services = _boot().services()

	services.game_flow.teardown()
	services.game_flow.teardown()
	services.input.system_menu_pressed.emit()

	assert_eq(services.deferrer.pending(), 0)


# ---- Events story 009: every holder's Deferrer is FrameLoop's one Deferrer ----

## Services fields whose module holds a Deferrer, and the presentation fields that never do
## (ADR-0006 Decisions 5 and 8 rule 1). A field not built is skipped and counted.
const HOLDER_FIELDS: Array[StringName] = [&"game_flow", &"options_handout", &"movement", &"heroes"]
const PRESENTATION_FIELDS: Array[StringName] = [&"kit", &"sound", &"title_owner"]


func _has_property(object: Object, property: StringName) -> bool:
	for info: Dictionary in object.get_property_list():
		if info["name"] == property:
			return true
	return false


# One line per breach: a holder whose `_deferrer` is not `shared`, a presentation module with one.
func _deferrer_faults(holders: Dictionary, presentation: Dictionary, shared: Deferrer) -> Array[String]:
	var out: Array[String] = []
	for field: String in holders:
		var module: Object = holders[field]
		if module != null and _has_property(module, &"_deferrer") \
				and not is_same(module.get(&"_deferrer"), shared):
			out.append("%s holds a Deferrer that is not FrameLoop's" % field)
	for field: String in presentation:
		var module: Object = presentation[field]
		if module != null and _has_property(module, &"_deferrer"):
			out.append("%s (presentation) has a _deferrer" % field)
	return out


func _fields(services: Services, names: Array[StringName]) -> Dictionary:
	var out: Dictionary = {}
	for field: StringName in names:
		out[String(field)] = services.get(field)
	return out


func test_every_holder_shares_framelooops_deferrer_and_presentation_holds_none() -> void:
	var services: Services = _boot().services()
	var shared: Deferrer = services.frame_loop.deferrer()
	var holders: Dictionary = _fields(services, HOLDER_FIELDS)
	var presentation: Dictionary = _fields(services, PRESENTATION_FIELDS)

	assert_true(is_same(shared, services.deferrer))
	assert_not_null(holders["game_flow"])
	assert_true(_has_property(holders["game_flow"], &"_deferrer"))
	assert_true(is_same(services.game_flow.get(&"_deferrer"), shared))
	assert_eq(_deferrer_faults(holders, presentation, shared), [] as Array[String])
	var skipped: int = 0
	for field: String in presentation:
		if presentation[field] == null:
			skipped += 1
	print("INFO    holders: %d presentation fields not built and skipped" % skipped)


func test_a_second_deferrer_and_a_presentation_deferrer_are_reported() -> void:
	var services: Services = _boot().services()
	var shared: Deferrer = services.frame_loop.deferrer()
	var other: Deferrer = Deferrer.new(10, services.logger)
	var stray: Holder = Holder.new(other)
	var presenter: Holder = Holder.new(shared)

	var faults: Array[String] = _deferrer_faults({"stray": stray}, {"presenter": presenter}, shared)

	assert_eq(faults.size(), 2, "\n".join(faults))
	assert_true(_has_line(faults, "stray holds"))
	assert_true(_has_line(faults, "presenter (presentation)"))


## A fixture module with a `_deferrer` field.
class Holder:
	extends RefCounted
	var _deferrer: Deferrer
	func _init(held: Deferrer) -> void:
		_deferrer = held


# ---- Events story 010: after every module's teardown no connection remains ----

func test_after_teardown_of_every_built_module_no_catalogue_signal_has_a_connection() -> void:
	var app: App = _boot()
	var services: Services = app.services()
	services.input.system_menu_pressed.emit()  # something pending, so teardown has work
	var faults_before: int = (services.log_sink as RecordingLogSink).fault_count()

	for pass_number: int in 2:
		for i: int in range(services.built.size() - 1, -1, -1):
			var module: Object = services.built[i]
			if module != services.frame_loop and module.has_method(&"teardown"):
				module.call(&"teardown")

	var owners: Dictionary = _owners(services)
	var checked: int = 0
	for row: Array in WiringCatalogue.ROWS:
		var owner: Object = owners.get(row[WiringCatalogue.BASE])
		if owner == null:
			continue
		checked += 1
		var announced: Signal = Signal(owner, row[WiringCatalogue.SIGNAL])
		var left: Array[String] = []
		for connection: Dictionary in announced.get_connections():
			var callable: Callable = connection["callable"]
			left.append("%s.%s" % [callable.get_object(), callable.get_method()])
		assert_eq(left, [] as Array[String], "%s.%s still connected" % [row[0], row[1]])
	assert_ge(checked, 1, "no catalogue signal was checked")
	assert_eq((services.log_sink as RecordingLogSink).fault_count(), faults_before)
	assert_eq(services.deferrer.pending(), 0)


func test_the_deferrer_teardown_clears_its_queue_and_is_safe_twice() -> void:
	var deferrer: Deferrer = Deferrer.new(10, Log.new(RecordingLogSink.new()))
	var hearer: Hearer = Hearer.new("x", [] as Array[String])
	deferrer.defer(hearer._on_got)
	assert_eq(deferrer.pending(), 1)

	deferrer.teardown()
	deferrer.teardown()

	assert_eq(deferrer.pending(), 0)
