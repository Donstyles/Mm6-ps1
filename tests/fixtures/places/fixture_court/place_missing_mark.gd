## The fixture court's script asking for a mark the layout does not have (place pipeline story
## 007): the bake must print its report and exit nonzero, naming the mark.
extends "res://tests/fixtures/places/fixture_court/place.gd"


## Builds the court, then asks for the missing mark.
func build(builder: PlaceBuilder, layout: PlaceLayout) -> void:
	super(builder, layout)
	layout.anchor(&"no_such_mark")
