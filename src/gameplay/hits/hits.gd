## Hits, damage and defence: the module class (ADR-0018 Decisions 1, 4, 5 and 6;
## design/gdd/hits-damage-and-defence.md). The glue over `HitsRules` and its one store,
## `HitsStore`: it checks a strike, works out every hit first (rule 20; draws per hit: hero pick,
## quality, harm), then applies each in the order taken through the `HarmReceivers` router (rule
## 1: no other system subtracts health), announces `strike_resolved` once, and answers the issuer
## once through `StrikeIssuer.answered` (ADR-0010 Decision 11).
##
## Built so far (hits stories 002, 007 to 014): refusals, all four shapes: direct (rule 10), reach
## (rules 7, 11, 12, 13; formula 1 on `MoverRegistry` cylinders, one world-only sight ray), burst
## (rules 9, 11, 13; formula 9 to each body's nearest point, one world-only sight ray from the
## centre) and shots (rule 8: at most `max_shots` in flight, swept once a step in `w4_shots` by one
## world ray and one `bodies_along`, worked out with the striker's numbers taken when loosed);
## sides (rule 3: every shape harms only the sides it names, and a reach, burst or shot never its
## own striker), rule 14's `one` and `all` on the party, quality with open (rules 15, 16), harm
## (formula 5), stagger (formula 6, rule 21), the last `account_keep` accounts (rule 25). Story
## 015: a shot lands in the step of its contact and is spent where a wall meets it or at its range
## (`whiff_place`), and rule 14's last-Down shot. Story 016: a receiver immune to the kind is hit
## for nothing (rule 18). Story 017: a strike is refused while the world is not Running (rule 27),
## and `stagger_rest` runs on the world clock per receiver (rule 21). Story 022's ruling 2: a party
## with no Standing hero takes no place in rule 13's count. Story 023: rule 22's pushes for a reach
## and a shot, the party's body once per strike; story 028: a burst's push from its centre, none
## within `bearing_dead_zone`. Stories 025 and 026: `charge_landings` charges the landings and
## returns heard in `w4_bodies` by formulas 7 and 8 (rule 23), a landing and a return within
## `fall_merge_time` merged per hero. Story 027: each hit's place (rule 26, ruling R24), and each
## landing or return that costs anyone is announced as a direct strike with the reason `fall` or
## `return` (ruling R48), its accounts kept, in `w4_landings` after the frame's shots. Story 029:
## the frame's went-down list holds every bearer (ADR-0018 Decision 4), so a receiver that went down
## earlier in the frame is touched for 0 by its later strikes (rule 27, ruling R72), and a striker
## down since an earlier frame is refused while one put down earlier in this frame still strikes
## (Decision 5, ruling R26). Story 037 (AC-47's busiest frame, ADR-0013 Decision 8 (a)): the
## per-hit and per-strike work is cut with no rule changed: each kind's ward stat name made once,
## the hit lists kept and reused, the frame's went-down list and the world time read once a strike,
## no rest looked up for a blow with no jolt, and the party's id made once.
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
## Rule 8: a shot handed while `max_shots` fly; none in flight is removed to make room.
const FAULT_TOO_MANY_SHOTS: StringName = &"too_many_shots"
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
## Formulas 7 and 8: the health limit a fall or a return takes a share of.
const STAT_MAX_HEALTH: StringName = &"max_health"
## Rule 23: the reason word of a fall's harm.
const REASON_FALL: StringName = &"fall"
## Rule 23: the reason word of a return's harm.
const REASON_RETURN: StringName = &"return"
## Party movement and camera rule 17's causes of a return to safe ground. `stuck` costs nothing.
const CAUSE_FELL_OUT: StringName = &"fell_out"
## The party came down where it cannot stand (deep water, a hollow so marked).
const CAUSE_CANNOT_STAND: StringName = &"cannot_stand"
## The party could not move; it costs nothing (rule 23).
const CAUSE_STUCK: StringName = &"stuck"
## Rule 23: a fall or a return is a direct strike of this kind (ignoring armour and wards).
const FALL_KIND: StringName = &"bodily"
## A return announced with a cause rule 17 does not name; nothing is charged.
const FAULT_UNKNOWN_RETURN_CAUSE: StringName = &"unknown_return_cause"
## Rules 3 and 4: the side of the party's body, the heroes' side (ADR-0018 Decision 4). The party
## is never a receiver, so its side is not asked of the router.
const SIDE_PARTY: StringName = &"party"
## A numerical guard on the registry's question, metres: `bodies_near` is asked a little beyond a
## burst's radius so a body exactly at the edge reaches formula 9, which decides. Not a design
## value.
const NEAR_PAD: float = 0.001
## `hero_odds` of a hero hit by a blow on `all`: every Standing hero takes it.
const ODDS_ALL: float = 1.0

var _kinds: Dictionary[StringName, HarmKind] = {}
## Rule 18's ward stat of each kind, `HitsRules.ward_stat_of(id)`, made once at construction so no
## text is formatted per hit (story 037).
var _ward_stats: Dictionary[StringName, StringName] = {}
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
# Rule 22: the strike being applied has pushed the party's body already (once per strike).
var _party_pushed: bool = false

