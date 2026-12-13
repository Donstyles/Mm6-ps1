## The fixture court's script with a refused builder call (place pipeline story 007): the build
## step reports an error, so the bake must print its report and exit nonzero, naming it.
extends "res://tests/fixtures/places/fixture_court/place.gd"


## Builds the court, then asks for a ground kind not in the list.
func build(builder: PlaceBuilder, layout: PlaceLayout) -> void:
	super(builder, layout)
	builder.ground(&"lava")
