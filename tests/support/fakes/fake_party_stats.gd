## Test double for `PartyStats` (ADR-0018 Guideline 11) until the heroes-and-party epic builds the
## base: it has the one signal Game flow hears, `party_down`, and emits it on `go_down`. When the
## real base exists this becomes `extends PartyStats` and the wiring row connects it.
class_name FakePartyStats
extends RefCounted

## Every hero is down (ADR-0006 catalogue; emitted in `f5_end_frame`).
signal party_down

## How many times `go_down` was called.
var downs: int = 0


## Emits `party_down`, as the real party does when its last hero falls.
func go_down() -> void:
	downs += 1
	party_down.emit()
