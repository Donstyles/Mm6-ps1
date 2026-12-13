## The migration steps of bindings.json (ADR-0015 Decision 5; an older table is migrated, never discarded). Step `n` is a static function from
## the parsed body of version `n` to version `n + 1`, carrying frozen copies of the names it needs
## and never reading live rows; it returns null when it cannot. None yet: the file is at version 1.
## A new step is one function here, its entry in `chain`, and a fixture of the old version in
## `tests/fixtures/settings/`.
class_name BindingsSteps
extends RefCounted


## The steps in order; this build's version is their number plus 1.
static func chain() -> Array[Callable]:
	var steps: Array[Callable] = []
	return steps
