extends Node
func f() -> void:
	get_tree().root.content_scale_factor = 1.0  # OK
	var w: ClockWriter = ClockWriter.new(view)  # OK
	var options: Settings = null  # OK
	var source: PartyViewSource = null  # OK
