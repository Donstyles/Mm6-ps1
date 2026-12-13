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
		if owner == null:
			continue  # an optional owner not passed yet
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


## Rule 4 (ADR-0006 Decision 10): `rows` (catalogue rows) against the connections on `owners`
## (base class name -> the object that declares the signals) and `listeners` (listener name -> the
## object holding its handlers). A row's listener is expected wired unless its `[signal, listener]`
## pair is in `not_yet`, or the row is `debug` and `is_release`. A signal's rows are merged across
## builds and ordered by `order` (the wiring order) before the connection order is compared. One
## line per fault, `Base.signal -> listener: why` or `Base.signal: why`; empty when all match.
static func check_catalogue(rows: Array, not_yet: Array, order: Array, owners: Dictionary,
		listeners: Dictionary, is_release: bool) -> Array[String]:
	var out: Array[String] = []
	var groups: Dictionary = {}  # "Base.signal" -> [base, signal, entries]; entry [name, build]
	for row: Array in rows:
		var key: String = "%s.%s" % [row[WiringCatalogue.BASE], row[WiringCatalogue.SIGNAL]]
		if not groups.has(key):
			groups[key] = [row[WiringCatalogue.BASE], row[WiringCatalogue.SIGNAL], []]
		for listener: Array in row[WiringCatalogue.LISTENERS]:
			groups[key][2].append([String(listener[0]), row[WiringCatalogue.BUILD]])
	var known: Dictionary = {}  # base -> signal names with a row
	for key: String in groups:
		var group: Array = groups[key]
		if not known.has(group[0]):
			known[group[0]] = []
		known[group[0]].append(group[1])
		out.append_array(_check_group(key, group, not_yet, order, owners, listeners, is_release))
	for base: Variant in owners:
		out.append_array(_check_unlisted(String(base), owners[base], known.get(base, []), listeners))
	return out


static func _check_group(key: String, group: Array, not_yet: Array, order: Array, owners: Dictionary,
		listeners: Dictionary, is_release: bool) -> Array[String]:
	var out: Array[String] = []
	var entries: Array = _in_wiring_order(key, group[2], order, out)
	var expected: Array[String] = []
	var forbidden: Array[String] = []
	var listed: Array[String] = []
	for entry: Array in entries:
		var who: String = entry[0]
		if _pair_in(not_yet, group[1], who):
			listed.append(who)
		elif is_release and entry[1] == &"debug":
			forbidden.append(who)
		else:
			expected.append(who)
	var actual: Array[String] = []
	var owner: Object = owners.get(group[0])
	if owner != null:
		for connection: Dictionary in owner.get_signal_connection_list(group[1]):
			var who: String = _listener_name(listeners, (connection["callable"] as Callable).get_object())
			if who.is_empty():
				out.append("%s -> %s: connected to an object that is no listener" % [key,
						(connection["callable"] as Callable).get_method()])
			else:
				actual.append(who)
	for who: String in actual:
		var where: String = "%s -> %s" % [key, who]
		if forbidden.has(who):
			out.append("%s: a debug row wired in a release build" % where)
		elif listed.has(who):
			out.append("%s: wired, but still in NOT_YET_WIRED" % where)
		elif not expected.has(who):
			out.append("%s: wired but the catalogue has no row for it" % where)
	for who: String in expected:
		if not actual.has(who):
			out.append("%s -> %s: not wired" % [key, who])
	var seen: Array[String] = []
	for who: String in actual:
		if seen.has(who):
			out.append("%s -> %s: wired twice" % [key, who])
		seen.append(who)
	var wired_order: Array[String] = []
	var catalogue_order: Array[String] = []
	for who: String in actual:
		if expected.has(who) and not wired_order.has(who):
			wired_order.append(who)
	for who: String in expected:
		if actual.has(who):
			catalogue_order.append(who)
	if wired_order != catalogue_order:
		out.append("%s: listeners wired in the order %s, the wiring order is %s" % [key, wired_order,
				catalogue_order])
	return out


# Connections on an owner's signals that no row names, to a listener of the game.
static func _check_unlisted(base: String, owner: Object, known_signals: Array, listeners: Dictionary) -> Array[String]:
	var out: Array[String] = []
	for signal_info: Dictionary in owner.get_signal_list():
		var signal_name: StringName = signal_info["name"]
		if known_signals.has(signal_name):
			continue
		for connection: Dictionary in owner.get_signal_connection_list(signal_name):
			var who: String = _listener_name(listeners, (connection["callable"] as Callable).get_object())
			if not who.is_empty():
				out.append("%s.%s -> %s: wired but the catalogue has no row for it" % [base, signal_name, who])
	return out


# The entries of one signal's rows, stably ordered by `order`; a name not in `order` is reported.
static func _in_wiring_order(key: String, entries: Array, order: Array, out: Array[String]) -> Array:
	var sorted: Array = []
	for entry: Array in entries:
		if not order.has(entry[0]):
			out.append("%s -> %s: not in the wiring order" % [key, entry[0]])
			continue
		var at: int = sorted.size()
		while at > 0 and order.find(sorted[at - 1][0]) > order.find(entry[0]):
			at -= 1
		sorted.insert(at, entry)
	return sorted


static func _pair_in(pairs: Array, signal_name: StringName, who: String) -> bool:
	for pair: Array in pairs:
		if pair[0] == signal_name and pair[1] == who:
			return true
	return false


static func _listener_name(listeners: Dictionary, target: Object) -> String:
	for who: Variant in listeners:
		if is_same(listeners[who], target):
			return String(who)
	return ""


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