## The heroes' ids, made once (architecture section 13.5: owners cache their ids).
var _hero_ids: Array[BearerId] = []
# Reused by one strike's work-out; never kept past `strike()`'s return.
# The hero slots of the frame's went-down list, in order, for rule 14's last-Down shot.
var _down_slots: Array[int] = []
# The hero slots one strike put down, sorted into slot order by `_note_downs`.
var _strike_down_slots: Array[int] = []
var _touched: Array[BearerId] = []
var _standing: Array[int] = []
var _covering: Array[int] = []
var _struck: Array[int] = []
var _taken: HarmTaken = HarmTaken.new()
# Story 037 (ADR-0013 Decision 8 (a)): one strike's worked-out hits and accounts, cleared at the
# start of each `_resolve_touched` and copied into the report and the answer, so no list is made
# per strike. Never handed out.
var _results: Array[HitResult] = []
var _hit_accounts: Array[HitAccount] = []
# Reused by a reach's gather (formula 1): the bodies near, the candidates that pass and their keys.
var _near: Array[BearerId] = []
var _reach_ids: Array[BearerId] = []
var _reach_angles: PackedFloat32Array = PackedFloat32Array()
var _reach_gaps: PackedFloat32Array = PackedFloat32Array()
var _sight: RayHit = RayHit.new()
# World queries story 035: a body's feet, radius and height from `MoverRegistry.body_shape` in one
# lookup. Read straight after each fill, never across another call that fills it.
var _shape: BodyShape = BodyShape.new()
# Reused by a burst's gather (formula 9): the candidates that pass and their distances.
var _burst_ids: Array[BearerId] = []
var _burst_distances: PackedFloat32Array = PackedFloat32Array()
# Reused by a shot's step (ADR-0010 Decision 10): its world ray and the bodies on its path.
var _shot_ray: RayHit = RayHit.new()
var _met_ids: Array[BearerId] = []
var _met_fractions: PackedFloat32Array = PackedFloat32Array()
## The shot being worked out, whose striker's numbers were taken when it left (rule 8); null
## for a strike resolved at once, whose striker is read now.
var _loosed: HitsStore.ShotInFlight = null
## Rule 26: where the strike being announced as a whiff was spent.
var _whiff_place: Vector3 = Vector3.ZERO
## Rule 26: where the shot being worked out was when its path met the receiver's padded body; the
## hit's place is the point of the body nearest it (ADR-0010 Decision 8).
var _shot_contact: Vector3 = Vector3.ZERO
## The party's body, the body of every hit on a hero (rule 4).
var _party_id: BearerId = BearerId.party()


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
		_ward_stats[kind.id] = HitsRules.ward_stat_of(kind.id)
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


## Resolves a strike at once (rule 27), a shot when it arrives: refuses one while a strike is in
## progress, one handed before this frame or held in flight, and one `HitsRules.strike_fault`
## names, each with one fault, nothing touched and no answer. A shot is also refused for its path
## (`HitsRules.shot_fault`) or while `max_shots` fly; otherwise it is taken into flight with the
## striker's numbers now (rule 8) and resolved by `step_shots`. Any other strike works out every
## hit, applies each in order, announces `strike_resolved` (or `whiffed` for a reach or burst that
## touched nobody), then answers the issuer once. The Strike is Hits' from this call on (ADR-0018
## Decision 2).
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
	var running: bool = _clocks.world_running()
	var fault: StringName = HitsRules.strike_fault(blow, _tuning, _kinds, running,
			running and _striker_down_earlier(blow))
	if fault != &"":
		_refuse(blow, fault)
		return
	if blow.shape == Strike.Shape.SHOT:
		_take_shot(blow)
		return
	_striking = true
	_resolve(blow)
	_striking = false


## The step in `w4_shots` (ADR-0004 Decision 2; ADR-0010 Decision 10): reads the world step once
## and moves every shot in flight, in the order loosed, along its path for that time. Each step's
## segment is one world ray (`MASK_WORLD`) and one `MoverRegistry.bodies_along` padded by the
## shot's radius, leaving out its striker's own body; the first along the path of the world's
## hit, a receiver it may harm, or the range's end ends it. On a receiver the strike resolves on
## that receiver alone and the issuer is answered here, whether the striker stands or not (ADR-0010
## Decision 11); on the world or at its range it is spent with a whiff and answered `touched =
## false`. With a world step of 0 no shot moves and nothing is asked (rule 27).
func step_shots(clocks: ClockView) -> void:
	var dt: float = clocks.world_step()
	if dt <= 0.0 or _store.shots.is_empty():
		return
	_striking = true
	var kept: int = 0
	for at: int in _store.shots.size():
		var shot: HitsStore.ShotInFlight = _store.shots[at]
		if _step_shot(shot, dt):
			_store.shots[kept] = shot
			kept += 1
		else:
			_store.flying.erase(shot.blow.get_instance_id())
	_store.shots.resize(kept)
	_striking = false


## Appends the last `account_keep` hit accounts to `out`, oldest first, without clearing it
## (rule 25; ADR-0018 Decision 5). Each is the record announced with its strike and never written
## again, so the caller may keep it (Decision 2).
func accounts(out: Array[HitAccount]) -> void:
	var count: int = _store.kept.size()
	for at: int in count:
		out.append(_store.kept[(_store.kept_oldest + at) % count])


