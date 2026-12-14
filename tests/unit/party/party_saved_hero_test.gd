## Heroes and party story 020 (lead ruling 1): `PartyRules.correct_saved_hero`, a saved hero record
## checked and brought into range, pure (GDD rule 20; Edge Cases "The party and its records";
## AC-22; ADR-0018 Decision 9 step 1; ADR-0003 Decision 9). A calling the data no longer has
## refuses; a natural value outside [`attr_min`, `attr_natural_max`], a pool below 0 or above
## `pool_limit_cap`, an empty or long name are corrected, one line each. No module is built.
extends "res://tests/support/test_case.gd"

# The GDD's knobs: attr_min 1, attr_natural_max 50, pool_limit_cap 999, hero_name_max 14.
const NATURAL_MAX: int = 50
const ATTR_MIN: int = 1
const CAP: int = 999
const NAME_MAX: int = 14
const TWENTY: String = "Aldithwynnebertha Ro"
const FOURTEEN: String = "Aldithwynneber"
const WARDEN_SPREAD: Array[int] = [14, 12, 9, 16, 9, 12, 12]

var _callings: Dictionary[StringName, CallingDef] = {}
var _tuning: PartyTuning = null


func before_each() -> void:
	var harness: DataHarness = PartyData.load_files(PartyData.files())
	_callings.clear()
	for calling: CallingDef in harness.catalog.records(PartySchema.CALLINGS_FILE_ID):
		_callings[calling.id] = calling
	_tuning = harness.catalog.knobs(PartySchema.KNOBS_FILE_ID) as PartyTuning


func after_each() -> void:
	_callings.clear()
	_tuning = null


# A whole, in-range saved Warden in code slot `slot`, as the store hands it back.
func _warden(slot: int = 0) -> Dictionary:
	var saved: Dictionary = {"slot": slot + 1, "name_text": "Aldith", "calling": &"warden",
			"portrait_set": &"aldith", "voice_set": &"voice_a", "health": 80, "mana": 0}
	for i: int in PartyData.ATTRIBUTES.size():
		saved[String(PartyData.ATTRIBUTES[i])] = WARDEN_SPREAD[i]
	return saved


func _correct(saved: Dictionary, slot: int = 0) -> SavedHero:
	var hero: SavedHero = SavedHero.new()
	var refusal: StringName = PartyRules.correct_saved_hero(slot, saved, _callings, _tuning, hero)
	assert_eq(refusal, &"", "the saved hero is accepted")
	return hero


func _with(changes: Dictionary, slot: int = 0) -> Dictionary:
	var saved: Dictionary = _warden(slot)
	saved.merge(changes, true)
	return saved


# ---- a clean record ---------------------------------------------------------------------------

func test_a_record_in_range_is_taken_as_saved_with_no_correction() -> void:
	# Act
	var hero: SavedHero = _correct(_warden(2), 2)
	# Assert
	assert_eq(hero.slot, 2)
	assert_eq(hero.name_text, "Aldith")
	assert_eq(hero.calling, &"warden")
	assert_eq(hero.portrait_set, &"aldith")
	assert_eq(hero.voice_set, &"voice_a")
	assert_eq(hero.naturals[&"grit"], 16)
	assert_eq(hero.naturals.size(), 7)
	assert_eq([hero.health, hero.health_set, hero.mana, hero.mana_set], [80, true, 0, true])
	assert_eq(hero.corrections, [] as Array[String])


func test_text_fields_saved_as_strings_are_read_as_ids() -> void:
	# Arrange: a decoded save holds strings, not StringNames
	var saved: Dictionary = _with({"calling": "warden", "portrait_set": "aldith", "voice_set": "voice_a"})
	# Act
	var hero: SavedHero = _correct(saved)
	# Assert
	assert_eq([hero.calling, hero.portrait_set, hero.voice_set], [&"warden", &"aldith", &"voice_a"])
	assert_eq(hero.corrections, [] as Array[String])


# ---- the refusal: a calling the data no longer has --------------------------------------------

func test_an_unknown_calling_refuses_the_hero() -> void:
	# Arrange
	var hero: SavedHero = SavedHero.new()
	# Act
	var refusal: StringName = PartyRules.correct_saved_hero(1, _with({"calling": &"berserker"}, 1), _callings, _tuning, hero)
	# Assert
	assert_eq(refusal, PartyRules.UNKNOWN_CALLING)
	assert_eq(hero.calling, &"berserker")
	assert_eq(hero.slot, 1)


