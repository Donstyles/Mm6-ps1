## Read-only view of the ledger for Sound's listener (ADR-0008 Key Interfaces `RoomSounds`;
## ADR-0012): the room-sound id of the room at a point. `PlaceRenderView.room_at` over the held
## place's `PlaceCell.rooms`, then `manifest.rooms[room].sound` (ADR-0001 Decisions 12 and 14).
## Reads rooms only, never the piece table (ADR-0020 D3, G5). Made once with the ledger
## (`LoadedPlace.room_sound_view()`); follows whichever place is held. Called once a frame:
## one `room_at` and one array read, no allocation. Main thread only.
##
## Usage:
## [codeblock]
## var sounds: RoomSounds = ledger.room_sound_view()          # Boot stage 7, kept
## var id: StringName = sounds.room_sound_at(listener_feet)   # &"": no room sound here
## [/codeblock]
class_name RoomSounds
extends RefCounted

var _held: HeldPlace
var _rooms: PlaceRenderView


## `held` is the ledger's shared state and `rooms` its render view (`LoadedPlace` makes this view;
## nothing else does).
func _init(held: HeldPlace, rooms: PlaceRenderView) -> void:
	_held = held
	_rooms = rooms


## The baked sound id of the room at `point`; `&""` when no played place is held (Validation 15b),
## when `room_at` gives -1 (in no box), or when the room declares no sound. The open air gives its
## own id only if the bake gave it one.
func room_sound_at(point: Vector3) -> StringName:
	if not _held.played or _held.manifest == null:
		return &""
	var room: int = _rooms.room_at(point)
	if room < 0 or room >= _held.manifest.rooms.size():
		return &""
	var info: RoomInfo = _held.manifest.rooms[room]
	if info == null:
		return &""
	return info.sound
