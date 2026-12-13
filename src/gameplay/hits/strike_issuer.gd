## The one reply path from Hits to whoever issued a strike (ADR-0010 Decision 11). Each issuer
## hands Hits an adapter on the `Strike`; Hits calls it once per strike, after "strike resolved"
## or "whiffed". A refused strike is never answered (ADR-0018 Decision 5).
@abstract
class_name StrikeIssuer
extends RefCounted


## Records only; called from inside the issuer's own strike() for immediate strikes. The
## StrikeAnswer is made new for each strike and belongs to the issuer from this call on
## (ADR-0018 Decision 2).
@abstract func answered(answer: StrikeAnswer) -> void
