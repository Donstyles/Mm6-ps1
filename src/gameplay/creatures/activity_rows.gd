## The plain arrays `ActivityRules` ranks and cuts (ADR-0020 Decision 6, steps 3 and 4): one entry
## a creature, parallel packed arrays, no methods but `resize` and `size` (ADR-0018 Decision 1's
## state form). The activity step (story 102) owns and fills it; the rules write only `target`,
## `tier` and `below_time`. Flags are bytes, 1 for true.
##
## Example:
## [codeblock]
## var rows: ActivityRows = ActivityRows.new()
## rows.resize(count)
## rows.placement[0] = 7
## [/codeblock]
class_name ActivityRows
extends RefCounted

## The creature's placement number in its place (the last tie-break, rule 4).
var placement: PackedInt32Array = PackedInt32Array()
## 1 when `ActivityRules.is_quiet` holds.
var quiet: PackedByteArray = PackedByteArray()
## 1 when `ActivityRules.is_candidate` holds.
var candidate: PackedByteArray = PackedByteArray()
## 1 when `ActivityRules.in_first_band` holds: route and sight, or sight with an act that reaches.
var first_band: PackedByteArray = PackedByteArray()
## 1 when the creature is a candidate by sight alone: no route, and no act that reaches the party.
## A quiet one takes at best a Still slot (ADR-0020 Decision 6: "under a grating ... is Still";
## Validation 4). Written by the activity step (story 102); 0 by default.
var still_only: PackedByteArray = PackedByteArray()
## Metres of path to the party's piece, `ActivityRules.NO_ROUTE` when none within reach.
var route_cost: PackedFloat32Array = PackedFloat32Array()
## Straight distance from the creature's feet to the party's, metres.
var distance: PackedFloat32Array = PackedFloat32Array()
## The tier the last cut ranked the creature into, before any delay; written by
## `ActivityRules.cut_tiers`.
var target: PackedByteArray = PackedByteArray()
## The creature's tier, an `ActivityRules.Tier`; read and written by `ActivityRules.cut_tiers`.
var tier: PackedByteArray = PackedByteArray()
## World seconds the creature has been quiet and ranked below its tier, or
## `ActivityRules.NOT_BELOW`; read and written by `ActivityRules.cut_tiers`.
var below_time: PackedFloat64Array = PackedFloat64Array()


## Sizes every array to `count`; new entries are 0, Active, and not below.
func resize(count: int) -> void:
	var old: int = below_time.size()
	placement.resize(count)
	quiet.resize(count)
	candidate.resize(count)
	first_band.resize(count)
	still_only.resize(count)
	route_cost.resize(count)
	distance.resize(count)
	target.resize(count)
	tier.resize(count)
	below_time.resize(count)
	for i: int in range(old, count):
		below_time[i] = ActivityRules.NOT_BELOW


## The number of entries.
func size() -> int:
	return placement.size()
