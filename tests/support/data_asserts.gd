## Shape check for records, shared by every module's schema test (ADR-0007 Validation 11).
class_name DataAsserts
extends RefCounted


## Returns what differs between `record`'s script variables (names not starting with `_`) and
## the fields of `spec`, plus a `<key>_set` bool for each `nullable()` field. Empty when they match.
static func record_shape_problems(record: Object, spec: RowSpec) -> PackedStringArray:
	var problems: PackedStringArray = PackedStringArray()
	var expected: Dictionary = {}
	for field: FieldSpec in spec.fields:
		expected[String(field.key)] = field.value_type()
		if field.is_nullable:
			expected[String(field.key) + "_set"] = TYPE_BOOL
	var actual: Dictionary = {}
	var script: Script = record.get_script() as Script
	for property: Dictionary in script.get_script_property_list():
		var name: String = property["name"]
		if name.begins_with("_") or not (int(property["usage"]) & PROPERTY_USAGE_SCRIPT_VARIABLE):
			continue
		actual[name] = property["type"]
	for name: String in expected:
		if not actual.has(name):
			problems.append("missing property %s" % name)
		elif actual[name] != expected[name]:
			problems.append("%s has type %d, expected %d" % [name, actual[name], expected[name]])
	for name: String in actual:
		if not expected.has(name):
			problems.append("extra property %s" % name)
	return problems
