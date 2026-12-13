## The report of one whole strike, what `StrikeSink.strike_resolved` carries (Hits rule 26;
## ADR-0018 Decision 5, Key Interfaces; ADR-0006 announces it once per strike). Made new for each
## strike, never pooled or written after it is announced (ADR-0018 Decision 2).
class_name BlowAccount
extends RefCounted

## The strike's shape, `Strike.Shape` (ADR-0010).
var shape: int
## The strike's kind of harm, a `hits_kinds` id.
var kind_id: StringName
## The strike's reason word (rule 5): `blow`, `shot`, `fall`, `return`, ...
var reason: StringName
## The strike's label, a text key.
var label: StringName
## The hero whose name is shown before the label; -1 for none.
var label_slot: int = -1
## Who struck; null for the world.
var striker: BearerId
## Rule 22's source: where the blow came from.
var source_point: Vector3
## Rule 26's hits, in the order applied. The issuer's answer shares these records.
var hits: Array[HitResult] = []
## Rule 25's account of each hit, parallel to `hits`.
var accounts: Array[HitAccount] = []
