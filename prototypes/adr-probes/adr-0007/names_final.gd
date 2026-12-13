# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
func _init() -> void:
	var names := ["list_json","has_file","read_text","Bad","WHOLE_LIMIT","knobs_file","table_file","extra_rows_file","check_across","keyed_by","max_rows","max_rows_from_knob","check_row","text_keys_from_id","whole","number","flag","word","one_of","ident","text_key","ref","list_of","rows_of","object","on_bad","optional","optional_from_knob","nullable","lo_from_knob","hi_from_knob","not_in","means","owned_by","registry","refuse_row","hold","remark","refuse_file","knob_value","rows_of_table","load_all","records","knobs","named_text_keys","check_text","Outcome","add_entry","stops_boot","count_of","entries","as_lines","problems","language_changed","load_language","line","count_line","has_words","check_keys","outcome","file","key_path","expected","found","consequence","file_id","version","required","record_maker","into_table","id","tell","needs_line","_sealed","from_row","_write_ok","room_light_reach_max","room_light_reach_max_set","name_key","post"]
	for b in ["Object","RefCounted","Node","Resource"]:
		var members := {}
		for m in ClassDB.class_get_method_list(b, false): members[m["name"]] = true
		for p in ClassDB.class_get_property_list(b, false): members[p["name"]] = true
		for s in ClassDB.class_get_signal_list(b, false): members[s["name"]] = true
		var hits := []
		for n in names:
			if members.has(n): hits.append(n)
		print("%s clashes: %s" % [b, hits])
	quit()