## Rule 26: where the whiff being announced happened, read by a `whiffed` listener during that
## burst (ADR-0006's `whiffed(blow)` row carries the strike only). For a shot, the point where its
## path met the world or its range ended, at the contact time within the step (rule 8); for a
## reach, the striker's feet; for a burst, its centre. Outside a `whiffed` burst it holds the last.
func whiff_place() -> Vector3:
	return _whiff_place


## The step in `w4_landings` (ADR-0004 Decision 2), the frame's last play step: charges every
## landing and return heard in `w4_bodies` this frame, in the order heard, then forgets them, so
## each is charged once (rule 23). A landing costs each Standing hero formula 7 on their own
## `max_health`, with the reason `fall`, met by no armour or ward and rolling nothing; a return
## for `fell_out` or `cannot_stand` costs formula 8, never the last point, with the reason
## `return`; `stuck` costs nothing. A landing and a return within `fall_merge_time` world seconds
## of each other, in either order, charge the second only what its cost exceeds the first's by
## (rule 23; story 026). Down heroes are not called. Each landing or return that charged anyone
## is then announced as its own `strike_resolved` (story 027): shape DIRECT, kind `bodily`, reason
## `fall` or `return`, one hit per hero charged with its place at the party body's middle, and
## each hit's account kept (rule 25); one that charged nobody announces nothing. No strike may be
## issued meanwhile (the step holds `_striking`, ADR-0006 Decision 6).
func charge_landings(clocks: ClockView) -> void:
	if _store.ground_is_landing.is_empty():
		return
	_striking = true
	var now: float = clocks.world_time()
	for at: int in _store.ground_is_landing.size():
		_charge_ground(_store.ground_is_landing[at], _store.ground_heights[at],
				_store.ground_causes[at], now)
	_store.ground_is_landing.clear()
	_store.ground_heights.clear()
	_store.ground_causes.clear()
	_striking = false


## ADR-0006's `PartyBodyView.landed` row, Hits R (`w4_bodies`): records the landing and its whole
## height for `charge_landings`. `speed` is Combat presentation's, not Hits'.
func _on_landed(height: float, _speed: float) -> void:
	_store.ground_is_landing.append(true)
	_store.ground_heights.append(height)
	_store.ground_causes.append(&"")


## ADR-0006's `PartyBodyView.returned` row, Hits R (`w4_bodies`): records the return and its cause
## for `charge_landings`.
func _on_returned(cause: StringName) -> void:
	_store.ground_is_landing.append(false)
	_store.ground_heights.append(0.0)
	_store.ground_causes.append(cause)


# Rule 23 on one heard landing or return, at world time `now`, hero by hero in slot order.
func _charge_ground(is_landing: bool, height: float, cause: StringName, now: float) -> void:
	if not is_landing and cause != CAUSE_FELL_OUT and cause != CAUSE_CANNOT_STAND \
			and cause != CAUSE_STUCK:
		_logger.fault(LOG_TAG, "return not charged (%s): %s" % [FAULT_UNKNOWN_RETURN_CAUSE, cause])
		return
	var kind: int = HitsStore.GROUND_LANDING if is_landing else HitsStore.GROUND_RETURN
	var other: int = HitsStore.GROUND_RETURN if is_landing else HitsStore.GROUND_LANDING
	var reason: StringName = REASON_FALL if is_landing else REASON_RETURN
	var results: Array[HitResult] = []
	var hit_accounts: Array[HitAccount] = []
	for slot: int in BearerId.HERO_SLOTS:
		var hero: BearerId = _hero_ids[slot]
		if not _receivers.can_be_harmed(hero):
			continue
		var limit: int = _stat(hero, STAT_MAX_HEALTH)
		var cost: int = 0
		if is_landing:
			cost = HitsRules.fall_cost(height, limit, _tuning)
		elif cause != CAUSE_STUCK:
			cost = HitsRules.return_cost(limit, _tuning)
		var charge: int = cost
		if _store.ground_last_kind[slot] == other \
				and now - _store.ground_last_time[slot] <= _tuning.fall_merge_time:
			charge = HitsRules.merged_charge(cost, _store.ground_last_cost[slot])
			_store.ground_last_kind[slot] = HitsStore.GROUND_NONE
		else:
			_store.ground_last_kind[slot] = kind
			_store.ground_last_cost[slot] = cost
			_store.ground_last_time[slot] = now
		if not is_landing:
			charge = HitsRules.return_harm(charge, _stats.call(&"health_of", slot))
		if charge > 0:
			_receivers.take_harm(hero, charge, reason, _taken)
			_ground_hit(hero, cost, charge, results, hit_accounts)
	if results.is_empty():
		return
	_note_downs(results)
	for account: HitAccount in hit_accounts:
		_keep(account)
	var report: BlowAccount = BlowAccount.new()
	report.shape = Strike.Shape.DIRECT
	report.kind_id = FALL_KIND
	report.reason = reason
	_emit_resolved(report, results, hit_accounts)


