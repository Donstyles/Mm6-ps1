## Heroes and party's test data, built in memory (story 001): the GDD's knobs (Tuning Knobs), the
## six callings of rule 3, the first party of rule 22 and the party's nine stat rows (rule 12), and
## a loader over a `MemoryDataSource`. No file is read.
##
## Example:
## [codeblock]
## var harness: DataHarness = PartyData.load_files(PartyData.files({"knobs": {"attr_step": 0}}))
## [/codeblock]
class_name PartyData
extends RefCounted

## Where Heroes and party's files live under the data root.
const ROOT: String = "res://assets/data/party/"
## The seven attributes, in the GDD's order (rule 4).
const ATTRIBUTES: Array[StringName] = [&"brawn", &"aim", &"quickness", &"grit", &"wits", &"spirit", &"fortune"]


## The knobs at the GDD's current values (Tuning Knobs), with `overrides` merged over them.
static func knobs(overrides: Dictionary = {}) -> Dictionary:
	var values: Dictionary = {
		"attr_baseline": 10, "attr_step": 4, "attr_natural_max": 50, "attr_final_max": 99,
		"attr_min": 1, "start_attr_total": 84, "pool_limit_cap": 999, "hurt_pct": 50,
		"grave_pct": 25, "flat_limit_low": -999, "flat_limit_high": 999, "pct_limit_low": -100,
		"pct_limit_high": 500, "max_modifiers_per_bearer": 128, "hero_name_max": 14,
	}
	values.merge(overrides, true)
	return values


## Rule 3's six callings, both tables, in the GDD's order.
static func calling_rows() -> Array:
	return [
		_calling("warden", 44, 4, "", 0, 0, [14, 12, 9, 16, 9, 12, 12]),
		_calling("hewer", 36, 4, "", 0, 0, [18, 12, 10, 14, 8, 10, 12]),
		_calling("outrider", 30, 3, "", 0, 0, [11, 16, 17, 11, 10, 9, 10]),
		_calling("wayfarer", 28, 3, "wits", 6, 1, [12, 13, 12, 12, 13, 10, 12]),
		_calling("tender", 24, 3, "spirit", 10, 2, [10, 10, 11, 12, 11, 17, 13]),
		_calling("scrivener", 18, 2, "wits", 12, 3, [7, 11, 12, 9, 18, 13, 14]),
	]


## Rule 22's first party, slots 1 to 4.
static func first_party_rows() -> Array:
	return [
		_hero(1, "Aldith", "warden", "aldith", "voice_a"),
		_hero(2, "Corm", "hewer", "corm", "voice_b"),
		_hero(3, "Wenna", "outrider", "wenna", "voice_a"),
		_hero(4, "Tobin", "scrivener", "tobin", "voice_b"),
	]


## Rule 12's nine hero stats this system owns: seven attributes and the two limits.
static func stat_rows() -> Array:
	var rows: Array = []
	for attribute: StringName in ATTRIBUTES:
		rows.append(_stat(String(attribute), "natural", 1, 99, 0))
	rows.append(_stat("max_health", "calling", 1, 999, 1))
	rows.append(_stat("max_mana", "calling", 0, 999, 1))
	return rows


## Heroes and party's four files. `parts` may hold `knobs` (overrides), `callings`,
## `first_party` and `stats` (whole row lists).
static func files(parts: Dictionary = {}) -> Dictionary:
	return {
		ROOT + "party_knobs.json": DataHarness.knobs_text(knobs(parts.get("knobs", {}))),
		ROOT + "party_callings.json": DataHarness.rows_text(parts.get("callings", calling_rows())),
		ROOT + "party_first_party.json": DataHarness.rows_text(parts.get("first_party", first_party_rows())),
		ROOT + "party_stats.json": DataHarness.rows_text(parts.get("stats", stat_rows())),
	}


## The files with the knobs file's `knob` left out.
static func files_without_knob(knob: String) -> Dictionary:
	var values: Dictionary = knobs()
	values.erase(knob)
	var made: Dictionary = files()
	made[ROOT + "party_knobs.json"] = DataHarness.knobs_text(values)
	return made


## Loads `files` with a new `PartySchema`.
static func load_files(made: Dictionary) -> DataHarness:
	return DataHarness.run(made, [PartySchema.new()] as Array[Schema])


## A copy of `rows` with `changes` merged over row `index` (a nested `spread` is replaced whole).
static func with_row(rows: Array, index: int, changes: Dictionary) -> Array:
	var copy: Array = rows.duplicate(true)
	(copy[index] as Dictionary).merge(changes, true)
	return copy


## A spread object from seven values in rule 4's order.
static func spread(values: Array) -> Dictionary:
	var made: Dictionary = {}
	for i: int in ATTRIBUTES.size():
		made[String(ATTRIBUTES[i])] = values[i]
	return made


static func _calling(id: String, base_health: int, per_grit: int, casting: String, base_mana: int, per_point: int, spread_values: Array) -> Dictionary:
	return {
		"id": id, "base_health": base_health, "health_per_grit": per_grit, "casting": casting,
		"base_mana": base_mana, "mana_per_point": per_point, "spread": spread(spread_values),
	}


static func _hero(slot: int, hero_name: String, calling: String, portrait: String, voice: String) -> Dictionary:
	return {"slot": slot, "name_text": hero_name, "calling": calling, "portrait_set": portrait, "voice_set": voice}


static func _stat(stat_name: String, base: String, lowest: int, highest: int, tier: int) -> Dictionary:
	return {
		"name": stat_name, "bearer": "hero", "base": base, "base_value": 0, "lowest": lowest,
		"highest": highest, "step": "whole", "tier": tier, "owner": "party",
	}
