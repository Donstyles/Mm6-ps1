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

## Arguments for each real `wire_<module>`, built with the module's real classes or fakes. A new
## wire method with no entry fails `test_every_real_wire_method_has_arguments_here`.
var _real_args: Dictionary = {}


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


func test_every_real_wire_method_has_arguments_here() -> void:
	for method: StringName in WireCheck.wire_methods(Wiring):
		assert_true(_real_args.has(method), "no arguments for %s in this test" % method)


func test_the_real_wiring_reports_nothing() -> void:
	var wiring: Wiring = Wiring.new()
	for method: StringName in WireCheck.wire_methods(Wiring):
		wiring.callv(method, _real_args.get(method, []))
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
