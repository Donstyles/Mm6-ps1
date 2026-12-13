## What every kit piece is handed by `setup_piece` (ADR-0011 Decision 3), built by App at Boot
## stage 10. Pieces read it; none of them writes it.
class_name KitParts
extends RefCounted

## The one `UiUnits`, refilled in place by the kit.
var units: UiUnits = null
## Words, through keys only (Guideline 7).
var text: Text = null
## Faces, inks, grounds and look rows.
var look: KitLook = null
## Queries only, for button pictures.
var input: InputActions = null
## Faults.
var logger: Log = null
