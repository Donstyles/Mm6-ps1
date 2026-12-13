## Each taker's share of the instance-uniform slots (ADR-0002 Key Interfaces, "Instance uniforms,
## the cap"; ADR-0013 Decision 5): figures 24, travelling parts 16, cards 96 to start. Their sum
## is at most `RenderKnobs.instance_uniform_max`, held by `RenderSchema`'s cross check. Read once
## at Boot from `render_knobs.json` and sealed (ADR-0007 Decision 7); `InstanceSlots` (story 010)
## reads it.
##
## Example:
## [codeblock]
## var shares: InstanceSlotShares = knobs.instance_slot_shares
## var spare: int = knobs.instance_uniform_max - shares.total()   # 64 at the start values
## [/codeblock]
class_name InstanceSlotShares
extends RefCounted

## Figures' share, 24 to start.
var figures: int:
	set(value):
		if _write_ok(&"figures"):
			figures = value
## Travelling parts' share, 16 to start.
var parts: int:
	set(value):
		if _write_ok(&"parts"):
			parts = value
## Fight cards' share, 96 to start.
var cards: int:
	set(value):
		if _write_ok(&"cards"):
			cards = value

var _sealed: bool = false:
	set(value):
		if _sealed and not value:
			push_error("InstanceSlotShares: a sealed record cannot be reopened")
			return
		_sealed = value


## Builds a sealed record from the checked shares.
static func from_row(row: Dictionary) -> InstanceSlotShares:
	var record: InstanceSlotShares = InstanceSlotShares.new()
	record.figures = row["figures"]
	record.parts = row["parts"]
	record.cards = row["cards"]
	record._sealed = true
	return record


## The three shares added up (136 at the start values).
func total() -> int:
	return figures + parts + cards


func _write_ok(field: StringName) -> bool:
	if _sealed:
		push_error("InstanceSlotShares is read-only: %s" % field)
	return not _sealed
