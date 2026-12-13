## The migration chains of the two files (ADR-0015 Decision 5). Step `n` is a `Callable` taking
## the parsed `Dictionary` of version `n` and returning the one of `n + 1`, or null when it fails.
## This build's version of a file is its number of steps plus 1.
class_name SettingsMigrations
extends RefCounted

var _options_steps: Array[Callable]
var _bindings_steps: Array[Callable]


## Builds chains from the steps; tests pass their own.
func _init(options_steps: Array[Callable], bindings_steps: Array[Callable]) -> void:
	_options_steps = options_steps
	_bindings_steps = bindings_steps


## The chains shipped with this build (`src/settings/migrations/`; none yet: both files are at version 1).
static func shipped() -> SettingsMigrations:
	return SettingsMigrations.new(OptionsSteps.chain(), BindingsSteps.chain())


## This build's version of settings.json.
func options_version() -> int:
	return _options_steps.size() + 1


## This build's version of bindings.json.
func bindings_version() -> int:
	return _bindings_steps.size() + 1


## Returns a migrated copy of `body` from `from_version`, or null when a step fails.
func migrate_options(body: Dictionary, from_version: int) -> Variant:
	return _migrate(_options_steps, body, from_version)


## Returns a migrated copy of `body` from `from_version`, or null when a step fails.
func migrate_bindings(body: Dictionary, from_version: int) -> Variant:
	return _migrate(_bindings_steps, body, from_version)


func _migrate(steps: Array[Callable], body: Dictionary, from_version: int) -> Variant:
	var current: Variant = body.duplicate(true)
	for index: int in range(from_version - 1, steps.size()):
		current = steps[index].call(current)
		if typeof(current) != TYPE_DICTIONARY:
			return null
		(current as Dictionary)["schema"] = index + 2
	return current
