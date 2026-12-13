## What an option's owner reads: the player's values, or the row's default (ADR-0015 Decision 3).
## An owner's `from_options` takes this view; faked by `FixedOptions` in tests.
@abstract
class_name OptionsView
extends RefCounted

## Emitted only by `Settings.step_settings`, once per changed owner a frame.
signal options_changed(owner_slug: StringName)


## The stored value if set, else the row's default. An unknown name is a fault and null.
@abstract func option(option_name: StringName) -> Variant


## True when the player set it and it was accepted.
@abstract func option_is_set(option_name: StringName) -> bool


## Typed read of a whole option; another kind is a fault and 0.
@abstract func option_whole(option_name: StringName) -> int


## Typed read of a number option; another kind is a fault and 0.0.
@abstract func option_number(option_name: StringName) -> float


## Typed read of a flag option; another kind is a fault and false.
@abstract func option_flag(option_name: StringName) -> bool


## Typed read of a word option; another kind is a fault and the empty name.
@abstract func option_word(option_name: StringName) -> StringName


## Fills `out` with an idents option's items; another kind is a fault and `out` is left empty.
@abstract func option_idents(option_name: StringName, out: Array[StringName]) -> void
