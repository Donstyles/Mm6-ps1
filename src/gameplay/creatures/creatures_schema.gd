## Creature behaviour's data (ADR-0007; ADR-0020 Decision 11): `creatures_activity_knobs.json`, a
## required knobs file, read once at Boot into the sealed `ActivityKnobs`. A knob outside its range
## is held to the nearest limit and reported (`Bad.CLAMP`); a wrong kind (a word in a number)
## refuses the file, so Boot stops naming it. `activity_interval` takes Game flow's
## `max_world_step` as a lower limit too (ADR-0020 Decision 11: "at least `max_world_step`").
##
## Example (a test; App lists it in `BootStages.shipped_schemas()`):
## [codeblock]
## var schemas: Array[Schema] = [CreaturesSchema.new()]
## var report: ValidationReport = catalog.load_all("res://assets/data", schemas)
## [/codeblock]
class_name CreaturesSchema
extends Schema

## The activity knobs file's id.
const ACTIVITY_FILE_ID: StringName = &"creatures_activity_knobs"

const _OWNER: StringName = &"creature-behaviour"


## Declares `assets/data/creatures/creatures_activity_knobs.json`.
func _init() -> void:
	super(&"creatures")
	var k: RowSpec = RowSpec.new()
	# ADR-0020 Decision 11: 0.1 to 1.0 s, and at least max_world_step.
	k.number(&"activity_interval", 0.1, 1.0, &"s").lo_from_knob(&"flow_tuning", &"max_world_step") \
			.on_bad(Bad.CLAMP) \
			.means("World seconds between two recomputes of the candidates (ADR-0020 Decision 6); at least max_world_step.").owned_by(_OWNER)
	# No record gives a range; 0 to 32 m is this story's proposal (Lead ruling needed).
	k.number(&"activity_margin", 0.0, 32.0, &"m").on_bad(Bad.CLAMP) \
			.means("Added to a kind's sense_reach for the sense distance (ADR-0020 Decision 6).").owned_by(_OWNER)
	# ADR-0020 Decision 11: 50 to 400 m.
	k.number(&"route_reach_max", 50.0, 400.0, &"m").on_bad(Bad.CLAMP) \
			.means("Most metres of path a route candidate may be from the party's piece (ADR-0020 Decision 6).").owned_by(_OWNER)
	# No record gives a range; 0.5 to 10 s is this story's proposal (Lead ruling needed).
	k.number(&"demote_delay", 0.5, 10.0, &"s").on_bad(Bad.CLAMP) \
			.means("Seconds a quiet creature is ranked below its tier before it moves down (ADR-0020 Decision 6).").owned_by(_OWNER)
	# The GDD's Tuning Knobs: 1.7 to 3.0 m.
	k.number(&"floor_gap", 1.7, 3.0, &"m").on_bad(Bad.CLAMP) \
			.means("Height between two pairs of feet past which, with the line cut, they are across a floor (rule 6).").owned_by(_OWNER)
	knobs_file(ACTIVITY_FILE_ID, 1, true, k, ActivityKnobs.from_row)
