## The fixture court's script with the east lift's cage as a baked part that travels between rooms
## (place pipeline story 014): it casts no shadow, carries 0 in `CUSTOM0.gba` and takes the
## instance-uniform shader variant.
extends "res://tests/fixtures/places/fixture_court/place.gd"


## True: the cage shades the bake.
func cage_shades() -> bool:
	return true


## True: the cage travels.
func cage_travels() -> bool:
	return true
