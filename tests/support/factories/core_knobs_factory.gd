## Builds the core knobs record for other modules' tests (ADR-0005's `CoreKnobsFactory.defaults()`).
class_name CoreKnobsFactory
extends RefCounted


## Returns a sealed record with the values the shipped file gives.
static func defaults() -> CoreKnobs:
	return CoreKnobs.from_row({"deferred_calls_max": 1000})
