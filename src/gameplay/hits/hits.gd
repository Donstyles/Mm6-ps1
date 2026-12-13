## Hits, damage and defence: the module class (ADR-0018 Decisions 1, 4, 5 and 6;
## design/gdd/hits-damage-and-defence.md). The glue over `HitsRules` and its one store,
## `HitsStore`: it checks a strike, works out every hit first (rule 20; draws per hit: hero pick,
## quality, harm), then applies each in the order taken through the `HarmReceivers` router (rule
## 1: no other system subtracts health), announces `strike_resolved` once, and answers the issuer
## once through `StrikeIssuer.answered` (ADR-0010 Decision 11).
##
## Built so far (hits stories 002, 007, 008, 009, 010): refusals, the direct and reach shapes (rules
## 7, 10, 11, 12, 13; formula 1 on `MoverRegistry` cylinders, one world-only sight ray), rule 14's
## `one` and `all` on the party, quality with open (rules 15, 16), harm (formula 5), stagger
## (formula 6, rule 21), the last `account_keep` accounts (rule 25). The burst and shot shapes,
## sides, the stagger rest and the rest of the world clock, pushes and the touched-for-0 rule
## arrive with their own stories; until then a burst or shot is refused with one fault,
## `shape_not_built`.
class_name Hits
extends StrikeSink

## The log tag of every Hits entry.
const LOG_TAG: StringName = &"hits"
## The issuer named in a fault when a strike has none.
const NO_ISSUER: String = "the world"
## ADR-0006 Decision 6: `strike` while a strike is in progress on this sink, the reply included.
const FAULT_STRIKE_IN_PROGRESS: StringName = &"strike_in_progress"
## ADR-0018 Decision 2: a Strike already handed to `strike()` this frame.
const FAULT_STRIKE_REUSED: StringName = &"strike_reused"
## `strike(null)`.
const FAULT_NO_STRIKE: StringName = &"no_strike"
## ADR-0018 Decision 6, ADR-0005: a strike that needs the actors before `bind_actors`.
const FAULT_ACTORS_NOT_BOUND: StringName = &"actors_not_bound"
## ADR-0005: `bind_actors` called a second time, or with a missing actor.
const FAULT_BIND_ACTORS: StringName = &"bind_actors_refused"
## Rule 16: a system marked a hero open; the mark is ignored.
const FAULT_HERO_MARKED_OPEN: StringName = &"hero_marked_open"
## A shape whose story is not built yet (burst 014, shot 012/015).
const FAULT_SHAPE_NOT_BUILT: StringName = &"shape_not_built"
## Rule 24's stat names Hits reads from Heroes and party's catalogue.
const STAT_MIGHT: StringName = &"might"
## Formula 3: the striker's part of the lean.
const STAT_KEENNESS: StringName = &"keenness"
## Formula 3: the receiver's part of the lean.
const STAT_SLIP: StringName = &"slip"
## Formula 5: taken off harm that armour meets.
const STAT_ARMOUR: StringName = &"armour"
## Formula 6: what a blow's jolt must meet to stagger (rule 21).
const STAT_FOOTING: StringName = &"footing"
## `hero_odds` of a hero hit by a blow on `all`: every Standing hero takes it.
const ODDS_ALL: float = 1.0

var _kinds: Dictionary[StringName, HarmKind] = {}
var _tuning: HitsTuning
## Heroes and party's `PartyStats` once that base exists; read only through `_stat`.
var _stats: RefCounted
var _receivers: HarmReceivers
var _world: WorldQuery
var _registry: MoverRegistry
var _chance: ChanceSource
var _clocks: ClockView
var _deferrer: Deferrer
var _logger: Log
var _store: HitsStore = HitsStore.new()

var _cover: CoverSource
var _open: OpenSource
var _party_push: PushSink
var _creature_push: PushSink
var _actors_bound: bool = false

var _announcing: bool = false
var _striking: bool = false

## The heroes' ids, made once (architecture section 13.5: owners cache their ids).
var _hero_ids: Array[BearerId] = []
# Reused by one strike's work-out; never kept past `strike()`'s return.
var _touched: Array[BearerId] = []
var _standing: Array[int] = []
var _covering: Array[int] = []
var _struck: Array[int] = []
var _taken: HarmTaken = HarmTaken.new()
# Reused by a reach's gather (formula 1): the bodies near, the candidates that pass and their keys.
var _near: Array[BearerId] = []
var _reach_ids: Array[BearerId] = []
var _reach_angles: PackedFloat32Array = PackedFloat32Array()
var _reach_gaps: PackedFloat32Array = PackedFloat32Array()
var _sight: RayHit = RayHit.new()


