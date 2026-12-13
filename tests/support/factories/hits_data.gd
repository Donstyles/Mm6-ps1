## Hits' test data, built in memory: the GDD's starting knobs (Tuning Knobs), Hits' own kind row
## (rule 18) and a loader over a `MemoryDataSource`. No file is read.
class_name HitsData
extends RefCounted

## Where Hits' files live under the data root.
const ROOT: String = "res://assets/data/hits/"


## The knobs at the GDD's current values (Tuning Knobs), with `overrides` merged over them.
static func knobs(overrides: Dictionary = {}) -> Dictionary:
	var values: Dictionary = {
		"glance_line": 20, "telling_line": 95, "glance_mult": 0.5, "telling_mult": 1.5,
		"lean_per_edge": 4, "fortune_lean": 2, "lean_limit": 40,
		"might_per_edge": 2, "armour_leak": 0.25, "ward_min": -100, "ward_max": 90, "turned_share": 0.5,
		"bearing_dead_zone": 0.2, "hero_footing": 20, "stagger_rest": 1.5, "max_targets_limit": 8,
		"safe_fall": 3.0, "fall_pct_start": 5, "fall_double_m": 2.5, "fall_pct_max": 100,
		"return_pct": 15, "fall_merge_time": 1.0, "max_shots": 64, "account_keep": 32,
	}
	values.merge(overrides, true)
	return values


## Rule 18's one kind of this document: `bodily`, which armour meets.
static func kind_rows() -> Array:
	return [{"id": "bodily", "armour_meets": true}]


## Hits' files from the given parts.
static func files(kinds: Array = kind_rows(), knob_overrides: Dictionary = {}) -> Dictionary:
	return {
		ROOT + "hits_tuning.json": DataHarness.knobs_text(knobs(knob_overrides)),
		ROOT + "hits_kinds.json": DataHarness.rows_text(kinds),
	}
