## Heroes and party story 017, the states' refusals (GDD States and Transitions; rules 8, 20, 21;
## AC-28, No-party and Building halves; ADR-0018 Decision 9). In No party every call about heroes
## or the party is refused (`no_party`) with nothing changed or announced. While Building (a part
## calling in from `rebuild_party`) the pool calls and the restores are refused (`building`), and
## "raise natural" is made and announces nothing.
##
## The Building calls are made from a part's callback, a Callable to a method of this suite, with
## the module kept in `_rig` (no lambda capturing the rig: module, part and rig would hold each
## other).
extends "res://tests/support/test_case.gd"

const REASON: StringName = &"test"
const SYSTEM: StringName = &"test_gear"
const LABEL: StringName = &"party.test.ring"
# The Warden's natural Aim (rule 3's spread).
const ALDITH_AIM: int = 12

var _rig: PartyRig = null
# What the Building callback saw: answers, results and the faults and announcements around them.
var _found: Dictionary = {}


func after_each() -> void:
	_rig = null
	_found.clear()


# ---- fixtures ---------------------------------------------------------------------------------

func _change(bearer: BearerId, stat_name: StringName) -> ModifierChange:
	var change: ModifierChange = ModifierChange.new()
	change.op = ModifierChange.Op.ADD
	change.bearer = bearer
	change.stat_name = stat_name
	change.kind = ModifierChange.Kind.FLAT
	change.value = 1.0
	change.source_system = SYSTEM
	change.source_item = &"ring"
	change.label = LABEL
	return change


func _apply_one(change: ModifierChange) -> ChangeAnswer:
	var changes: Array[ModifierChange] = [change]
	var answer: ChangeAnswer = ChangeAnswer.new()
	_rig.party.apply(changes, answer)
	return answer


# A part's callback: every call the Building row of the States table names, made from inside the
# building step.
func _calls_while_building(_store: WorldState, _from_save: bool) -> void:
	var pools: PartyPools = _rig.party.party_pools()
	var health: PoolAnswer = PoolAnswer.new()
	pools.change_health(PartyRig.CORM, -5, REASON, health)
	var mana: PoolAnswer = PoolAnswer.new()
	pools.change_mana(PartyRig.TOBIN, -5, REASON, mana)
	var faults_before_restore: int = _rig.faults().size()
	_rig.party.restore_hero(PartyRig.CORM, REASON)
	_rig.party.restore_party(REASON)
	var restore_faults: Array[String] = _rig.faults().slice(faults_before_restore)
	var added: int = _rig.party.raise_natural(PartyRig.ALDITH, &"aim", 2, REASON)
	_found = {
		"state": _rig.party.party_state(),
		"health": [health.applied, health.refused],
		"mana": [mana.applied, mana.refused],
		"spent": pools.spend_mana(PartyRig.TOBIN, 1, REASON),
		"restore_faults": restore_faults,
		"added": added,
		"aim": _rig.party.natural_of(PartyRig.ALDITH, &"aim"),
		"heard": _rig.heard.size(),
	}


# ---- AC-28, No party ---------------------------------------------------------------------------

