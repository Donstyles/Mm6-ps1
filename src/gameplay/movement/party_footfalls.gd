## The party's footfall sounds (GDD `design/gdd/party-movement-and-camera.md` rule 22's Visual/Audio
## table and AC-38; ADR-0010 Decision 7; EPIC lead ruling 3; party movement story 015). Movement
## records each footfall of a step with its ground kind and the party's feet; Movement's
## `f6_present` step asks Sound for them (ADR-0012 Decision 5: only F6 steps before Sound's ask),
## each the sound the kind's `footfall` ref names, placed at the feet. A kind naming no footfall
## asks nothing. Records are dropped at every step's start, so a frame's footfalls are asked once,
## in their frame, and none pile up when no F6 step runs. Owned by Movement; arrays reused.
class_name PartyFootfalls
extends RefCounted

var _sounds: Dictionary[StringName, StringName] = {}
var _names: Array[StringName] = []
var _places: PackedVector3Array = PackedVector3Array()
var _request: SoundRequest = SoundRequest.new()


## `kinds` are the sealed `GroundKind` rows; each that names a footfall gives its sound.
func _init(kinds: Array) -> void:
	for kind: GroundKind in kinds:
		if kind.footfall_set and kind.footfall != &"":
			_sounds[kind.id] = kind.footfall


## Drops what was recorded and not asked (each step's start).
func clear() -> void:
	_names.clear()
	_places.clear()


## Records one footfall on `ground_kind` at `feet`; nothing for a kind naming no footfall.
func note(ground_kind: StringName, feet: Vector3) -> void:
	var sound: StringName = _sounds.get(ground_kind, &"")
	if sound == &"":
		return
	_names.append(sound)
	_places.append(feet)


## Asks `requests` for each footfall recorded, in order, placed; then drops them. With `requests`
## null (no Sound built) nothing is asked and they are dropped.
func ask(requests: SoundRequests) -> void:
	if requests != null:
		for index: int in _names.size():
			_request.reset()
			_request.position = _places[index]
			_request.has_position = true
			requests.play(_names[index], _request)
	clear()
