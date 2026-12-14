## Creature behaviour's data (ADR-0007; ADR-0020 Decision 11): `creatures_activity_knobs.json`, a
## required knobs file, read once at Boot into the sealed `ActivityKnobs`. A knob outside its range
## is held to the nearest limit and reported (`Bad.CLAMP`); a wrong kind (a word in a number)
## refuses the file, so Boot stops naming it. `activity_interval` takes Game flow's
## `max_world_step` as a lower limit too (ADR-0020 Decision 11: "at least `max_world_step`").
## `activity_settle_max` is held to nothing: a 0, a fraction or a missing value refuses the file
## (story 107).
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

## ADR-0020 Decision 8's `place_pieces_max`: the upper limit of `activity_settle_max`.
const PLACE_PIECES_MAX: int = 4096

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
	# ADR-0020 amendment 2026-12-14 (b) (story 107): a whole number of pieces above 0, no hold: a
	# 0, a fraction or a missing value refuses the file and stops Boot naming the field. 4,096 is
	# `place_pieces_max` (ADR-0020 Decision 8): no job settles more than the place holds. 32 shipped,
	# from story 110's sweep (its Builder notes, the PERF lines); story 107 shipped 48.
	k.whole(&"activity_settle_max", 1, PLACE_PIECES_MAX, &"pieces") \
			.means("Most pieces the activity recompute job settles in one frame, across its classes' searches (ADR-0020 amendment 2026-12-14 (b)). 32 is story 110's measurement (story 107 lead ruling 6: the largest value whose 99th-percentile job frame that does not cut stays inside 0.4 ms at x 1.5): on the two-floor place, 256 placements, the container, over two sweeps after the listing moved into the slices, 99th percentile 0.242 to 0.253 ms at 32 and 0.317 to 0.332 ms at 48; 8 frames a job. Story 107 had 48 (99th percentile 0.219 to 0.255 ms before the listing moved). The cut frame measured 0.50 to 0.64 ms mean at every sliced value, over 0.4 ms at x 1.5, and awaits a lead ruling (story 110). Measured again on the real creature store.").owned_by(_OWNER)
	knobs_file(ACTIVITY_FILE_ID, 1, true, k, ActivityKnobs.from_row)