## ADR-0018's constructor (Key Interfaces): the sealed kinds and knobs from `DataCatalog`,
## Heroes and party's stats, the receiver router, the world and the registry, Hits' own `hits`
## chance stream, the frame's clocks, the one deferrer and the game's log (ADR-0005).
## `stats` is typed `RefCounted` until Heroes and party's `PartyStats` base exists; it must answer
## `stat_value(bearer: BearerId, stat_name: StringName) -> float`.
func _init(kinds: Array[HarmKind], tuning: HitsTuning, stats: RefCounted, receivers: HarmReceivers,
		world: WorldQuery, registry: MoverRegistry, chance: ChanceSource, clocks: ClockView,
		deferrer: Deferrer, logger: Log) -> void:
	for kind: HarmKind in kinds:
		_kinds[kind.id] = kind
	_tuning = tuning
	_stats = stats
	_receivers = receivers
	_world = world
	_registry = registry
	_chance = chance
	_clocks = clocks
	_deferrer = deferrer
	_logger = logger
	for slot: int in BearerId.HERO_SLOTS:
		_hero_ids.append(BearerId.hero(slot))


## Stage 9, once, after Hero actions, Creature behaviour and Movement are built (ADR-0018
## Decision 6). A second call, or a missing actor, logs one fault and changes nothing.
func bind_actors(cover: CoverSource, open: OpenSource, party_push: PushSink,
		creature_push: PushSink) -> void:
	if _actors_bound or cover == null or open == null or party_push == null or creature_push == null:
		_logger.fault(LOG_TAG, "%s: %s" % [FAULT_BIND_ACTORS,
				"already bound" if _actors_bound else "an actor is missing"])
		return
	_cover = cover
	_open = open
	_party_push = party_push
	_creature_push = creature_push
	_actors_bound = true


## True only while Hits is announcing.
func is_announcing() -> bool:
	return _announcing


## Resolves a strike at once (rule 27): refuses one while a strike is in progress, one handed
## before this frame, and one `HitsRules.strike_fault` names, each with one fault, nothing touched
## and no answer. Otherwise works out every hit, applies each in order, announces
## `strike_resolved` (or `whiffed` for a reach or burst that touched nobody), then answers the
## issuer once. The Strike is Hits' from this call on (ADR-0018 Decision 2).
func strike(blow: Strike) -> void:
	if _striking:
		_refuse(blow, FAULT_STRIKE_IN_PROGRESS)
		return
	if blow == null:
		_logger.fault(LOG_TAG, "strike refused (%s)" % FAULT_NO_STRIKE)
		return
	if _handed_before(blow):
		_refuse(blow, FAULT_STRIKE_REUSED)
		return
	var fault: StringName = HitsRules.strike_fault(blow, _tuning, _kinds)
	if fault != &"":
		_refuse(blow, fault)
		return
	if blow.shape != Strike.Shape.DIRECT and blow.shape != Strike.Shape.REACH:
		_refuse(blow, FAULT_SHAPE_NOT_BUILT)
		return
	_striking = true
	_resolve(blow)
	_striking = false


## Appends the last `account_keep` hit accounts to `out`, oldest first, without clearing it
## (rule 25; ADR-0018 Decision 5). Each is the record announced with its strike and never written
## again, so the caller may keep it (Decision 2).
func accounts(out: Array[HitAccount]) -> void:
	var count: int = _store.kept.size()
	for at: int in count:
		out.append(_store.kept[(_store.kept_oldest + at) % count])


## ADR-0006's `party_ready` row, Hits D: a new game, a load or "Try again" empties the kept
## accounts (rule 25; ADR-0018 Decision 9), at the drain.
func _on_party_ready() -> void:
	_deferrer.defer(_empty_accounts)


## True when `kind_id` is one of the kinds Hits was given at Boot.
func is_harm_kind(kind_id: StringName) -> bool:
	return _kinds.has(kind_id)


