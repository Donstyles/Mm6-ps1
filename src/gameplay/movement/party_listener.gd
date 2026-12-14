## Where sounds are heard from (GDD `design/gdd/party-movement-and-camera.md` rule 19 and AC-38;
## ADR-0012 Decision 14; party movement story 015): the party view's shown pose (the eyes, the
## borrower's pose, or the way back), never the drawn pose, so the listener does not swing with a
## view kick. Rooms rest on World structure's `RoomSounds` (ADR-0008), not built: no room yet.
## Holds the view source and one reused pose; allocates nothing a call.
##
## Example:
## [codeblock]
## sound.setup(clocks, defs, profiles, rooms, knobs, party_size, output, takes,
##         PartyListener.new(movement.view_keeper()), query, chance, logger)
## [/codeblock]
class_name PartyListener
extends ListenerView

var _view: PartyViewSource
var _pose: ViewPose = ViewPose.new()


## `view` is Movement's keeper as `PartyViewSource`.
func _init(view: PartyViewSource) -> void:
	_view = view


## The shown pose as a transform, read now.
func listener_transform() -> Transform3D:
	_view.shown_pose(_pose)
	return _pose.to_transform()


## No room: `&""` until a place's rooms are read (ADR-0008's `RoomSounds`).
func room_sound_id() -> StringName:
	return &""
