## A `RecordingReceivers` that records no call as text (Hits story 035): the timed busy frame's
## receiver router, so the time `FrameTimer` gives Hits' steps is Hits' own and not the recording
## double's string formatting (about 3 us a call, some 2,300 calls in AC-47's frame). It answers as
## `RecordingReceivers` does from what a test sets, keyed by a whole number in place of
## `BearerId.describe()`, and still keeps `harm_calls`, so a test can compare the two doubles'
## harm. `calls` stays empty.
##
## Story 037: the answering calls Hits makes per body and per hit work the key out in place (the
## same arithmetic as `key_of`) and read an unset bearer without making a default list, so the
## double's own cost stays out of Hits' figure (story 035 ruling 2).
class_name QuietReceivers
extends RecordingReceivers

## Strides of the whole-number key: kind (3 values), then slot + 1 (5 values), then creature + 1.
const KIND_STRIDE: int = 1
const SLOT_STRIDE: int = 3
const CREATURE_STRIDE: int = 15

var _quiet_health: Dictionary[int, int] = {}
var _quiet_sides: Dictionary[int, StringName] = {}
var _quiet_edges: Dictionary[int, int] = {}
var _quiet_untouchable: Dictionary[int, bool] = {}
var _quiet_immune: Dictionary[int, Array] = {}
## The unset sides by kind (PARTY, HERO, CREATURE), as `RecordingReceivers` answers them.
var _unset_sides: Array[StringName] = [&"", &"party", &"hostile"]


## The whole-number key of `bearer`: different for every kind, slot and creature number.
static func key_of(bearer: BearerId) -> int:
	return bearer.kind * KIND_STRIDE + (bearer.slot + 1) * SLOT_STRIDE \
			+ (bearer.creature + 1) * CREATURE_STRIDE


## Sets the health `bearer` has; above 0 it can be harmed. An unset bearer has 0.
func set_health(bearer: BearerId, health: int) -> void:
	_quiet_health[key_of(bearer)] = health


## The health `bearer` has now.
func health_of(bearer: BearerId) -> int:
	return _quiet_health.get(bearer.kind * KIND_STRIDE + (bearer.slot + 1) * SLOT_STRIDE
			+ (bearer.creature + 1) * CREATURE_STRIDE, 0)


## Sets the side `side_of` answers for `bearer`.
func set_side(bearer: BearerId, side: StringName) -> void:
	_quiet_sides[key_of(bearer)] = side


## Sets the Fortune edge `fortune_edge` answers for `bearer`; 0 when unset.
func set_fortune_edge(bearer: BearerId, edge: int) -> void:
	_quiet_edges[key_of(bearer)] = edge


## Marks `bearer` untouchable.
func set_untouchable(bearer: BearerId) -> void:
	_quiet_untouchable[key_of(bearer)] = true


## Marks `bearer` immune to `kind_id`.
func set_immune(bearer: BearerId, kind_id: StringName) -> void:
	var key: int = key_of(bearer)
	if not _quiet_immune.has(key):
		_quiet_immune[key] = []
	_quiet_immune[key].append(kind_id)


## The side set for `bearer`; unset, `party` for a hero, `hostile` for a creature (as
## `RecordingReceivers`), `&""` for anything else.
func side_of(bearer: BearerId) -> StringName:
	return _quiet_sides.get(bearer.kind * KIND_STRIDE + (bearer.slot + 1) * SLOT_STRIDE
			+ (bearer.creature + 1) * CREATURE_STRIDE, _unset_sides[bearer.kind])


## True while the scripted health is above 0.
func can_be_harmed(bearer: BearerId) -> bool:
	return _quiet_health.get(bearer.kind * KIND_STRIDE + (bearer.slot + 1) * SLOT_STRIDE
			+ (bearer.creature + 1) * CREATURE_STRIDE, 0) > 0


## True when the test marked `bearer` untouchable.
func is_untouchable(bearer: BearerId) -> bool:
	return _quiet_untouchable.get(bearer.kind * KIND_STRIDE + (bearer.slot + 1) * SLOT_STRIDE
			+ (bearer.creature + 1) * CREATURE_STRIDE, false)


## True when the test marked `bearer` immune to `kind_id`.
func is_immune_to_harm(bearer: BearerId, kind_id: StringName) -> bool:
	var kinds: Variant = _quiet_immune.get(bearer.kind * KIND_STRIDE + (bearer.slot + 1) * SLOT_STRIDE
			+ (bearer.creature + 1) * CREATURE_STRIDE)
	return kinds != null and (kinds as Array).has(kind_id)


## The Fortune edge set for `bearer`, 0 when unset.
func fortune_edge(bearer: BearerId) -> int:
	return _quiet_edges.get(bearer.kind * KIND_STRIDE + (bearer.slot + 1) * SLOT_STRIDE
			+ (bearer.creature + 1) * CREATURE_STRIDE, 0)


## Keeps the call in `harm_calls`, lowers the scripted health by what it can take, and answers
## that amount and whether the health reached 0 from above; then calls `on_take_harm` if set.
func take_harm(bearer: BearerId, amount: int, reason: StringName, out: HarmTaken) -> void:
	harm_calls.append([bearer, amount, reason])
	out.clear()
	var key: int = bearer.kind * KIND_STRIDE + (bearer.slot + 1) * SLOT_STRIDE \
			+ (bearer.creature + 1) * CREATURE_STRIDE
	var before: int = _quiet_health.get(key, 0)
	var taken: int = clampi(amount, 0, before)
	_quiet_health[key] = before - taken
	out.taken = taken
	out.went_down = before > 0 and before - taken == 0
	if on_take_harm.is_valid():
		on_take_harm.call(bearer, amount, reason)