# Story 027: one hero's hit by a fall or a return, after its "take harm" (`_taken`): a direct strike
# of `FALL_KIND` that rolls nothing (quality SOLID), met by no armour or ward, never staggering or
# pushing, its place the party body's middle (rule 26). `cost` is formula 7's or 8's before the
# merge and the hold; `charge` what was asked.
func _ground_hit(hero: BearerId, cost: int, charge: int, results: Array[HitResult],
		hit_accounts: Array[HitAccount]) -> void:
	var result: HitResult = HitResult.new()
	result.receiver = hero
	result.quality = HitResult.Quality.SOLID
	result.harm_worked = charge
	result.harm_taken = _taken.taken
	result.went_down = _taken.went_down
	result.place = _middle_of(_party_id)
	var account: HitAccount = HitAccount.new()
	account.receiver = hero
	account.hero_odds = ODDS_ALL
	account.quality_mult = HitsRules.quality_mult(result.quality, _tuning)
	account.harm_low = cost
	account.harm_high = cost
	account.harm_rolled = cost
	account.harm_worked = charge
	account.harm_taken = result.harm_taken
	results.append(result)
	hit_accounts.append(account)


## ADR-0006's `party_ready` row, Hits D: a new game, a load or "Try again" empties the kept
## accounts (rule 25; ADR-0018 Decision 9) and spends every shot in flight with no hit, no whiff
## and no answer (story 033 lead ruling 2: a route to a load with no `area_left` carries no shot
## into the new world), at the drain. Nothing else is cleared (story 026 ruling 4).
func _on_party_ready() -> void:
	_deferrer.defer(_empty_accounts)
	_deferrer.defer(_spend_shots)


## ADR-0006's `area_left` row, Hits D (ADR-0008 Decision 8; GDD rule 29; story 033): the party
## left `_place_name`, for a crossing, a load or "Try again". The answer runs at the drain after
## `step_loading` and announces nothing; it never queries the world, which is already freed.
func _on_area_left(_place_name: StringName) -> void:
	_deferrer.defer(_leave_area)


# Rule 29 (story 033): every shot in flight is spent with no hit, no whiff and no answer, since the
# issuer's place is gone (ADR-0010 Decision 11). Only one place is held at a time, so every shot
# was in it. `HitsStore.clear()` also empties `last_staggered` (story 017 ruling 5: no creature
# number's rest carries into the next place) and the per-hero ground merge window (story 026
# ruling 4), with the kept accounts.
func _leave_area() -> void:
	_store.clear()


## True when `kind_id` is one of the kinds Hits was given at Boot.
func is_harm_kind(kind_id: StringName) -> bool:
	return _kinds.has(kind_id)


# Rule 20: gather, check the actors, work out every hit, apply in order, announce, answer.
func _resolve(blow: Strike) -> void:
	match blow.shape:
		Strike.Shape.REACH:
			_gather_reach(blow, _touched)
		Strike.Shape.BURST:
			_gather_burst(blow, _touched)
		_:
			_gather_direct(blow, _touched)
	_resolve_touched(blow)


# Rule 8: a shot past its path check and under `max_shots` is taken into flight, its striker's
# might, keenness and Fortune edge read now (only those the strike will use); else one fault.
func _take_shot(blow: Strike) -> void:
	var fault: StringName = HitsRules.shot_fault(blow)
	if fault == &"" and _store.shots.size() >= _tuning.max_shots:
		fault = FAULT_TOO_MANY_SHOTS
	if fault != &"":
		_refuse(blow, fault)
		return
	var shot: HitsStore.ShotInFlight = HitsStore.ShotInFlight.new()
	shot.blow = blow
	shot.start = blow.start
	shot.velocity = blow.direction.normalized() * blow.speed
	shot.life = blow.shot_range / blow.speed
	if blow.uses_might:
		shot.might = _stat(blow.striker, STAT_MIGHT)
	if blow.rolls_quality and blow.striker != null:
		shot.keenness = _stat(blow.striker, STAT_KEENNESS)
		shot.fortune_edge = _receivers.fortune_edge(blow.striker)
	_store.shots.append(shot)
	_store.flying[blow.get_instance_id()] = true


# One shot's step of `dt` world seconds (rule 8; ADR-0010 Decision 10). True while it flies on.
func _step_shot(shot: HitsStore.ShotInFlight, dt: float) -> bool:
	var blow: Strike = shot.blow
	var step_time: float = minf(dt, shot.life - shot.age)
	var at_range: bool = shot.life - shot.age <= dt + HitsRules.SHOT_TIME_EPSILON
	var from: Vector3 = HitsRules.shot_point(shot.start, shot.velocity, blow.drop, shot.age)
	var to: Vector3 = HitsRules.shot_point(shot.start, shot.velocity, blow.drop, shot.age + step_time)
	var wall: float = INF
	if _world.ray(from, to, WorldQuery.MASK_WORLD, _shot_ray):
		wall = _shot_ray.fraction
	_registry.bodies_along(from, to, blow.shot_radius, _own_body(blow.striker), _met_ids, _met_fractions)
	for index: int in _met_ids.size():
		if _met_fractions[index] > wall:
			break
		var met: BearerId = _met_ids[index]
		if not _shot_may_harm(blow, met):
			continue
		_touched.clear()
		_touched.append(met)
		_shot_contact = HitsRules.shot_point(shot.start, shot.velocity, blow.drop,
				HitsRules.shot_contact_time(shot.age, step_time, _met_fractions[index]))
		_loosed = shot
		_resolve_touched(blow)
		_loosed = null
		return false
	if wall <= 1.0 or at_range:
		if wall <= 1.0:
			_whiff_place = HitsRules.shot_point(shot.start, shot.velocity, blow.drop,
					HitsRules.shot_contact_time(shot.age, step_time, wall))
		else:
			_whiff_place = to
		_touched.clear()
		_resolve_touched(blow)
		return false
	shot.age += step_time
	return true


