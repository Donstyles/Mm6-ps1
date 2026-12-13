## Runs the part id scan over the place scripts and exits 1 when any `part(` call is refused,
## printing each line; exits 0 on a clean tree (ADR-0001 Key Interfaces). Started by
## `tools/ci/part_id_check.sh`:
## `godot --headless --path . -s res://tools/place/ids/part_id_check_run.gd [-- <folder>]`.
extends SceneTree


func _initialize() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var dir: String = args[0] if args.size() > 0 else PartIdScan.PLACES_DIR
	var problems: PackedStringArray = PartIdScan.scan_dir(dir)
	for problem: String in problems:
		print(problem)
	print("part_id_check: %d refused under %s" % [problems.size(), dir])
	quit(1 if problems.size() > 0 else 0)
