## What a place's bake writes for the game to read (ADR-0001 Decision 7 and Key Interfaces):
## versions, source hashes, the sun and haze, rooms, openings, cells, navigation classes, parts,
## ids, placements and puzzles. Build output: never edited by hand (ADR-0001 Decision 10).
##
## Example: `ResourceLoader.load("res://assets/baked/gate_court/manifest.res") as PlaceManifest`.
class_name PlaceManifest
extends Resource

## The engine version that baked the place.
@export var engine_version: String = ""
## The bake tool's version.
@export var tool_version: String = ""
## SHA-256 hex of the layout, the script and `ids.txt`, in that order.
@export var source_hashes: PackedStringArray = PackedStringArray()
## Unit, toward the sun.
@export var sun_direction: Vector3 = Vector3.ZERO
## The shadow tone kept (ADR-0001 Decision 6).
@export var shadow_keep: Color = Color(0, 0, 0, 0)
## The shade light (ADR-0001 Decision 6).
@export var shade_light: Color = Color(0, 0, 0, 0)
## The global haze figures.
@export var haze: HazeFigures = null
## The place's haze colour.
@export var haze_colour: Color = Color(0, 0, 0, 0)
## The rooms; the index is the room number.
@export var rooms: Array[RoomInfo] = []
## The openings.
@export var openings: Array[OpeningInfo] = []
## The cells.
@export var cells: Array[PlaceCell] = []
## A copy of `world_nav_classes.json`, checked against it at Boot.
@export var nav_classes: Array[NavClass] = []
## The lowest collision vertex less `fall_out_margin`.
@export var fall_out_height: float = 0.0
## The parts.
@export var parts: Array[PlacePart] = []
## Every line of `ids.txt`.
@export var id_list: Array[IdEntry] = []
## Every mark, part and puzzle id, duplicates kept, in the order found.
@export var ids_present: Array[IdEntry] = []
## The snapped placements.
@export var placements: Array[PlacementInfo] = []
## The puzzles the place script declared, in call order (place pipeline story 052; ADR-0001
## amendment 2026-12-14 (c)): elements, finite states, rules over trigger events and pose effects,
## and the goal. Empty for a place with none.
@export var puzzles: Array[PuzzleInfo] = []
## The joins between the place's layers, in the script's order (ADR-0001 Amendment 2026-12-14 (b);
## place pipeline story 020).
@export var joins: Array[JoinInfo] = []
## The pieces, two ints a piece: its cell index, then its room number (ADR-0020 Decision 1 and Key
## Interfaces; place pipeline story 068). Numbered from 0 in cell order, then room order in a cell.
@export var pieces: PackedInt32Array = PackedInt32Array()
## Per cell, in `cells` order: the index of its first piece. A cell's pieces run to the next cell's
## first, or to the piece count for the last cell; a room maps to its piece by its offset in the run.
@export var piece_lookup: PackedInt32Array = PackedInt32Array()
## The visibility table (ADR-0020 Decision 2; place pipeline story 021): one row a piece of
## `ceil((pieces + far forms) / 8)` bytes; piece `p` is bit `p & 7` of byte `p >> 3` of the row, far
## form `i` is bit `pieces + i`. Empty until the bake writes it; `PieceTable.sees` then answers true.
@export var seen_bits: PackedByteArray = PackedByteArray()
## The hex SHA-256 of what `seen_bits` was made from (story 021); empty until the bake writes it.
@export var visibility_hash: String = ""
## The route graph of each size class (ADR-0020 Decision 6; place pipeline story 069), in
## `nav_classes` order and then the party's rule-25 class: CSR arrays of the edges leaving each piece
## and the same edges reversed. Empty until the bake writes it.
@export var route_classes: Array[RouteGraph] = []
## The parts whose swept volume or join gates a route edge, in `parts` order; a route edge's gate
## index names one here (story 069).
@export var gate_parts: Array[StringName] = []
## The world camera's `far` for this place, in metres: the longest step-3 ray plus 5 percent, 300 to
## 4,000 (ADR-0020 Decision 4). 0 until the bake writes it; the render bridge then keeps the knob's.
@export var view_far: float = 0.0
## The far picture's camera `near` (90 percent of the nearest far-picture form's nearest distance)
## and `far` (110 percent of the farthest's, at most 8,000), in metres; both 0 when the place has no
## far picture (ADR-0020 Decision 4). Added by period-rendering story 033 for the render bridge's
## first read; the place pipeline's bake writes them.
@export var far_near: float = 0.0
@export var far_far: float = 0.0
## The place's sky (place pipeline story 037): a scene of one mesh on the plain sky shader with the
## place's painted sky, saved once beside the cells and in no cell and no room. Empty for a place
## with no sky; the camera's clear colour (the far haze colour) then shows.
@export var sky_path: String = ""
## The place's far layers (place pipeline story 038): a scene of plain meshes on the far shader,
## saved once beside the cells and in no cell and no room, as the sky is. Empty for a place with none.
@export var far_path: String = ""
## True for a test place (place pipeline story 090 lead ruling 3): baked and checked like any
## other, never offered to the player (the catalogue's arrival choices, travel and kingdom layout
## skip it). The place script declares it with the builder's `test_only()`; the bake writes it.
@export var test_only: bool = false
