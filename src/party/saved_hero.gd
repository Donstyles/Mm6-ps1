## One hero read back from a save and brought into range (heroes-and-party story 020; GDD rule 20,
## Edge Cases "The party and its records"; ADR-0018 Decision 9 step 1; ADR-0003 Decision 9). Filled
## by `PartyRules.correct_saved_hero` from the fields the store hands back; the build from a save
## puts it into the module's store once every saved hero has passed. Caller-owned, reused as `out`
## and cleared by the callee before filling (ADR-0018 Guideline 4).
##
## The field names are the saved record's (`game/party/hero/<slot + 1>`, kind `hero`, story 019):
## `HeroesAndParty` registers and writes them by these constants.
##
## Example:
## [codeblock]
## var hero: SavedHero = SavedHero.new()
## var refusal: StringName = PartyRules.correct_saved_hero(0, {"calling": &"warden"}, callings, tuning, hero)
## hero.corrections   # one line per field brought into range
## [/codeblock]
class_name SavedHero
extends RefCounted

## The saved slot, 1 to 4 (the id's number).
const FIELD_SLOT: String = "slot"
## The hero's name, the player's words.
const FIELD_NAME: String = "name_text"
## The calling's id, looked up in the callings table (ADR-0003 Decision 9).
const FIELD_CALLING: String = "calling"
## The portrait set's id.
const FIELD_PORTRAIT: String = "portrait_set"
## The voice set's id.
const FIELD_VOICE: String = "voice_set"
## The current health.
const FIELD_HEALTH: String = "health"
## The current mana.
const FIELD_MANA: String = "mana"

## The hero's slot, 0 to 3 (EPIC producer decision 4).
var slot: int = 0
## The name, cut to `hero_name_max` or the calling's `default_hero_name` when empty.
var name_text: String = ""
## The calling's id; `&""` when the record named none.
var calling: StringName = &""
## The portrait set's id.
var portrait_set: StringName = &""
## The voice set's id.
var voice_set: StringName = &""
## Each attribute's natural value, attribute id to value, in [`attr_min`, `attr_natural_max`].
var naturals: Dictionary[StringName, int] = {}
## The health, in [0, `pool_limit_cap`]; meaningful when `health_set`.
var health: int = 0
## False when the record held no usable health: the build fills it to the limit.
var health_set: bool = false
## The mana, in [0, `pool_limit_cap`]; meaningful when `mana_set`.
var mana: int = 0
## False when the record held no usable mana: the build fills it to the limit.
var mana_set: bool = false
## One line per correction, each naming the slot (1 to 4), the field, what was saved and what it
## became. The build logs each as one warning (a report, not an announcement).
var corrections: Array[String] = []


## The fields of rule 2's saved record, other than the seven attributes, in the order registered.
static func record_fields() -> Array[String]:
	return [FIELD_SLOT, FIELD_NAME, FIELD_CALLING, FIELD_PORTRAIT, FIELD_VOICE]


## Resets every field to its starting value.
func clear() -> void:
	slot = 0
	name_text = ""
	calling = &""
	portrait_set = &""
	voice_set = &""
	naturals.clear()
	health = 0
	health_set = false
	mana = 0
	mana_set = false
	corrections.clear()
