## The platform spine's data: the required knobs file `core_knobs`.
class_name CoreSchema
extends Schema


## Declares `assets/data/core/core_knobs.json`.
func _init() -> void:
	super(&"core")
	var knobs: RowSpec = RowSpec.new()
	# No on_bad: a wrong cap is a shipped-data fault, so the file is refused (Decision 5 default).
	knobs.whole(&"deferred_calls_max", 1, 100000, &"calls") \
		.means("Most calls the Deferrer holds before it reports an overflow (ADR-0006 Decision 8).") \
		.owned_by(&"ADR-0006")
	knobs_file(&"core_knobs", 1, true, knobs, CoreKnobs.from_row)
