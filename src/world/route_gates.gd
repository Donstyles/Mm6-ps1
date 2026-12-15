## Whether a gated route is open (ADR-0020 Decisions 6 and 7 and Key Interfaces; place pipeline
## story 069). A narrow base (ADR-0005 Decision 3): the parts' owner (system 14) implements it with
## its adapter; until system 14 is designed, the place pipeline's stand-in runner (story 054) is its
## only implementer in the game, and `FakeRouteGates` (tests/support/) in tests. A route edge whose
## gate names a part (`PlaceManifest.gate_parts`) is walked only while `is_open` says that part's way
## is open: a door open, a portcullis up, a lift at that floor, a drawbridge down.
##
## Example (the activity step):
## [codeblock]
## if gates.serial() != _last_serial:
##     _last_serial = gates.serial()   # a gate opened or closed: recompute
## var open: bool = gates.is_open(manifest.gate_parts[gate])
## [/codeblock]
@abstract class_name RouteGates
extends RefCounted


## True while the way through part `part_id` is open. A part the owner does not know is shut.
## Allocates nothing.
@abstract func is_open(part_id: StringName) -> bool


## A count that rises by one whenever any gate opens or closes, and never otherwise; the activity
## step compares it with its last read (ADR-0020 Decision 7). Allocates nothing.
@abstract func serial() -> int
