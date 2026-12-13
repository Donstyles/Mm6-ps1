## The fixture court with a deep-water floor 0.05 m above the grass at its arrival, so the arrival
## stands on a kind no body may stand on and the bake fails naming it (place pipeline story 013b).
extends "res://tests/fixtures/places/fixture_court/place.gd"


func build(builder: PlaceBuilder, layout: PlaceLayout) -> void:
	super.build(builder, layout)
	builder.room(&"court")
	builder.ground(&"deep_water")
	builder.quad(SHADER, Vector3(-1, 0.05, -1), Vector3(1, 0.05, -1), Vector3(1, 0.05, 1), Vector3(-1, 0.05, 1), Vector3.UP)
