## Hits' narrow base: the one way to strike (ADR-0018 Decision 5, Key Interfaces; architecture
## section 13.4). Signals are ADR-0006's catalogue rows.
##
## Not yet here: `strike_resolved(account: BlowAccount)`, declared when `BlowAccount` is built
## (hits story 007).
@abstract
class_name StrikeSink
extends RefCounted

## A strike touched nobody (rule 26). Announced once per strike.
signal whiffed(blow: Strike)
## A blow staggered `receiver` by formula 6 (rule 21); never one that went down or died.
signal staggered(receiver: BearerId)


## True only during one burst of this owner's emits. Tests and debug asserts only.
@abstract func is_announcing() -> bool


## Resolves at once (rule 27), a shot when it arrives. Refused (fault, nothing touched) per
## Decision 5. The Strike is handed over: Hits owns it from this call on (Decision 2).
@abstract func strike(blow: Strike) -> void


## Appends the last account_keep hit accounts, oldest first (rule 25). Kept records, never
## written again, so the caller may keep them (Decision 2).
@abstract func accounts(out: Array[HitAccount]) -> void


## True when `kind_id` is a kind of harm in the data (rule 18, Decision 7).
@abstract func is_harm_kind(kind_id: StringName) -> bool