# Rule 8: a shot stops at a receiver of a side it harms (rule 3) that can be harmed now (the party
# while a hero Standing can be, or in the frame its last Standing hero went Down: rule 14) and
# passes through any other.
func _shot_may_harm(blow: Strike, met: BearerId) -> bool:
	if not _side_harmed(blow, met):
		return false
	if met.kind != BearerId.Kind.PARTY:
		return _touchable(met)
	return _any_hero_standing() or _last_down_now() >= 0


# Rule 14: true while at least one hero can be harmed now and is not untouchable.
func _any_hero_standing() -> bool:
	for hero: BearerId in _hero_ids:
		if _receivers.can_be_harmed(hero) and not _receivers.is_untouchable(hero):
			return true
	return false


# Rule 14 (ADR-0018 Decision 4): the hero slot that went Down last in this frame, or -1.
func _last_down_now() -> int:
	_down_slots.clear()
	if _store.went_down_frame == _clocks.frame_index():
		for bearer: BearerId in _store.went_down:
			if bearer.kind == BearerId.Kind.HERO:
				_down_slots.append(bearer.slot)
	return HitsRules.last_down(_down_slots)


# Rules 2 and 27 (ADR-0018 Decision 4): true when `bearer` is in this frame's went-down list.
func _down_this_frame(bearer: BearerId) -> bool:
	if _store.went_down_frame != _clocks.frame_index():
		return false
	return _has(_store.went_down, bearer)


# Rules 2 and 27 for a hero or a creature a strike may touch: not untouchable, and either able to
# be harmed now or put down earlier in this frame (touched for 0, ruling R72). One down since an
# earlier frame is not touched.
func _touchable(bearer: BearerId) -> bool:
	if _receivers.is_untouchable(bearer):
		return false
	return _receivers.can_be_harmed(bearer) or _down_this_frame(bearer)


# Rule 27 (ADR-0018 Decision 5, ruling R26): true when the strike's striker, a hero or a creature,
# cannot be harmed now and did not go down earlier in this frame, so it went down in an earlier
# frame. A strike from the world (no striker) or the party's body is never refused for this.
func _striker_down_earlier(blow: Strike) -> bool:
	var striker: BearerId = blow.striker
	if striker == null or striker.kind == BearerId.Kind.PARTY:
		return false
	return not _receivers.can_be_harmed(striker) and not _down_this_frame(striker)


# Keeps every bearer this strike put down in this frame's list, in the order of its hits, its
# heroes in slot order among themselves (ADR-0018 Decision 4; story 029 widened it from heroes).
func _note_downs(results: Array[HitResult]) -> void:
	var frame: int = _clocks.frame_index()
	if _store.went_down_frame != frame:
		_store.went_down.clear()
		_store.went_down_frame = frame
	_strike_down_slots.clear()
	for result: HitResult in results:
		if result.went_down and result.receiver.kind == BearerId.Kind.HERO:
			_strike_down_slots.append(result.receiver.slot)
	_strike_down_slots.sort()
	var next_hero: int = 0
	for result: HitResult in results:
		if not result.went_down:
			continue
		if result.receiver.kind == BearerId.Kind.HERO:
			_store.went_down.append(_hero_ids[_strike_down_slots[next_hero]])
			next_hero += 1
		else:
			_store.went_down.append(result.receiver)


# Rule 20 on the receivers in `_touched`: check the actors, work out every hit, apply in order,
# keep the accounts, announce, answer.
func _resolve_touched(blow: Strike) -> void:
	if not _actors_bound and _needs_actors(blow, _touched):
		_refuse(blow, FAULT_ACTORS_NOT_BOUND)
		return
	var results: Array[HitResult] = _results
	var hit_accounts: Array[HitAccount] = _hit_accounts
	results.clear()
	hit_accounts.clear()
	# Rule 27 (ruling R72): one put down earlier in this frame is touched for 0. The frame's list
	# does not change while the hits are worked out, so whether it holds anyone is read once.
	var downs_this_frame: bool = _store.went_down_frame == _clocks.frame_index() \
			and not _store.went_down.is_empty()
	for receiver: BearerId in _touched:
		if receiver.kind == BearerId.Kind.PARTY:
			_work_out_party(blow, results, hit_accounts)
		else:
			# The list is read first, so a receiver not in it costs no extra question.
			var for_nothing: bool = downs_this_frame and _has(_store.went_down, receiver) \
					and not _receivers.can_be_harmed(receiver)
			_work_out(blow, receiver, 0.0, results, hit_accounts, for_nothing)
	_touched.clear()
	_party_pushed = false
	var now: float = _clocks.world_time()
	for at: int in results.size():
		_apply(blow, results[at], hit_accounts[at], now)
	_note_downs(results)
	for account: HitAccount in hit_accounts:
		_keep(account)
	_announce(blow, results, hit_accounts)
	_answer(blow, results)


