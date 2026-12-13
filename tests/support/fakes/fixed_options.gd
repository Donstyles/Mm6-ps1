## Test double for `OptionsView`: values set by hand; `announce(owner)` emits `options_changed`.
class_name FixedOptions
extends OptionsView

var _defs: Dictionary = {}  # StringName -> OptionDef
var _values: Dictionary = {}


## Builds a view over `defs`; an option never set reads its row's default.
func _init(defs: Array[OptionDef] = []) -> void:
	for def: OptionDef in defs:
		_defs[def.id] = def


## Sets `option_name` to `value` as if the player chose it.
func put(option_name: StringName, value: Variant) -> void:
	_values[option_name] = value


## Emits `options_changed` for `owner_slug`.
func announce(owner_slug: StringName) -> void:
	options_changed.emit(owner_slug)


func option(option_name: StringName) -> Variant:
	if _values.has(option_name):
		return _values[option_name]
	var def: OptionDef = _defs.get(option_name)
	return null if def == null else def.default_value


func option_is_set(option_name: StringName) -> bool:
	return _values.has(option_name)


func option_whole(option_name: StringName) -> int:
	return int(option(option_name))


func option_number(option_name: StringName) -> float:
	return float(option(option_name))


func option_flag(option_name: StringName) -> bool:
	return bool(option(option_name))


func option_word(option_name: StringName) -> StringName:
	return StringName(option(option_name))


func option_idents(option_name: StringName, out: Array[StringName]) -> void:
	out.clear()
	var held: Variant = option(option_name)
	if held != null:
		out.append_array(held)
