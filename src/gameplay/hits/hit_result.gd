## Rule 26's entry for one receiver hit by a strike (ADR-0018 Decision 5, Key Interfaces). Made new
## for each strike, never pooled (ADR-0018 Decision 2).
##
## Not yet here: `receiver: BearerId`, added when `BearerId` is built (no ADR names its path).
class_name HitResult
extends RefCounted

## Rule 15's three qualities; NONE when touched for 0 (rule 27) or immune.
enum Quality { NONE = 0, GLANCING = 1, SOLID = 2, TELLING = 3 }

## How cleanly the blow landed.
var quality: HitResult.Quality = HitResult.Quality.NONE
## Harm worked out by formula 5.
var harm_worked: int
## Harm the receiver's owner really took.
var harm_taken: int
## The receiver went Down or died.
var went_down: bool
## Formula 6 staggered it.
var staggered: bool
## Rule 22 pushed it.
var pushed: bool
## Immune to the strike's kind.
var immune: bool
## Armour took `turned_share` or more (rule 26).
var turned: bool
## Rule 26's place of the hit.
var place: Vector3
