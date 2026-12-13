## Test double for `OptionsView` over option rows: every query returns the row's default and notes
## the id; an id with no row is noted as missing (settings story 015).
class_name RecordingOptionsView
extends OptionsView

## Every id read, in order, repeats included.
var read_ids: Array[StringName] = []
## Every id read that has no row.
var missing_ids: Array[StringName] = []

var _defs: Dictionary[StringName, OptionDef] = {}


## Builds the view over `defs`.
func _init(defs: Array[OptionDef]) -> void:
	for def: OptionDef in defs:
		_defs[def.id] = def


func option(option_name: StringName) -> Variant:
	read_ids.append(option_name)
	var def: OptionDef = _defs.get(option_name)
	if def == null:
		missing_ids.append(option_name)
		return null
	return def.default_value


func option_is_set(option_name: StringName) -> bool:
	option(option_name)
	return false


func option_whole(option_name: StringName) -> int:
	return int(option(option_name))


func option_number(option_name: StringName) -> float:
	return float(option(option_name))


func option_flag(option_name: StringName) -> bool:
	return bool(option(option_name))


func option_word(option_name: StringName) -> StringName:
	var held: Variant = option(option_name)
	return &"" if held == null else StringName(held)


func option_idents(option_name: StringName, out: Array[StringName]) -> void:
	out.clear()
	var held: Variant = option(option_name)
	if held != null:
		out.append_array(held)