func test_a_missing_or_empty_calling_refuses_the_hero() -> void:
	# Arrange
	var missing: Dictionary = _warden()
	missing.erase("calling")
	var hero: SavedHero = SavedHero.new()
	# Act
	var without: StringName = PartyRules.correct_saved_hero(0, missing, _callings, _tuning, hero)
	var empty: StringName = PartyRules.correct_saved_hero(0, _with({"calling": &""}), _callings, _tuning, hero)
	var not_text: StringName = PartyRules.correct_saved_hero(0, _with({"calling": 3}), _callings, _tuning, hero)
	# Assert
	assert_eq([without, empty, not_text], [PartyRules.UNKNOWN_CALLING, PartyRules.UNKNOWN_CALLING, PartyRules.UNKNOWN_CALLING])


# ---- natural values ---------------------------------------------------------------------------

func test_a_natural_of_60_becomes_50_with_one_line() -> void:
	# Act
	var hero: SavedHero = _correct(_with({"brawn": 60}))
	# Assert
	assert_eq(hero.naturals[&"brawn"], NATURAL_MAX)
	assert_eq(hero.corrections.size(), 1, str(hero.corrections))
	if hero.corrections.size() == 1:
		assert_true(hero.corrections[0].contains("brawn") and hero.corrections[0].contains("60"), hero.corrections[0])


func test_a_natural_of_0_becomes_1_with_one_line() -> void:
	# Act
	var hero: SavedHero = _correct(_with({"aim": 0}))
	# Assert
	assert_eq(hero.naturals[&"aim"], ATTR_MIN)
	assert_eq(hero.corrections.size(), 1, str(hero.corrections))


func test_naturals_at_1_and_at_50_are_kept_with_no_line() -> void:
	# Act
	var hero: SavedHero = _correct(_with({"aim": ATTR_MIN, "brawn": NATURAL_MAX}))
	# Assert
	assert_eq([hero.naturals[&"aim"], hero.naturals[&"brawn"]], [ATTR_MIN, NATURAL_MAX])
	assert_eq(hero.corrections, [] as Array[String])


func test_a_missing_natural_takes_the_callings_starting_value_with_one_line() -> void:
	# Arrange
	var saved: Dictionary = _warden()
	saved.erase("grit")
	saved["wits"] = "nine"
	# Act
	var hero: SavedHero = _correct(saved)
	# Assert
	assert_eq([hero.naturals[&"grit"], hero.naturals[&"wits"]], [16, 9])
	assert_eq(hero.corrections.size(), 2, str(hero.corrections))


# ---- pools ------------------------------------------------------------------------------------

func test_health_of_minus_5_becomes_0_with_one_line() -> void:
	# Act
	var hero: SavedHero = _correct(_with({"health": -5}))
	# Assert
	assert_eq([hero.health, hero.health_set], [0, true])
	assert_eq(hero.corrections.size(), 1, str(hero.corrections))


func test_pools_above_the_cap_become_the_cap_and_mana_below_0_becomes_0() -> void:
	# Act
	var hero: SavedHero = _correct(_with({"health": CAP + 1, "mana": -1}))
	# Assert
	assert_eq([hero.health, hero.mana], [CAP, 0])
	assert_eq(hero.corrections.size(), 2, str(hero.corrections))


func test_a_pool_above_its_limit_but_inside_the_cap_is_no_correction() -> void:
	# Act: 200 is above a Warden's 108, which the build holds when it ends
	var hero: SavedHero = _correct(_with({"health": 200}))
	# Assert
	assert_eq(hero.health, 200)
	assert_eq(hero.corrections, [] as Array[String])


func test_a_missing_pool_is_left_unset_with_one_line() -> void:
	# Arrange
	var saved: Dictionary = _warden()
	saved.erase("mana")
	# Act
	var hero: SavedHero = _correct(saved)
	# Assert
	assert_false(hero.mana_set, "the build fills it to the limit")
	assert_true(hero.health_set)
	assert_eq(hero.corrections.size(), 1, str(hero.corrections))


# ---- names ------------------------------------------------------------------------------------

