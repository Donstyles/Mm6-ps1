## The kit's read-only view for the HUD (ADR-0011 Key Interfaces): what the last recorded
## `top_changed` said about the top of Game flow's stack. The kit is its only writer; the HUD reads.
@abstract
class_name KitLayers
extends RefCounted

## -1 none, else `ScreenDef.Form`; a notice is PANEL.
@abstract func top_form() -> int

## `TopState.base_mode_id` of the last recorded `top_changed`; `&""` before the first (frame 1's
## F0), which no reader sees, as `Hud.present` first runs in frame 1's F6.
@abstract func base_mode() -> StringName

## `TopState.plates_wanted` of the same record.
@abstract func plates_wanted() -> bool