# Rule 20: gather, check the actors, work out every hit, apply in order, announce, answer.
func _resolve(blow: Strike) -> void:
	if blow.shape == Strike.Shape.REACH:
		_gather_reach(blow, _touched)
	else:
		_gather_direct(blow, _touched)
	if not _actors_bound and _needs_actors(blow, _touched):
		_refuse(blow, FAULT_ACTORS_NOT_BOUND)
		return
	var results: Array[HitResult] = []
	var hit_accounts: Array[HitAccount] = []
	for receiver: BearerId in _touched:
		if receiver.kind == BearerId.Kind.PARTY:
			_work_out_party(blow, results, hit_accounts)
		else:
			_work_out(blow, receiver, 0.0, results, hit_accounts)
	_touched.clear()
	for at: int in results.size():
		_apply(blow, results[at], hit_accounts[at])
	for account: HitAccount in hit_accounts:
		_keep(account)
	_announce(blow, results, hit_accounts)
	_answer(blow, results)


# Rule 10: the receivers a direct strike names, each once in the order named, leaving out one
# that is untouchable or cannot be harmed now (rule 2). The party stays one entry; rule 14 picks
# its heroes when the hit is worked out.
func _gather_direct(blow: Strike, out: Array[BearerId]) -> void:
	out.clear()
	for named: BearerId in blow.receivers:
		if named == null or _has(out, named):
			continue
		if named.kind != BearerId.Kind.PARTY:
			if _receivers.is_untouchable(named) or not _receivers.can_be_harmed(named):
				continue
		out.append(named)


# Rules 7, 11, 12 and 13 (formula 1; ADR-0010 Decisions 8 and 10): the receivers a reach touches,
# nearest first, at most `most_receivers`. Candidates are the registry's bodies near the striker's
# feet in bearer order, leaving out the striker's own body (rule 3: a hero's is the party's) and a
# creature that is untouchable or cannot be harmed now (rule 2). Each must pass distance, angle and
# height, then one world-only ray from the middle of the band to the body's middle (bodies never
# block it). There is no roll to hit (rule 12). Sides are story 014's.
func _gather_reach(blow: Strike, out: Array[BearerId]) -> void:
	out.clear()
	_reach_ids.clear()
	_reach_angles.clear()
	_reach_gaps.clear()
	var own: BearerId = _own_body(blow.striker)
	var reach: float = blow.striker_radius + blow.reach_range \
			+ maxf(absf(blow.band_low), absf(blow.band_high))
	_registry.bodies_near(blow.feet, reach, _near)
	var forward: Vector2 = Vector2(-sin(blow.facing), -cos(blow.facing))
	var eye: Vector3 = blow.feet + Vector3.UP * (blow.band_low + blow.band_high) * 0.5
	for id: BearerId in _near:
		if own != null and id.equals(own):
			continue
		if id.kind != BearerId.Kind.PARTY:
			if _receivers.is_untouchable(id) or not _receivers.can_be_harmed(id):
				continue
		var feet: Vector3 = _registry.feet_of(id)
		var radius: float = _registry.radius_of(id)
		var height: float = _registry.height_of(id)
		var flat: Vector2 = Vector2(feet.x - blow.feet.x, feet.z - blow.feet.z)
		var flat_distance: float = flat.length()
		var bearing_deg: float = 0.0
		if flat_distance > 0.0:
			bearing_deg = rad_to_deg(absf(forward.angle_to(flat)))
		var gap: float = HitsRules.reach_gap(flat_distance, blow.striker_radius, radius)
		var off_angle: float = HitsRules.reach_off_angle(flat_distance, bearing_deg, radius)
		var low: float = feet.y - blow.feet.y
		var band_ok: bool = HitsRules.bands_overlap(low, low + height, blow.band_low, blow.band_high)
		if not HitsRules.reach_touches(gap, off_angle, blow.reach_range, blow.half_angle_deg, band_ok, true):
			continue
		var sight_clear: bool = not _world.ray(eye, feet + Vector3.UP * height * 0.5,
				WorldQuery.MASK_WORLD, _sight)
		if not sight_clear:
			continue
		_reach_ids.append(id)
		_reach_angles.append(off_angle)
		_reach_gaps.append(gap)
	HitsRules.order_reach(_reach_ids, _reach_angles, _reach_gaps, blow.most_receivers, out)


# Rule 3 and rule 4: the body a striker strikes from, which its strike never touches. A hero
# strikes from the party's body; null for the world.
static func _own_body(striker: BearerId) -> BearerId:
	if striker == null:
		return null
	if striker.kind == BearerId.Kind.HERO:
		return BearerId.party()
	return striker


