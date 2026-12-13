## Stage 10 stand-in for `ListenerView` (ADR-0005 amendment (2); boot story 014): the listener sits
## at the origin, facing the default way, in no room. Holds nothing. Replaced by App's keeper-backed
## adapter from the party-movement-and-view epic (Movement), which deletes this file; rooms also
## rest on ADR-0001.
class_name StillListener
extends ListenerView


## The origin, unturned.
func listener_transform() -> Transform3D:
	return Transform3D.IDENTITY


## No room: the empty id.
func room_sound_id() -> StringName:
	return &""
