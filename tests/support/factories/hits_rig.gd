## Builds a `Hits` with ADR-0018's whole constructor over test doubles, for the module tests:
## `RecordingReceivers` as the router, `FakePartyStats`, `FixedChance`, a real `MoverRegistry`
## (ADR-0010: real in tests), `FakeWorldQuery` (or a world handed in, such as a test place's
## `PhysicsWorldQuery`), a `ClockView` a `ClockWriter` moves on, a real
## `Deferrer`, and a `Log` over a `RecordingLogSink`. `bind()` hands the actors (ADR-0018
## Decision 6). The first party's names are the GDD's (Acceptance Criteria preamble).
class_name HitsRig
extends RefCounted

## The first party's slots (Heroes and party rule 22; Hits AC-19's order).
const ALDITH: int = 0
## Corm's slot.
const CORM: int = 1
## Wenna's slot.
const WENNA: int = 2
## Tobin's slot.
const TOBIN: int = 3
## The first party's health limits in slot order (Hits formula 7's table: Aldith 108, Corm 92,
## Wenna 63, Tobin 36).
const FIRST_PARTY_LIMITS: Array[int] = [108, 92, 63, 36]
## The `registry_grid` knob's default, metres (ADR-0010 Decision 14).
const REGISTRY_GRID: float = 4.0
## The health `stand_striker` gives a striker that has none set: alive, never put down by a test.
const STRIKER_HEALTH: int = 1000
## The `deferred_calls_max` knob's default (ADR-0006 Decision 8).
const DEFERRED_CALLS_MAX: int = 1000

## The receiver router stand-in, heroes and creatures alike.
var receivers: RecordingReceivers = RecordingReceivers.new()
## Final stats per bearer.
var stats: FakePartyStats = FakePartyStats.new()
## Hits' chance stream, when the rig was not handed one.
var chance: FixedChance = FixedChance.new()
## The stream Hits was built with: `chance`, or the source handed to `_init`.
var source: ChanceSource
## The cover source handed by `bind()`.
var cover: FixedCover = FixedCover.new()
## The open source handed by `bind()`.
var open: FixedOpen = FixedOpen.new()
## Movement's push sink, handed by `bind()`.
var party_push: RecordingPushSink = RecordingPushSink.new()
## Creature behaviour's push sink, handed by `bind()`.
var creature_push: RecordingPushSink = RecordingPushSink.new()
## Every log entry.
var log_sink: RecordingLogSink = RecordingLogSink.new()
## The frame's clocks; `next_frame()` moves them on.
var clocks: ClockView = ClockView.new()
## The registry Hits is built with.
var registry: MoverRegistry
## The scripted world, Hits' world unless another was handed to `_init`.
var world: FakeWorldQuery = FakeWorldQuery.new()
## The world Hits was built with: `world`, or the `world_query` handed to `_init`.
var world_in_use: WorldQuery
## The one deferrer Hits was built with; a test drains it as FrameLoop would.
var deferrer: Deferrer
## The module under test.
var hits: Hits

var _writer: ClockWriter


## Builds the module; `bind_now` also hands the actors. `sink`, when given, receives the log.
## `chance_source`, when given, is Hits' stream in place of `chance` (a seeded `SeededChance`).
## `world_query`, when given, is Hits' world in place of `world` (a test place's real query, which
## the caller sets up over `registry` after this returns). `router` and `party_stats`, when given,
## replace `receivers` and `stats` (story 035's timing hands `QuietReceivers` and
## `QuietPartyStats`). The clocks start one Running frame in.
func _init(bind_now: bool = true, tuning: HitsTuning = HitsStrikes.tuning(),
		sink: RecordingLogSink = null, chance_source: ChanceSource = null,
		world_query: WorldQuery = null, router: RecordingReceivers = null,
		party_stats: FakePartyStats = null) -> void:
	if sink != null:
		log_sink = sink
	if router != null:
		receivers = router
	if party_stats != null:
		stats = party_stats
	var logger: Log = Log.new(log_sink)
	source = chance_source if chance_source != null else chance
	world_in_use = world_query if world_query != null else world
	_writer = ClockWriter.new(clocks)
	# Hits story 026: a return's hold reads `health_of`, which answers the receivers' health.
	stats.health_source = receivers
	registry = MoverRegistry.new(clocks, REGISTRY_GRID, logger)
	deferrer = Deferrer.new(DEFERRED_CALLS_MAX, logger)
	hits = Hits.new(HitsStrikes.kind_list(), tuning, stats, receivers, world_in_use, registry, source,
			clocks, deferrer, logger)
	# Hits story 017: a strike is refused unless the world is Running (rule 27), so the rig starts
	# in its first Running frame, as play does when an issuer acts.
	next_frame()
	if bind_now:
		bind()


## Hands Hits the four actors, as App does once at stage 9.
func bind() -> void:
	hits.bind_actors(cover, open, party_push, creature_push)


## Gives all four heroes `health` and the first party's starting-kit armour (Hits rule 24:
## Warden 4, Hewer 3, Outrider 2, Scrivener 0, as AC-19 reads them).
func first_party(health: int) -> void:
	var armour: Array[int] = [4, 3, 2, 0]
	for slot: int in BearerId.HERO_SLOTS:
		receivers.set_health(BearerId.hero(slot), health)
		receivers.set_side(BearerId.hero(slot), &"party")
		stats.set_stat(BearerId.hero(slot), Hits.STAT_ARMOUR, armour[slot])


## The first party at full health with its limits (formula 7's table) as the stat `max_health`,
## and the starting-kit armour of `first_party`.
func full_first_party() -> void:
	first_party(0)
	for slot: int in BearerId.HERO_SLOTS:
		stats.set_stat(BearerId.hero(slot), Hits.STAT_MAX_HEALTH, FIRST_PARTY_LIMITS[slot])
		receivers.set_health(BearerId.hero(slot), FIRST_PARTY_LIMITS[slot])


## Cuts every connection on the module's signals, so a test's listener that holds this rig
## leaves no reference cycle (call it after the test).
func release() -> void:
	for entry: Dictionary in hits.get_signal_list():
		var name: StringName = entry["name"]
		for connection: Dictionary in hits.get_signal_connection_list(name):
			hits.disconnect(name, connection["callable"])


## Hits story 029 (rule 27, ADR-0018 Decision 5): a striker that cannot be harmed and did not go
## down this frame is refused, and `RecordingReceivers` answers 0 health for a bearer not set. Gives
## `blow`'s striker `STRIKER_HEALTH` when it has none set, and returns `blow`, so a test that only
## needs a living striker says so where it strikes.
func stand_striker(blow: Strike) -> Strike:
	if blow != null and blow.striker != null and blow.striker.kind != BearerId.Kind.PARTY \
			and receivers.health_of(blow.striker) == 0:
		receivers.set_health(blow.striker, STRIKER_HEALTH)
	return blow


## Moves the clocks on one frame, world Running.
func next_frame() -> void:
	_writer.write(0.0, 0.0, 0.0, 1.0, ClockView.Level.RUNNING, true)


## Moves the clocks on one frame whose world step is `seconds`, world Running, so world time
## passes (Hits story 026: the merge window is measured on the world clock).
func next_frame_after(seconds: float) -> void:
	_writer.write(seconds, seconds, seconds, 1.0, ClockView.Level.RUNNING, true)


## The fault entries' texts, in order.
func faults() -> PackedStringArray:
	var texts: PackedStringArray = PackedStringArray()
	for entry: Array in log_sink.entries:
		if entry[0] == Log.Level.FAULT:
			texts.append(entry[2])
	return texts
