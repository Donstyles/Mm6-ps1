## A place script fixture whose every part id the CI check accepts (place pipeline story 005).
## Read as text by `PartIdScan`; never run.
extends RefCounted


func build(builder: PlaceBuilder, layout: PlaceLayout) -> void:
	builder.part("fixture_court/lift/east", &"lift")
	builder.end_part()
	# A comment is not read: part(anything_at_all, &"gate")
	builder.part(layout.mark_id(&"east_lift") + "/cage", &"lift_cage", true)
	builder.end_part()
	builder.part(
		layout.mark_id("east_lift") + "/counterweight",
		&"weight")
	builder.end_part()
