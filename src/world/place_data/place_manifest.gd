## What a place's bake writes for the game to read (ADR-0001 Decision 7 and Key Interfaces):
## versions, source hashes, the sun and haze, rooms, openings, cells, navigation classes, parts,
## ids and placements. Build output: never edited by hand (ADR-0001 Decision 10).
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
## Every mark and part id, duplicates kept, in the order found.
@export var ids_present: Array[IdEntry] = []
## The snapped placements.
@export var placements: Array[PlacementInfo] = []
