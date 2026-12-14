## The fixture court's script with the east lift's cage built on `wade` ground (place pipeline
## story 014): a part face of a `cannot_stand` or `wade` kind fails the bake.
extends "res://tests/fixtures/places/fixture_court/place.gd"


## A wading kind, refused on a part.
func cage_ground() -> StringName:
	return &"wade"
