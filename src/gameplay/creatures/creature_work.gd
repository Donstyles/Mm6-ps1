## What an Active creature does each frame besides its tier (GDD rules 3 and following): its time
## counted, its think when due, and its move with the move's probes. Only `CreatureFrame` calls it,
## and only for creatures in the think ring, so a Still or Dormant creature never counts time,
## thinks, moves, probes or asks for a path (ADR-0020 Decision 5). Creature behaviour's core stories
## implement it; `RecordingCreatureWork` (tests/support/fakes/) fakes it.
##
## Example:
## [codeblock]
## work.count_time(id, clocks.world_step())
## work.think(id)
## [/codeblock]
@abstract class_name CreatureWork
extends RefCounted


## Moves creature `id`'s act times on by `world_step` (tells end, releases happen: GDD rule 3).
@abstract func count_time(id: BearerId, world_step: float) -> void


## Creature `id`'s think: senses, mind, where to go, whether to begin an act, a path asked.
@abstract func think(id: BearerId) -> void


## Creature `id`'s move for `world_step` in `w4_bodies`, with its ground probes.
@abstract func move(id: BearerId, world_step: float) -> void
