## A place script fixture with three part ids the CI check refuses, on lines 9, 11 and 13 (place
## pipeline story 005). Read as text by `PartIdScan`; never run.
extends RefCounted


func build(builder: PlaceBuilder, layout: PlaceLayout) -> void:
	var lift_id: String = "fixture_court/lift/west"
	builder.part("fixture_court/lift/east", &"lift")
	builder.part(lift_id, &"lift")
	builder.end_part()
	builder.part("fixture_court/gate/%s" % "north", &"gate")
	builder.end_part()
	builder.part(str(layout.place_seed()), &"gate")
	builder.end_part()