func test_an_empty_name_becomes_the_callings_default_hero_name_with_one_line() -> void:
	# Act
	var hero: SavedHero = _correct(_with({"name_text": ""}))
	# Assert
	assert_eq(hero.name_text, _callings[&"warden"].default_hero_name)
	assert_eq(hero.name_text, "Warden")
	assert_eq(hero.corrections.size(), 1, str(hero.corrections))


func test_a_default_hero_name_longer_than_hero_name_max_is_cut_to_it() -> void:
	# Arrange: Scrivener (9) at a hero_name_max of 8
	var harness: DataHarness = PartyData.load_files(PartyData.files({"knobs": {"hero_name_max": 8}}))
	var tuning: PartyTuning = harness.catalog.knobs(PartySchema.KNOBS_FILE_ID) as PartyTuning
	var hero: SavedHero = SavedHero.new()
	# Act
	PartyRules.correct_saved_hero(0, _with({"calling": &"scrivener", "name_text": ""}), _callings, tuning, hero)
	# Assert
	assert_eq(hero.name_text, "Scrivene")


func test_a_missing_name_becomes_the_callings_default_hero_name() -> void:
	# Arrange
	var saved: Dictionary = _with({"calling": &"scrivener"})
	saved.erase("name_text")
	# Act
	var hero: SavedHero = _correct(saved)
	# Assert
	assert_eq(hero.name_text, "Scrivener")
	assert_eq(hero.corrections.size(), 1, str(hero.corrections))


func test_a_20_character_name_is_cut_to_its_first_14_with_one_line() -> void:
	# Act
	var hero: SavedHero = _correct(_with({"name_text": TWENTY}))
	# Assert
	assert_eq(hero.name_text, FOURTEEN)
	assert_eq(hero.name_text.length(), NAME_MAX)
	assert_eq(hero.corrections.size(), 1, str(hero.corrections))


func test_a_name_of_exactly_14_is_kept_and_15_is_cut() -> void:
	# Act
	var at_14: SavedHero = _correct(_with({"name_text": FOURTEEN}))
	var at_15: SavedHero = _correct(_with({"name_text": FOURTEEN + "x"}))
	# Assert
	assert_eq([at_14.name_text, at_14.corrections.size()], [FOURTEEN, 0])
	assert_eq([at_15.name_text, at_15.corrections.size()], [FOURTEEN, 1])


# ---- the slot field and the id sets -------------------------------------------------------------

func test_a_slot_field_other_than_the_ids_is_reported_and_the_id_decides() -> void:
	# Act
	var hero: SavedHero = _correct(_with({"slot": 3}, 0), 0)
	# Assert
	assert_eq(hero.slot, 0)
	assert_eq(hero.corrections.size(), 1, str(hero.corrections))


func test_missing_portrait_and_voice_sets_become_empty_with_one_line_each() -> void:
	# Arrange
	var saved: Dictionary = _warden()
	saved.erase("portrait_set")
	saved.erase("voice_set")
	# Act
	var hero: SavedHero = _correct(saved)
	# Assert
	assert_eq([hero.portrait_set, hero.voice_set], [&"", &""])
	assert_eq(hero.corrections.size(), 2, str(hero.corrections))


# ---- the criterion's five together --------------------------------------------------------------

func test_the_five_out_of_range_values_give_one_line_each_naming_the_slot() -> void:
	# Arrange
	var saved: Dictionary = _with({"brawn": 60, "aim": 0, "health": -5, "name_text": TWENTY}, 3)
	# Act
	var hero: SavedHero = _correct(saved, 3)
	# Assert
	assert_eq([hero.naturals[&"brawn"], hero.naturals[&"aim"], hero.health, hero.name_text],
			[NATURAL_MAX, ATTR_MIN, 0, FOURTEEN])
	assert_eq(hero.corrections.size(), 4, str(hero.corrections))
	for line: String in hero.corrections:
		assert_true(line.begins_with("saved hero 4:"), line)


func test_out_is_cleared_before_it_is_filled() -> void:
	# Arrange
	var hero: SavedHero = SavedHero.new()
	PartyRules.correct_saved_hero(0, _with({"brawn": 60}), _callings, _tuning, hero)
	# Act
	PartyRules.correct_saved_hero(1, _warden(1), _callings, _tuning, hero)
	# Assert
	assert_eq(hero.corrections, [] as Array[String])
	assert_eq(hero.slot, 1)
