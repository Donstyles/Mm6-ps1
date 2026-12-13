## Presentation's read view of each body's last ground hit (ADR-0010 Decision 8, ADR-0014's ask;
## ADR-0005's narrow bases), so a figure needs no ray of its own. The registry makes its one
## implementation and answers it from `ground_view()`.
@abstract
class_name BodyGroundView
extends RefCounted


## Copies the last ground hit kept for the body of `id` (`MoverRegistry.set_last_ground`) into
## `out`, every field, and answers true; `out.found` says whether that hit found ground. A body
## with none kept, or no body for `id` (never set, or removed): answers false and leaves `out` as
## it was. Allocates nothing.
@abstract func last_ground_of(id: BearerId, out: GroundHit) -> bool