# Rule 10: the receivers a direct strike names, each once in the order named, leaving out one of
# a side the strike does not harm (rule 3) and one that is untouchable or cannot be harmed now
# (rule 2) unless it was put down earlier in this frame (rule 27: touched for 0). The party stays
# one entry; rule 14 picks its heroes when the hit is worked out.
func _gather_direct(blow: Strike, out: Array[BearerId]) -> void:
	out.clear()
	for named: BearerId in blow.receivers:
		if named == null or _has(out, named):
			continue
		if not _side_harmed(blow, named):
			continue
		if named.kind != BearerId.Kind.PARTY and not _touchable(named):
			continue
		out.append(named)


# Rules 7, 11, 12 and 13 (formula 1; ADR-0010 Decisions 8 and 10): the receivers a reach touches,
# nearest first, at most `most_receivers`. Candidates are the registry's bodies near the striker's
# feet in bearer order, leaving out the striker's own body (rule 3: a hero's is the party's), a
# body of a side the strike does not harm (rule 3) and a creature that is untouchable or cannot be
# harmed now (rule 2). Each must pass distance, angle and height, then one world-only ray from the
# middle of the band to the body's middle (bodies never block it). There is no roll to hit (rule
# 12).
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
		if not _may_touch(blow, own, id):
			continue
		_registry.body_shape(id, _shape)
		var feet: Vector3 = _shape.feet
		var radius: float = _shape.radius
		var height: float = _shape.height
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


# Rules 9, 11 and 13 (formula 9; ADR-0010 Decisions 8 and 10): the receivers a burst touches,
# nearest its centre first, at most `most_receivers`. Candidates are the registry's bodies within
# the radius of the centre in bearer order, left out as for a reach (`_may_touch`: the striker's
# own body, a side not harmed, untouchable or cannot be harmed). Each must be within the radius
# measured to its body's nearest point, then have one world-only ray from the centre to its
# middle clear, unless the centre is inside its body (rule 11). Every receiver taken has the full
# harm (rule 9): no lesser harm toward the edge.
func _gather_burst(blow: Strike, out: Array[BearerId]) -> void:
	out.clear()
	_burst_ids.clear()
	_burst_distances.clear()
	var own: BearerId = _own_body(blow.striker)
	_registry.bodies_near(blow.centre, blow.burst_radius + NEAR_PAD, _near)
	for id: BearerId in _near:
		if not _may_touch(blow, own, id):
			continue
		_registry.body_shape(id, _shape)
		var feet: Vector3 = _shape.feet
		var radius: float = _shape.radius
		var height: float = _shape.height
		var flat_distance: float = Vector2(feet.x - blow.centre.x, feet.z - blow.centre.z).length()
		var distance: float = HitsRules.burst_distance(flat_distance, radius, blow.centre.y, feet.y,
				feet.y + height)
		if not HitsRules.burst_touches(distance, blow.burst_radius, true):
			continue
		var sight_clear: bool = HitsRules.burst_centre_inside(flat_distance, radius, blow.centre.y,
				feet.y, feet.y + height)
		if not sight_clear:
			sight_clear = not _world.ray(blow.centre, feet + Vector3.UP * height * 0.5,
					WorldQuery.MASK_WORLD, _sight)
		# Formula 9's distance passed above; with it, `burst_touches` is the sight alone.
		if not sight_clear:
			continue
		_burst_ids.append(id)
		_burst_distances.append(distance)
	HitsRules.order_burst(_burst_ids, _burst_distances, blow.most_receivers, out)


# Rules 2 and 3 for a reach's or a burst's candidate: not the striker's own body, of a side the
# strike harms, and (for a creature or a hero) not untouchable and either able to be harmed now or
# put down earlier in this frame (`_touchable`; rule 27, ruling R72: touched for 0, keeping its
# place under `most_receivers`). The party takes a place only while a hero is Standing: rule 14's
# "the party is not touched at all" (story 022's lead ruling 2), so a reach or burst passes over it
# to what is behind. Rule 8's last-Down shot is a shot's alone (`_shot_may_harm`); a reach or burst
# never touches the party for 0. Which heroes take the blow is asked when rule 14 picks them (story
# 010's lead ruling).
func _may_touch(blow: Strike, own: BearerId, id: BearerId) -> bool:
	if own != null and id.equals(own):
		return false
	if not _side_harmed(blow, id):
		return false
	if id.kind != BearerId.Kind.PARTY:
		return _touchable(id)
	return _any_hero_standing()


# Rule 3: true when `blow` names the side of `receiver`; the party's body is side `party` (rule 4).
func _side_harmed(blow: Strike, receiver: BearerId) -> bool:
	var side: StringName = SIDE_PARTY
	if receiver.kind != BearerId.Kind.PARTY:
		side = _receivers.side_of(receiver)
	return HitsRules.harms_side(blow.harms_sides, side)


