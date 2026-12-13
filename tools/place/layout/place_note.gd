## A note mark as `PlaceLayout.notes()` gives it: words for "something should happen here". The
## bake builds nothing from a note and lists every note in its report (ADR-0001 Decision 2).
## ADR-0001's Key Interfaces call it `Note`; it is `PlaceNote` because a global class `Note` would
## hide the input module's enum `RawBatch.Note`.
##
## Example: `note.name` is `&"bird_here"` and `note.text` the words the owner typed.
class_name PlaceNote
extends RefCounted

## The note mark's node name.
var name: StringName = &""
## Where the note stands, in the place's space.
var transform: Transform3D = Transform3D.IDENTITY
## The words.
var text: String = ""
