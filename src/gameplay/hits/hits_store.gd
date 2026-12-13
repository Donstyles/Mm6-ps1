## Hits' one store (ADR-0018 Decision 1): plain state with no methods but `clear()`. Written only
## by `Hits`.
class_name HitsStore
extends RefCounted

## ADR-0018 Decision 1's `ShotsInFlight`: one shot in flight (rule 8), holding the handed-over
## `Strike` and the striker's numbers taken when it was loosed. Its place is worked out from
## where it started and how long it has flown, so every step rate puts it in the same places.
class ShotInFlight:
	extends RefCounted
	## The strike, Hits' from `strike()` on (ADR-0018 Decision 2); never written by Hits.
	var blow: Strike
	## Where it was loosed, `blow.start`.
	var start: Vector3
	## Its velocity when loosed, m/s: `blow.direction` made unit length, times `blow.speed`.
	var velocity: Vector3
	## World seconds flown so far.
	var age: float
	## World seconds it may fly: `blow.shot_range` over `blow.speed`.
	var life: float
	## Rule 8: the striker's `might` when it left; 0 when the strike does not use might.
	var might: int
	## Rule 8: the striker's `keenness` when it left; 0 when the strike does not roll quality.
	var keenness: int
	## Rule 8: the striker's Fortune edge when it left; 0 when the strike does not roll quality.
	var fortune_edge: int


## ADR-0018 Decision 2: the instance ids of the Strikes handed to `strike()` in frame
## `handed_frame`, so that a Strike handed twice is refused (`strike_reused`).
var handed: Dictionary[int, bool] = {}
## The frame index `handed` belongs to; -1 before the first strike.
var handed_frame: int = -1
## Rule 8: the shots in flight, in the order loosed; never more than `max_shots`.
var shots: Array[ShotInFlight] = []
## ADR-0018 Decision 2: the instance ids of the Strikes in `shots`, so that one handed again in a
## later frame is refused (`strike_reused`).
var flying: Dictionary[int, bool] = {}
## Rule 25: the last `account_keep` hit accounts, a ring. Below `account_keep` entries it fills in
## order; once full, the oldest is at `kept_oldest` and a new account takes its place.
var kept: Array[HitAccount] = []
## The position of the oldest entry of `kept` once it is full; 0 while it fills.
var kept_oldest: int = 0


## ADR-0018 Decision 4 (rules 2, 14 and 27; story 029): every bearer, hero or creature, whose
## `HarmTaken.went_down` Hits saw in frame `went_down_frame`, in the order seen; within one strike
## the heroes are in slot order. A receiver that cannot be harmed and is here this frame is touched
## for 0, and a striker that cannot be harmed and is here still strikes.
var went_down: Array[BearerId] = []
## The frame index `went_down` belongs to; -1 before anyone went down.
var went_down_frame: int = -1
## Rule 21 (formula 6): the world-clock seconds each receiver was last staggered, keyed by its
## kind, slot and creature number; a receiver never staggered has no entry. World seconds do not
## pass while the world is Stopped, so that time never counts toward `stagger_rest` (story 017).
var last_staggered: Dictionary[Vector3i, float] = {}

## Rule 23: what Party movement and camera announced in `w4_bodies` and `charge_landings` has not
## charged yet, in the order heard. A landing has its height and the cause `&""`; a return has
## height 0 and its cause.
var ground_is_landing: Array[bool] = []
## The height of each heard landing, metres (0 for a return).
var ground_heights: PackedFloat64Array = PackedFloat64Array()
## The cause of each heard return (`&""` for a landing).
var ground_causes: Array[StringName] = []
## Rule 23's merge window per hero slot: what was charged last and is still open to a merge,
## `GROUND_NONE`, `GROUND_LANDING` or `GROUND_RETURN`. A merge closes it.
var ground_last_kind: PackedInt32Array = PackedInt32Array([0, 0, 0, 0])
## The cost of that charge (formula 7's `fall_harm`, or formula 8's `return_cost` before its hold).
var ground_last_cost: PackedInt32Array = PackedInt32Array([0, 0, 0, 0])
## When it was charged, world seconds (the world clock, so time Stopped never counts).
var ground_last_time: PackedFloat64Array = PackedFloat64Array([0.0, 0.0, 0.0, 0.0])

## Nothing charged is open to a merge.
const GROUND_NONE: int = 0
## A landing's charge is open to a merge.
const GROUND_LANDING: int = 1
## A return's charge is open to a merge.
const GROUND_RETURN: int = 2

## Empties the store.
func clear() -> void:
	handed.clear()
	handed_frame = -1
	shots.clear()
	flying.clear()
	kept.clear()
	kept_oldest = 0
	went_down.clear()
	went_down_frame = -1
	last_staggered.clear()
	ground_is_landing.clear()
	ground_heights.clear()
	ground_causes.clear()
	ground_last_kind.fill(GROUND_NONE)
	ground_last_cost.fill(0)
	ground_last_time.fill(0.0)
