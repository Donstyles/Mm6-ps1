## What `KitPiece.describe()` appends for one piece (ADR-0011 Decision 8): what the screen reader
## is sent and what tests read headless. Travels in no signal.
class_name PieceState
extends RefCounted

## The piece's own id.
var piece_id: StringName = &""
## The piece's kind, a row of rule 6's table.
var kind: StringName = &""
## The look it is drawn in.
var look: KitPiece.Look = KitPiece.Look.REST
## Its words, already through `Text`.
var words: String = ""
## Its value, where the kind has one.
var value: String = ""
## Whether it is checked, where the kind can be.
var checked: bool = false
## Its absolute unit rect, from the canvas origin.
var rect_u: Rect2 = Rect2()
## Whether it is shown.
var shown: bool = false
## Whether it takes focus (rule 6).
var focusable: bool = false
## The reason line's words while unavailable.
var reason: String = ""
