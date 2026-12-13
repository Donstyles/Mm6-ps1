## The whole read view (ADR-0017 Decision 2): for the render bridge, App's listener and Figures
## adapters, and the HUD's read view. Never handed to a play module. Faked by `FixedPartyView`.
## Made here by period-rendering story 005 under that epic's lead ruling 14; Movement's stories
## own it (`PartyViewKeeper` extends it).
##
## Example:
## [codeblock]
## var pose: ViewPose = ViewPose.new()
## view.shown_pose(pose)
## var fov: float = view.fov_deg()   # -1.0 before any options
## [/codeblock]
@abstract class_name PartyViewSource
extends EyePoseSource


## Writes the shown pose into `out`: the eyes, the borrower's pose, or the way back.
@abstract func shown_pose(out: ViewPose) -> void


## True when the shown pose is the eye pose (At the eyes, no lease, no return).
@abstract func at_eyes() -> bool


## The picture's height in degrees: the handed `view_fov`. Before any options: -1.0, with one
## fault, on the first call only.
@abstract func fov_deg() -> float


## AC-19, rule 17 (ADR-0017 Revision 2026-12-14): how far the picture is still the region's
## far-haze colour after a return to safe ground: 1.0 on the frame of the return, falling linearly
## to 0.0 over `return_fade` (s) on the stage clock, then cleared to 0.0; 0.0 when there was no
## return; at `return_fade` 0, 1.0 for that one frame only. A placing gives no fade. Movement hands
## it; the render bridge draws it.
@abstract func return_fade_amount() -> float
