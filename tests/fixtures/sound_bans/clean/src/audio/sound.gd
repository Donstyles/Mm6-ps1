extends Node
# Sound asks the device through VoiceOutput; it names no engine audio class.


func ok(sound_finished: bool) -> void:
	var rays: int = 3 if sound_finished else 4
	print_rich("")