# ADR-0018 Decision 6: cover for a blow on `one` on the party, open for a creature's quality
# roll, the push sinks for a strike that pushes anyone.
func _needs_actors(blow: Strike, touched: Array[BearerId]) -> bool:
	for receiver: BearerId in touched:
		if receiver.kind == BearerId.Kind.PARTY and blow.falls_on == Strike.FallsOn.ONE:
			return true
		if receiver.kind == BearerId.Kind.CREATURE and blow.rolls_quality:
			return true
		if blow.push > 0.0:
			return true
	return false


# Rule 14: the Standing heroes now; `one` asks cover once and draws the pick (the first draw of
# the hit), `all` takes every Standing hero in slot order with no draw. Each takes the whole blow.
func _work_out_party(blow: Strike, results: Array[HitResult], hit_accounts: Array[HitAccount]) -> void:
	_standing.clear()
	for hero: BearerId in _hero_ids:
		if _receivers.can_be_harmed(hero) and not _receivers.is_untouchable(hero):
			_standing.append(hero.slot)
	_covering.clear()
	if blow.falls_on == Strike.FallsOn.ONE and not _standing.is_empty():
		_cover.covering(_covering)
	HitsRules.heroes_struck(blow.falls_on, _standing, _covering, _chance, _struck)
	for slot: int in _struck:
		var odds: float = ODDS_ALL
		if blow.falls_on == Strike.FallsOn.ONE:
			odds = HitsRules.hero_chance(slot, _standing, _covering)
		_work_out(blow, _hero_ids[slot], odds, results, hit_accounts)


# One hit worked out, nothing applied: open, the lean, quality (formulas 3, 4), harm (formula 5).
func _work_out(blow: Strike, receiver: BearerId, odds: float, results: Array[HitResult],
		hit_accounts: Array[HitAccount]) -> void:
	var result: HitResult = HitResult.new()
	result.receiver = receiver
	var account: HitAccount = HitAccount.new()
	account.label = blow.label
	account.label_slot = blow.label_slot
	account.striker = blow.striker
	account.receiver = receiver
	account.hero_odds = odds
	var is_open: bool = blow.rolls_quality and _is_open(receiver)
	account.was_open = is_open
	var lean_value: int = 0
	if blow.rolls_quality and not is_open:
		lean_value = _lean(blow, receiver, account)
	result.quality = HitsRules.quality(lean_value, blow.rolls_quality, is_open, _tuning, _chance, account)
	var kind: HarmKind = _kinds[blow.kind_id]
	var might: int = _stat(blow.striker, STAT_MIGHT) if blow.uses_might else 0
	var armour: int = _stat(receiver, STAT_ARMOUR)
	var ward: int = 0 if blow.ignores_wards else _stat(receiver, HitsRules.ward_stat_of(kind.id))
	HitsRules.harm(blow, kind, might, result.quality, armour, ward, _tuning, _chance, account, result)
	account.jolt_worked = HitsRules.jolt_now(blow.jolt, HitsRules.quality_mult(result.quality, _tuning))
	account.footing = _stat(receiver, STAT_FOOTING)
	results.append(result)
	hit_accounts.append(account)


# Formula 3 with its parts written into the account (lead ruling 3 on story 004). A strike from
# the world has no keenness and no Fortune edge.
func _lean(blow: Strike, receiver: BearerId, account: HitAccount) -> int:
	var keenness: int = _stat(blow.striker, STAT_KEENNESS)
	var slip: int = _stat(receiver, STAT_SLIP)
	var edge_striker: int = _receivers.fortune_edge(blow.striker) if blow.striker != null else 0
	var edge_receiver: int = _receivers.fortune_edge(receiver)
	account.lean_keenness = keenness
	account.lean_slip = slip
	account.lean_fortune = _tuning.fortune_lean * (edge_striker - edge_receiver)
	account.lean_strike = blow.lean
	return HitsRules.lean(keenness, slip, edge_striker, edge_receiver, blow.lean, _tuning)


# Rule 16: only a creature can be open. A hero the open source calls open is refused and
# reported, and the blow rolls as on any other hero.
func _is_open(receiver: BearerId) -> bool:
	if _open == null:
		return false
	var marked: bool = _open.is_open(receiver)
	if marked and receiver.kind != BearerId.Kind.CREATURE:
		_logger.fault(LOG_TAG, "%s: %s's open mark refused (rule 16: a hero is never open)" % [
				FAULT_HERO_MARKED_OPEN, receiver.describe()])
		return false
	return marked


