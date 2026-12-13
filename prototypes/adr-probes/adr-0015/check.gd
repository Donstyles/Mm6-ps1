# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
func _init():
	var d := "user://killrun"
	var out := "C:"
	for file_name: String in ["settings.json", "settings.json.bak", "settings.json.tmp"]:
		var p: String = d + "/" + file_name
		if not FileAccess.file_exists(p):
			out += " %s missing;" % file_name
			continue
		var j := JSON.new()
		var good: bool = j.parse(FileAccess.get_file_as_string(p)) == OK and j.data is Dictionary and (j.data as Dictionary).get("end", false) == true
		var n: Variant = (j.data as Dictionary).get("knobs", {}).get("n", -1) if good else -1
		out += " %s good %s n %s;" % [file_name, good, n]
	print(out)
	quit()
