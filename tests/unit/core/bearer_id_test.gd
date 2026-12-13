## `BearerId` (architecture section 13.5; ADR-0018 Decision 2; ADR-0006 Decision 5): a value
## record of `kind`, `slot` and `creature`, compared with `equals()`, made once per bearer by its
## owner and cached there.
extends "res://tests/support/test_case.gd"

## A creature number for the tests; any number the roster hands out.
const CREATURE_A: int = 7
## A second creature number.
const CREATURE_B: int = 8


func test_party_has_kind_party_and_no_slot_or_creature() -> void:
	var id: BearerId = BearerId.party()
	assert_eq(id.kind, BearerId.Kind.PARTY)
	assert_eq(id.slot, BearerId.NO_SLOT)
	assert_eq(id.creature, BearerId.NO_CREATURE)


func test_hero_has_kind_hero_and_its_slot() -> void:
	for slot: int in BearerId.HERO_SLOTS:
		var id: BearerId = BearerId.hero(slot)
		assert_eq(id.kind, BearerId.Kind.HERO)
		assert_eq(id.slot, slot)
		assert_eq(id.creature, BearerId.NO_CREATURE)


func test_creature_has_kind_creature_and_its_number() -> void:
	var id: BearerId = BearerId.for_creature(CREATURE_A)
	assert_eq(id.kind, BearerId.Kind.CREATURE)
	assert_eq(id.slot, BearerId.NO_SLOT)
	assert_eq(id.creature, CREATURE_A)


func test_equals_compares_values_not_instances() -> void:
	assert_true(BearerId.hero(2).equals(BearerId.hero(2)), "two records of hero 2")
	assert_true(BearerId.party().equals(BearerId.party()), "two records of the party")
	assert_true(BearerId.for_creature(CREATURE_A).equals(BearerId.for_creature(CREATURE_A)))


func test_equals_tells_bearers_apart() -> void:
	assert_false(BearerId.hero(1).equals(BearerId.hero(2)), "two heroes")
	assert_false(BearerId.for_creature(CREATURE_A).equals(BearerId.for_creature(CREATURE_B)))
	assert_false(BearerId.hero(0).equals(BearerId.for_creature(0)), "hero 0 is not creature 0")
	assert_false(BearerId.party().equals(BearerId.hero(0)), "the party is not hero 0")
	assert_false(BearerId.hero(0).equals(null), "null is nobody")


func test_equals_is_symmetric() -> void:
	var a: BearerId = BearerId.hero(3)
	var b: BearerId = BearerId.hero(3)
	var c: BearerId = BearerId.for_creature(CREATURE_A)
	assert_eq(a.equals(b), b.equals(a))
	assert_eq(a.equals(c), c.equals(a))


func test_a_made_record_is_sealed() -> void:
	assert_true(BearerId.hero(1).is_sealed())
	assert_true(BearerId.party().is_sealed())
	assert_true(BearerId.for_creature(CREATURE_A).is_sealed())


func test_text_names_the_bearer_for_the_log() -> void:
	assert_eq(BearerId.party().describe(), "party")
	assert_eq(BearerId.hero(2).describe(), "hero 2")
	assert_eq(BearerId.for_creature(CREATURE_A).describe(), "creature 7")
