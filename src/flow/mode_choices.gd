## The player's choice on a mode Game flow owns; App hands it only to the interface layer. A
## narrow base: no state, no `_init` parameters.
@abstract
class_name ModeChoices
extends RefCounted


## Accepted only when `mode_id` is on top, Game flow owns it and offers `choice`; anything else
## is refused with one fault. Answered at once, applied at the next F0.
@abstract func choose(mode_id: StringName, choice: StringName) -> RequestAnswer