func test_in_no_party_every_call_about_heroes_or_the_party_is_refused_with_nothing_changed() -> void:
	# Arrange
	_rig = PartyRig.new()
	var pools: PartyPools = _rig.party.party_pools()
	var walk_before: float = _rig.party.stat_value(BearerId.party(), &"party_walk_speed") \
			if _rig.party.catalogue_entry(BearerId.Kind.PARTY, &"party_walk_speed") != null else 0.0
	# Act
	var health: PoolAnswer = PoolAnswer.new()
	pools.change_health(PartyRig.ALDITH, -5, REASON, health)
	var mana: PoolAnswer = PoolAnswer.new()
	pools.change_mana(PartyRig.TOBIN, 5, REASON, mana)
	var spent: bool = pools.spend_mana(PartyRig.TOBIN, 1, REASON)
	var on_hero: ChangeAnswer = _apply_one(_change(BearerId.hero(PartyRig.CORM), &"brawn"))
	var on_party: ChangeAnswer = _apply_one(_change(BearerId.party(), &"party_walk_speed"))
	var added: int = _rig.party.raise_natural(PartyRig.ALDITH, &"aim", 2, REASON)
	_rig.party.restore_hero(PartyRig.ALDITH, REASON)
	_rig.party.restore_party(REASON)
	# Assert
	assert_eq([health.applied, health.refused], [0, PartyRules.NO_PARTY], "change_health")
	assert_eq([mana.applied, mana.refused], [0, PartyRules.NO_PARTY], "change_mana")
	assert_false(spent, "spend_mana")
	assert_eq([on_hero.accepted, on_hero.reason], [false, PartyRules.NO_PARTY], "a modifier on a hero")
	assert_eq([on_party.accepted, on_party.reason], [false, PartyRules.NO_PARTY], "a modifier on the party")
	assert_eq(added, 0, "raise_natural")
	assert_eq(_rig.party.modifier_count(BearerId.party()), 0, "the party bearer holds nothing")
	if _rig.party.catalogue_entry(BearerId.Kind.PARTY, &"party_walk_speed") != null:
		assert_eq(_rig.party.stat_value(BearerId.party(), &"party_walk_speed"), walk_before)
	assert_eq(_rig.party.party_state(), PartyStats.PartyState.NO_PARTY)
	assert_eq(_rig.heard, [], "nothing announced")


func test_in_no_party_the_restores_and_raise_name_the_missing_party_in_their_faults() -> void:
	# Arrange
	_rig = PartyRig.new()
	# Act
	_rig.party.raise_natural(PartyRig.ALDITH, &"aim", 2, REASON)
	_rig.party.restore_hero(PartyRig.ALDITH, REASON)
	_rig.party.restore_party(REASON)
	# Assert
	var faults: Array[String] = _rig.faults()
	assert_eq(faults.size(), 3, str(faults))
	for fault: String in faults:
		assert_true(fault.contains("no party") or fault.contains(String(PartyRules.NO_PARTY)), fault)


# ---- AC-28, Building ---------------------------------------------------------------------------

func test_while_building_pools_and_restores_are_refused_and_a_raise_is_made_silently() -> void:
	# Arrange
	_rig = PartyRig.new()
	var journal: Array[StringName] = []
	var part: RecordingBuildPart = RecordingBuildPart.new(&"caller", journal)
	part.on_rebuild = _calls_while_building
	var parts: Array[PartyBuildPart] = [part]
	_rig.party.bind_build_parts(parts)
	# Act
	var status: int = _rig.build_live()
	# Assert
	assert_eq(status, LoadingTask.Status.DONE)
	assert_eq(_found.get("state"), PartyStats.PartyState.BUILDING, "called while Building")
	assert_eq(_found.get("health"), [0, HeroesAndParty.BUILDING], "change_health refused")
	assert_eq(_found.get("mana"), [0, HeroesAndParty.BUILDING], "change_mana refused")
	assert_eq(_found.get("spent"), false, "spend_mana refused")
	var restore_faults: Array = _found.get("restore_faults", [])
	assert_eq(restore_faults.size(), 2, str(restore_faults))
	for fault: Variant in restore_faults:
		assert_true(String(fault).contains(String(HeroesAndParty.BUILDING)), String(fault))
	assert_eq(_found.get("added"), 2, "raise_natural made")
	assert_eq(_found.get("aim"), ALDITH_AIM + 2, "12 becomes 14")
	assert_eq(_found.get("heard"), 0, "nothing announced while Building")
	assert_eq(_rig.heard, [[&"party_ready"]], "party_ready alone")
	assert_eq(_rig.party.natural_of(PartyRig.ALDITH, &"aim"), ALDITH_AIM + 2, "the raise kept")
	assert_eq(_rig.party.health_of(PartyRig.CORM), 92, "Corm's pool filled, not cut by 5")
	assert_eq(_rig.party.mana_of(PartyRig.TOBIN), 66, "Tobin's pool filled")
