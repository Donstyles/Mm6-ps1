## Where a module gets its random numbers: handed in, never looked up. A narrow base: no state,
## no `_init` parameters. Real source: `SeededChance`. Test double: `FixedChance`.
@abstract
class_name ChanceSource
extends RefCounted


## Returns a float in [0, 1): never 1.0.
@abstract func next_float() -> float


## Returns an int from `lo` to `hi`, both included.
@abstract func next_int(lo: int, hi: int) -> int