# Rule 20: one "take harm" with the amount and the strike's reason; a hit of no harm calls nothing.
# Then rule 21: formula 6 on this hit, never for a receiver that went down or died of it (ruling
# R97 point 9), and `staggered` in its own burst right after this hit's harm (ADR-0006 Decision
# 11). The rest runs from no earlier stagger until story 017 keeps the times on the world clock.
func _apply(blow: Strike, result: HitResult, account: HitAccount) -> void:
	if result.harm_worked > 0:
		_receivers.take_harm(result.receiver, result.harm_worked, blow.reason, _taken)
		result.harm_taken = _taken.taken
		result.went_down = _taken.went_down
	account.harm_taken = result.harm_taken
	result.staggered = not result.went_down and HitsRules.staggers(blow.jolt,
			HitsRules.quality_mult(result.quality, _tuning), account.footing,
			HitsRules.NEVER_STAGGERED, _clocks.world_time(), _tuning)
	account.staggered = result.staggered
	if result.staggered:
		_announcing = true
		staggered.emit(result.receiver)
		_announcing = false


# Rule 26: one burst, `strike_resolved` with the whole strike, or `whiffed` for a reach or burst
# that touched nobody (a direct strike that touched nobody announces nothing).
func _announce(blow: Strike, results: Array[HitResult], hit_accounts: Array[HitAccount]) -> void:
	if results.is_empty():
		if blow.shape == Strike.Shape.REACH or blow.shape == Strike.Shape.BURST:
			_announcing = true
			whiffed.emit(blow)
			_announcing = false
		return
	var report: BlowAccount = BlowAccount.new()
	report.shape = blow.shape
	report.kind_id = blow.kind_id
	report.reason = blow.reason
	report.label = blow.label
	report.label_slot = blow.label_slot
	report.striker = blow.striker
	report.hits.assign(results)
	report.accounts.assign(hit_accounts)
	_announcing = true
	strike_resolved.emit(report)
	_announcing = false


# ADR-0010 Decision 11: one answer, made new, after the announcement and inside `strike()`.
func _answer(blow: Strike, results: Array[HitResult]) -> void:
	if blow.issuer == null:
		return
	var answer: StrikeAnswer = StrikeAnswer.new()
	answer.ticket = blow.ticket
	answer.touched = not results.is_empty()
	answer.hits.assign(results)
	blow.issuer.answered(answer)


# Rule 25: keeps a finished account in the ring of the last `account_keep`, the oldest dropped.
func _keep(account: HitAccount) -> void:
	if _store.kept.size() < _tuning.account_keep:
		_store.kept.append(account)
		return
	_store.kept[_store.kept_oldest] = account
	_store.kept_oldest = (_store.kept_oldest + 1) % _store.kept.size()


# The deferred answer of `party_ready`: no account of the last party is kept.
func _empty_accounts() -> void:
	_store.kept.clear()
	_store.kept_oldest = 0


# ADR-0018 Decision 2: true when `blow` was handed to `strike()` before in this frame; else
# keeps it. The list is emptied at the first strike of a new frame index.
func _handed_before(blow: Strike) -> bool:
	var frame: int = _clocks.frame_index()
	if frame != _store.handed_frame:
		_store.handed.clear()
		_store.handed_frame = frame
	var key: int = blow.get_instance_id()
	if _store.handed.has(key):
		return true
	_store.handed[key] = true
	return false


# A rule 24 stat's final value on `bearer`, whole; 0 for no bearer (the world).
func _stat(bearer: BearerId, stat_name: StringName) -> int:
	if bearer == null:
		return 0
	var value: float = _stats.call(&"stat_value", bearer, stat_name)
	return roundi(value)


# One fault naming the reason, the issuer and the label (rule 5, ADR-0018 Decision 5).
func _refuse(blow: Strike, fault: StringName) -> void:
	var label: String = String(blow.label) if blow != null else ""
	_logger.fault(LOG_TAG, "strike refused (%s) from %s: %s" % [fault, _issuer_name(blow), label])


static func _has(ids: Array[BearerId], id: BearerId) -> bool:
	for each: BearerId in ids:
		if each.equals(id):
			return true
	return false


# The issuing system's name for a fault: the issuer adapter's class, or NO_ISSUER.
func _issuer_name(blow: Strike) -> String:
	if blow == null or blow.issuer == null:
		return NO_ISSUER
	var script: Script = blow.issuer.get_script() as Script
	if script == null:
		return blow.issuer.get_class()
	var global_name: StringName = script.get_global_name()
	return String(global_name) if global_name != &"" else script.resource_path
