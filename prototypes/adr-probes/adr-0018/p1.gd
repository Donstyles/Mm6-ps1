# PROTOTYPE - NOT FOR PRODUCTION
extends SceneTree
func _init() -> void:
	var parties: Array[PartyStats] = [RealParty.new(), FakeParty.new()]
	for p in parties:
		var c := ModifierChange.new(); c.value = 2.0
		var z := ModifierChange.new(); z.value = 0.0
		var list: Array[ModifierChange] = [c, z]
		var ans := ChangeAnswer.new()
		print(p.get_script().get_global_name(), " apply=", p.apply(list, ans), " idx=", ans.failed_index, " reason=", ans.reason)
		var b: Dictionary[StringName, float] = {&"might": 3.0}
		print(" bearer=", p.add_creature_bearer(5, b), " default=", p.with_default(2), " explicit=", p.with_default(2, 5))
	# untyped array passed where typed expected
	var untyped: Array = [ModifierChange.new()]
	var ans2 := ChangeAnswer.new()
	var ok = parties[0].apply(untyped, ans2)
	print("untyped passed: ", ok)
	quit()
