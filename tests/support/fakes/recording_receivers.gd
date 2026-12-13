## Test double for `HarmReceivers` (ADR-0018 Guideline 11's `RecordingReceivers`; Decision 4: one
## recording fake serves heroes and creatures alike). Answers from a health, side, Fortune edge,
## untouchable mark and immunities a test sets per bearer, and records every call in order. A side
## not set is the GDD's Acceptance Criteria preamble's (a hero `party`, a stand-in `hostile`).
## `take_harm` lowers the scripted health and answers what was really taken (GDD rule 20).
class_name RecordingReceivers
extends HarmReceivers

## Every call, in order, as text: `take_harm hero 2 8 blow`, `fortune_edge creature 1`, ...
var calls: PackedStringArray = PackedStringArray()
## Every `take_harm` call, in order, as `[bearer: BearerId, amount: int, reason: StringName]`.
var harm_calls: Array[Array] = []
## Called with `(bearer, amount, reason)` after each `take_harm` is answered, when a test sets it
## (Hits story 032: a Conditions that strikes back from inside a strike).
var on_take_harm: Callable = Callable()

var _health: Dictionary[String, int] = {}
var _sides: Dictionary[String, StringName] = {}
var _edges: Dictionary[String, int] = {}
var _untouchable: Dictionary[String, bool] = {}
var _immune: Dictionary[String, bool] = {}


## Sets the health `bearer` has; above 0 it can be harmed. An unset bearer has 0.
func set_health(bearer: BearerId, health: int) -> void:
	_health[bearer.describe()] = health


## The health `bearer` has now.
func health_of(bearer: BearerId) -> int:
	return _health.get(bearer.describe(), 0)


## Sets the side `side_of` answers for `bearer`.
func set_side(bearer: BearerId, side: StringName) -> void:
	_sides[bearer.describe()] = side


## Sets the Fortune edge `fortune_edge` answers for `bearer`; 0 when unset.
func set_fortune_edge(bearer: BearerId, edge: int) -> void:
	_edges[bearer.describe()] = edge


## Marks `bearer` untouchable.
func set_untouchable(bearer: BearerId) -> void:
	_untouchable[bearer.describe()] = true


## Marks `bearer` immune to `kind_id`.
func set_immune(bearer: BearerId, kind_id: StringName) -> void:
	_immune["%s/%s" % [bearer.describe(), kind_id]] = true


## The side set for `bearer`; when none was set, the AC preamble's: `party` for a hero, `hostile`
## for a stand-in creature (GDD rule 3), `&""` for anything else.
func side_of(bearer: BearerId) -> StringName:
	calls.append("side_of %s" % bearer.describe())
	var unset: StringName = &""
	match bearer.kind:
		BearerId.Kind.HERO:
			unset = &"party"
		BearerId.Kind.CREATURE:
			unset = &"hostile"
	return _sides.get(bearer.describe(), unset)


## True while the scripted health is above 0.
func can_be_harmed(bearer: BearerId) -> bool:
	calls.append("can_be_harmed %s" % bearer.describe())
	return health_of(bearer) > 0


## True when the test marked `bearer` untouchable.
func is_untouchable(bearer: BearerId) -> bool:
	calls.append("is_untouchable %s" % bearer.describe())
	return _untouchable.get(bearer.describe(), false)


## True when the test marked `bearer` immune to `kind_id`.
func is_immune_to_harm(bearer: BearerId, kind_id: StringName) -> bool:
	calls.append("is_immune_to_harm %s %s" % [bearer.describe(), kind_id])
	return _immune.get("%s/%s" % [bearer.describe(), kind_id], false)


## The Fortune edge set for `bearer`, 0 when unset.
func fortune_edge(bearer: BearerId) -> int:
	calls.append("fortune_edge %s" % bearer.describe())
	return _edges.get(bearer.describe(), 0)


## Records the call, lowers the scripted health by what it can take, and answers that amount and
## whether the health reached 0 from above; then calls `on_take_harm` if set.
func take_harm(bearer: BearerId, amount: int, reason: StringName, out: HarmTaken) -> void:
	calls.append("take_harm %s %d %s" % [bearer.describe(), amount, reason])
	harm_calls.append([bearer, amount, reason])
	out.clear()
	var before: int = health_of(bearer)
	var taken: int = clampi(amount, 0, before)
	_health[bearer.describe()] = before - taken
	out.taken = taken
	out.went_down = before > 0 and before - taken == 0
	if on_take_harm.is_valid():
		on_take_harm.call(bearer, amount, reason)
	return
