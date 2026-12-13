## What the options screens hold: the view and the means to change it (ADR-0015 Decision 3).
## Only the options screens' owner, `Settings` and App hold one.
@abstract
class_name OptionsEditor
extends OptionsView


## Checks and stores one value; out of range is held. False and a log line when the name is
## unknown or the value of the wrong kind. Emits nothing: owners hear it at `step_settings`.
@abstract func set_option(option_name: StringName, value: Variant) -> bool


## Unsets one option.
@abstract func reset_option(option_name: StringName) -> void


## Unsets every option of one owner.
@abstract func reset_owner(owner_slug: StringName) -> void


## Unsets every option; bindings are Input's.
@abstract func reset_all() -> void


## The row of one option, for the screens; null for an unknown name.
@abstract func option_def(option_name: StringName) -> OptionDef


## Fills `out` with the ids of one owner's options, in row order.
@abstract func option_names(owner_slug: StringName, out: Array[StringName]) -> void
