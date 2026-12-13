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
			&"Deferrer": services.deferrer, &"Text": services.text, &"OptionsView": services.settings}


func _listeners(services: Services) -> Dictionary:
	return {"Game flow": services.game_flow, "Input": services.input, "Settings": services.settings,
			"options handout": services.options_handout, "kit": services.kit,
			"Sound": services.sound}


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
