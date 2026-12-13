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
