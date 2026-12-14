## Story 006: every narrow base is abstract, stateless and takes no `_init` parameters
## (ADR-0005 Validation 7, Decision 3).
##
## Each story that declares a narrow base appends one instance of a class that extends it to
## `_base_witnesses()` (ADR-0005 D3's table: `AppExit`, `ClockSource`, `DataSource`, `WindowSize`,
## ...). The base script is reached through the witness's `class_name`, never `load("...gd")`.
extends "res://tests/support/test_case.gd"


var _witness_log: Array[String] = []
var _witness_journal: Array[StringName] = []


## One instance per narrow base, each of a fake or real class that extends it directly.
## Appended to by the stories that add a base.
func _base_witnesses() -> Array[Object]:
	return [
		RecordingLogSink.new(),  # LogSink
		FixedChance.new(),  # ChanceSource
		RecordingAppExit.new(),  # AppExit
		ManualClockSource.new(ClockWriter.new(ClockView.new())),  # ClockSource
		RecordingLoadingTask.new(&"witness", _witness_log),  # LoadingTask
		RecordingModeRequests.new(),  # ModeRequests
		RecordingModeChoices.new(),  # ModeChoices
		RecordingCollectStep.new(),  # CollectStep
		RecordingSaveWriter.new(&"w", _witness_journal),  # SaveWriter
		FakeParty.new(),  # PartyStats
		FakeParty.new().pools(),  # PartyPools
		RecordingBuildPart.new(&"w", _witness_journal),  # PartyBuildPart
		RecordingPlaceTasks.new(),  # PlaceTasks
	]


func _base_of(witness: Object) -> Script:
	return (witness.get_script() as Script).get_base_script()


# Names of the member variables a script declares itself (not its category rows).
func _declared_vars(script: Script) -> Array[String]:
	var names: Array[String] = []
	for property: Dictionary in script.get_script_property_list():
		if int(property["usage"]) & PROPERTY_USAGE_SCRIPT_VARIABLE != 0:
			names.append(String(property["name"]))
	return names


# Largest parameter count of any `_init` the script declares; 0 when it declares none.
func _init_parameter_count(script: Script) -> int:
	var most: int = 0
	for method: Dictionary in script.get_script_method_list():
		if method["name"] == "_init":
			most = maxi(most, (method["args"] as Array).size())
	return most


func test_every_base_is_abstract() -> void:
	for witness: Object in _base_witnesses():
		var base: Script = _base_of(witness)
		assert_not_null(base)
		assert_true(base.is_abstract(), "%s is not @abstract" % base.resource_path)


func test_every_base_declares_no_var() -> void:
	for witness: Object in _base_witnesses():
		var base: Script = _base_of(witness)
		assert_eq(_declared_vars(base), [] as Array[String], base.resource_path)


func test_every_base_declares_no_init_with_parameters() -> void:
	for witness: Object in _base_witnesses():
		var base: Script = _base_of(witness)
		assert_eq(_init_parameter_count(base), 0, base.resource_path)


func test_the_checks_do_see_a_var_and_a_concrete_class() -> void:
	# A check never seen to fail proves nothing: the concrete sink has a var and is not abstract.
	var concrete: Script = RecordingLogSink.new().get_script() as Script

	assert_eq(_declared_vars(concrete), ["entries"] as Array[String])
	assert_false(concrete.is_abstract())


func test_the_init_check_sees_a_parameter() -> void:
	var with_parameter: Script = SeededChance.new(NullLog.new()).get_script() as Script

	assert_eq(_init_parameter_count(with_parameter), 1)


func test_the_save_and_place_witnesses_reach_their_bases_at_the_named_paths() -> void:
	# Story 006b: each witness extends its base directly, and the base lives where ADR-0005's Key
	# Interfaces put it.
	var collect_step: Object = RecordingCollectStep.new()
	var save_writer: Object = RecordingSaveWriter.new(&"w", _witness_journal)
	var place_tasks: Object = RecordingPlaceTasks.new()

	assert_true(collect_step is CollectStep)
	assert_true(save_writer is SaveWriter)
	assert_true(place_tasks is PlaceTasks)
	assert_eq(_base_of(collect_step).resource_path, "res://src/persistence/save/collect_step.gd")
	assert_eq(_base_of(save_writer).resource_path, "res://src/persistence/save/save_writer.gd")
	assert_eq(_base_of(place_tasks).resource_path, "res://src/world/place_tasks.gd")