# Rule 3 and rule 4: the body a striker strikes from, which its strike never touches. A hero
# strikes from the party's body; null for the world.
# The party's id is the one made at construction (`_party_id`), not a new one per strike.
func _own_body(striker: BearerId) -> BearerId:
	if striker == null:
		return null
	if striker.kind == BearerId.Kind.HERO:
		return _party_id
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
	if _standing.is_empty() and _loosed != null:
		var last: int = _last_down_now()
		if last >= 0:
			_work_out(blow, _hero_ids[last], ODDS_ALL, results, hit_accounts, true)
		return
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
# A receiver immune to the strike's kind (rule 18), or one `for_nothing` touches (rule 27: the
# last-Down shot; story 029: a receiver put down earlier in the frame), lands with quality NONE and harm 0, draws nothing and asks nothing more; `_apply`
# then neither harms nor staggers it, and `_push` does not push it.
func _work_out(blow: Strike, receiver: BearerId, odds: float, results: Array[HitResult],
		hit_accounts: Array[HitAccount], for_nothing: bool = false) -> void:
	var result: HitResult = HitResult.new()
	result.receiver = receiver
	result.place = _place_of(blow, receiver)
	var account: HitAccount = HitAccount.new()
	account.label = blow.label
	account.label_slot = blow.label_slot
	account.striker = blow.striker
	account.receiver = receiver
	account.hero_odds = odds
	if not for_nothing:
		result.immune = _receivers.is_immune_to_harm(receiver, blow.kind_id)
	if for_nothing or result.immune:
		results.append(result)
		hit_accounts.append(account)
		return
	var is_open: bool = blow.rolls_quality and _is_open(receiver)
	account.was_open = is_open
	var lean_value: int = 0
	if blow.rolls_quality and not is_open:
		lean_value = _lean(blow, receiver, account)
	result.quality = HitsRules.quality(lean_value, blow.rolls_quality, is_open, _tuning, _chance, account)
	var kind: HarmKind = _kinds[blow.kind_id]
	var might: int = 0
	if blow.uses_might:
		might = _loosed.might if _loosed != null else _stat(blow.striker, STAT_MIGHT)
	var armour: int = _stat(receiver, STAT_ARMOUR)
	var ward_stat: StringName = _ward_stats[kind.id]
	var ward: int = 0 if blow.ignores_wards else _stat(receiver, ward_stat)
	HitsRules.harm(blow, kind, might, result.quality, armour, ward, _tuning, _chance, account, result,
			ward_stat)
	account.jolt_worked = HitsRules.jolt_now(blow.jolt, HitsRules.quality_mult(result.quality, _tuning))
	account.footing = _stat(receiver, STAT_FOOTING)
	results.append(result)
	hit_accounts.append(account)


# Formula 3 with its parts written into the account (lead ruling 3 on story 004). A strike from
# the world has no keenness and no Fortune edge; a shot's are those its striker left with (rule 8).
func _lean(blow: Strike, receiver: BearerId, account: HitAccount) -> int:
	var keenness: int = 0
	var edge_striker: int = 0
	if _loosed != null:
		keenness = _loosed.keenness
		edge_striker = _loosed.fortune_edge
	elif blow.striker != null:
		keenness = _stat(blow.striker, STAT_KEENNESS)
		edge_striker = _receivers.fortune_edge(blow.striker)
	var slip: int = _stat(receiver, STAT_SLIP)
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
# R97 point 9) nor for one hit for nothing, quality NONE (immune, rule 18; touched for 0, rule 27),
# and `staggered` in its own burst right after this hit's harm (ADR-0006 Decision
# 11). The rest is measured on the world clock from the receiver's last stagger, kept in the store
# (story 017), so time the world was Stopped never counts toward `stagger_rest`. `now` is the world
# time, read once per strike (story 037). A blow with no jolt never staggers (formula 6), so its
# receiver's rest is not looked up.
func _apply(blow: Strike, result: HitResult, account: HitAccount, now: float) -> void:
	if result.harm_worked > 0:
		_receivers.take_harm(result.receiver, result.harm_worked, blow.reason, _taken)
		result.harm_taken = _taken.taken
		result.went_down = _taken.went_down
	account.harm_taken = result.harm_taken
	var lands_for_nothing: bool = result.quality == HitResult.Quality.NONE
	var key: Vector3i = Vector3i.ZERO
	result.staggered = false
	if not result.went_down and not lands_for_nothing and blow.jolt > 0:
		key = _stagger_key(result.receiver)
		result.staggered = HitsRules.staggers(blow.jolt,
				HitsRules.quality_mult(result.quality, _tuning), account.footing,
				_store.last_staggered.get(key, HitsRules.NEVER_STAGGERED), now, _tuning)
	account.staggered = result.staggered
	if result.staggered:
		_store.last_staggered[key] = now
		_announcing = true
		staggered.emit(result.receiver)
		_announcing = false
	_push(blow, result, account)


