## Version-one watch and preference files. Read only the data types the chapter
## writes. Never instantiate engine objects or load resources from player data.
class_name LanternRecord
extends RefCounted

var sections: Dictionary = {}

func set_value(section: String, key: String, value: Variant) -> void:
	if not sections.has(section): sections[section] = {}
	sections[section][key] = value

func get_value(section: String, key: String, fallback: Variant = null) -> Variant:
	return sections.get(section,{}).get(key,fallback)

func has_section(section: String) -> bool:
	return sections.has(section)

func has_section_key(section: String, key: String) -> bool:
	return sections.get(section,{}).has(key)

func clear() -> void:
	sections.clear()

func encode_to_text() -> String:
	var lines := PackedStringArray()
	for section: String in sections:
		lines.append("["+section+"]")
		for key: String in sections[section]:
			lines.append(key+"="+var_to_str(sections[section][key]))
		lines.append("")
	return "\n".join(lines)

func load(path: String) -> Error:
	if not FileAccess.file_exists(path): return ERR_FILE_NOT_FOUND
	return parse(FileAccess.get_file_as_string(path))

func parse(text: String) -> Error:
	clear()
	if text.is_empty() or text.length()>1048576: return ERR_PARSE_ERROR
	var section := ""
	var lines := text.split("\n")
	var i := 0
	while i<lines.size():
		var line := lines[i].strip_edges()
		i += 1
		if line.is_empty() or line.begins_with(";"): continue
		if line.begins_with("[") and line.ends_with("]"):
			section = line.substr(1,line.length()-2)
			if not section.is_valid_identifier() or sections.has(section): return ERR_PARSE_ERROR
			sections[section] = {}
			continue
		var split := line.find("=")
		if section=="" or split<=0: return ERR_PARSE_ERROR
		var key := line.left(split).strip_edges()
		if not key.is_valid_identifier() or has_section_key(section,key): return ERR_PARSE_ERROR
		var raw := line.substr(split+1).strip_edges()
		if raw=="{":
			var start := i
			while i<lines.size() and lines[i].strip_edges()!="}": i += 1
			if i==lines.size(): return ERR_PARSE_ERROR
			raw = "{"+ "\n".join(lines.slice(start,i))+"}"
			i += 1
		var value: Variant = _value(raw,key)
		if value==null: return ERR_PARSE_ERROR
		set_value(section,key,value)
	return OK

func _value(raw: String, key: String) -> Variant:
	if raw=="true" or raw=="false": return raw=="true"
	if raw.is_valid_int() and str(raw.to_int())==raw: return raw.to_int()
	for prefix: String in ["Array[String](","Array[int](","Array[Vector2i]("]:
		if raw.begins_with(prefix) and raw.ends_with(")"):
			raw = raw.substr(prefix.length(),raw.length()-prefix.length()-1)
			break
	if key=="chart":
		if raw=="[]": return []
		if not raw.begins_with("[Vector2i(") or not raw.ends_with(")]"): return null
		var cells: Array[Vector2i] = []
		for pair: String in raw.trim_prefix("[Vector2i(").trim_suffix(")]").split("), Vector2i("):
			var parts := pair.split(", ")
			if parts.size()!=2 or cells.size()>=12000: return null
			for part: String in parts:
				if not part.is_valid_int() or part.length()>4: return null
			cells.append(Vector2i(parts[0].to_int(),parts[1].to_int()))
		return cells
	var json := JSON.new()
	if json.parse(raw)!=OK: return null
	var data: Variant = json.data
	if data is String: return data
	if not (data is Array or data is Dictionary): return null
	# JSON decodes numbers as doubles. The only numeric collections are
	# inventory counts and training ranks, both bounded integer fields.
	var indices: Array = data.keys() if data is Dictionary else range(data.size())
	for index: Variant in indices:
		var item: Variant = data[index]
		if item is String: continue
		if not item is float or absf(item)>1000000 or item!=floorf(item): return null
		data[index] = int(item)
	return data
