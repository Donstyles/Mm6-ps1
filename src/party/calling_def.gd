## One calling, a row of `assets/data/party/party_callings.json` (GDD rule 3; ADR-0018 Key
## Interfaces' `CallingDef`; ADR-0007 Decision 7): the six things a calling gives, sealed after
## Boot, and the working name a hero loaded with an empty name takes (`default_hero_name`, epic lead
## ruling 4, story 020). The shown name is the text key `party.calling.<id>.name`.
##
## Example:
## [codeblock]
## var callings: Array[CallingDef] = catalog.records(PartySchema.CALLINGS_FILE_ID)
## var limit: int = PartyFormulas.max_health_base(callings[0].base_health,
##         callings[0].spread[&"grit"], callings[0].health_per_grit)
## [/codeblock]
class_name CallingDef
extends RefCounted

## The text key pattern of a calling's name, filled from the id (ADR-0007 Decision 9).
const NAME_KEY_PATTERN: String = "party.calling.%s.name"

## The calling's id, such as `warden`.
var id: StringName:
	set(value):
		if _write_ok(&"id"):
			id = value
## The text key of the calling's name, `party.calling.<id>.name`; not a field of the file.
var name_key: StringName:
	set(value):
		if _write_ok(&"name_key"):
			name_key = value
## Base health (formula 3; safe 10 to 80).
var base_health: int:
	set(value):
		if _write_ok(&"base_health"):
			base_health = value
## Health per point of final Grit (formula 3; safe 1 to 6).
var health_per_grit: int:
	set(value):
		if _write_ok(&"health_per_grit"):
			health_per_grit = value
## The casting attribute: `&""` for none, `wits` or `spirit` (rule 3).
var casting: StringName:
	set(value):
		if _write_ok(&"casting"):
			casting = value
## Base mana (formula 4; safe 0 to 40); 0 when `casting` is none.
var base_mana: int:
	set(value):
		if _write_ok(&"base_mana"):
			base_mana = value
## Mana per point of the casting attribute (formula 4; safe 0 to 5); 0 when `casting` is none.
var mana_per_point: int:
	set(value):
		if _write_ok(&"mana_per_point"):
			mana_per_point = value
## The starting spread of natural attributes, attribute id to value (rule 3), adding up to
## `start_attr_total`. Read-only.
var spread: Dictionary[StringName, int]:
	set(value):
		if _write_ok(&"spread"):
			spread = value
## The name a hero loaded from a save with an empty name takes (Edge Cases "The party and its
## records": "an empty one becomes the calling's name"; epic lead ruling 4). Words, not a text key
## (H&P holds no `Text`), 1 to `PartySchema.DEFAULT_NAME_MAX` characters; cut to `hero_name_max`
## when used.
var default_hero_name: String:
	set(value):
		if _write_ok(&"default_hero_name"):
			default_hero_name = value

var _sealed: bool = false:
	set(value):
		if _sealed and not value:
			push_error("CallingDef: a sealed record cannot be reopened")
			return
		_sealed = value


## Builds a sealed record from a checked row (ADR-0007 Decision 7); checks nothing. The row's
## `spread` is already the read-only lookup `spread_from_row` made.
static func from_row(row: Dictionary) -> CallingDef:
	var record: CallingDef = CallingDef.new()
	record.id = row["id"]
	record.name_key = StringName(NAME_KEY_PATTERN % row["id"])
	record.base_health = row["base_health"]
	record.health_per_grit = row["health_per_grit"]
	record.casting = row["casting"]
	record.base_mana = row["base_mana"]
	record.mana_per_point = row["mana_per_point"]
	record.spread = row["spread"]
	record.default_hero_name = String(row["default_hero_name"])
	record._sealed = true
	return record


## Builds the read-only spread lookup from the checked `spread` object (the object field's maker).
static func spread_from_row(row: Dictionary) -> Dictionary[StringName, int]:
	var made: Dictionary[StringName, int] = {}
	for key: Variant in row:
		made[StringName(str(key))] = int(row[key])
	made.make_read_only()
	return made


## Returns true when the calling casts (its casting attribute is not none).
func casts() -> bool:
	return casting != &""


func _write_ok(field: StringName) -> bool:
	if _sealed:
		push_error("CallingDef is read-only: %s" % field)
	return not _sealed
