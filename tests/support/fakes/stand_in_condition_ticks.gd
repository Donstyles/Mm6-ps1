## Stand-in for Conditions' tick side (Conditions rule 12; ADR-0018 Decision 8), until the
## conditions epic builds the real module: it holds Hits as a `StrikeSink`, as
## `Conditions.bind_strike_sink` will (ADR-0005's `bind_*` pairs), and gives it one direct strike
## per tick: harm low and high both the tick's amount, no might, no quality roll, no jolt and no
## push, ignoring armour but not wards, side `world`, no striker, a reason word and a label.
## `step_conditions` is its `w3_conditions` step (ADR-0004 Decision 2): every tick made due is
## issued then, in the order made due. It records every tick it tries and how deep the calls went,
## so a test can prove the calls between the two modules cannot loop (architecture section 3.3).
class_name StandInConditionTicks
extends RefCounted

## The stand-in kind's reason word, passed on with a tick's harm (Conditions rule 12). Poisoned's
## own word is Conditions' data; this one is the test's.
const TICK_REASON: StringName = &"poison"
## The text key a tick's account shows (ADR-0018 Decision 5).
const TICK_LABEL: StringName = &"condition.test_poisoned.name"
## Rule 3: a tick is struck by the world.
const SIDE_WORLD: StringName = &"world"
## Rule 3: the world harms both the party and hostile creatures.
const SIDES_HARMED: Array[StringName] = [&"party", &"hostile"]

## How many ticks were handed to the sink, refused ones included.
var tried: int = 0
## The deepest a tick was handed while another was still being handed (1: never nested).
var deepest: int = 0

var _sink: StrikeSink
var _kind_id: StringName
var _depth: int = 0
var _due_bearers: Array[BearerId] = []
var _due_amounts: PackedInt32Array = PackedInt32Array()


## `kind_id` is the harm kind each tick carries; Hits' own `bodily` by default, since the `venom`
## kind is added to Hits' table by Conditions' rows (Conditions epic).
func _init(kind_id: StringName = &"bodily") -> void:
	_kind_id = kind_id


## Takes the sink, as App's `bind_strike_sink` does once at Boot.
func bind_strike_sink(sink: StrikeSink) -> void:
	_sink = sink


## Makes a tick of `amount` due on `bearer` at the next `step_conditions`.
func due(bearer: BearerId, amount: int) -> void:
	_due_bearers.append(bearer)
	_due_amounts.append(amount)


## The `w3_conditions` step: issues every due tick in the order made due, then forgets them.
func step_conditions(_clocks: ClockView) -> void:
	var bearers: Array[BearerId] = _due_bearers.duplicate()
	var amounts: PackedInt32Array = _due_amounts.duplicate()
	_due_bearers.clear()
	_due_amounts.clear()
	for at: int in bearers.size():
		tick_now(bearers[at], amounts[at])


## Hands the sink one tick of `amount` on `bearer` at once, recording the try and its depth. A
## test calls it from inside a call Hits makes, to make Conditions strike back mid-strike.
func tick_now(bearer: BearerId, amount: int) -> void:
	tried += 1
	_depth += 1
	deepest = maxi(deepest, _depth)
	_sink.strike(make_tick(bearer, amount))
	_depth -= 1


## Conditions rule 12's direct strike for one tick of `amount` on `bearer`.
func make_tick(bearer: BearerId, amount: int) -> Strike:
	var blow: Strike = Strike.new()
	blow.shape = Strike.Shape.DIRECT
	blow.receivers.append(bearer)
	blow.striker = null
	blow.side = SIDE_WORLD
	blow.harms_sides.assign(SIDES_HARMED)
	blow.harm_low = amount
	blow.harm_high = amount
	blow.kind_id = _kind_id
	blow.uses_might = false
	blow.rolls_quality = false
	blow.lean = 0
	blow.most_receivers = 1
	blow.falls_on = Strike.FallsOn.ONE
	blow.jolt = 0
	blow.push = 0.0
	blow.ignores_armour = true
	blow.ignores_wards = false
	blow.reason = TICK_REASON
	blow.label = TICK_LABEL
	return blow
