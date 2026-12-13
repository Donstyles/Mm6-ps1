# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
## Probe 7: a prototype of ADR-0006 Decision 10's static wire check, run against the fixture in fx/.
## Expected: 1 good object wire and 1 good typed-array wire pass; the wrong type, the wrong count,
## the inner-class trap (both sides), the wrong typed array and the signal not on the narrow base fail.

var globals: Dictionary = {}   # class name -> {"base", "path"}

func _initialize() -> void:
	for g: Dictionary in ProjectSettings.get_global_class_list():
		globals[g["class"]] = g
	var wiring := FxWiring.new()
	var listener := FxListener.new()
	var owner := FxOwner.new()
	wiring.wire_listener(listener, owner)
	var problems: Array[String] = check_wiring(wiring, &"wire_listener", [listener, owner])
	for p in problems:
		print("P7.FAIL ", p)
	print("P7.problems ", problems.size())
	quit()

## Returns one line per problem. args are the objects the wire method was called with, in order.
func check_wiring(wiring: Object, method: StringName, args: Array) -> Array[String]:
	var out: Array[String] = []
	var params: Array = []
	for m: Dictionary in wiring.get_script().get_script_method_list():
		if m["name"] == method:
			params = m["args"]
	var listeners: Array[Object] = []
	for i in params.size():
		var cls: String = params[i]["class_name"]
		if not globals.has(cls):
			out.append("%s param %s is not typed on a global class" % [method, params[i]["name"]])
	for i in params.size():
		var cls: String = params[i]["class_name"]
		var declared: Array[String] = []
		for s: Dictionary in (load(globals[cls]["path"]) as Script).get_script_signal_list():
			declared.append(s["name"])
		var obj: Object = args[i]
		for sig: Dictionary in obj.get_signal_list():
			for c: Dictionary in obj.get_signal_connection_list(sig["name"]):
				var cb: Callable = c["callable"]
				if not args.has(cb.get_object()):
					continue
				var where := "%s.%s -> %s" % [cls, sig["name"], cb.get_method()]
				if c["flags"] != 0:
					out.append("%s: flags %d" % [where, c["flags"]])
				if not declared.has(sig["name"]):
					out.append("%s: signal not declared on the parameter's type %s" % [where, cls])
				var sig_args: Array = _signal_args(obj, sig["name"])
				var h_args: Array = _method_args(cb.get_object(), cb.get_method())
				if h_args.size() != sig_args.size() or cb.get_argument_count() != sig_args.size():
					out.append("%s: %d handler args for %d signal args" % [where, h_args.size(), sig_args.size()])
					continue
				for k in sig_args.size():
					var why: String = _assignable(sig_args[k], h_args[k])
					if why != "":
						out.append("%s: arg %d: %s" % [where, k, why])
	return out

func _signal_args(obj: Object, sig_name: String) -> Array:
	for s: Dictionary in obj.get_signal_list():
		if s["name"] == sig_name:
			return s["args"]
	return []

func _method_args(obj: Object, m_name: String) -> Array:
	for m: Dictionary in obj.get_script().get_script_method_list():
		if m["name"] == m_name:
			return m["args"]
	return []

## "" when a value of the signal's argument type can be passed to the handler's parameter.
func _assignable(s: Dictionary, h: Dictionary) -> String:
	if s["type"] != h["type"]:
		return "type %s against %s" % [type_string(s["type"]), type_string(h["type"])]
	if s["type"] == TYPE_OBJECT:
		var sc: String = s["class_name"]
		var hc: String = h["class_name"]
		if not globals.has(sc):
			return "signal argument class '%s' is not a global class_name" % sc
		if not globals.has(hc):
			return "handler parameter class '%s' is not a global class_name" % hc
		var c: String = sc
		while globals.has(c):
			if c == hc:
				return ""
			c = globals[c]["base"]
		return "%s is not assignable to %s" % [sc, hc]
	if s["type"] == TYPE_ARRAY and (s["hint"] == PROPERTY_HINT_ARRAY_TYPE or h["hint"] == PROPERTY_HINT_ARRAY_TYPE):
		if s["hint_string"] != h["hint_string"]:
			return "Array[%s] against Array[%s]" % [s["hint_string"], h["hint_string"]]
		if not globals.has(s["hint_string"]) and ClassDB.class_exists(s["hint_string"]):
			return "array element '%s' is not a global class_name" % s["hint_string"]
	return ""
