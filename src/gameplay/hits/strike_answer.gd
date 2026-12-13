## Hits' answer to one strike's issuer (ADR-0010 Decision 11). Made new for each strike and handed
## over to the issuer (ADR-0018 Decision 2).
class_name StrikeAnswer
extends RefCounted

## The issuer's ticket from the `Strike`.
var ticket: int
## True when the strike touched any receiver.
var touched: bool
## One entry per receiver hit, shared read-only with the announced account.
var hits: Array[HitResult] = []
