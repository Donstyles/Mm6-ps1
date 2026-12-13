extends Node

func read() -> void:
	var a: FileAccess = FileAccess.open("user://settings.json", FileAccess.READ)  # S01
	var b: String = OS.get_user_data_dir()  # S02
	var c: String = ProjectSettings.globalize_path("user://x")  # S03
	var d: ConfigFile = ConfigFile.new()  # S04
	ProjectSettings.save_custom("override.cfg")  # S05
	DirAccess.copy_absolute("a", "b")  # S06
