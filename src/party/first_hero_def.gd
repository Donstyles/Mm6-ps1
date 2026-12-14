## One hero of the first party, a row of `assets/data/party/party_first_party.json` (GDD rule 22;
## ADR-0018 Key Interfaces' `FirstHeroDef`; ADR-0007 Decision 7), sealed after Boot. Each hero
## starts at its calling's spread (rule 22).
##
## Example:
## [codeblock]
## var heroes: Array[FirstHeroDef] = catalog.records(PartySchema.FIRST_PARTY_FILE_ID)
## var code_slot: int = heroes[0].slot - 1  # ADR-0006 D2 numbers slots 0 to 3
## [/codeblock]
class_name FirstHeroDef
extends RefCounted

## The slot as the GDD and the file number it, 1 to 4 (rule 1); code slots are this minus 1.
var slot: int:
	set(value):
		if _write_ok(&"slot"):
			slot = value
## The hero's name: the player's words, not a text key (ADR-0018 `HeroRecord.name_text`),
## 1 to `hero_name_max` characters.
var name_text: String:
	set(value):
		if _write_ok(&"name_text"):
			name_text = value
## The id of the hero's calling, a row of `party_callings` (rule 3).
var calling: StringName:
	set(value):
		if _write_ok(&"calling"):
			calling = value
## The hero's portrait set (rule 2).
var portrait_set: StringName:
	set(value):
		if _write_ok(&"portrait_set"):
			portrait_set = value
## The hero's voice set (rule 2).
var voice_set: StringName:
	set(value):
		if _write_ok(&"voice_set"):
			voice_set = value

var _sealed: bool = false:
	set(value):
		if _sealed and not value:
			push_error("FirstHeroDef: a sealed record cannot be reopened")
			return
		_sealed = value


## Builds a sealed record from a checked row (ADR-0007 Decision 7); checks nothing.
static func from_row(row: Dictionary) -> FirstHeroDef:
	var record: FirstHeroDef = FirstHeroDef.new()
	record.slot = row["slot"]
	record.name_text = String(row["name_text"])
	record.calling = row["calling"]
	record.portrait_set = row["portrait_set"]
	record.voice_set = row["voice_set"]
	record._sealed = true
	return record


func _write_ok(field: StringName) -> bool:
	if _sealed:
		push_error("FirstHeroDef is read-only: %s" % field)
	return not _sealed
