## The static wire check (ADR-0006 Decision 10 rules 1 to 3): reads one `wire_<module>` call's
## parameters and every connection it made, and reports each that the engine would only fail on at
## the first emit. Seeded by probe P7 (`prototypes/adr-probes/adr-0006/p7_wire_check.gd`).
class_name WireCheck
extends RefCounted


## The names of the `wire_` methods declared by `wiring_script`'s own script.
static func wire_methods(wiring_script: Script) -> Array[StringName]:
	var names: Array[StringName] = []
	for entry: Dictionary in wiring_script.get_script_method_list():
		var name: String = entry["name"]
		if name.begins_with("wire_"):
			names.append(StringName(name))
	return names


## Returns one line per fault found in the connections made by `wiring`'s `method`, from its
## recorded arguments (`wired_with`); empty when there is none. A line reads
## `method: Class.signal -> handler: why`.
static func check(wiring: Wiring, method: StringName) -> Array[String]:
	var out: Array[String] = []
	var globals: Dictionary = _globals()
	var args: Array = wiring.wired_with(method)
	var params: Array = _method_args(wiring.get_script(), method)
	if params.size() != args.size():
		out.append("%s: called with %d arguments, declares %d" % [method, args.size(), params.size()])
		return out
	var typed_ok: bool = true
	for param: Dictionary in params:
		if not globals.has(String(param["class_name"])):
			out.append("%s: parameter %s is not typed on a global class" % [method, param["name"]])
			typed_ok = false
	if not typed_ok:
		return out
	for i: int in params.size():
		var declared: Array[String] = _declared_signals(globals, String(params[i]["class_name"]))
		var owner: Object = args[i]
		for signal_info: Dictionary in owner.get_signal_list():
			var signal_name: String = signal_info["name"]
			for connection: Dictionary in owner.get_signal_connection_list(signal_name):
				var callable: Callable = connection["callable"]
				if not args.has(callable.get_object()):
					continue
				var where: String = "%s: %s.%s -> %s" % [method, params[i]["class_name"],
						signal_name, callable.get_method()]
				out.append_array(_check_connection(where, globals, declared, owner, signal_name,
						connection, callable))
	return out


static func _check_connection(where: String, globals: Dictionary, declared: Array[String],
		owner: Object, signal_name: String, connection: Dictionary, callable: Callable) -> Array[String]:
	var out: Array[String] = []
	if int(connection["flags"]) != 0:
		out.append("%s: flags %d, none allowed" % [where, connection["flags"]])
	if not declared.has(signal_name):
		out.append("%s: signal not declared on the parameter's class" % where)
	var handler_args: Array = _method_args(callable.get_object().get_script(), callable.get_method())
	if handler_args.is_empty() and callable.get_argument_count() > 0:
		out.append("%s: the handler is not a method of its object's script" % where)
		return out
	var signal_args: Array = _signal_args(owner, signal_name)
	if handler_args.size() != signal_args.size():
		out.append("%s: %d handler args for %d signal args" % [where, handler_args.size(), signal_args.size()])
		return out
	for k: int in signal_args.size():
		var why: String = _assignable(globals, signal_args[k], handler_args[k])
		if why != "":
			out.append("%s: arg %d: %s" % [where, k, why])
	return out


# "" when a value of the signal's argument type can be passed to the handler's parameter.
static func _assignable(globals: Dictionary, signal_arg: Dictionary, handler_arg: Dictionary) -> String:
	if signal_arg["type"] != handler_arg["type"]:
		return "type %s against %s" % [type_string(signal_arg["type"]), type_string(handler_arg["type"])]
	if signal_arg["type"] == TYPE_OBJECT:
		var signal_class: String = signal_arg["class_name"]
		var handler_class: String = handler_arg["class_name"]
		if not globals.has(signal_class):
			return "signal argument class '%s' is not a global class" % signal_class
		if not globals.has(handler_class):
			return "handler parameter class '%s' is not a global class" % handler_class
		var walk: String = signal_class
		while globals.has(walk):
			if walk == handler_class:
				return ""
			walk = globals[walk]["base"]
		return "%s is not assignable to %s" % [signal_class, handler_class]
	if signal_arg["type"] == TYPE_INT and signal_arg["class_name"] != handler_arg["class_name"]:
		return "enum '%s' against '%s'" % [signal_arg["class_name"], handler_arg["class_name"]]
	if signal_arg["type"] == TYPE_ARRAY and (signal_arg["hint"] == PROPERTY_HINT_ARRAY_TYPE
			or handler_arg["hint"] == PROPERTY_HINT_ARRAY_TYPE):
		if signal_arg["hint_string"] != handler_arg["hint_string"]:
			return "Array[%s] against Array[%s]" % [signal_arg["hint_string"], handler_arg["hint_string"]]
		if not globals.has(signal_arg["hint_string"]) and ClassDB.class_exists(signal_arg["hint_string"]):
			return "array element '%s' is not a global class" % signal_arg["hint_string"]
	return ""


static func _globals() -> Dictionary:
	var found: Dictionary = {}
	for entry: Dictionary in ProjectSettings.get_global_class_list():
		found[String(entry["class"])] = entry
	return found


static func _declared_signals(globals: Dictionary, class_name_in: String) -> Array[String]:
	var names: Array[String] = []
	var script: Script = load(globals[class_name_in]["path"]) as Script
	while script != null:
		for entry: Dictionary in script.get_script_signal_list():
			names.append(String(entry["name"]))
		script = script.get_base_script()
	return names


static func _signal_args(owner: Object, signal_name: String) -> Array:
	for entry: Dictionary in owner.get_signal_list():
		if entry["name"] == signal_name:
			return entry["args"]
	return []


static func _method_args(script: Script, method: StringName) -> Array:
	while script != null:
		for entry: Dictionary in script.get_script_method_list():
			if entry["name"] == method:
				return entry["args"]
		script = script.get_base_script()
	return []
