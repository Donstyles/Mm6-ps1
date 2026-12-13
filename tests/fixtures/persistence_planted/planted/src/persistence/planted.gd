## World-state story 002 fixture: text only, never loaded (the folder has a .gdignore). Every line
## marked with a P number must be reported by tools/ci/persistence_call_check.sh; no other line.
extends RefCounted


func planted() -> void:
	var a = f.get_var()  # P01
	var b = bytes_to_var(x)  # P02
	var c = buf.decode_var(0)  # P03
	var d = m.base64_to_variant(s)  # P04
	var e = str_to_var(s)  # P05
	var g = j.to_native(x)  # P06
	var h = dict_to_inst(dict)  # P07
	var i: ConfigFile = null  # P08
	var k: ResourceLoader = null  # P09
	var l = load(p)  # P10
	var n: PackedScene = null  # P11
	var o = ClassDB  # P12
	var q: Expression = null  # P13
	obj.set_script(s)  # P14
	var r = obj.source_code  # P15
	var t: GDScript = null  # P16
	ps.load_resource_pack(x)  # P17
	var u = scene.instantiate()  # P18
	obj.call(name)  # P19
	obj.callv(name, args)  # P20
	obj.call_deferred(name)  # P21
	var w = Callable(obj, name)  # P22
	obj.set_indexed(p, v)  # P23
	var y = obj.get_indexed(p)  # P24
	var z = obj.script  # P25
	obj.set_meta(key, v)  # P26
	ex.execute(p)  # P27
	var aa = get_node(p)  # P28
	ex.parse_expressions_for_values(x)  # P29
	var ab = instance_from_id(id)  # P30
	var ac = OS.get_name()  # P31
	var ad = JSON.to_native(x)  # P32
	var ae = FileAccess.get_file_as_string(p)  # P33
	var id := "%s#%s" % [a, b]; var v := bytes_to_var(x)  # P34
	var af = bytes_to_var_with_objects(x)  # P35
	var ag = preload(p)  # P36
	var ah = node.get_node_or_null(p)  # P37
	var ai = RefCounted.new()  # P38
	var aj: Variant.Type = Variant.Type.TYPE_INT  # P39
