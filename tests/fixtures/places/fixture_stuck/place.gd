## A fixture place whose script never ends in time (place pipeline story 016): `build` sleeps for
## `SLEEP_MSEC`, standing in for a headless bake that hangs (a failed headless script keeps the
## engine running, ADR-0001 Implementation Guidelines). `tools/bake_all.gd` and the layout root's
## button must kill it past their limit. If nothing kills it, it wakes and asks for a mark that is
## not there, so the bake fails by name and a broken kill leaves no process running for long.
## Read by `tests/integration/places/place_bake_commands_test.gd`.
extends RefCounted

## How long `build` sleeps, in milliseconds: far past the test's limit.
const SLEEP_MSEC: int = 20000


## Sleeps, then fails the bake by asking `layout` for a mark it does not hold.
func build(_builder: PlaceBuilder, layout: PlaceLayout) -> void:
	OS.delay_msec(SLEEP_MSEC)
	layout.anchor(&"woke_unkilled")