# Rule 22 (ADR-0010 Decision 11): after the hit's stagger, a strike with a push shoves what it landed
# on, flat and away from the blow's source, unless the blow was glancing or landed for nothing
# (immune, rule 18; touched for 0, rule 27). A hit that put its receiver down is still pushed. A
# hero's hit pushes the party's body through `party_push`, once per strike however many heroes it
# fell on; a creature's goes to `creature_push`. A hit with no direction (`_push_direction` ZERO)
# is not pushed. Each pushed hit reports it, and its account shows the speed given.
func _push(blow: Strike, result: HitResult, account: HitAccount) -> void:
	if blow.push <= 0.0 or result.quality == HitResult.Quality.NONE \
			or result.quality == HitResult.Quality.GLANCING:
		return
	var body: BearerId = result.receiver
	if body.kind == BearerId.Kind.HERO:
		body = _party_id
	var direction: Vector3 = _push_direction(blow, body)
	if direction == Vector3.ZERO:
		return
	result.pushed = true
	account.push_speed = blow.push
	if body.kind != BearerId.Kind.PARTY:
		_creature_push.push(body, direction, blow.push)
	elif not _party_pushed:
		_party_pushed = true
		_party_push.push(body, direction, blow.push)


# Rule 22's source, flat and of unit length, or ZERO for no direction. A reach: from the striker's
# feet to the body's middle, or along the striker's facing when the two middles are one. A shot:
# the way it flew in, its velocity when loosed laid flat (a shot fired straight down has none). A
# burst: from its centre to the body's middle, laid flat; none when that flat distance is within
# `bearing_dead_zone` (story 028). A direct strike names no source in rule 22, so it pushes nothing
# (story 023's notes).
func _push_direction(blow: Strike, body: BearerId) -> Vector3:
	var flat: Vector3 = Vector3.ZERO
	match blow.shape:
		Strike.Shape.REACH:
			flat = _registry.feet_of(body) - blow.feet
			flat.y = 0.0
			if flat.is_zero_approx():
				flat = Vector3(-sin(blow.facing), 0.0, -cos(blow.facing))
		Strike.Shape.SHOT:
			if _loosed != null:
				flat = Vector3(_loosed.velocity.x, 0.0, _loosed.velocity.z)
		Strike.Shape.BURST:
			flat = _middle_of(body) - blow.centre
			flat.y = 0.0
			if flat.length() <= _tuning.bearing_dead_zone:
				return Vector3.ZERO
	if flat.is_zero_approx():
		return Vector3.ZERO
	return flat.normalized()


# Rule 26: one burst, `strike_resolved` with the whole strike, or `whiffed` for a reach, burst or
# shot that touched nobody (a direct strike that touched nobody announces nothing).
func _announce(blow: Strike, results: Array[HitResult], hit_accounts: Array[HitAccount]) -> void:
	if results.is_empty():
		if blow.shape == Strike.Shape.REACH:
			_whiff_place = blow.feet
		elif blow.shape == Strike.Shape.BURST:
			_whiff_place = blow.centre
		if blow.shape != Strike.Shape.DIRECT:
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
	_emit_resolved(report, results, hit_accounts)


# Rule 26: one `strike_resolved` burst with `report`'s hits and accounts filled in.
func _emit_resolved(report: BlowAccount, results: Array[HitResult], hit_accounts: Array[HitAccount]) -> void:
	report.hits.assign(results)
	report.accounts.assign(hit_accounts)
	_announcing = true
	strike_resolved.emit(report)
	_announcing = false


# Rule 26's place of a hit on `receiver` (ruling R24): a hero's body is the party's (rule 4). A
# shot's is the point of the body nearest where its path met it; a reach's the point nearest the
# striker's feet raised to the body's middle; a burst's the point nearest its centre; a direct
# strike's (a fall and a return too) the body's middle. A receiver with no body in the registry
# has its place at the origin.
func _place_of(blow: Strike, receiver: BearerId) -> Vector3:
	var body: BearerId = _party_id if receiver.kind == BearerId.Kind.HERO else receiver
	match blow.shape:
		Strike.Shape.SHOT:
			return _registry.nearest_point(body, _shot_contact)
		Strike.Shape.REACH:
			var middle: Vector3 = _middle_of(body)
			return _registry.nearest_point(body, Vector3(blow.feet.x, middle.y, blow.feet.z))
		Strike.Shape.BURST:
			return _registry.nearest_point(body, blow.centre)
	return _middle_of(body)


# The middle of `body`'s cylinder in the registry: its feet raised by half its height.
func _middle_of(body: BearerId) -> Vector3:
	_registry.body_shape(body, _shape)
	return _shape.feet + Vector3.UP * _shape.height * 0.5


# ADR-0010 Decision 11: one answer, made new, after the announcement: inside `strike()`, or in
# `step_shots` for a shot.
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


# The deferred answer of `party_ready` (story 033 lead ruling 2; rule 29; ADR-0010 Decision 11):
# every shot in flight is spent with no call, and only the shots.
func _spend_shots() -> void:
	_store.shots.clear()
	_store.flying.clear()


# ADR-0018 Decision 2: true when `blow` was handed to `strike()` before in this frame or is held in
# flight; else keeps it. The frame's list is emptied at the first strike of a new frame index.
func _handed_before(blow: Strike) -> bool:
	var frame: int = _clocks.frame_index()
	if frame != _store.handed_frame:
		_store.handed.clear()
		_store.handed_frame = frame
	var key: int = blow.get_instance_id()
	if _store.handed.has(key) or _store.flying.has(key):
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


# The store's key for a receiver's last stagger: its kind, slot and creature number (a bearer id
# is a value record; two instances of one bearer give the same key).
static func _stagger_key(receiver: BearerId) -> Vector3i:
	return Vector3i(receiver.kind, receiver.slot, receiver.creature)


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
