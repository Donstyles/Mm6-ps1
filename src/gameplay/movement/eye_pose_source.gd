## The eyes only (ADR-0017 ruling 26): what every play module is handed and typed on. Faked by
## `FixedPartyView` (tests/support/fakes/), which serves both bases. Made here by
## period-rendering story 005 under that epic's lead ruling 14; Movement's stories own it.
##
## Example:
## [codeblock]
## var pose: ViewPose = ViewPose.new()
## eyes.eye_pose(pose)
## [/codeblock]
@abstract class_name EyePoseSource
extends RefCounted


## Writes the eye pose into `out`: never borrowed, never kicked. Allocates nothing.
@abstract func eye_pose(out: ViewPose) -> void
